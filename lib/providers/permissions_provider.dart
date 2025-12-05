import 'package:flutter/foundation.dart';
import '../models/user_permissions.dart';

class PermissionsProvider with ChangeNotifier {
  UserPermissions? _permissions;

  UserPermissions? get permissions => _permissions;
  
  bool get isOwner => _permissions?.role == 'dueño';
  bool get isWorker => _permissions?.role == 'trabajador';

  // Cargar permisos según el rol
  void loadPermissions(String role) {
    _permissions = UserPermissions.fromRole(role);
    notifyListeners();
  }

  // Verificar permisos específicos
  bool can(String permission) {
    if (_permissions == null) return false;
    
    switch (permission) {
      // Inventario
      case 'view_inventory': return _permissions!.canViewInventory;
      case 'create_product': return _permissions!.canCreateProduct;
      case 'edit_product': return _permissions!.canEditProduct;
      case 'delete_product': return _permissions!.canDeleteProduct;
      
      // Stock
      case 'view_stock': return _permissions!.canViewStock;
      case 'add_stock': return _permissions!.canAddStock;
      case 'remove_stock': return _permissions!.canRemoveStock;
      case 'modify_stock': return _permissions!.canModifyStock;
      
      // Catálogos
      case 'view_catalogs': return _permissions!.canViewCatalogs;
      case 'upload_catalog': return _permissions!.canUploadCatalog;
      case 'send_catalog': return _permissions!.canSendCatalog;
      case 'delete_catalog': return _permissions!.canDeleteCatalog;
      
      // Clientes
      case 'view_clients': return _permissions!.canViewClients;
      case 'add_client': return _permissions!.canAddClient;
      case 'edit_client': return _permissions!.canEditClient;
      case 'delete_client': return _permissions!.canDeleteClient;
      case 'categorize_client': return _permissions!.canCategorizeClient;
      
      // Costos
      case 'view_internal_costs': return _permissions!.canViewInternalCosts;
      case 'modify_internal_costs': return _permissions!.canModifyInternalCosts;
      case 'view_external_costs': return _permissions!.canViewExternalCosts;
      case 'modify_external_costs': return _permissions!.canModifyExternalCosts;
      
      // Compras
      case 'view_purchases': return _permissions!.canViewPurchases;
      case 'add_purchase': return _permissions!.canAddPurchase;
      case 'edit_purchase': return _permissions!.canEditPurchase;
      case 'delete_purchase': return _permissions!.canDeletePurchase;
      
      // Usuarios
      case 'view_users': return _permissions!.canViewUsers;
      case 'create_user': return _permissions!.canCreateUser;
      case 'edit_user': return _permissions!.canEditUser;
      case 'delete_user': return _permissions!.canDeleteUser;
      case 'change_user_role': return _permissions!.canChangeUserRole;
      
      default: return false;
    }
  }
}

