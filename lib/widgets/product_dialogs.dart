import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/inventory_provider.dart';

class ProductDialogs {
  /// Diálogo para Agregar o Editar un Producto
  static Future<void> showAddEditProductDialog({
    required BuildContext context,
    Product? product, // Si se pasa, es modo edición
  }) async {
    final isEditing = product != null;
    final formKey = GlobalKey<FormState>();

    final nameController = TextEditingController(text: product?.name ?? '');
    final brandController = TextEditingController(text: product?.brand ?? '');
    final purchasePriceController = TextEditingController(
      text: isEditing ? product.purchasePrice.toStringAsFixed(2) : '',
    );
    final salePriceController = TextEditingController(
      text: isEditing ? product.salePrice.toStringAsFixed(2) : '',
    );
    final stockController = TextEditingController(
      text: isEditing ? product.stock.toString() : '',
    );

    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            isEditing ? 'Editar Producto' : 'Agregar Nuevo Producto',
            style: TextStyle(
              color: Colors.pink[800],
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Nombre
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre del Producto *',
                      prefixIcon: Icon(Icons.shopping_bag_outlined, color: Colors.pink),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'El nombre es obligatorio (RN-01)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  // Marca
                  TextFormField(
                    controller: brandController,
                    decoration: const InputDecoration(
                      labelText: 'Marca *',
                      prefixIcon: Icon(Icons.branding_watermark_outlined, color: Colors.pink),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'La marca es obligatoria';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  // Precio de Compra
                  TextFormField(
                    controller: purchasePriceController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Precio de Compra *',
                      prefixIcon: Icon(Icons.attach_money, color: Colors.pink),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Requerido';
                      }
                      final price = double.tryParse(value);
                      if (price == null || price <= 0) {
                        return 'Debe ser > 0 (RN-02)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  // Precio de Venta
                  TextFormField(
                    controller: salePriceController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Precio de Venta *',
                      prefixIcon: Icon(Icons.monetization_on, color: Colors.pink),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Requerido';
                      }
                      final price = double.tryParse(value);
                      if (price == null || price <= 0) {
                        return 'Debe ser > 0 (RN-03)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  // Cantidad disponible / Existencia
                  TextFormField(
                    controller: stockController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: isEditing ? 'Stock Actual *' : 'Cantidad Inicial *',
                      prefixIcon: const Icon(Icons.inventory_2_outlined, color: Colors.pink),
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Requerido';
                      }
                      final stock = int.tryParse(value);
                      if (stock == null || stock < 0) {
                        return 'No puede ser negativo (RN-04/10)';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text('Cancelar', style: TextStyle(color: Colors.grey[600])),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pink[800],
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  final provider = Provider.of<InventoryProvider>(context, listen: false);
                  
                  final newProduct = Product(
                    id: product?.id,
                    name: nameController.text.trim(),
                    brand: brandController.text.trim(),
                    purchasePrice: double.parse(purchasePriceController.text),
                    salePrice: double.parse(salePriceController.text),
                    stock: int.parse(stockController.text),
                  );

                  String? error;
                  if (isEditing) {
                    error = await provider.updateProduct(newProduct);
                  } else {
                    error = await provider.addProduct(newProduct);
                  }

                  if (error != null) {
                    // Mostrar error localmente en SnackBar de la app (el context de dialog se cierra o no)
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(error),
                          backgroundColor: Colors.red[800],
                        ),
                      );
                    }
                  } else {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isEditing
                                ? 'Producto actualizado con éxito'
                                : 'Producto registrado con éxito',
                          ),
                          backgroundColor: Colors.green[800],
                        ),
                      );
                    }
                    if (dialogContext.mounted) {
                      Navigator.of(dialogContext).pop();
                    }
                  }
                }
              },
              child: Text(isEditing ? 'Guardar Cambios' : 'Registrar'),
            ),
          ],
        );
      },
    );
  }

  /// Diálogo para Registrar una Venta
  static Future<void> showRegisterSaleDialog({
    required BuildContext context,
    Product? selectedProduct, // Si se pre-selecciona
  }) async {
    final formKey = GlobalKey<FormState>();
    final quantityController = TextEditingController(text: '1');
    Product? chosenProduct = selectedProduct;

    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        final provider = Provider.of<InventoryProvider>(context);
        // Filtrar productos que tengan stock > 0
        final availableProducts = provider.products.where((p) => p.stock > 0).toList();

        return StatefulBuilder(
          builder: (stateContext, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text(
                'Registrar Venta',
                style: TextStyle(
                  color: Colors.pink[800],
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (selectedProduct != null) ...[
                        // Mostrar info del producto pre-seleccionado
                        Text(
                          selectedProduct.name,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Marca: ${selectedProduct.brand} | Precio: \$${selectedProduct.salePrice.toStringAsFixed(2)}',
                          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Existencias Disponibles: ${selectedProduct.stock}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: selectedProduct.stock <= 3 ? Colors.orange[800] : Colors.green[800],
                          ),
                        ),
                      ] else ...[
                        // Selector dropdown de productos con stock > 0
                        const Text('Seleccionar Producto:'),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<Product>(
                          isExpanded: true,
                          initialValue: chosenProduct,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          ),
                          hint: const Text('Selecciona un maquillaje'),
                          items: availableProducts.map((p) {
                            return DropdownMenuItem<Product>(
                              value: p,
                              child: Text(
                                '${p.name} - ${p.brand} (\$${p.salePrice.toStringAsFixed(2)}) (Stock: ${p.stock})',
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (Product? value) {
                            setDialogState(() {
                              chosenProduct = value;
                            });
                          },
                          validator: (value) {
                            if (value == null) {
                              return 'Seleccione un producto';
                            }
                            return null;
                          },
                        ),
                      ],
                      const SizedBox(height: 16),
                      // Cantidad a vender
                      TextFormField(
                        controller: quantityController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Cantidad a vender *',
                          prefixIcon: Icon(Icons.calculate_outlined, color: Colors.pink),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Requerido';
                          }
                          final quantity = int.tryParse(value);
                          if (quantity == null || quantity <= 0) {
                            return 'Debe ser mayor a cero (RN-15/16)';
                          }
                          if (chosenProduct != null && quantity > chosenProduct!.stock) {
                            return 'Excede stock disponible (${chosenProduct!.stock})';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text('Cancelar', style: TextStyle(color: Colors.grey[600])),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pink[800],
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () async {
                    if (formKey.currentState!.validate() && chosenProduct != null) {
                      final quantity = int.parse(quantityController.text);
                      
                      String? error = await provider.registerSale(
                        chosenProduct!.id!,
                        quantity,
                      );

                      if (error != null) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(error),
                              backgroundColor: Colors.red[800],
                            ),
                          );
                        }
                      } else {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Venta registrada con éxito (Stock actualizado)'),
                              backgroundColor: Colors.green[800],
                            ),
                          );
                        }
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop();
                        }
                      }
                    }
                  },
                  child: const Text('Registrar Venta'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// Diálogo para Confirmar Eliminación (CU-05)
  static Future<bool> showDeleteConfirmationDialog({
    required BuildContext context,
    required Product product,
  }) async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
              const SizedBox(width: 8),
              Text(
                '¿Eliminar Producto?',
                style: TextStyle(
                  color: Colors.red[800],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Text(
            '¿Está seguro de que desea eliminar "${product.name}" de la marca "${product.brand}"?\n\nEsta operación es permanente y no se podrá recuperar la información (RN-14).',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text('Cancelar', style: TextStyle(color: Colors.grey[600])),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[800],
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    ) ?? false;
  }
}
