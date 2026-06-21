import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/inventory_provider.dart';
import '../models/product.dart';
import '../widgets/product_dialogs.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Inventario de Productos',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _searchController.clear();
              Provider.of<InventoryProvider>(context, listen: false).loadInventory();
            },
            tooltip: 'Recargar Inventario',
          ),
        ],
      ),
      body: Column(
        children: [
          // Barra de búsqueda interactiva (CU-03)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar por nombre o marca...',
                prefixIcon: const Icon(Icons.search, color: Colors.pink),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          Provider.of<InventoryProvider>(context, listen: false).search('');
                          setState(() {});
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.pink.withValues(alpha: 0.05),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              onChanged: (value) {
                Provider.of<InventoryProvider>(context, listen: false).search(value);
                setState(() {});
              },
            ),
          ),

          // Lista de productos
          Expanded(
            child: Consumer<InventoryProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator(color: Colors.pink));
                }

                final products = provider.products;

                if (products.isEmpty) {
                  // Flujo Alternativo: Sin coincidencias o inventario vacío
                  final isSearching = _searchController.text.trim().isNotEmpty;
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isSearching ? Icons.search_off_rounded : Icons.inventory_2_outlined,
                            size: 64,
                            color: Colors.pink.withValues(alpha: 0.4),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            isSearching
                                ? 'No se encontraron resultados' // CU-03 A1
                                : 'El inventario está vacío', // CU-02 A1
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            isSearching
                                ? 'Prueba escribiendo otra palabra o borrando el filtro.'
                                : '¡Agrega un nuevo cosmético tocando el botón flotante!',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return _buildProductCard(context, product);
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ProductDialogs.showAddEditProductDialog(context: context);
        },
        backgroundColor: Colors.pink[800],
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, Product product) {
    // Definir estado de stock rígido según reglas de negocio
    final bool isOutOfStock = product.stock == 0; // RN-20
    final bool isLowStock = product.stock > 0 && product.stock <= 3; // RN-19

    Color cardBorderColor = Colors.transparent;
    Color stockBadgeColor = Colors.green[100]!;
    Color stockTextColor = Colors.green[800]!;
    String stockText = '${product.stock} disp.';

    if (isOutOfStock) {
      cardBorderColor = Colors.red[300]!;
      stockBadgeColor = Colors.red[100]!;
      stockTextColor = Colors.red[800]!; // RN-21: Los productos agotados deberán mostrarse en color rojo.
      stockText = 'Agotado';
    } else if (isLowStock) {
      cardBorderColor = Colors.orange[300]!;
      stockBadgeColor = Colors.orange[100]!;
      stockTextColor = Colors.orange[800]!;
      stockText = 'Bajo Stock: ${product.stock}';
    }

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cardBorderColor, width: isOutOfStock || isLowStock ? 1.5 : 0.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info principal
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        product.brand.toUpperCase(),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.pink[300],
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                // Badge de Stock
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: stockBadgeColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    stockText,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: stockTextColor,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Precios
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'P. Compra',
                          style: TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                        Text(
                          '\$${product.purchasePrice.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 24),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'P. Venta',
                          style: TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                        Text(
                          '\$${product.salePrice.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.pink[800],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                // Botones de acción rápidos
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Botón Vender (deshabilitado si no hay stock)
                    IconButton(
                      icon: const Icon(Icons.monetization_on_outlined),
                      color: Colors.green[700],
                      onPressed: isOutOfStock
                          ? null
                          : () {
                              ProductDialogs.showRegisterSaleDialog(
                                context: context,
                                selectedProduct: product,
                              );
                            },
                      tooltip: 'Registrar Venta',
                    ),
                    // Botón Editar
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      color: Colors.blue[700],
                      onPressed: () {
                        ProductDialogs.showAddEditProductDialog(
                          context: context,
                          product: product,
                        );
                      },
                      tooltip: 'Editar Producto',
                    ),
                    // Botón Eliminar
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      color: Colors.red[700],
                      onPressed: () async {
                        final confirmed = await ProductDialogs.showDeleteConfirmationDialog(
                          context: context,
                          product: product,
                        );
                        if (confirmed && context.mounted) {
                          await Provider.of<InventoryProvider>(context, listen: false)
                              .deleteProduct(product.id!);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Producto eliminado permanentemente'),
                                backgroundColor: Colors.black87,
                              ),
                            );
                          }
                        }
                      },
                      tooltip: 'Eliminar Producto',
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
