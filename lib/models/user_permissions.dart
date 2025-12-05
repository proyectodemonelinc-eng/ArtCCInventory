// Modelo de permisos para usuarios
class UserPermissions {
  final String role;
  
  // Permisos de Inventario
  final bool canViewInventory;
  final bool canCreateProduct;
  final bool canEditProduct;
  final bool canDeleteProduct;
  
  // Permisos de Stock
  final bool canViewStock;
  final bool canAddStock;
  final bool canRemoveStock;
  final bool canModifyStock;
  
  // Permisos de Catálogos
  final bool canViewCatalogs;
  final bool canUploadCatalog;
  final bool canSendCatalog;
  final bool canDeleteCatalog;
  final bool canViewClients;
  final bool canAddClient;
  final bool canEditClient;
  final bool canDeleteClient;
  final bool canCategorizeClient;
  
  // Permisos de Costos
  final bool canViewInternalCosts;
  final bool canModifyInternalCosts;
  final bool canViewExternalCosts;
  final bool canModifyExternalCosts;
  
  // Permisos de Compras/Historial
  final bool canViewPurchases;
  final bool canAddPurchase;
  final bool canEditPurchase;
  final bool canDeletePurchase;
  
  // Permisos de Usuarios (solo dueños)
  final bool canViewUsers;
  final bool canCreateUser;
  final bool canEditUser;
  final bool canDeleteUser;
  final bool canChangeUserRole;

  UserPermissions({
    required this.role,
    required this.canViewInventory,
    required this.canCreateProduct,
    required this.canEditProduct,
    required this.canDeleteProduct,
    required this.canViewStock,
    required this.canAddStock,
    required this.canRemoveStock,
    required this.canModifyStock,
    required this.canViewCatalogs,
    required this.canUploadCatalog,
    required this.canSendCatalog,
    required this.canDeleteCatalog,
    required this.canViewClients,
    required this.canAddClient,
    required this.canEditClient,
    required this.canDeleteClient,
    required this.canCategorizeClient,
    required this.canViewInternalCosts,
    required this.canModifyInternalCosts,
    required this.canViewExternalCosts,
    required this.canModifyExternalCosts,
    required this.canViewPurchases,
    required this.canAddPurchase,
    required this.canEditPurchase,
    required this.canDeletePurchase,
    required this.canViewUsers,
    required this.canCreateUser,
    required this.canEditUser,
    required this.canDeleteUser,
    required this.canChangeUserRole,
  });

  // Factory para crear permisos según el rol
  factory UserPermissions.fromRole(String role) {
    if (role == 'dueño') {
      return UserPermissions.owner();
    } else {
      return UserPermissions.worker();
    }
  }

  // Permisos para dueño (acceso total)
  factory UserPermissions.owner() {
    return UserPermissions(
      role: 'dueño',
      // Inventario - TODO
      canViewInventory: true,
      canCreateProduct: true,
      canEditProduct: true,
      canDeleteProduct: true,
      // Stock - TODO
      canViewStock: true,
      canAddStock: true,
      canRemoveStock: true,
      canModifyStock: true,
      // Catálogos - TODO
      canViewCatalogs: true,
      canUploadCatalog: true,
      canSendCatalog: true,
      canDeleteCatalog: true,
      canViewClients: true,
      canAddClient: true,
      canEditClient: true,
      canDeleteClient: true,
      canCategorizeClient: true,
      // Costos - TODO (internos y externos)
      canViewInternalCosts: true,
      canModifyInternalCosts: true,
      canViewExternalCosts: true,
      canModifyExternalCosts: true,
      // Compras - TODO
      canViewPurchases: true,
      canAddPurchase: true,
      canEditPurchase: true,
      canDeletePurchase: true,
      // Usuarios - SOLO DUEÑOS
      canViewUsers: true,
      canCreateUser: true,
      canEditUser: true,
      canDeleteUser: true,
      canChangeUserRole: true,
    );
  }

  // Permisos para trabajador (limitado)
  factory UserPermissions.worker() {
    return UserPermissions(
      role: 'trabajador',
      // Inventario - Ver y modificar, NO eliminar
      canViewInventory: true,
      canCreateProduct: true,
      canEditProduct: true,
      canDeleteProduct: false,
      // Stock - Ver y modificar
      canViewStock: true,
      canAddStock: true,
      canRemoveStock: true,
      canModifyStock: true,
      // Catálogos - Ver y enviar, NO eliminar
      canViewCatalogs: true,
      canUploadCatalog: true,
      canSendCatalog: true,
      canDeleteCatalog: false,
      // Clientes - Ver y agregar, NO eliminar ni editar
      canViewClients: true,
      canAddClient: true,
      canEditClient: false,
      canDeleteClient: false,
      canCategorizeClient: true,
      // Costos - SOLO ver externos, NO modificar
      canViewInternalCosts: false,
      canModifyInternalCosts: false,
      canViewExternalCosts: true,
      canModifyExternalCosts: false,
      // Compras - Ver y agregar, NO eliminar ni editar
      canViewPurchases: true,
      canAddPurchase: true,
      canEditPurchase: false,
      canDeletePurchase: false,
      // Usuarios - NO acceso
      canViewUsers: false,
      canCreateUser: false,
      canEditUser: false,
      canDeleteUser: false,
      canChangeUserRole: false,
    );
  }
}

