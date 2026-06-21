import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/inventory_provider.dart';
import '../services/pdf_report_helper.dart';
import '../widgets/product_dialogs.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Resumen de Inventario',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Provider.of<InventoryProvider>(
                context,
                listen: false,
              ).loadInventory();
            },
            tooltip: 'Actualizar Datos',
          ),
        ],
      ),
      body: Consumer<InventoryProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.pink),
            );
          }

          // Filtro para mostrar alertas críticas en el Dashboard (stock <= 3)
          final alertProducts = provider.products
              .where((p) => p.stock <= 3)
              .toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Saludo o Bienvenida de la marca
                const Text(
                  '¡Hola bienvenid@!',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const Text(
                  'Este es el estado actual de tu negocio.',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
                const SizedBox(height: 20),

                // Grid de KPIs
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.3,
                  children: [
                    _buildKpiCard(
                      title: 'Productos Totales',
                      value: '${provider.totalProducts}',
                      icon: Icons.inventory_2,
                      color: Colors.pink[800]!,
                    ),
                    _buildKpiCard(
                      title: 'Ventas Realizadas',
                      value: '${provider.totalSalesCount}',
                      icon: Icons.shopping_bag,
                      color: Colors.teal[700]!,
                    ),
                    _buildKpiCard(
                      title: 'Bajo Stock (≤ 3)',
                      value: '${provider.lowStockProducts}',
                      icon: Icons.warning_amber_rounded,
                      color: Colors.orange[800]!,
                      highlight: provider.lowStockProducts > 0,
                    ),
                    _buildKpiCard(
                      title: 'Agotados (0)',
                      value: '${provider.outOfStockProducts}',
                      icon: Icons.error_outline_rounded,
                      color: Colors.red[800]!,
                      highlight: provider.outOfStockProducts > 0,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Accesos Rápidos
                const Text(
                  'Acciones Rápidas',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _buildActionButton(
                        context: context,
                        label: 'Nuevo Producto',
                        icon: Icons.add_circle_outline,
                        color: Colors.pink[50]!,
                        textColor: Colors.pink[800]!,
                        onPressed: () {
                          ProductDialogs.showAddEditProductDialog(
                            context: context,
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildActionButton(
                        context: context,
                        label: 'Vender',
                        icon: Icons.monetization_on_outlined,
                        color: Colors.teal[50]!,
                        textColor: Colors.teal[800]!,
                        onPressed: () {
                          final hasProductsWithStock = provider.products.any(
                            (p) => p.stock > 0,
                          );
                          if (!hasProductsWithStock) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'No hay productos disponibles con stock para vender.',
                                ),
                                backgroundColor: Colors.orange,
                              ),
                            );
                            return;
                          }
                          ProductDialogs.showRegisterSaleDialog(
                            context: context,
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildActionButton(
                        context: context,
                        label: 'Reporte PDF',
                        icon: Icons.picture_as_pdf_outlined,
                        color: Colors.deepPurple[50]!,
                        textColor: Colors.deepPurple[800]!,
                        onPressed: () async {
                          // CU-09 A1: Inventario vacío
                          if (provider.products.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text(
                                  'No se puede generar reporte. Inventario vacío (CU-09 A1).',
                                ),
                                backgroundColor: Colors.orange[800],
                              ),
                            );
                            return;
                          }

                          // Generar reporte
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Generando reporte PDF...'),
                              duration: Duration(seconds: 1),
                            ),
                          );
                          await PdfReportHelper.generateAndPrintReport(
                            provider.products,
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Alertas Críticas (Productos agotados o bajo stock)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Alertas de Inventario',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                    if (alertProducts.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red[50],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${alertProducts.length} críticos',
                          style: TextStyle(
                            color: Colors.red[800],
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),

                if (alertProducts.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.green[100]!),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          color: Colors.green[800],
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            '¡Excelente! Todo tu inventario se encuentra en óptimas condiciones.',
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: alertProducts.length,
                    itemBuilder: (context, index) {
                      final product = alertProducts[index];
                      final isAgotado = product.stock == 0;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isAgotado ? Colors.red[50] : Colors.orange[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isAgotado
                                ? Colors.red[100]!
                                : Colors.orange[100]!,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  product.brand.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isAgotado
                                    ? Colors.red[800]
                                    : Colors.orange[800],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                isAgotado
                                    ? 'Agotado (0)'
                                    : 'Stock: ${product.stock}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    bool highlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: highlight ? color.withValues(alpha: 0.5) : Colors.grey[200]!,
          width: highlight ? 2.0 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[600],
                ),
              ),
              Icon(icon, color: color, size: 20),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: highlight ? color : Colors.grey[800],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required BuildContext context,
    required String label,
    required IconData icon,
    required Color color,
    required Color textColor,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: textColor),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
