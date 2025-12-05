import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class InventoryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'products';

  // Obtener todos los productos
  Stream<List<Product>> getProducts() {
    return _firestore
        .collection(_collection)
        .orderBy('nombre')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Product.fromFirestore(doc.data(), doc.id))
          .toList();
    });
  }

  // Obtener un producto por ID
  Future<Product?> getProductById(String id) async {
    try {
      final doc = await _firestore.collection(_collection).doc(id).get();
      if (doc.exists) {
        return Product.fromFirestore(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      print('Error al obtener producto: $e');
      return null;
    }
  }

  // Buscar productos por código de identidad
  Future<List<Product>> searchByCodigo(String codigo) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('codigoIdentidad', isEqualTo: codigo)
          .get();
      
      return snapshot.docs
          .map((doc) => Product.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e) {
      print('Error al buscar producto: $e');
      return [];
    }
  }

  // Buscar productos por nombre
  Stream<List<Product>> searchByName(String query) {
    return _firestore
        .collection(_collection)
        .where('nombre', isGreaterThanOrEqualTo: query)
        .where('nombre', isLessThanOrEqualTo: '$query\uf8ff')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Product.fromFirestore(doc.data(), doc.id))
          .toList();
    });
  }

  // Agregar un nuevo producto
  Future<String?> addProduct(Product product) async {
    try {
      final docRef = _firestore.collection(_collection).doc();
      final productData = product.copyWith(
        id: docRef.id,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ).toFirestore();
      
      // Agregar timestamps de Firestore
      productData['createdAt'] = FieldValue.serverTimestamp();
      productData['updatedAt'] = FieldValue.serverTimestamp();
      
      await docRef.set(productData);
      print('✅ Producto agregado: ${product.nombre}');
      return docRef.id;
    } catch (e) {
      print('❌ Error al agregar producto: $e');
      return null;
    }
  }

  // Actualizar un producto
  Future<bool> updateProduct(Product product) async {
    try {
      final productData = product.copyWith(
        updatedAt: DateTime.now(),
      ).toFirestore();
      
      // Usar timestamp de Firestore
      productData['updatedAt'] = FieldValue.serverTimestamp();
      
      await _firestore
          .collection(_collection)
          .doc(product.id)
          .update(productData);
      print('✅ Producto actualizado: ${product.nombre}');
      return true;
    } catch (e) {
      print('❌ Error al actualizar producto: $e');
      return false;
    }
  }

  // Eliminar un producto
  Future<bool> deleteProduct(String id) async {
    try {
      await _firestore.collection(_collection).doc(id).delete();
      print('✅ Producto eliminado: $id');
      return true;
    } catch (e) {
      print('❌ Error al eliminar producto: $e');
      return false;
    }
  }

  // Verificar si un código de identidad ya existe
  Future<bool> codigoExists(String codigo, {String? excludeId}) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('codigoIdentidad', isEqualTo: codigo)
          .get();
      
      if (excludeId != null) {
        // Excluir el producto actual si estamos editando
        return snapshot.docs.any((doc) => doc.id != excludeId);
      }
      
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      print('Error al verificar código: $e');
      return false;
    }
  }

  // Actualizar cantidad actual (stock)
  Future<bool> updateStock(String id, int nuevaCantidad) async {
    try {
      await _firestore.collection(_collection).doc(id).update({
        'cantidadActual': nuevaCantidad,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      print('Error al actualizar stock: $e');
      return false;
    }
  }
}
