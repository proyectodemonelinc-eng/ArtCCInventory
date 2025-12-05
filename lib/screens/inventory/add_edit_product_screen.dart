import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/inventory_provider.dart';
import '../../models/product.dart';
import '../../utils/app_theme.dart';

class AddEditProductScreen extends StatefulWidget {
  final Product? product;

  const AddEditProductScreen({super.key, this.product});

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codigoController = TextEditingController();
  final _nombreController = TextEditingController();
  final _proveedorController = TextEditingController();
  final _kitController = TextEditingController();
  final _valorController = TextEditingController();
  final _cantidadComprarController = TextEditingController();
  final _cantidadActualController = TextEditingController();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _codigoController.text = widget.product!.codigoIdentidad;
      _nombreController.text = widget.product!.nombre;
      _proveedorController.text = widget.product!.proveedor;
      _kitController.text = widget.product!.kitLleva;
      _valorController.text = widget.product!.valorCompra.toStringAsFixed(0);
      _cantidadComprarController.text = widget.product!.cantidadAComprar.toString();
      _cantidadActualController.text = widget.product!.cantidadActual.toString();
    }
  }

  @override
  void dispose() {
    _codigoController.dispose();
    _nombreController.dispose();
    _proveedorController.dispose();
    _kitController.dispose();
    _valorController.dispose();
    _cantidadComprarController.dispose();
    _cantidadActualController.dispose();
    super.dispose();
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final product = Product(
        id: widget.product?.id ?? '',
        codigoIdentidad: _codigoController.text.trim(),
        nombre: _nombreController.text.trim(),
        proveedor: _proveedorController.text.trim(),
        kitLleva: _kitController.text.trim(),
        valorCompra: double.parse(_valorController.text.trim()),
        cantidadAComprar: int.parse(_cantidadComprarController.text.trim()),
        cantidadActual: int.parse(_cantidadActualController.text.trim()),
        createdAt: widget.product?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final provider = Provider.of<InventoryProvider>(context, listen: false);
      bool success;

      if (widget.product == null) {
        success = await provider.addProduct(product);
      } else {
        success = await provider.updateProduct(product);
      }

      setState(() => _isLoading = false);

      if (success && mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.product == null
                  ? 'Producto agregado exitosamente'
                  : 'Producto actualizado exitosamente',
            ),
            backgroundColor: Colors.green,
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              provider.errorMessage ?? 'Error al guardar el producto',
            ),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  Future<void> _deleteProduct() async {
    if (widget.product == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: Text(
          '¿Estás seguro de que deseas eliminar "${widget.product!.nombre}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      setState(() => _isLoading = true);
      final provider = Provider.of<InventoryProvider>(context, listen: false);
      final success = await provider.deleteProduct(widget.product!.id);
      setState(() => _isLoading = false);

      if (success && mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Producto eliminado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              provider.errorMessage ?? 'Error al eliminar el producto',
            ),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product == null ? 'Agregar Producto' : 'Editar Producto'),
        actions: [
          if (widget.product != null)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _isLoading ? null : _deleteProduct,
              color: AppTheme.error,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Código de identidad
                    TextFormField(
                      controller: _codigoController,
                      decoration: const InputDecoration(
                        labelText: 'Código de Identidad *',
                        hintText: 'Ej: PROD-001',
                        prefixIcon: Icon(Icons.qr_code),
                        border: OutlineInputBorder(),
                      ),
                      enabled: widget.product == null, // Solo editable al crear
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'El código de identidad es requerido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Nombre
                    TextFormField(
                      controller: _nombreController,
                      decoration: const InputDecoration(
                        labelText: 'Nombre del Producto *',
                        hintText: 'Ej: Kit Cianotipia',
                        prefixIcon: Icon(Icons.inventory_2),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'El nombre es requerido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Proveedor
                    TextFormField(
                      controller: _proveedorController,
                      decoration: const InputDecoration(
                        labelText: 'Proveedor *',
                        hintText: 'Ej: Proveedor ABC',
                        prefixIcon: Icon(Icons.business),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'El proveedor es requerido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Kit que lleva
                    TextFormField(
                      controller: _kitController,
                      decoration: const InputDecoration(
                        labelText: 'Qué Kit Lleva *',
                        hintText: 'Ej: Kit Sensorial Completo',
                        prefixIcon: Icon(Icons.shopping_bag),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'El kit es requerido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Valor de compra
                    TextFormField(
                      controller: _valorController,
                      decoration: const InputDecoration(
                        labelText: 'Valor de Compra *',
                        hintText: 'Ej: 35000',
                        prefixIcon: Icon(Icons.attach_money),
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'El valor de compra es requerido';
                        }
                        final valor = double.tryParse(value);
                        if (valor == null || valor < 0) {
                          return 'Ingrese un valor válido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Cantidad a comprar
                    TextFormField(
                      controller: _cantidadComprarController,
                      decoration: const InputDecoration(
                        labelText: 'Cantidad a Comprar *',
                        hintText: 'Ej: 10',
                        prefixIcon: Icon(Icons.shopping_cart),
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'La cantidad a comprar es requerida';
                        }
                        final cantidad = int.tryParse(value);
                        if (cantidad == null || cantidad < 0) {
                          return 'Ingrese una cantidad válida';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Cantidad actual (stock)
                    TextFormField(
                      controller: _cantidadActualController,
                      decoration: const InputDecoration(
                        labelText: 'Cantidad Actual (Stock) *',
                        hintText: 'Ej: 5',
                        prefixIcon: Icon(Icons.warehouse),
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'La cantidad actual es requerida';
                        }
                        final cantidad = int.tryParse(value);
                        if (cantidad == null || cantidad < 0) {
                          return 'Ingrese una cantidad válida';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),

                    // Botón guardar
                    ElevatedButton(
                      onPressed: _isLoading ? null : _saveProduct,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        widget.product == null ? 'Agregar Producto' : 'Guardar Cambios',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
