import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Wrapper seguro para evitar acceder al objeto User directamente
/// y prevenir el error de pigeonUserDetails
class SafeUserWrapper {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  /// Obtiene el UID del usuario actual de forma segura
  /// Retorna null si hay algún error
  Future<String?> getCurrentUserId() async {
    try {
      // Esperar un momento para que el usuario esté inicializado
      await Future.delayed(const Duration(milliseconds: 500));
      
      final user = _auth.currentUser;
      if (user == null) return null;
      
      // Intentar obtener el UID con múltiples reintentos
      for (int i = 0; i < 3; i++) {
        try {
          final uid = user.uid;
          return uid;
        } catch (e) {
          if (i < 2) {
            await Future.delayed(Duration(milliseconds: 300 * (i + 1)));
            continue;
          }
          print('⚠️ Error al obtener UID después de 3 intentos: $e');
          return null;
        }
      }
    } catch (e) {
      print('⚠️ Error crítico al obtener UID: $e');
      return null;
    }
    return null;
  }
  
  /// Obtiene el email del usuario desde Firestore
  /// Si no existe, intenta obtenerlo del usuario actual (con cuidado)
  Future<String?> getUserEmail(String uid) async {
    try {
      // Primero intentar desde Firestore
      final userDoc = await _firestore.collection('users').doc(uid).get();
      if (userDoc.exists && userDoc.data() != null) {
        final email = userDoc.data()!['email'] as String?;
        if (email != null && email.isNotEmpty) {
          return email;
        }
      }
      
      // Si no está en Firestore, intentar del usuario actual
      await Future.delayed(const Duration(milliseconds: 500));
      final user = _auth.currentUser;
      if (user != null) {
        try {
          final email = user.email;
          if (email != null && email.isNotEmpty) {
            return email;
          }
        } catch (e) {
          print('⚠️ No se pudo obtener email del usuario: $e');
        }
      }
    } catch (e) {
      print('⚠️ Error al obtener email: $e');
    }
    return null;
  }
  
  /// Verifica si el usuario está autenticado sin acceder al objeto User
  Future<bool> isUserAuthenticated() async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      final uid = await getCurrentUserId();
      return uid != null;
    } catch (e) {
      return false;
    }
  }
}
