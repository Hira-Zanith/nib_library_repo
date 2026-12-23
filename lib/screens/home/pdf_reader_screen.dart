import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../../services/book_service.dart';

class PdfReaderScreen extends StatefulWidget {
  final String title;
  final String pdfUrl;

  const PdfReaderScreen({
    super.key,
    required this.title,
    required this.pdfUrl,
  });

  @override
  State<PdfReaderScreen> createState() => _PdfReaderScreenState();
}

class _PdfReaderScreenState extends State<PdfReaderScreen> {
  String? _errorMessage;
  Key _viewerKey = UniqueKey();

  @override
  Widget build(BuildContext context) {
    final finalUrl = BookService.convertToDirectUrl(widget.pdfUrl);

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: finalUrl.isEmpty
          ? const Center(
              child: Text('មិនមានឯកសារ PDF សម្រាប់សៀវភៅនេះទេ។'),
            )
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 56,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'មិនអាចបើកឯកសារ PDF បានទេ',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey.shade700),
                        ),
                        const SizedBox(height: 8),
                        SelectableText(
                          'URL: $finalUrl',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: () {
                            setState(() {
                              _errorMessage = null;
                              _viewerKey = UniqueKey();
                            });
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text('សាកល្បងម្តងទៀត'),
                        ),
                      ],
                    ),
                  ),
                )
              : SfPdfViewer.network(
                  finalUrl,
                  key: _viewerKey,
                  onDocumentLoadFailed: (PdfDocumentLoadFailedDetails details) {
                    setState(() {
                      _errorMessage = details.description;
                    });
                  },
                ),
    );
  }
}