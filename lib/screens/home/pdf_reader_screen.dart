import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class PdfReaderScreen extends StatelessWidget {
  final String title;
  final String pdfUrl;

  const PdfReaderScreen({
    super.key,
    required this.title,
    required this.pdfUrl,
  });

  String _normalizePdfUrl(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return '';

    if (trimmed.contains('github.com/') && trimmed.contains('/blob/')) {
      return trimmed
          .replaceFirst('https://github.com/', 'https://raw.githubusercontent.com/')
          .replaceFirst('/blob/', '/');
    }

    final driveRegex = RegExp(r'/d/([a-zA-Z0-9_-]+)');
    final match = driveRegex.firstMatch(trimmed);
    if (trimmed.contains('drive.google.com') && match != null) {
      return 'https://drive.google.com/uc?export=download&id=${match.group(1)}';
    }
    return trimmed;
  }

  @override
  Widget build(BuildContext context) {
    final finalUrl = _normalizePdfUrl(pdfUrl);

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