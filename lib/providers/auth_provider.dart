import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  
  User? _user;
  String _userRole = 'trabajador';
  String? _userDisplayName;
  bool _isLoading = false;
  String? _errorMessage;

  User? get user => _user;
  String get userRole => _userRole;
  String? get userDisplayName => _userDisplayName;
  bool get isAuthenticated => _user != null;
  bool get isOwner => _userRole == 'dueño';
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  AuthProvider() {
    _init();
  }

  void _init() {
    // SOLUCIÓN ALTERNATIVA: Listener simplificado que NO accede al User directamente
    _authService.authStateChanges.listen((User? user) async {
      print('🔔 Listener de authStateChanges activado');
      
      if (user != null) {
        // Esperar tiempo suficiente
        await Future.delayed(const Duration(milliseconds: 1200));
        
        try {
          // NO usar el objeto user del listener
          // Obtener UID de forma segura usando el wrapper
          // Esperar más tiempo antes de intentar
          await Future.delayed(const Duration(milliseconds: 500));
          
          // Intentar obtener UID sin acceder al User
          // Usar un enfoque completamente diferente
          final currentUser = _authService.currentUser;
          if (currentUser != null) {
            // Intentar obtener UID con manejo de errores robusto
            String? uid;
            for (int attempt = 0; attempt < 5; attempt++) {
              try {
                await Future.delayed(Duration(milliseconds: 200 * (attempt + 1)));
                uid = currentUser.uid;
                if (uid != null && uid.isNotEmpty) {
                  break;
                }
              } catch (e) {
                print('⚠️ Intento ${attempt + 1} falló al obtener UID: $e');
                if (attempt == 4) {
                  print('❌ No se pudo obtener UID después de 5 intentos');
                  // Continuar sin usuario, se reintentará más tarde
                  return;
                }
              }
            }
            
            if (uid != null && uid.isNotEmpty) {
              print('✅ UID obtenido: $uid');
              
              // Solo asignar el usuario después de tener el UID
              _user = currentUser;
              
              // Cargar datos desde Firestore
              _userRole = await _authService.getUserRole(uid);
              _userDisplayName = await _authService.getUserDisplayName(uid);
              
              // Obtener email y asegurar documento
              String? email = await _authService.getUserEmail(uid);
              if (email == null || email.isEmpty) {
                // Si no hay email, usar uno temporal
                email = 'user_$uid@temp.com';
              }
              
              await _authService.ensureUserDocumentExists(uid, email);
              
              print('✅ Usuario procesado. Rol: $_userRole');
            }
          }
        } catch (e) {
          print('⚠️ Error crítico en listener: $e');
          _user = null;
          _userRole = 'trabajador';
          _userDisplayName = null;
        }
      } else {
        _user = null;
        _userRole = 'trabajador';
        _userDisplayName = null;
      }
      
      notifyListeners();
    });
  }

  Future<void> checkAuthStatus() async {
    try {
      final currentUser = _authService.currentUser;
      if (currentUser != null) {
        // Esperar un momento para evitar error de pigeonUserDetails
        await Future.delayed(const Duration(milliseconds: 300));
        
        try {
          // Obtener UID de forma segura
          final uid = currentUser.uid;
          _user = currentUser;
          _userRole = await _authService.getUserRole(uid);
          _userDisplayName = await _authService.getUserDisplayName(uid);
        } catch (e) {
          print('⚠️ Error al verificar estado de autenticación: $e');
          _user = null;
          _userRole = 'trabajador';
          _userDisplayName = null;
        }
      } else {
        _user = null;
        _userRole = 'trabajador';
        _userDisplayName = null;
      }
    } catch (e) {
      print('⚠️ Error en checkAuthStatus: $e');
      _user = null;
      _userRole = 'trabajador';
      _userDisplayName = null;
    }
    notifyListeners();
  }

  Future<void> _loadUserData() async {
    if (_user != null) {
      try {
        // Obtener UID de forma segura
        final uid = _user!.uid;
        _userRole = await _authService.getUserRole(uid);
        _userDisplayName = await _authService.getUserDisplayName(uid);
        notifyListeners();
      } catch (e) {
        print('⚠️ Error al cargar datos del usuario: $e');
        // Intentar obtener el usuario actual de forma segura
        final currentUser = _authService.currentUser;
        if (currentUser != null) {
          try {
            final uid = currentUser.uid;
            _user = currentUser;
            _userRole = await _authService.getUserRole(uid);
            _userDisplayName = await _authService.getUserDisplayName(uid);
            notifyListeners();
          } catch (e2) {
            print('⚠️ Error al obtener usuario actual: $e2');
          }
        }
      }
    }
  }

  Future<void> _loadUserRole() async {
    if (_user != null) {
      _userRole = await _authService.getUserRole(_user!.uid);
      notifyListeners();
    }
  }

  // Cargar permisos (se llama desde fuera cuando se tiene el contexto)
  void loadPermissions(dynamic permissionsProvider) {
    permissionsProvider.loadPermissions(_userRole);
  }

  // Registrar nuevo usuario
  Future<bool> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
    required String role,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      print('Iniciando registro de usuario: $email');
      
      final userCredential = await _authService.registerWithEmailAndPassword(
        email: email,
        password: password,
        displayName: displayName,
        role: role,
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Tiempo de espera agotado. Verifica tu conexión a internet.');
        },
      );
      
      if (userCredential != null && userCredential.user != null) {
        _user = userCredential.user;
        _userRole = role;
        print('Usuario registrado exitosamente: ${_user?.uid}');
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _isLoading = false;
        _errorMessage = 'No se pudo crear el usuario';
        notifyListeners();
        return false;
      }
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      String errorMsg = 'Error al registrar usuario';
      
      switch (e.code) {
        case 'weak-password':
          errorMsg = 'La contraseña es muy débil';
          break;
        case 'email-already-in-use':
          errorMsg = 'Este email ya está registrado';
          break;
        case 'invalid-email':
          errorMsg = 'El email no es válido';
          break;
        case 'operation-not-allowed':
          errorMsg = 'Operación no permitida';
          break;
        default:
          errorMsg = 'Error: ${e.message ?? e.code}';
      }
      
      _errorMessage = errorMsg;
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error al registrar usuario: ${e.toString()}';
      print('Error en registro: $e');
      notifyListeners();
      return false;
    }
  }

  // Iniciar sesión con email y contraseña
  // MÉTODO 7: Confiar completamente en el listener de authStateChanges
  // NO acceder al objeto User en absoluto
  Future<bool> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      print('Iniciando sesión: $email');
      
      final userCredential = await _authService.signInWithEmailAndPassword(
        email: email,
        password: password,
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Tiempo de espera agotado. Verifica tu conexión a internet.');
        },
      );
      
      if (userCredential != null) {
        // MÉTODO 7: NO hacer nada más aquí
        // El listener de authStateChanges se encargará de todo:
        // - Obtener el usuario cuando esté completamente inicializado
        // - Asignar _user
        // - Cargar datos desde Firestore
        // - Crear documento si no existe
        // - Notificar a los listeners
        
        print('✅ Credenciales recibidas');
        print('⏳ Esperando que el listener de authStateChanges procese el usuario...');
        
        // Esperar un momento para que el listener procese
        // Pero NO intentar acceder al User aquí
        await Future.delayed(const Duration(milliseconds: 2000));
        
        // Verificar si el listener ya procesó el usuario
        if (_user != null) {
          print('✅ Usuario procesado por el listener. Rol: $_userRole');
        } else {
          print('⚠️ El usuario aún no ha sido procesado por el listener, pero el login fue exitoso');
          print('   El listener lo procesará en breve...');
        }
        
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _isLoading = false;
        _errorMessage = 'No se pudo iniciar sesión';
        notifyListeners();
        return false;
      }
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      String errorMsg = 'Error al iniciar sesión';
      
      switch (e.code) {
        case 'user-not-found':
          errorMsg = 'No existe una cuenta con este email';
          break;
        case 'wrong-password':
          errorMsg = 'Contraseña incorrecta';
          break;
        case 'invalid-email':
          errorMsg = 'El email no es válido';
          break;
        case 'user-disabled':
          errorMsg = 'Esta cuenta ha sido deshabilitada';
          break;
        case 'too-many-requests':
          errorMsg = 'Demasiados intentos. Intenta más tarde';
          break;
        default:
          errorMsg = 'Error: ${e.message ?? e.code}';
      }
      
      _errorMessage = errorMsg;
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error al iniciar sesión: ${e.toString()}';
      print('Error en login: $e');
      notifyListeners();
      return false;
    }
  }

  // Recuperar contraseña
  Future<bool> resetPassword(String email) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _authService.resetPassword(email);
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error al enviar email de recuperación: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    try {
      _isLoading = true;
      notifyListeners();
      
      await _authService.signOut();
      _user = null;
      _userRole = 'trabajador';
      _userDisplayName = null;
      _errorMessage = null;
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Error al cerrar sesión: ${e.toString()}';
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

