import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../utils/app_theme.dart';

class UpdateStockDialog extends StatefulWidget {
  final Product product;
  final Function(int) onUpdate;

  const UpdateStockDialog({
    super.key,
    required this.product,
    required this.onUpdate,
  });

  @override
  State<UpdateStockDialog> createState() => _UpdateStockDialogState();
}

class _UpdateStockDialogState extends State<UpdateStockDialog> {
  final _controller = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _controller.text = widget.product.cantidadActual.toString();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleUpdate() {
    final cantidad = int.tryParse(_controller.text);
    if (cantidad == null || cantidad < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingrese una cantidad válida'),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    widget.onUpdate(cantidad);
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Actualizar Stock: ${widget.product.nombre}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Código: ${widget.product.codigoIdentidad}',
            style: TextStyle(
              color: AppTheme.textGray,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            decoration: const InputDecoration(
              labelText: 'Cantidad Actual',
              hintText: 'Ingrese la cantidad',
              prefixIcon: Icon(Icons.warehouse),
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            autofocus: true,
            enabled: !_isLoading,
          ),
          const SizedBox(height: 8),
          Text(
            'Stock actual: ${widget.product.cantidadActual}',
            style: TextStyle(
              color: AppTheme.textGray,
              fontSize: 12,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _handleUpdate,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryBlue,
            foregroundColor: Colors.white,
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Actualizar'),
        ),
      ],
    );
  }
}
