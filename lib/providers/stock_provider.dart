import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/inventory_service.dart';

class StockProvider with ChangeNotifier {
  final InventoryService _inventoryService = InventoryService();
  
  List<Product> _products = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _filterType = 'todos'; // 'todos', 'stockBajo', 'sinStock', 'conStock'

  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get filterType => _filterType;

  StockProvider() {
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

  // Filtrar productos según búsqueda y filtro
  List<Product> get filteredProducts {
    List<Product> filtered = _products;

    // Aplicar filtro de tipo
    switch (_filterType) {
      case 'stockBajo':
        filtered = filtered.where((p) => p.cantidadActual > 0 && p.cantidadActual < 5).toList();
        break;
      case 'sinStock':
        filtered = filtered.where((p) => p.cantidadActual == 0).toList();
        break;
      case 'conStock':
        filtered = filtered.where((p) => p.cantidadActual > 0).toList();
        break;
      case 'todos':
      default:
        // No filtrar por tipo
        break;
    }

    // Aplicar búsqueda
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((product) {
        return product.nombre.toLowerCase().contains(query) ||
               product.codigoIdentidad.toLowerCase().contains(query) ||
               product.proveedor.toLowerCase().contains(query) ||
               product.kitLleva.toLowerCase().contains(query);
      }).toList();
    }

    // Ordenar por cantidad actual (menor primero para ver los que necesitan atención)
    filtered.sort((a, b) => a.cantidadActual.compareTo(b.cantidadActual));

    return filtered;
  }

  // Estadísticas de stock
  int get totalProductos => _products.length;
  int get productosConStock => _products.where((p) => p.cantidadActual > 0).length;
  int get productosSinStock => _products.where((p) => p.cantidadActual == 0).length;
  int get productosStockBajo => _products.where((p) => p.cantidadActual > 0 && p.cantidadActual < 5).length;
  int get totalUnidadesStock => _products.fold(0, (sum, p) => sum + p.cantidadActual);

  // Establecer query de búsqueda
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // Establecer tipo de filtro
  void setFilterType(String type) {
    _filterType = type;
    notifyListeners();
  }

  // Actualizar stock de un producto
  Future<bool> updateStock(String productId, int nuevaCantidad) async {
    try {
      _isLoading = true;
      notifyListeners();

      final success = await _inventoryService.updateStock(productId, nuevaCantidad);
      _isLoading = false;
      
      if (success) {
        _errorMessage = null;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Error al actualizar el stock';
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

  // Incrementar stock
  Future<bool> incrementStock(String productId, int cantidad) async {
    try {
      final product = _products.firstWhere((p) => p.id == productId);
      final nuevaCantidad = product.cantidadActual + cantidad;
      return await updateStock(productId, nuevaCantidad);
    } catch (e) {
      _errorMessage = 'Error: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  // Decrementar stock
  Future<bool> decrementStock(String productId, int cantidad) async {
    try {
      final product = _products.firstWhere((p) => p.id == productId);
      final nuevaCantidad = (product.cantidadActual - cantidad).clamp(0, double.infinity).toInt();
      return await updateStock(productId, nuevaCantidad);
    } catch (e) {
      _errorMessage = 'Error: ${e.toString()}';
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
