<#
.SYNOPSIS
    Capture review screenshots from the running Almina Clothing app, then zip them.
.DESCRIPTION
    Walks the app screen by screen: prints the name and what to show, waits for
    Enter, then grabs a PNG with adb. Splash, font scaling and airplane mode are
    prepared and undone for you. Use -Prefix before/after to keep two runs apart,
    and -Only to recapture a few screens.
.EXAMPLE
    .\tools\capture_screens.ps1 -Prefix before
.EXAMPLE
    .\tools\capture_screens.ps1 -Only home_top,drawer,shop_grid
#>
[CmdletBinding()]
param(
    [string]   $Prefix = '',
    [string[]] $Only = @(),
    [string]   $Device = ''
)

$ErrorActionPreference = 'Stop'
$Root    = Split-Path -Parent $PSScriptRoot
$Package = 'com.example.cloths_app'
$MinSize = 10KB
# Used by the duplicate-frame and black-frame checks.
Add-Type -AssemblyName System.Drawing

# --- 1. adb: PATH first, then the standard SDK location ---------------------
$adb = (Get-Command adb -ErrorAction SilentlyContinue).Source
if (-not $adb) {
    $sdk = Join-Path $env:LOCALAPPDATA 'Android\Sdk\platform-tools\adb.exe'
    if (Test-Path $sdk) { $adb = $sdk }
}
if (-not $adb) {
    Write-Host 'adb not found. Install Android SDK Platform-Tools from' -ForegroundColor Red
    Write-Host 'https://developer.android.com/studio#command-line-tools-only' -ForegroundColor Red
    exit 1
}

# --- 2. One device, please ---------------------------------------------------
$devices = @(& $adb devices | Select-String "`tdevice$" | ForEach-Object { ($_ -split "`t")[0] })
if ($devices.Count -eq 0) {
    Write-Host 'No Android device connected. Plug one in and enable USB debugging.' -ForegroundColor Red
    exit 1
}
if ($devices.Count -gt 1 -and -not $Device) {
    Write-Host 'More than one device attached. Re-run with -Device <serial>:' -ForegroundColor Yellow
    $devices | ForEach-Object { Write-Host "  $_" }; exit 1
}
if ($Device) { $devices = @($Device | Where-Object { $devices -contains $_ }) }
$serial = $devices[0]
Write-Host "Device $serial via $adb" -ForegroundColor DarkGray

# --- 2b. The right app has to be in front -----------------------------------
$focus = (& $adb -s $serial shell dumpsys window | Select-String 'mCurrentFocus' | Select-Object -First 1)
$focusLine = if ($focus) { $focus.Line.Trim() } else { 'unknown' }
Write-Host "Foreground: $focusLine" -ForegroundColor DarkGray
if ($focusLine -notmatch [regex]::Escape($Package)) {
    Write-Host "The Almina app ($Package) is not in the foreground. Open it on the" -ForegroundColor Red
    Write-Host 'device, then run this again.' -ForegroundColor Red
    exit 1
}

