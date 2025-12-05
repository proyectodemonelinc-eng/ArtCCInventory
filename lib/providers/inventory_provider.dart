import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/inventory_service.dart';

class InventoryProvider with ChangeNotifier {
  final InventoryService _inventoryService = InventoryService();
  
  List<Product> _products = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  InventoryProvider() {
    _loadProducts();
  }

  // Cargar productos desde Firestore
  void _loadProducts() {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _inventoryService.getProducts().listen(
      (products) {
        _products = products;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (error) {
        _isLoading = false;
        _errorMessage = 'Error al cargar productos: $error';
        print('Error en stream de productos: $error');
        notifyListeners();
      },
    );
  }

  // Filtrar productos por búsqueda
  List<Product> get filteredProducts {
    if (_searchQuery.isEmpty) {
      return _products;
    }
    
    final query = _searchQuery.toLowerCase();
    return _products.where((product) {
      return product.nombre.toLowerCase().contains(query) ||
             product.codigoIdentidad.toLowerCase().contains(query) ||
             product.proveedor.toLowerCase().contains(query) ||
             product.kitLleva.toLowerCase().contains(query);
    }).toList();
  }

  // Establecer query de búsqueda
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // Agregar producto
  Future<bool> addProduct(Product product) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      // Verificar si el código ya existe
      final codigoExists = await _inventoryService.codigoExists(product.codigoIdentidad);
      if (codigoExists) {
        _isLoading = false;
        _errorMessage = 'El código de identidad ya existe';
        notifyListeners();
        return false;
      }

      final id = await _inventoryService.addProduct(product);
      if (id != null) {
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
        return true;
      } else {
        _isLoading = false;
        _errorMessage = 'Error al agregar el producto';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  // Actualizar producto
  Future<bool> updateProduct(Product product) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      // Verificar si el código ya existe (excluyendo el producto actual)
      final codigoExists = await _inventoryService.codigoExists(
        product.codigoIdentidad,
        excludeId: product.id,
      );
      if (codigoExists) {
        _isLoading = false;
        _errorMessage = 'El código de identidad ya existe';
        notifyListeners();
        return false;
      }

      final success = await _inventoryService.updateProduct(product);
      _isLoading = false;
      if (success) {
        _errorMessage = null;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Error al actualizar el producto';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  // Eliminar producto
  Future<bool> deleteProduct(String id) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final success = await _inventoryService.deleteProduct(id);
      _isLoading = false;
      if (success) {
        _errorMessage = null;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Error al eliminar el producto';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  // Actualizar stock
  Future<bool> updateStock(String id, int nuevaCantidad) async {
    try {
      _isLoading = true;
      notifyListeners();

      final success = await _inventoryService.updateStock(id, nuevaCantidad);
      _isLoading = false;
      return success;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error al actualizar stock: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  // Limpiar error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
