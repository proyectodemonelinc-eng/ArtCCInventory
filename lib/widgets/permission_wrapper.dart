import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/permissions_provider.dart';

/// Widget que muestra contenido solo si el usuario tiene el permiso requerido
class PermissionWrapper extends StatelessWidget {
  final String permission;
  final Widget child;
  final Widget? fallback;

  const PermissionWrapper({
    super.key,
    required this.permission,
    required this.child,
    this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    final permissionsProvider = Provider.of<PermissionsProvider>(context);
    
    if (permissionsProvider.can(permission)) {
      return child;
    }
    
    return fallback ?? const SizedBox.shrink();
  }
}

/// Widget que muestra un botón solo si el usuario tiene el permiso
class PermissionButton extends StatelessWidget {
  final String permission;
  final Widget button;
  final VoidCallback? onPressed;

  const PermissionButton({
    super.key,
    required this.permission,
    required this.button,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final permissionsProvider = Provider.of<PermissionsProvider>(context);
    
    if (!permissionsProvider.can(permission)) {
      return const SizedBox.shrink();
    }
    
    return button;
  }
}

