import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/permissions_provider.dart';
import 'auth/login_screen.dart';
import 'welcome_screen.dart';
import 'home/home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      
      // Esperar un momento para mostrar el splash
      await Future.delayed(const Duration(seconds: 1));
      
      if (!mounted) return;
      
      // Verificar estado de autenticación con timeout
      await authProvider.checkAuthStatus().timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          print('⚠️ Timeout al verificar autenticación, continuando...');
        },
      );
      
      if (!mounted) return;
      
      // Navegar según el estado de autenticación
      if (authProvider.isAuthenticated) {
        // Cargar permisos antes de ir a Home
        final permissionsProvider = Provider.of<PermissionsProvider>(context, listen: false);
        authProvider.loadPermissions(permissionsProvider);
        
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const WelcomeScreen()),
        );
      }
    } catch (e) {
      print('❌ Error en splash screen: $e');
      // Si hay error, ir a welcome screen de todas formas
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const WelcomeScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1E3A5F), // Azul oscuro
              Color(0xFF2C2C2C), // Gris oscuro
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo de ArtCC (temporal, luego se reemplazará con imagen)
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.science,
                  size: 60,
                  color: Color(0xFF1E3A5F),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'ARTCC',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'ARTE + CIENCIA + CONCIENCIA',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 48),
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

