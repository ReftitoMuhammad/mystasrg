import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import 'dart:ui';
import 'Pages/welcome_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.delayed(const Duration(milliseconds: 1000));
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'STAS RG Overview Research App',
      // --- PERUBAHAN TEMA UTAMA DI SINI ---
      theme: ThemeData(
        brightness: Brightness.light, // Mengatur tema menjadi terang
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green, // Menggunakan hijau sebagai warna dasar
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<String> targetMacAddresses = ["D8:06:26:00:06:70"];
  final Duration scanDuration = const Duration(seconds: 5);
  bool _isScanning = false;
  bool _scanFailed = false;
  bool _isBluetoothOff = true;
  StreamSubscription<BluetoothAdapterState>? _adapterStateSubscription;
  StreamSubscription<List<ScanResult>>? _scanResultsSubscription;
  final Map<String, List<int>> rssiBuffer = {};

  Timer? _animationTimer;
  String _animatedEllipsis = ".";

  @override
  void initState() {
    super.initState();
    _setupListeners();
    _startTextAnimation();
  }

  @override
  void dispose() {
    _animationTimer?.cancel();
    _adapterStateSubscription?.cancel();
    _scanResultsSubscription?.cancel();
    FlutterBluePlus.stopScan();
    super.dispose();
  }

  void _startTextAnimation() {
    _animationTimer = Timer.periodic(const Duration(milliseconds: 500), (
      timer,
    ) {
      if (mounted) {
        setState(() {
          if (_animatedEllipsis.length == 3) {
            _animatedEllipsis = ".";
          } else {
            _animatedEllipsis += ".";
          }
        });
      }
    });
  }

  /// Mengatur listener untuk memantau status Bluetooth dan hasil scan.
  void _setupListeners() {
    _adapterStateSubscription = FlutterBluePlus.adapterState.listen((state) {
      if (mounted) {
        setState(() => _isBluetoothOff = state != BluetoothAdapterState.on);
        if (state == BluetoothAdapterState.on) {
          _initializeAndScan();
        }
      }
    });

    _scanResultsSubscription = FlutterBluePlus.scanResults.listen((results) {
      if (!_isScanning) return;
      for (ScanResult r in results) {
        if (targetMacAddresses.any(
          (mac) =>
              mac.toLowerCase() == r.device.remoteId.toString().toLowerCase(),
        )) {
          final deviceId = r.device.remoteId.toString();
          if (!rssiBuffer.containsKey(deviceId)) {
            rssiBuffer[deviceId] = [];
          }
          rssiBuffer[deviceId]!.add(r.rssi);
        }
      }
    });
  }

  /// Memeriksa izin lalu memulai scan pertama.
  Future<void> _initializeAndScan() async {
    bool permissionsGranted = await _checkPermissions();
    if (permissionsGranted && mounted) {
      _startScan();
    }
  }

  /// Meminta semua izin yang diperlukan.
  Future<bool> _checkPermissions() async {
    if (await Permission.bluetoothScan.request().isGranted &&
        await Permission.bluetoothConnect.request().isGranted &&
        await Permission.location.request().isGranted) {
      return true;
    } else {
      if (mounted) _showPermissionErrorDialog();
      return false;
    }
  }

  /// Pemicu untuk memulai pemindaian.
  void _startScan() {
    if (_isScanning) return;

    rssiBuffer.clear();
    setState(() {
      _isScanning = true;
      _scanFailed = false;
    });

    FlutterBluePlus.startScan(timeout: null);

    Future.delayed(scanDuration, () {
      if (_isScanning) {
        FlutterBluePlus.stopScan();
        if (mounted) {
          setState(() => _isScanning = false);
          _processDetectedDevices();
        }
      }
    });
  }

  /// Memproses data beacon yang ditemukan.
  void _processDetectedDevices() {
    if (rssiBuffer.isEmpty) {
      setState(() => _scanFailed = true);
      return;
    }

    String? nearestMacAddress;
    double? highestAverageRssi;

    rssiBuffer.forEach((macAddress, rssiList) {
      final averageRssi = rssiList.reduce((a, b) => a + b) / rssiList.length;
      if (highestAverageRssi == null || averageRssi > highestAverageRssi!) {
        nearestMacAddress = macAddress;
        highestAverageRssi = averageRssi;
      }
    });

    if (nearestMacAddress != null) {
      _showAlert(nearestMacAddress!);
    } else {
      setState(() => _scanFailed = true);
    }
  }

  /// Menampilkan dialog sukses dan menavigasi ke halaman sambutan.
  void _showAlert(String macAddress) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            title: const Text("Selamat Datang di My STAS-RG"),
            content: const Text("Sinyal beacon berhasil terdeteksi."),
            actions: [
              TextButton(
                onPressed: () {
                  FlutterBluePlus.stopScan();
                  Navigator.of(context).pop();
                  _navigateToWelcomePage();
                },
                child: const Text("OK"),
              ),
            ],
          ),
    );
  }

  /// Navigasi ke halaman sambutan.
  void _navigateToWelcomePage() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const WelcomePage()),
    );
  }

  /// Menampilkan dialog jika izin ditolak.
  void _showPermissionErrorDialog() {
    if (!mounted) return;
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text("Permission Error"),
            content: const Text(
              "Bluetooth and Location permissions are required to scan for BLE devices.",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text("OK"),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Stack(
        children: [
          // Background Hijau dengan Efek Blur
          Positioned.fill(
            child: Container(color: Colors.grey[200]),
          ), // Background terang
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.primary.withOpacity(0.3),
              ),
            ),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 70, sigmaY: 70),
              // Overlay putih agar blur terlihat di background terang
              child: Container(color: Colors.white.withOpacity(0.1)),
            ),
          ),

          // Konten Utama
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  Card(
                    // Warna card disesuaikan untuk tema terang
                    color: Colors.white.withOpacity(0.6),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                      side: BorderSide(color: Colors.white.withOpacity(0.5)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
                      child: Column(
                        children: [
                          Image.asset(
                            'assets/images/logo_stas.png',
                            height: 80,
                            width: 80,
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            "STAS-RG",
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Overview & Monitoring",
                            style: TextStyle(
                              fontSize: 18,
                              color: theme.textTheme.bodyMedium?.color
                                  ?.withOpacity(0.7),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.7),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Aplikasi monitoring aktivitas riset berbasis teknologi xBeacon-P2 dengan navigasi otomatis dan visualisasi data real-time.",
                                  style: TextStyle(fontSize: 15, height: 1.5),
                                ),
                                const SizedBox(height: 20),
                                _buildFeatureRow(
                                  Icons.location_on,
                                  "Navigasi otomatis berbasis lokasi",
                                ),
                                const SizedBox(height: 12),
                                _buildFeatureRow(
                                  Icons.bar_chart,
                                  "Visualisasi data interaktif",
                                ),
                                const SizedBox(height: 12),
                                _buildFeatureRow(
                                  Icons.sensors,
                                  "Integrasi teknologi xBeacon-P2",
                                ),
                                const SizedBox(height: 12),
                                _buildFeatureRow(
                                  Icons.watch_later,
                                  "Monitoring laboratorium real-time",
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const Spacer(),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: _buildScannerUI(),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          Icons.check_circle,
          color: Theme.of(context).colorScheme.primary,
          size: 24,
        ),
        const SizedBox(width: 16),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 15))),
      ],
    );
  }

  Widget _buildScannerUI() {
    String statusText = "Mempersiapkan...";
    IconData statusIcon = Icons.hourglass_empty;
    Color iconColor = Colors.grey;

    if (_isBluetoothOff) {
      statusText = "Bluetooth tidak aktif";
      statusIcon = Icons.bluetooth_disabled;
      iconColor = Colors.blue;
    } else if (_isScanning) {
      statusText = "Mencari perangkat$_animatedEllipsis";
      statusIcon = Icons.radar;
      iconColor = Theme.of(context).colorScheme.primary;
    } else if (_scanFailed) {
      statusText = "Sinyal tidak ditemukan";
      statusIcon = Icons.error_outline;
      iconColor = Colors.red;
    } else if (rssiBuffer.isNotEmpty) {
      statusText = "Memuat$_animatedEllipsis";
      statusIcon = Icons.check_circle;
      iconColor = Colors.green;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: iconColor.withOpacity(0.1),
              child: Icon(statusIcon, size: 30, color: iconColor),
            ),
            if (_isScanning)
              SizedBox(
                width: 66,
                height: 66,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(iconColor),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          statusText,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          "Mendeteksi beacon di area sekitar",
          style: TextStyle(color: Colors.grey),
        ),
        if (_scanFailed)
          Padding(
            padding: const EdgeInsets.only(top: 10.0),
            child: ElevatedButton.icon(
              onPressed: _startScan,
              icon: const Icon(Icons.refresh),
              label: const Text("Scan Ulang"),
              style: ElevatedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.onError,
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
      ],
    );
  }
}
