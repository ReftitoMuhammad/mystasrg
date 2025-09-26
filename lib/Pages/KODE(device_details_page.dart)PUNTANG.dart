import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:video_player/video_player.dart';

class DeviceDetailsPage extends StatefulWidget {
  final String macAddress;
  final String title;
  final String videoPath;
  final String description;

  const DeviceDetailsPage({
    super.key,
    required this.macAddress,
    required this.title,
    required this.videoPath,
    required this.description,
  });

  @override
  State<DeviceDetailsPage> createState() => _DeviceDetailsPageState();
}

class _DeviceDetailsPageState extends State<DeviceDetailsPage>
    with SingleTickerProviderStateMixin {
  late VideoPlayerController _controller;
  bool _isError = false;
  late TabController _tabController;

  final List<Map<String, dynamic>> sejarahGoaBelandaBab = [
    {
      "title": "Sejarah Goa Belanda",
      "content":
          "Goa Belanda di kawasan Gunung Puntang merupakan bagian integral dari kompleks Stasiun Radio Malabar yang dibangun oleh pemerintah kolonial Belanda pada awal abad ke-20. Pembangunan goa ini dimulai sekitar tahun 1917, bersamaan dengan pembangunan stasiun radio tersebut.",
    },
    {
      "title": "Fungsi dan Konstruksi",
      "content":
          "Goa ini dibangun dengan menggunakan tenaga kerja paksa dari penduduk pribumi. Dengan panjang sekitar 165 meter dan tinggi 170 cm, goa ini dirancang untuk menyimpan peralatan penting dan mahal yang dibeli langsung dari Jerman, serta melindungi kabel-kabel komunikasi dari gangguan luar. Struktur goa terdiri dari beberapa lorong dan ruangan yang digunakan sebagai ruang kontrol dan penyimpanan.",
    },
    {
      "title": "Peran Strategis",
      "content":
          "Selain sebagai tempat penyimpanan, Goa Belanda juga berfungsi sebagai pusat komunikasi dan perlindungan bagi personel Stasiun Radio Malabar. Lokasinya yang tersembunyi dan terlindungi menjadikannya tempat yang ideal untuk menjaga keamanan peralatan dan personel dari ancaman eksternal.",
    },
    {
      "title": "Kondisi Saat Ini",
      "content":
          "Saat ini, Goa Belanda masih dapat dikunjungi dan menjadi salah satu destinasi wisata sejarah di kawasan Gunung Puntang. Meskipun beberapa bagian goa telah mengalami kerusakan, struktur utamanya masih kokoh dan memberikan gambaran tentang teknologi dan strategi pertahanan pada masa kolonial.",
    },
    {
      "title": "Gunung Puntang Saat Ini: Dari Sejarah Menjadi Destinasi",
      "content":
          "**1. Wisata Alam dan Sejarah**\n"
          "Kini, Gunung Puntang dikenal sebagai destinasi favorit untuk berkemah, trekking, dan napak tilas sejarah. Berbagai komunitas pelestarian sejarah rutin menyelenggarakan kegiatan seperti \"Napak Tilas Radio Malabar\" dan ekspedisi sejarah.\n\n"
          "**2. Peran Edukasi dan Budaya**\n"
          "Kawasan ini juga menjadi tempat edukasi sejarah teknologi komunikasi. Banyak wisatawan, pelajar, dan peneliti datang untuk belajar tentang bagaimana Indonesia pernah memainkan peran penting dalam sejarah komunikasi dunia.\n\n"
          "**3. Produk Unggulan: Kopi Puntang**\n"
          "Kopi yang ditanam di lereng Gunung Puntang dikenal sebagai salah satu kopi terbaik di Indonesia, bahkan sempat memenangkan penghargaan internasional. Kopi jenis \"Sunda Gulali\" memiliki cita rasa manis, fruity, dan kompleks.",
    },
    {"title": "Video Dokumentasi", "isVideo": true},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: sejarahGoaBelandaBab.length,
      vsync: this,
    );
    _controller = VideoPlayerController.asset(widget.videoPath)
      ..initialize()
          .then((_) {
            setState(() {});
          })
          .catchError((_) {
            setState(() {
              _isError = true;
            });
          });
  }

  @override
  void dispose() {
    _controller.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Widget _buildVideoPlayer() {
    if (_isError) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Text(
          "Gagal memuat video. Pastikan file video ada dan path sudah benar.",
          style: TextStyle(color: Colors.red, fontSize: 18),
          textAlign: TextAlign.center,
        ),
      );
    }
    if (!_controller.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AspectRatio(
          aspectRatio: _controller.value.aspectRatio,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: VideoPlayer(_controller),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              iconSize: 40,
              icon: Icon(
                _controller.value.isPlaying
                    ? Icons.pause_circle_filled
                    : Icons.play_circle_fill,
                color: Theme.of(context).primaryColor,
              ),
              onPressed: () {
                setState(() {
                  _controller.value.isPlaying
                      ? _controller.pause()
                      : _controller.play();
                });
              },
            ),
            const SizedBox(width: 18),
            Text(
              _controller.value.isPlaying ? "Pause" : "Play",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(width: 24),
            IconButton(
              icon: const Icon(Icons.fullscreen),
              iconSize: 36,
              tooltip: "Full Screen",
              onPressed: () async {
                final wasPlaying = _controller.value.isPlaying;
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) =>
                            FullScreenVideoPage(controller: _controller),
                  ),
                );
                if (wasPlaying) {
                  _controller.play();
                }
              },
            ),
          ],
        ),
        VideoProgressIndicator(
          _controller,
          allowScrubbing: true,
          colors: VideoProgressColors(
            playedColor: Theme.of(context).primaryColor,
            backgroundColor: Colors.grey[300]!,
            bufferedColor: Colors.blueGrey,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(fontSize: 22)),
        backgroundColor:
            Colors.blue.shade700, // Ganti warna background jika mau
        foregroundColor: Colors.white, // Ganti warna teks dan ikon panah
        // centerTitle: true, // Membuat judul di tengah
        elevation: 10,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              indicatorColor: Colors.blue.shade700,
              labelColor: Colors.blue.shade700,
              unselectedLabelColor: Colors.grey,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
              tabs:
                  sejarahGoaBelandaBab
                      .map(
                        (bab) => Tab(
                          child: Text(
                            bab['title'] as String,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children:
            sejarahGoaBelandaBab.map((bab) {
              if (bab['isVideo'] == true) {
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: _buildVideoPlayer(),
                );
              } else {
                return LayoutBuilder(
                  builder:
                      (context, constraints) => SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: IntrinsicHeight(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 16,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Center(
                                    child: Image.asset(
                                      'assets/images/stas.jpg',
                                      height: 90,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  Text(
                                    bab['title'] ?? "",
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Expanded(
                                    child: MarkdownBody(
                                      data: bab['content'] ?? "",
                                      styleSheet: MarkdownStyleSheet(
                                        p: const TextStyle(
                                          fontSize: 18,
                                          color: Colors.black87,
                                          height: 1.5,
                                        ),
                                        strong: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.blueAccent,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                );
              }
            }).toList(),
      ),
    );
  }
}

class FullScreenVideoPage extends StatelessWidget {
  final VideoPlayerController controller;
  const FullScreenVideoPage({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: AspectRatio(
                aspectRatio: controller.value.aspectRatio,
                child: VideoPlayer(controller),
              ),
            ),
            Positioned(
              top: 16,
              left: 16,
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 32,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            Positioned(
              bottom: 32,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(
                      controller.value.isPlaying
                          ? Icons.pause
                          : Icons.play_arrow,
                      color: Colors.white,
                      size: 40,
                    ),
                    onPressed: () {
                      if (controller.value.isPlaying) {
                        controller.pause();
                      } else {
                        controller.play();
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
