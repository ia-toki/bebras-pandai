part of '_pages.dart';

class MaterialMenu extends StatefulWidget {
  const MaterialMenu({this.isGuest = false, super.key});

  final bool isGuest;

  @override
  State<MaterialMenu> createState() => _MaterialMenuState();
}

final List<String> imgList = [
  'https://pandai.bebras.or.id/img/carousel5.ad104915.png',
  'https://pandai.bebras.or.id/img/banner2023.95952847.jpeg',
  'https://pandai.bebras.or.id/img/bebrasBanner.96a43a30.jpg',
  'https://pandai.bebras.or.id/img/grow-with-google-bebras-id.8d80a623.jpg',
];

class _MaterialMenuState extends State<MaterialMenu> {
  String basePath =
      '/storage/emulated/0/Android/data/com.toki.bebras_pandai/files/PDF_Download/';
  int filterIndex = 0;
  final materialRepository = MaterialRepository();
  late Stream<List<LearningMaterial>> materialsStream;
  late final _availableBanners = Future.wait(imgList.map((url) async {
    final image = NetworkImage(url);
    var loaded = true;
    await precacheImage(image, context, onError: (_, __) => loaded = false);
    return loaded ? image : null;
  }));

  @override
  void initState() {
    super.initState();
    _initializeStream();
  }

  @override
  void didUpdateWidget(MaterialMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isGuest != widget.isGuest) {
      _initializeStream();
    }
  }

  void _initializeStream() {
    if (!widget.isGuest) {
      context.read<HomeCubit>().fetchUser();
    }
    materialsStream =
        materialRepository.getListMaterials(isGuest: widget.isGuest);
  }

  Widget materialTab(String text, int index) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 3),
      constraints: const BoxConstraints(
        minWidth: 60,
        maxWidth: 140,
        minHeight: 20,
        maxHeight: 25,
      ),
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor:
              filterIndex == index ? const Color(0xFF1BB8E1) : Colors.white,
          side: BorderSide(
            color: filterIndex == index ? const Color(0xFF1BB8E1) : Colors.grey,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: Text(text,
            style: TextStyle(
              fontSize: 14,
              color:
                  filterIndex == index ? Colors.white : const Color(0xFF9E9E9E),
            )),
        onPressed: () {
          setState(() {
            filterIndex = index;
          });
        },
      ),
    );
  }

  Widget materialItem(
    String docId,
    String title,
    String url,
    // ignore: avoid_positional_boolean_parameters
    bool isPrintable,
  ) {
    return InkWell(
      onTap: () {
        context.push(
          Uri(
            path: '/material/$docId',
            queryParameters: {
              'id': docId,
              'title': title,
              'pdfUrl': url,
              if (widget.isGuest) 'guest': 'true',
            },
          ).toString(),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        margin: const EdgeInsets.only(
          bottom: 12,
          left: 5,
          right: 5,
        ),
        height: 80,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.all(
            Radius.circular(
              24,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1.5,
              blurRadius: 1,
              offset: const Offset(1, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Image.asset(
              Assets.icon,
              width: 40,
            ),
            const SizedBox(
              width: 10,
            ),
            Expanded(
              child: Text(title),
            ),
            if (isPrintable)
              IconButton(
                onPressed: () {
                  _generatePdf(docId);
                },
                icon: const Icon(
                  Icons.print_rounded,
                  size: 28,
                  color: Color(0xFF1BB8E1),
                ),
                iconSize: 28,
              ),
          ],
        ),
      ),
    );
  }

  Widget _greeting(String name) {
    return RichText(
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        text: 'Selamat Datang\n',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w400,
        ),
        children: [
          TextSpan(
            text: toBeginningOfSentenceCase('$name!'),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BebrasScaffold(
      fullWidth: true,
      body: Column(
        children: [
          Stack(
            alignment: Alignment.topCenter,
            children: [
              // The original curve ends 30 px above its clip box at the center.
              Positioned.fill(
                bottom: -30,
                child: ClipPath(
                  clipper: ClipPathClass(),
                  child: const ColoredBox(color: Color(0xFF1BB8E1)),
                ),
              ),
              SizedBox(
                height: 168,
                width: double.infinity,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(25, 32, 25, 0),
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: widget.isGuest
                            ? _greeting('Tamu')
                            : BlocBuilder<HomeCubit, HomeState>(
                                builder: (_, state) => state is HomeSuccess
                                    ? _greeting(state.user.name)
                                    : const SizedBox.shrink(),
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: Column(
                  children: [
                    FutureBuilder<List<NetworkImage?>>(
                      future: _availableBanners,
                      builder: (_, snapshot) {
                        final images =
                            snapshot.data?.whereType<NetworkImage>().toList();
                        if (images == null || images.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: _banners(images),
                        );
                      },
                    ),
                    buildMaterialCategory(context),
                    Expanded(child: buildMaterialList()),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context
              .go(widget.isGuest ? '/main?guest=true' : '/quiz_registration');
        },
        child: const FaIcon(FontAwesomeIcons.graduationCap),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: 0,
        isGuest: widget.isGuest,
      ),
    );
  }

  Column buildMaterialCategory(BuildContext context) {
    return Column(
      children: [
        const SizedBox(
          height: 20,
        ),
        const SizedBox(
          width: double.infinity,
          child: Text(
            'Daftar Materi',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(
          height: 10,
        ),
        SizedBox(
          height: 40,
          width: MediaQuery.of(context).size.width - 10,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: <Widget>[
              ...bebrasGroupList.map(
                (e) => materialTab(
                  widget.isGuest && e.key == 'umum' ? 'Semua' : e.label,
                  e.index,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _banners(List<NetworkImage> images) {
    return CarouselSlider(
      options: CarouselOptions(
        height: 150,
        viewportFraction: 1,
        autoPlay: images.length > 1,
        enableInfiniteScroll: images.length > 1,
        autoPlayInterval: const Duration(seconds: 3),
      ),
      items: [
        for (final image in images)
          InkWell(
            onTap: () async {
              final url = Uri.parse(
                'https://bebras.or.id/v3/bebras-indonesia-challenge-2023/',
              );
              if (!await launchUrl(url)) {
                throw Exception('Could not launch $url');
              }
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image(
                image: image,
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ),
      ],
    );
  }

  Widget buildMaterialList() {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: StreamBuilder<List<LearningMaterial>>(
        key: ValueKey(widget.isGuest),
        stream: materialsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Materi gagal dimuat.'));
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final group = bebrasGroupList[filterIndex].key;
          final showAll = widget.isGuest && group == 'umum';
          final items = snapshot.data!.where((book) {
            return showAll || book.group == group;
          }).map((book) {
            return materialItem(
              book.id,
              book.title,
              book.url,
              !kIsWeb && File('$basePath${book.id}.pdf').existsSync(),
            );
          }).toList();

          if (items.isEmpty) {
            return Container(
              padding: const EdgeInsets.all(10),
              margin: const EdgeInsets.only(bottom: 12, top: 12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(
                child: Text('Materi belum ada'),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: items,
          );
        },
      ),
    );
  }

  // PDF print
  Future<void> _generatePdf(String id) async {
    try {
      final file = File('$basePath$id.pdf');
      final fileInByte = file.readAsBytesSync();
      await Printing.layoutPdf(onLayout: (_) => fileInByte);
    } catch (e) {
      // Do Nothing
    }
  }
}
