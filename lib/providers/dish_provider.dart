import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/dish.dart';
import '../models/category.dart';
import '../services/api_service.dart';

class DishProvider with ChangeNotifier {
  List<Dish> _dishes = [];
  List<DishCategory> _categories = []; // Sử dụng DishCategory
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  DishCategory? _selectedCategory; // Sử dụng DishCategory

  // Getters
  List<Dish> get dishes => _dishes;
  List<DishCategory> get categories => _categories; // Sử dụng DishCategory
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  DishCategory? get selectedCategory => _selectedCategory; // Sử dụng DishCategory

  // Load data
  Future<void> loadDishes() async {
    _setLoading(true);
    try {
      print('Loading dishes with query: $_searchQuery, category: ${_selectedCategory?.name}');
      _dishes = await ApiService.getDishes(
        search: _searchQuery.isEmpty ? null : _searchQuery,
        categoryId: _selectedCategory?.id,
      );
      print('Loaded ${_dishes.length} dishes');
      _error = null;
    } catch (e) {
      print('Error loading dishes: $e');
      _error = e.toString();
      _dishes = []; // Clear dishes on error
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadCategories() async {
    try {
      print('Loading categories...');
      _categories = await ApiService.getCategories();
      print('Loaded ${_categories.length} categories');
      _error = null;
    } catch (e) {
      print('Error loading categories: $e');
      _error = e.toString();
      _categories = []; // Clear categories on error
    }
    notifyListeners();
  }

  // CRUD operations
  Future<void> createDish(Dish dish, File? imageFile) async {
    _setLoading(true);
    try {
      await ApiService.createDish(dish, imageFile);
      await loadDishes(); // Reload dishes
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateDish(String documentId, Dish dish, File? imageFile) async {
    _setLoading(true);
    try {
      await ApiService.updateDish(documentId, dish, imageFile);
      await loadDishes(); // Reload dishes
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteDish(String documentId) async {
    _setLoading(true);
    try {
      await ApiService.deleteDish(documentId);
      await loadDishes(); // Reload dishes
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  // Search and filter
  void setSearchQuery(String query) {
    _searchQuery = query;
    loadDishes();
  }

  void setSelectedCategory(DishCategory? category) { // Sử dụng DishCategory
    _selectedCategory = category;
    loadDishes();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = null;
    loadDishes();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}