# Hold the screen on for the whole run; always released in the finally below.
& $adb -s $serial shell svc power stayon true | Out-Null
try {

# --- helpers -----------------------------------------------------------------
# PowerShell's `>` re-encodes native stdout as text and corrupts PNG bytes, so
# the stream is copied through verbatim instead.
function Save-Screen {
    param([string]$Path)
    $p = [Diagnostics.Process]::Start([Diagnostics.ProcessStartInfo]@{
        FileName = $adb; Arguments = "-s $serial exec-out screencap -p"
        UseShellExecute = $false; RedirectStandardOutput = $true; CreateNoWindow = $true
    })
    $ms = [IO.MemoryStream]::new()
    $p.StandardOutput.BaseStream.CopyTo($ms); $p.WaitForExit()
    [IO.File]::WriteAllBytes($Path, $ms.ToArray())
}

# --- image inspection (System.Drawing ships with Windows, no extra packages) --
# $SkipTop drops the status bar so the clock doesn't make every frame differ.
function Get-Image {
    param([string]$Path, [int]$SkipTop = 150)
    $src = [System.Drawing.Bitmap]::FromFile($Path)
    $top = [Math]::Min($SkipTop, [int]($src.Height / 4))
    $w = $src.Width; $h = $src.Height - $top
    $crop = [System.Drawing.Bitmap]::new($w, $h, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($crop)
    $g.DrawImage($src, (New-Object System.Drawing.Rectangle 0, 0, $w, $h),
        (New-Object System.Drawing.Rectangle 0, $top, $w, $h), [System.Drawing.GraphicsUnit]::Pixel)
    $g.Dispose(); $src.Dispose()
    return $crop
}

# SHA256 of the pixels below the status bar.
function Get-BodyHash {
    param($Bitmap)
    $rect = [System.Drawing.Rectangle]::new(0, 0, $Bitmap.Width, $Bitmap.Height)
    $data = $Bitmap.LockBits($rect, [System.Drawing.Imaging.ImageLockMode]::ReadOnly,
        [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $len = [Math]::Abs($data.Stride) * $rect.Height
    $buf = [byte[]]::new($len)
    [System.Runtime.InteropServices.Marshal]::Copy($data.Scan0, $buf, 0, $len)
    $Bitmap.UnlockBits($data)
    return [BitConverter]::ToString(
        [System.Security.Cryptography.SHA256]::Create().ComputeHash($buf)).Replace('-', '')
}

# Share of sampled pixels that are essentially black, 0.0 to 1.0.
function Get-BlackRatio {
    param($Bitmap)
    $step = [Math]::Max(1, [int][Math]::Floor([Math]::Sqrt($Bitmap.Width * $Bitmap.Height / 20000.0)))
    $black = 0; $seen = 0
    for ($y = 0; $y -lt $Bitmap.Height; $y += $step) {
        for ($x = 0; $x -lt $Bitmap.Width; $x += $step) {
            $c = $Bitmap.GetPixel($x, $y); $seen++
            if ($c.R -lt 32 -and $c.G -lt 32 -and $c.B -lt 32) { $black++ }
        }
    }
    if ($seen -eq 0) { return 0.0 }
    return $black / $seen
}

# Setup some screens need, and how to undo it afterwards.
function Invoke-Prep {
    param([string]$Kind)
    switch ($Kind) {
        'relaunch' { & $adb -s $serial shell am force-stop $Package
                     & $adb -s $serial shell am start -n "$Package/.MainActivity" | Out-Null }
        'bigfont'   { & $adb -s $serial shell settings put system font_scale 1.30 | Out-Null }
        'offline'   { & $adb -s $serial shell cmd connectivity airplane-mode enable | Out-Null }
    }
}
function Clear-Prep {
    param([string]$Kind)
    switch ($Kind) {
        'bigfont'   { & $adb -s $serial shell settings put system font_scale 1.00 | Out-Null }
        'offline'   { & $adb -s $serial shell cmd connectivity airplane-mode disable | Out-Null }
    }
}

# --- 3. Screens to capture. Prep: '', relaunch, bigfont or offline ----------
$List = @(
    @{ N = 'splash';                P = 'relaunch'; H = 'Relaunching - catch the splash as fast as possible.' }
    @{ N = 'home_top';              H = 'Home, scrolled to the very top.' }
    @{ N = 'home_scrolled';         H = 'Home, scrolled to Best Sellers / New in.' }
    @{ N = 'drawer';                H = 'Home, menu drawer open.' }
    @{ N = 'search_overlay';        H = 'Shop search open, a few letters typed.' }
    @{ N = 'search_no_results';     H = 'Shop search with a query that matches nothing.' }
    @{ N = 'shop_grid';             H = 'Shop tab, product grid in view.' }
    @{ N = 'shop_filter_sheet';     H = 'Shop, Filter bottom sheet open.' }
    @{ N = 'shop_sort_sheet';       H = 'Shop, Sort bottom sheet open.' }
    @{ N = 'product_top';           H = 'Product detail at the top (gallery).' }
    @{ N = 'product_scrolled';      H = 'Product detail, scrolled to size and details.' }
    @{ N = 'product_no_size_error'; H = 'Product detail, Add to bag tapped with no size chosen.' }
    @{ N = 'cart_empty';            H = 'Bag tab, empty.' }
    @{ N = 'cart_with_items';       H = 'Bag tab, 2 or more items.' }
    @{ N = 'wishlist_empty';        H = 'Wishlist tab, empty.' }
    @{ N = 'wishlist_with_items';   H = 'Wishlist tab, with saved items.' }
    @{ N = 'checkout_top';          H = 'Checkout, first step (shipping).' }
    @{ N = 'checkout_validation';   H = 'Checkout, empty required fields submitted.' }
    @{ N = 'order_success';         H = 'Order success (only with a real test order).' }
    @{ N = 'profile_logged_out';    H = 'Profile tab, logged out.' }
    @{ N = 'login';                 H = 'Login screen.' }
    @{ N = 'login_error';           H = 'Login with a wrong password, error showing.' }
    @{ N = 'signup';                H = 'Create account screen.' }
    @{ N = 'forgot_password';       H = 'Forgot password screen.' }
    @{ N = 'profile_logged_in';     H = 'Profile tab, logged in with a test account.' }
    @{ N = 'orders_list';           H = 'Orders list.' }
    @{ N = 'order_detail';          H = 'One order''s detail page.' }
    @{ N = 'about';                 H = 'Our story.' }
    @{ N = 'contact';               H = 'Customer care.' }
    @{ N = 'text_scale_home';       P = 'bigfont'; H = 'Home, system font at its largest.' }
    @{ N = 'text_scale_product';    P = 'bigfont'; H = 'Product detail, system font at its largest.' }
    @{ N = 'offline_home';          P = 'offline'; H = 'Home with airplane mode on.' }
)
# Accept both `-Only a,b` and `-Only a -Only b`, including when the script is
# launched via `powershell -File`, where the list arrives as one string.
if ($Only) { $Only = @($Only -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }
if ($Only.Count) { $List = $List | Where-Object { $Only -contains $_.N } }

# --- 4. Walk the list, capturing as you go ---------------------------------
$tag = if ($Prefix) { "${Prefix}_" } else { '' }
$dir = Join-Path $Root ("screenshots_{0}{1}_{2}" -f $tag, (Get-Date -Format 'yyyyMMdd'), (Get-Date -Format 'HHmm'))
New-Item -ItemType Directory -Path $dir | Out-Null
Write-Host "Capturing to $dir" -ForegroundColor Cyan

$last = -1; $n = 0; $prevHash = ''; $flagged = @()
foreach ($s in $List) {
    $n++
    Write-Host ''
    Write-Host ("[{0}/{1}] {2}" -f $n, $List.Count, $s.N) -ForegroundColor Yellow
    Write-Host "    $($s.H)"
    if ($s.P) { Write-Host '    (preparing the device...)'; Invoke-Prep $s.P }

    $ans = Read-Host '    Enter to capture, s to skip, r to retake the previous'
    if ($ans -eq 'r' -and $last -ge 0) {
        $n--; $s = $List[$n - 1]
        if ($s.P) { Invoke-Prep $s.P }
        Read-Host '    Enter to capture the replacement'
    } elseif ($ans -eq 's') { Clear-Prep $s.P; continue }

    $file = Join-Path $dir ('{0}{1:00}_{2}.png' -f $tag, $n, $s.N)

    # Capture, then keep going until the frame looks plausible. Retakes are
    # capped so a screen that never satisfies the check still moves on.
    $hash = ''; $problem = ''; $tries = 0
    while ($true) {
        Start-Sleep -Seconds 2      # let animations and image loads settle
        Save-Screen $file
        try {
            $bmp = Get-Image $file
            try {
                $hash = Get-BodyHash $bmp
                $black = Get-BlackRatio $bmp
            } finally { $bmp.Dispose() }
            $problem = if ($black -gt 0.98) {
                'Black frame - the app may have crashed or the screen is locked'
            } elseif ($prevHash -and $hash -eq $prevHash) {
                'Same as previous screen - did you navigate?'
            } else { '' }
        } catch {
            $problem = "Could not inspect the image ($($_.Exception.Message))"
        }

        if (-not $problem) { break }
        Write-Host "    $problem" -ForegroundColor Red
        $tries++
        if ($tries -gt 2) { Write-Host '    giving up on this one, keeping it' -ForegroundColor DarkYellow; $problem = 'kept'; break }
        $again = Read-Host '    Enter to retake, s to keep it and move on'
        if ($again -eq 's') { $problem = 'kept'; break }
    }

    Write-Host "    saved $n - $($s.N)" -ForegroundColor DarkGreen
    if ($problem -eq 'kept') { $flagged += "$($s.N): $problem" }
    if ($hash) { $prevHash = $hash }
    $last = $n
    Clear-Prep $s.P
}

# --- 5. Check every PNG is real, then bundle --------------------------------
$pngs = Get-ChildItem (Join-Path $dir '*.png') | Sort-Object Name
$thin = $pngs | Where-Object { $_.Length -le $MinSize }
Write-Host ''
if ($thin) {
    Write-Host 'Too small to be a real screenshot - check the app was on screen:' -ForegroundColor Red
    $thin | ForEach-Object { Write-Host "    $($_.Name)  $([math]::Round($_.Length / 1KB, 1)) KB" }
} else { Write-Host "All $($pngs.Count) screenshots are over 10 KB." -ForegroundColor Green }
if ($flagged) {
    Write-Host ''
    Write-Host 'You accepted these after a warning:' -ForegroundColor Yellow
    $flagged | ForEach-Object { Write-Host "    $_" }
}

$suffix = if ($Prefix) { "_$Prefix" } else { '' }
$zip = Join-Path $Root "almina_screenshots$suffix.zip"
if (Test-Path $zip) { Remove-Item $zip }
Compress-Archive -Path (Join-Path $dir '*.png') -DestinationPath $zip
Write-Host ''
Write-Host "Zip:  $zip" -ForegroundColor Cyan
Write-Host "Files: $($pngs.Count)"

# --- 6. Hand the screen back to the device ---------------------------------
} finally {
    & $adb -s $serial shell svc power stayon false | Out-Null
}
