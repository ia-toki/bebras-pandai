part of '_pages.dart';

class PdfViewerPage extends StatefulWidget {
  final String? pdfUrl;
  final String? id;
  final String? title;

  const PdfViewerPage({
    required this.pdfUrl,
    super.key,
    this.id,
    this.title,
  });

  @override
  State<PdfViewerPage> createState() => _PdfViewerPageState();
}

class _PdfViewerPageState extends State<PdfViewerPage> {
  String basePath =
      '/storage/emulated/0/Android/data/com.toki.bebras_pandai/files/PDF_Download/';
  String localPathPdf = '';
  String remotePathPdf = '';
  late final Future<WebPdfSource> _webPdf;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      _webPdf = _resolveWebPdf();
    } else {
      initializePdf();
    }
  }

  Future<WebPdfSource> _resolveWebPdf() async {
    final book = await catalogPdfSource(
      id: widget.id,
      url: widget.pdfUrl,
      base: Uri.base,
      viewerPath: const String.fromEnvironment('BEBRAS_PDF_VIEWER'),
    );
    if (book != null) return book;
    final uri = Uri.parse(await _getDownloadUrl(widget.pdfUrl!));
    return (viewer: uri, file: uri);
  }

  Future<void> initializePdf() async {
    final file = File('$basePath${widget.id}.pdf');
    // ignore: avoid_slow_async_io
    if (await file.exists()) {
      setState(() {
        localPathPdf = file.path;
      });
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kIsWeb ? const Color(0xFF1BB8E1) : Colors.black54,
        title: Text(
          widget.title.toString(), // name
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          if (kIsWeb)
            FutureBuilder<WebPdfSource>(
              future: _webPdf,
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const SizedBox.shrink();
                return Link(
                  uri: snapshot.data!.file,
                  target: LinkTarget.blank,
                  builder: (context, openLink) => IconButton(
                    tooltip: 'Buka di tab baru',
                    onPressed: openLink,
                    icon: const Icon(Icons.open_in_new, color: Colors.white),
                  ),
                );
              },
            )
          else
            IconButton(
              onPressed: () async {
                await _generatePdf();
              },
              icon: const Icon(Icons.print_rounded),
            ),
        ],
      ),
      body: Stack(
        children: [
          if (kIsWeb)
            _buildWebViewer()
          else
            FutureBuilder(
              future: _loadPdf(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  if (snapshot.hasError) {
                    return const Center(child: Text('Error loading PDF'));
                  }
                  return PDFView(
                    filePath: localPathPdf,
                    onError: (error) {
                      // Handle PDF view error
                    },
                    onPageError: (page, error) {
                      // Handle PDF view error on a specific page
                    },
                  );
                }
                return const Center(child: CircularProgressIndicator());
              },
            ),
        ],
      ),
    );
  }

  Widget _buildWebViewer() {
    return FutureBuilder<WebPdfSource>(
      future: _webPdf,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text(
              'PDF tidak dapat dibuka.',
              textAlign: TextAlign.center,
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return SizedBox.expand(
          child: buildWebPdfFrame(snapshot.data!.viewer.toString()),
        );
      },
    );
  }

  Future<void> _loadPdf() async {
    if (localPathPdf == '') {
      await fetchUrlPdfFile(widget.pdfUrl.toString());
    }
    // Return a Future to satisfy the FutureBuilder
    return Future.value();
  }

  // Pdf Print
  Future<void> _generatePdf() async {
    try {
      final file = File('$basePath${widget.id}.pdf');
      final fileInByte = file.readAsBytesSync();
      await Printing.layoutPdf(onLayout: (_) => fileInByte);
    } catch (e) {
      // Do Nothing
    }
  }

  Future<bool> saveFile(String url, String fileName) async {
    try {
      Directory? directory;
      directory = await getExternalStorageDirectory();
      var newPath = '';
      newPath = '${directory!.path}/PDF_Download';
      directory = Directory(newPath);

      final saveFile = File('${directory.path}/$fileName');
      if (kDebugMode) {
        print(saveFile.path);
      }
      final isDirectoryExist = directory.existsSync();
      if (!isDirectoryExist) {
        await directory.create(recursive: true);
      }
      if (isDirectoryExist) {
        await Dio().download(
          url,
          saveFile.path,
        );
        setState(() {
          localPathPdf = saveFile.path;
        });
      }

      return true;
    } catch (e) {
      debugPrint(e.toString());
      return false;
    }
  }

  Future<void> fetchUrlPdfFile(String urlReference) async {
    try {
      final url = await _getDownloadUrl(urlReference);
      setState(() {
        remotePathPdf = url;
      });
      await saveFile(url, '${widget.id}.pdf');
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<String> _getDownloadUrl(String urlReference) async {
    final uri = Uri.tryParse(urlReference);
    if (uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty &&
        uri.host != 'firebasestorage.googleapis.com' &&
        uri.host != 'storage.googleapis.com' &&
        !uri.host.endsWith('.storage.googleapis.com')) {
      return urlReference;
    }
    return FirebaseStorage.instance.refFromURL(urlReference).getDownloadURL();
  }
}
