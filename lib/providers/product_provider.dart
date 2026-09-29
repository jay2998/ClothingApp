import 'package:flutter/foundation.dart';
import '../core/api/api_client.dart';
import '../core/api/api_endpoints.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';

enum SortOption {
  featured('featured', 'Featured'),
  priceAsc('price-asc', 'Price: low to high'),
  priceDesc('price-desc', 'Price: high to low'),
  nameAsc('name', 'Name: A to Z');

  final String key;
  final String label;
  const SortOption(this.key, this.label);
}

class ProductProvider extends ChangeNotifier {
  final ApiClient _api = ApiClient();

  List<ProductModel> _products = [];
  List<CategoryModel> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;

  String _searchQuery = '';
  String _selectedCategory = 'All Products';
  String _selectedDepartment = 'All'; // 'All', 'Men', 'Women', 'Kids'
  SortOption _selectedSort = SortOption.featured;

  bool _isFiltering = false;
  bool get isFiltering => _isFiltering;

  List<ProductModel> get allProducts => _products;
  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  String get selectedDepartment => _selectedDepartment;
  SortOption get selectedSort => _selectedSort;

  List<ProductModel> get filteredProducts {
    final pool = _products;
    final query = _searchQuery.trim().toLowerCase();
    final selectedCat = _selectedCategory.trim().toLowerCase();
    final isAllCat = selectedCat.isEmpty || selectedCat == 'all' || selectedCat == 'all products';
    final dept = _selectedDepartment.trim().toLowerCase();
    final isAllDept = dept.isEmpty || dept == 'all';

    List<ProductModel> list = pool.where((p) {
      final pCatName = (p.categoryName ?? '').trim().toLowerCase();
      final pDept = (p.department ?? '').trim().toLowerCase();

      final matchesCat = isAllCat || pCatName.contains(selectedCat) || selectedCat.contains(pCatName);
      final matchesDept = isAllDept || pDept == dept;
      final matchesQuery = query.isEmpty ||
          p.title.toLowerCase().contains(query) ||
          (p.description != null && p.description!.toLowerCase().contains(query)) ||
          pCatName.contains(query);

      return matchesCat && matchesDept && matchesQuery;
    }).toList();

    switch (_selectedSort) {
      case SortOption.priceAsc:
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case SortOption.priceDesc:
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case SortOption.nameAsc:
        list.sort((a, b) => a.title.compareTo(b.title));
        break;
      case SortOption.featured:
        break;
    }
    return list;
  }

  List<ProductModel> get menProducts =>
      _products.where((p) => p.department?.toLowerCase() == 'men').toList();

  List<ProductModel> get womenProducts =>
      _products.where((p) => p.department?.toLowerCase() == 'women').toList();

  List<ProductModel> get kidsProducts =>
      _products.where((p) => p.department?.toLowerCase() == 'kids').toList();

  List<ProductModel> get bestSellers =>
      _products.where((p) => p.isBestSeller || p.rating >= 4.8).take(6).toList();

  List<ProductModel> get newArrivals =>
      _products.where((p) => p.isNewArrival || p.tag == 'New').take(6).toList();

  List<ProductModel> get saleProducts =>
      _products.where((p) => p.tag == 'Sale' || p.hasDiscount).take(6).toList();

  ProductProvider() {
    loadProducts();
    loadCategories();
  }

  int _currentPage = 1;
  final int _pageSize = 8;
  final bool _hasMore = true;
  bool _isLoadingMore = false;

  int get currentPage => _currentPage;
  bool get hasMore => _hasMore;
  bool get isLoadingMore => _isLoadingMore;

  List<ProductModel> get paginatedProducts {
    final list = filteredProducts;
    final end = (_currentPage * _pageSize).clamp(0, list.length);
    return list.take(end).toList();
  }

  bool get canLoadMore => (_currentPage * _pageSize) < filteredProducts.length;

  Future<void> loadMore() async {
    if (_isLoadingMore || !canLoadMore) return;
    _isLoadingMore = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 300));
    _currentPage++;
    _isLoadingMore = false;
    notifyListeners();
  }

  Future<void> loadProducts() async {
    _isLoading = true;
    _errorMessage = null;
    _currentPage = 1;
    notifyListeners();

    try {
      final response = await _api.get(ApiEndpoints.products);
      final data = response.data;
      List rawList = [];
      if (data is List) {
        rawList = data;
      } else if (data is Map && data['data'] is List) {
        rawList = data['data'];
      } else if (data is Map && data['products'] is List) {
        rawList = data['products'];
      }

      _products = rawList.map((e) => ProductModel.fromJson(e as Map<String, dynamic>)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _products = [];
      _errorMessage = 'Failed to connect to backend server.';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadCategories() async {
    try {
      final response = await _api.get(ApiEndpoints.categories);
      final data = response.data;
      List rawList = [];
      if (data is List) {
        rawList = data;
      } else if (data is Map && data['data'] is List) {
        rawList = data['data'];
      }
      _categories = rawList.map((e) => CategoryModel.fromJson(e as Map<String, dynamic>)).toList();
      notifyListeners();
    } catch (_) {
      _categories = [];
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _currentPage = 1;
    _isFiltering = true;
    notifyListeners();
    Future.delayed(const Duration(milliseconds: 200), () {
      _isFiltering = false;
      notifyListeners();
    });
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    _currentPage = 1;
    _isFiltering = true;
    notifyListeners();
    Future.delayed(const Duration(milliseconds: 200), () {
      _isFiltering = false;
      notifyListeners();
    });
  }

  void setSelectedDepartment(String department) {
    _selectedDepartment = department;
    _currentPage = 1;
    _isFiltering = true;
    notifyListeners();
    Future.delayed(const Duration(milliseconds: 200), () {
      _isFiltering = false;
      notifyListeners();
    });
  }

  void setSelectedSort(SortOption sort) {
    _selectedSort = sort;
    _currentPage = 1;
    _isFiltering = true;
    notifyListeners();
    Future.delayed(const Duration(milliseconds: 200), () {
      _isFiltering = false;
      notifyListeners();
    });
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = 'All Products';
    _selectedDepartment = 'All';
    _selectedSort = SortOption.featured;
    _currentPage = 1;
    _isFiltering = true;
    notifyListeners();
    Future.delayed(const Duration(milliseconds: 200), () {
      _isFiltering = false;
      notifyListeners();
    });
  }

  Future<ProductModel?> fetchProductBySlug(String slug) async {
    final local = _products.where((p) => p.slug == slug || p.id.toString() == slug).firstOrNull;
    if (local != null) return local;

    try {
      final response = await _api.get(ApiEndpoints.productBySlug(slug));
      final data = response.data;
      final raw = data['data'] ?? data['product'] ?? data;
      if (raw is Map<String, dynamic>) {
        return ProductModel.fromJson(raw);
      }
    } catch (_) {}
    return null;
  }
}
