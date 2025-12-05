import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'safe_user_wrapper.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final SafeUserWrapper _safeWrapper = SafeUserWrapper();

  // Obtener usuario actual
  User? get currentUser => _auth.currentUser;

  // Stream de cambios de autenticación
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Registrar nuevo usuario con email y contraseña
  Future<UserCredential?> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
    required String role, // 'dueño' o 'trabajador'
  }) async {
    try {
      print('🔵 Iniciando registro en Firebase Auth...');
      
      // Crear usuario en Firebase Authentication
      final UserCredential userCredential = 
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user == null) {
        throw Exception('No se pudo crear el usuario');
      }

      // Obtener datos del usuario de forma segura antes de pasar
      final uid = user.uid;
      // Usar el email del parámetro en lugar de extraerlo del user
      
      print('✅ Usuario creado en Firebase Auth: $uid');

      // No actualizamos displayName en Firebase Auth para evitar errores de tipo
      // Lo guardamos directamente en Firestore donde es más confiable
      
      // Guardar información del usuario en Firestore
      print('🔵 Guardando datos en Firestore...');
      await _saveUserDataDirectly(
        uid: uid,
        email: email,
        displayName: displayName,
        role: role,
      );

      print('✅ Registro completo exitoso');
      return userCredential;
    } catch (e, stackTrace) {
      print('❌ Error al registrar usuario:');
      print('   Error: $e');
      print('   Stack: $stackTrace');
      rethrow;
    }
  }

  // Iniciar sesión con email y contraseña
  // SOLUCIÓN ALTERNATIVA: Usar wrapper seguro y evitar User completamente
  Future<UserCredential?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      print('🔵 Iniciando sesión en Firebase Auth...');
      
      // Solo hacer el login, NO acceder al User
      final UserCredential userCredential = 
          await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      print('✅ Credenciales de autenticación recibidas');
      
      // Esperar un tiempo suficiente
      await Future.delayed(const Duration(milliseconds: 1500));
      
      // Intentar obtener el UID usando el wrapper seguro
      final uid = await _safeWrapper.getCurrentUserId();
      
      if (uid != null) {
        print('✅ UID obtenido de forma segura: $uid');
        
        // Verificar/crear documento en Firestore
        try {
          final userDoc = await _firestore.collection('users').doc(uid).get();
          if (!userDoc.exists) {
            print('⚠️ Usuario no existe en Firestore, creando documento...');
            await _saveUserDataDirectly(
              uid: uid,
              email: email,
              displayName: email.split('@')[0],
              role: 'trabajador',
            );
            print('✅ Documento creado en Firestore');
          } else {
            await _updateLastLogin(uid);
          }
        } catch (e) {
          print('⚠️ Error al verificar/crear documento: $e');
        }
      } else {
        print('⚠️ No se pudo obtener UID, el listener lo manejará');
      }
      
      return userCredential;
    } catch (e, stackTrace) {
      print('❌ Error al iniciar sesión:');
      print('   Error: $e');
      print('   Stack: $stackTrace');
      rethrow;
    }
  }

  // Guardar datos del usuario en Firestore (método antiguo - mantenido por compatibilidad)
  @Deprecated('Usar _saveUserDataDirectly en su lugar')
  Future<void> _saveUserData(
    User user, {
    String? displayName,
    String? role,
  }) async {
    // Obtener datos de forma segura
    final uid = user.uid;
    final email = user.email ?? '';
    await _saveUserDataDirectly(
      uid: uid,
      email: email,
      displayName: displayName,
      role: role,
    );
  }

  // Guardar datos del usuario en Firestore usando solo datos primitivos
  Future<void> _saveUserDataDirectly({
    required String uid,
    required String email,
    String? displayName,
    String? role,
    String? photoUrl,
  }) async {
    try {
      print('🔵 Intentando guardar usuario en Firestore...');
      print('   UID: $uid');
      print('   Email: $email');
      print('   DisplayName: $displayName');
      print('   Role: $role');
      
      final userDoc = _firestore.collection('users').doc(uid);
      
      final userData = {
        'uid': uid,
        'email': email,
        'displayName': displayName ?? '',
        'photoURL': photoUrl,
        'createdAt': FieldValue.serverTimestamp(),
        'lastLogin': FieldValue.serverTimestamp(),
        'role': role ?? 'trabajador', // Por defecto es trabajador
      };

      print('🔵 Datos preparados: $userData');
      print('🔵 Guardando en Firestore...');

      // Usar set con merge para no sobrescribir datos existentes
      await userDoc.set(userData, SetOptions(merge: true));
      
      print('✅ Usuario guardado exitosamente en Firestore: $uid');
      
      // Verificar que se guardó correctamente
      final doc = await userDoc.get();
      if (doc.exists) {
        print('✅ Verificación: Documento existe en Firestore');
        print('   Datos guardados: ${doc.data()}');
      } else {
        print('⚠️ ADVERTENCIA: Documento no existe después de guardar');
      }
    } on FirebaseException catch (e) {
      print('❌ Error de Firebase al guardar usuario:');
      print('   Código: ${e.code}');
      print('   Mensaje: ${e.message}');
      print('   Stack: ${e.stackTrace}');
      
      // Relanzar el error para que se muestre al usuario
      throw Exception('Error al guardar datos en Firestore: ${e.message}');
    } catch (e, stackTrace) {
      print('❌ Error inesperado al guardar usuario en Firestore:');
      print('   Error: $e');
      print('   Stack: $stackTrace');
      
      // Relanzar el error
      throw Exception('Error al guardar datos: $e');
    }
  }

  // Obtener email del usuario desde Firestore si existe, o usar fallback
  Future<String?> getUserEmail(String uid) async {
    try {
      final userDoc = await _firestore.collection('users').doc(uid).get();
      if (userDoc.exists && userDoc.data() != null) {
        final email = userDoc.data()!['email'] as String?;
        if (email != null && email.isNotEmpty) {
          return email;
        }
      }
    } catch (e) {
      print('⚠️ Error al obtener email desde Firestore: $e');
    }
    return null;
  }

  // Verificar y crear documento de usuario en Firestore si no existe
  Future<void> ensureUserDocumentExists(String uid, String email) async {
    try {
      final userDoc = await _firestore.collection('users').doc(uid).get();
      if (!userDoc.exists) {
        print('⚠️ Usuario no existe en Firestore, creando documento...');
        await _saveUserDataDirectly(
          uid: uid,
          email: email,
          displayName: email.split('@')[0],
          role: 'trabajador',
        );
        print('✅ Documento de usuario creado en Firestore');
      } else {
        print('✅ Usuario existe en Firestore');
        // Actualizar último login
        await _updateLastLogin(uid);
      }
    } catch (e) {
      print('⚠️ Error al verificar/crear documento en Firestore: $e');
      // No relanzamos el error
    }
  }

  // Actualizar último login
  Future<void> _updateLastLogin(String uid) async {
    try {
      print('🔵 Actualizando lastLogin para usuario: $uid');
      await _firestore.collection('users').doc(uid).update({
        'lastLogin': FieldValue.serverTimestamp(),
      });
      print('✅ lastLogin actualizado correctamente');
    } on FirebaseException catch (e) {
      print('❌ Error de Firebase al actualizar último login:');
      print('   Código: ${e.code}');
      print('   Mensaje: ${e.message}');
      // No relanzamos el error, es opcional
    } catch (e) {
      print('❌ Error inesperado al actualizar último login: $e');
      // No relanzamos el error, es opcional
    }
  }

  // Obtener rol del usuario
  Future<String> getUserRole(String uid) async {
    try {
      final userDoc = await _firestore.collection('users').doc(uid).get();
      if (userDoc.exists) {
        return userDoc.data()?['role'] ?? 'trabajador';
      }
      return 'trabajador';
    } catch (e) {
      print('Error al obtener rol: $e');
      return 'trabajador';
    }
  }

  // Obtener displayName del usuario desde Firestore
  Future<String> getUserDisplayName(String uid) async {
    try {
      final userDoc = await _firestore.collection('users').doc(uid).get();
      if (userDoc.exists) {
        final data = userDoc.data();
        if (data != null && data['displayName'] != null && data['displayName'].toString().isNotEmpty) {
          return data['displayName'] as String;
        }
        // Si no hay displayName, usar email
        if (data != null && data['email'] != null) {
          return (data['email'] as String).split('@')[0];
        }
      }
      return 'Usuario';
    } catch (e) {
      print('Error al obtener displayName: $e');
      return 'Usuario';
    }
  }

  // Cerrar sesión
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Recuperar contraseña
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      print('Error al enviar email de recuperación: $e');
      rethrow;
    }
  }
}

