import 'dart:io';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import '../models/bingo_carton.dart';

/// Servicio para exportar cartones de Bingo a PDF
class PdfService {
  static Future<pw.Document> generateCards(
    List<BingoCard> cards, {
    String slogan = '',
    File? logoImage,
  }) async {
    final pdf = pw.Document();
    pw.MemoryImage? logoPdfImage;

    if (logoImage != null) {
      final bytes = await logoImage.readAsBytes();
      logoPdfImage = pw.MemoryImage(bytes);
    }

    for (int i = 0; i < cards.length; i++) {
      final card = cards[i];

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (context) {
            return pw.Center(
              child: pw.Column(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    children: [
                      if (slogan.isNotEmpty)
                        pw.Padding(
                          padding: const pw.EdgeInsets.only(bottom: 12),
                          child: pw.Text(
                            slogan,
                            style: pw.TextStyle(
                              fontSize: 18,
                              fontStyle: pw.FontStyle.italic,
                              color: PdfColor.fromInt(3413854),
                            ),
                          ),
                        ),
                      pw.Text(
                        'Cartón ${i + 1}',
                        style: pw.TextStyle(
                          fontSize: 28,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 16),
                      _buildCardTable(card),
                    ],
                  ),
                  if (logoPdfImage != null)
                    pw.Image(logoPdfImage, width: 180, height: 180),
                ],
              ),
            );
          },
        ),
      );
    }

    return pdf;
  }

  static pw.Table _buildCardTable(BingoCard card) {
    const headers = ['B', 'I', 'N', 'G', 'O'];

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColor.fromInt(0xff555555), width: 2),
      columnWidths: const {
        0: pw.FixedColumnWidth(80),
        1: pw.FixedColumnWidth(80),
        2: pw.FixedColumnWidth(80),
        3: pw.FixedColumnWidth(80),
        4: pw.FixedColumnWidth(80),
      },
      children: [
        // Encabezados
        pw.TableRow(
          children: headers
              .map(
                (h) => pw.Container(
                  height: 40,
                  alignment: pw.Alignment.center,
                  child: pw.Text(
                    h,
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        // Números
        ...List.generate(
          5,
          (r) => pw.TableRow(
            children: List.generate(5, (c) {
              final value = card.grid[r][c];
              final isCenter = r == 2 && c == 2;
              return pw.Container(
                height: 80,
                color: isCenter
                    ? PdfColor.fromInt(0xffffe0b2)
                    : PdfColor.fromInt(0xffffffff),
                alignment: pw.Alignment.center,
                child: pw.Text(
                  isCenter ? 'LIBRE' : value.toString(),
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
