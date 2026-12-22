import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../../services/book_service.dart';

class PdfReaderScreen extends StatelessWidget {
  final String title;
  final String pdfUrl;

  const PdfReaderScreen({
    super.key,
    required this.title,
    required this.pdfUrl,
  });

  @override
  Widget build(BuildContext context) {
    final finalUrl = BookService.convertToDirectUrl(pdfUrl);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: finalUrl.isEmpty
          ? const Center(
              child: Text('មិនមានឯកសារ PDF សម្រាប់សៀវភៅនេះទេ។'),
            )
          : SfPdfViewer.network(
              finalUrl,
              onDocumentLoadFailed: (PdfDocumentLoadFailedDetails details) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'មិនអាចបើកឯកសារ PDF បានទេ៖ ${details.description}',
                    ),
                  ),
                );
              },
            ),
    );
  }
}