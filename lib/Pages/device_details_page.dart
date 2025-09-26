import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'research_list.dart';
import 'research_sensor.dart';
import 'video_player.dart';
import 'package:photo_view/photo_view.dart';

class DeviceDetailsPage extends StatefulWidget {
  final String macAddress;
  final String title;
  final String description;
  final String videoPath;
  final List<String> sensors;
  final String? partnerLogoPath;
  final String? architectureImagePath;

  const DeviceDetailsPage({
    super.key,
    required this.macAddress,
    required this.title,
    required this.description,
    required this.videoPath,
    required this.sensors,
    this.partnerLogoPath,
    this.architectureImagePath,
  });

  @override
  State<DeviceDetailsPage> createState() => _DeviceDetailsPageState();
}

class _DeviceDetailsPageState extends State<DeviceDetailsPage> {
  late VideoPlayerController _controller;
  bool _isVideoInitialized = false;
  bool _isVideoError = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(widget.videoPath)
      ..initialize()
          .then((_) {
            if (mounted) {
              setState(() {
                _isVideoInitialized = true;
              });
              _controller.setLooping(true);
            }
          })
          .catchError((error) {
            // Jika terjadi error saat inisialisasi, ubah state
            print("Video player error: $error");
            if (mounted) {
              setState(() {
                _isVideoError = true;
              });
            }
          });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showSensorDialog() {
    showDialog(
      context: context,
      builder: (context) => SensorListDialog(sensors: widget.sensors),
    );
  }

  void _showArchitectureDialog() {
    // Hanya tampilkan dialog jika path gambar ada
    if (widget.architectureImagePath == null ||
        widget.architectureImagePath!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gambar arsitektur tidak tersedia untuk riset ini.'),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder:
          (context) => Dialog(
            child: Stack(
              alignment: Alignment.topRight,
              children: [
                PhotoView(
                  imageProvider: AssetImage(widget.architectureImagePath!),
                ),
                IconButton(
                  icon: const CircleAvatar(
                    backgroundColor: Colors.black54,
                    child: Icon(Icons.close, color: Colors.white),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      drawer: const AppDrawer(), // Gunakan AppDrawer dari research_list.dart
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // KARTU PENJELASAN (sesuai desain baru)
            Card(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Expanded membuat logo mengambil ruang yang tersedia
                        Expanded(
                          child: Image.asset(
                            'assets/images/stas.jpg',
                            height: 60,
                            fit: BoxFit.contain,
                          ),
                        ),
                        // Tampilkan logo mitra HANYA JIKA ADA
                        if (widget.partnerLogoPath != null)
                          Expanded(
                            child: Image.asset(
                              widget.partnerLogoPath!,
                              height: 60,
                              fit: BoxFit.contain,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      widget.description,
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // TOMBOL SENSOR (yang memanggil _showSensorDialog)
            Row(
              children: [
                // Tombol Sensor
                Expanded(
                  child: ElevatedButton(
                    onPressed: _showSensorDialog,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Text("ALAT"),
                        SizedBox(width: 8),
                        Icon(Icons.open_in_new, size: 20),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16), // Jarak antar tombol
                // Tombol Sistem Arsitektur
                Expanded(
                  child: ElevatedButton(
                    onPressed: _showArchitectureDialog,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Text("ARSITEKTUR"),
                        SizedBox(width: 8),
                        Icon(Icons.account_tree_outlined, size: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // PEMUTAR VIDEO (sesuai desain baru)
            if (_isVideoError)
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                color: Colors.grey[300],
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48.0),
                  child: Column(
                    children: const [
                      Icon(Icons.error_outline, color: Colors.red, size: 40),
                      SizedBox(height: 16),
                      Text(
                        "Video tidak dapat dimuat.",
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            else if (_isVideoInitialized)
              VideoPlayerCard(controller: _controller)
            else
              const Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }
}
