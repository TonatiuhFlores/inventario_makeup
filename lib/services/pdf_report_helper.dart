import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../models/product.dart';

class PdfReportHelper {
  /// Genera un reporte PDF con la lista de productos y abre el diálogo de impresión/compartido
  static Future<void> generateAndPrintReport(List<Product> products) async {
    final pdf = pw.Document();

    final formattedDateTime = DateFormat('dd/MM/yyyy HH:mm:ss').format(DateTime.now());
    
    // Calcular el valor total estimado del inventario (precio de venta * stock)
    double totalEstimatedValue = 0;
    int totalItems = 0;
    for (var p in products) {
      totalEstimatedValue += p.salePrice * p.stock;
      totalItems += p.stock;
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Encabezado
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      "SISTEMA DE INVENTARIO",
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.pink800,
                      ),
                    ),
                    pw.Text(
                      "Productos Cosméticos & Maquillaje",
                      style: pw.TextStyle(
                        fontSize: 14,
                        color: PdfColors.grey700,
                        fontStyle: pw.FontStyle.italic,
                      ),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      "Reporte de Inventario",
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.grey800,
                      ),
                    ),
                    pw.Text(
                      "Generado: $formattedDateTime", // RN-24: El reporte debe incluir fecha y hora de generación
                      style: const pw.TextStyle(
                        fontSize: 10,
                        color: PdfColors.grey600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            pw.Divider(color: PdfColors.pink200, thickness: 2, height: 20),

            // Resumen de Métricas
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: PdfColors.pink50,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                children: [
                  _buildSummaryItem("Productos Registrados", "${products.length}"),
                  _buildSummaryItem("Total Artículos en Stock", "$totalItems"),
                  _buildSummaryItem("Valor Estimado Ventas", "\$${totalEstimatedValue.toStringAsFixed(2)}"),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // Tabla de Inventario (RN-25: contener todos los productos; RN-26: existencias y precios de venta)
            pw.Table(
              border: const pw.TableBorder(
                horizontalInside: pw.BorderSide(color: PdfColors.grey300, width: 0.5),
              ),
              columnWidths: const {
                0: pw.FlexColumnWidth(3.5), // Nombre
                1: pw.FlexColumnWidth(2.5), // Marca
                2: pw.FlexColumnWidth(1.5), // P. Compra
                3: pw.FlexColumnWidth(1.5), // P. Venta
                4: pw.FlexColumnWidth(1.5), // Stock
              },
              children: [
                // Cabecera de la Tabla
                pw.TableRow(
                  decoration: const pw.BoxDecoration(
                    color: PdfColors.pink800,
                  ),
                  children: [
                    _buildTableHeaderCell("Nombre Producto"),
                    _buildTableHeaderCell("Marca"),
                    _buildTableHeaderCell("P. Compra", alignRight: true),
                    _buildTableHeaderCell("P. Venta", alignRight: true),
                    _buildTableHeaderCell("Existencias", alignRight: true),
                  ],
                ),
                // Contenido de la Tabla
                ...products.map((p) {
                  return pw.TableRow(
                    children: [
                      _buildTableCell(p.name, bold: true),
                      _buildTableCell(p.brand),
                      _buildTableCell("\$${p.purchasePrice.toStringAsFixed(2)}", alignRight: true),
                      _buildTableCell("\$${p.salePrice.toStringAsFixed(2)}", alignRight: true),
                      _buildTableCell(
                        "${p.stock}",
                        alignRight: true,
                        color: p.stock == 0
                            ? PdfColors.red700
                            : (p.stock <= 3 ? PdfColors.orange700 : PdfColors.black),
                        bold: p.stock <= 3,
                      ),
                    ],
                  );
                }),
              ],
            ),

            // Pie de página de la página
            pw.SizedBox(height: 30),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Text(
                "Fin del reporte. Total de registros: ${products.length}",
                style: const pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.grey600,
                  fontStyle: pw.FontStyle.italic,
                ),
              ),
            ),
          ];
        },
      ),
    );

    // Abrir visor de impresión y guardado
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Reporte_Inventario_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.pdf',
    );
  }

  static pw.Widget _buildSummaryItem(String label, String value) {
    return pw.Column(
      children: [
        pw.Text(
          label,
          style: const pw.TextStyle(
            fontSize: 10,
            color: PdfColors.grey700,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.pink800,
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildTableHeaderCell(String text, {bool alignRight = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      child: pw.Align(
        alignment: alignRight ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
        child: pw.Text(
          text,
          style: pw.TextStyle(
            color: PdfColors.white,
            fontWeight: pw.FontWeight.bold,
            fontSize: 10,
          ),
        ),
      ),
    );
  }

  static pw.Widget _buildTableCell(
    String text, {
    bool alignRight = false,
    PdfColor color = PdfColors.black,
    bool bold = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 6),
      child: pw.Align(
        alignment: alignRight ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
        child: pw.Text(
          text,
          style: pw.TextStyle(
            color: color,
            fontSize: 9,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
