import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';

class CatalogsScreen extends StatelessWidget {
  const CatalogsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.folder,
              size: 80,
              color: AppTheme.accentPurple,
            ),
            const SizedBox(height: 16),
            Text(
              'Catálogos',
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Subir y enviar catálogos a clientes',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppTheme.textGray,
                  ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Próximamente: Gestión de catálogos y clientes',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }
}

