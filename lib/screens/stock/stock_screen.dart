import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/stock_provider.dart';
import '../../models/product.dart';
import '../../utils/app_theme.dart';
import 'update_stock_dialog.dart';

class StockScreen extends StatefulWidget {
  const StockScreen({super.key});

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stock'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterDialog(context),
            tooltip: 'Filtros',
          ),
        ],
      ),
      body: Column(
        children: [
          // Estadísticas
          _buildStatistics(),
          
          // Barra de búsqueda
          _buildSearchBar(),
          
          // Lista de productos
          Expanded(
            child: Consumer<StockProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading && provider.products.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.errorMessage != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: AppTheme.error,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          provider.errorMessage!,
                          style: TextStyle(color: AppTheme.error),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => provider.clearError(),
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  );
                }

                final products = provider.filteredProducts;

                if (products.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.warehouse_outlined,
                          size: 80,
                          color: AppTheme.textGray,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          provider.searchQuery.isEmpty
                              ? 'No hay productos en el stock'
                              : 'No se encontraron productos',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: AppTheme.textGray,
                              ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    // El stream se actualiza automáticamente
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      return _buildStockCard(context, products[index], provider);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics() {
    return Consumer<StockProvider>(
      builder: (context, provider, child) {
        return Container(
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.primaryBlue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                'Total',
                provider.totalProductos.toString(),
                Icons.inventory_2,
                AppTheme.primaryBlue,
              ),
              _buildStatItem(
                'Con Stock',
                provider.productosConStock.toString(),
                Icons.check_circle,
                Colors.green,
              ),
              _buildStatItem(
                'Sin Stock',
                provider.productosSinStock.toString(),
                Icons.cancel,
                AppTheme.error,
              ),
              _buildStatItem(
                'Stock Bajo',
                provider.productosStockBajo.toString(),
                Icons.warning,
                AppTheme.primaryOrange,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: AppTheme.textGray,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Consumer<StockProvider>(
      builder: (context, provider, child) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Buscar productos...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: provider.searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () => provider.setSearchQuery(''),
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.grey[100],
            ),
            onChanged: (value) => provider.setSearchQuery(value),
          ),
        );
      },
    );
  }

  Widget _buildStockCard(
    BuildContext context,
    Product product,
    StockProvider provider,
  ) {
    // Determinar color según stock
    Color stockColor;
    IconData stockIcon;
    if (product.cantidadActual == 0) {
      stockColor = AppTheme.error;
      stockIcon = Icons.cancel;
    } else if (product.cantidadActual < 5) {
      stockColor = AppTheme.primaryOrange;
      stockIcon = Icons.warning;
    } else {
      stockColor = Colors.green;
      stockIcon = Icons.check_circle;
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Fila 1: Nombre y código
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.nombre,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        product.codigoIdentidad,
                        style: TextStyle(
                          color: AppTheme.textGray,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                // Indicador de stock
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: stockColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: stockColor, width: 2),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(stockIcon, color: stockColor, size: 20),
                      const SizedBox(width: 6),
                      Text(
                        '${product.cantidadActual}',
                        style: TextStyle(
                          color: stockColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Fila 2: Información adicional
            Row(
              children: [
                Expanded(
                  child: _buildInfoChip(
                    Icons.business,
                    product.proveedor,
                  ),
                ),
                Expanded(
                  child: _buildInfoChip(
                    Icons.shopping_bag,
                    product.kitLleva,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Fila 3: Acciones de stock
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showUpdateStockDialog(
                      context,
                      product,
                      provider,
                    ),
                    icon: const Icon(Icons.edit),
                    label: const Text('Actualizar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primaryBlue,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Botón para incrementar rápidamente
                IconButton(
                  onPressed: () => _quickIncrement(context, product, provider),
                  icon: const Icon(Icons.add),
                  color: Colors.green,
                  tooltip: 'Agregar 1 unidad',
                ),
                // Botón para decrementar rápidamente
                IconButton(
                  onPressed: product.cantidadActual > 0
                      ? () => _quickDecrement(context, product, provider)
                      : null,
                  icon: const Icon(Icons.remove),
                  color: AppTheme.error,
                  tooltip: 'Quitar 1 unidad',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.textGray),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.textGray,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog(BuildContext context) {
    final provider = Provider.of<StockProvider>(context, listen: false);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filtrar Stock'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('Todos'),
              value: 'todos',
              groupValue: provider.filterType,
              onChanged: (value) {
                provider.setFilterType(value!);
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('Con Stock'),
              value: 'conStock',
              groupValue: provider.filterType,
              onChanged: (value) {
                provider.setFilterType(value!);
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('Sin Stock'),
              value: 'sinStock',
              groupValue: provider.filterType,
              onChanged: (value) {
                provider.setFilterType(value!);
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('Stock Bajo (< 5)'),
              value: 'stockBajo',
              groupValue: provider.filterType,
              onChanged: (value) {
                provider.setFilterType(value!);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showUpdateStockDialog(
    BuildContext context,
    Product product,
    StockProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (context) => UpdateStockDialog(
        product: product,
        onUpdate: (nuevaCantidad) async {
          final success = await provider.updateStock(product.id, nuevaCantidad);
          if (success && context.mounted) {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Stock actualizado exitosamente'),
                backgroundColor: Colors.green,
              ),
            );
          } else if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  provider.errorMessage ?? 'Error al actualizar stock',
                ),
                backgroundColor: AppTheme.error,
              ),
            );
          }
        },
      ),
    );
  }

  void _quickIncrement(BuildContext context, Product product, StockProvider provider) async {
    final success = await provider.incrementStock(product.id, 1);
    if (success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Stock de ${product.nombre} incrementado'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _quickDecrement(BuildContext context, Product product, StockProvider provider) async {
    final success = await provider.decrementStock(product.id, 1);
    if (success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Stock de ${product.nombre} decrementado'),
          backgroundColor: AppTheme.primaryOrange,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}
