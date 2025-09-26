import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import 'Pages/KODE(device_details_page.dart)PUNTANG.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Goa Puntang - Welcome',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue.shade700),
        useMaterial3: true,
        visualDensity: VisualDensity.adaptivePlatformDensity,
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
  // --- KONFIGURASI ---
  final List<String> targetMacAddresses = ["D8:06:26:00:06:61"];
  final Duration scanDuration = const Duration(seconds: 5);

  // --- VARIABEL STATE UNTUK MENGATUR TAMPILAN ---
  bool _isScanning = false;
  bool _scanFailed = false;
  bool _isBluetoothOff = true; // Anggap Bluetooth mati pada awalnya

  // --- STREAM SUBSCRIPTIONS UNTUK MANAJEMEN YANG LEBIH BAIK ---
  StreamSubscription<BluetoothAdapterState>? _adapterStateSubscription;
  StreamSubscription<List<ScanResult>>? _scanResultsSubscription;

  // --- BUFFER DATA BEACON ---
  final Map<String, List<int>> rssiBuffer = {};

  @override
  void initState() {
    super.initState();
    _setupListeners();
  }

  @override
  void dispose() {
    // Batalkan semua listener untuk mencegah memory leak
    _adapterStateSubscription?.cancel();
    _scanResultsSubscription?.cancel();
    FlutterBluePlus.stopScan();
    super.dispose();
  }

  /// Mengatur semua listener di awal.
  void _setupListeners() {
    // Listener untuk status adapter Bluetooth
    _adapterStateSubscription = FlutterBluePlus.adapterState.listen((
      state,
    ) async {
      if (mounted) {
        setState(() {
          _isBluetoothOff = state != BluetoothAdapterState.on;
        });

        if (state == BluetoothAdapterState.on) {
          print("--- Bluetooth ON. Memulai inisialisasi... ---");
          await _initializeAndScan();
        }
      }
    });

    // Listener untuk hasil scan. Di-setup sekali dan berjalan terus.
    _scanResultsSubscription = FlutterBluePlus.scanResults.listen((results) {
      if (!_isScanning) return; // Hanya proses jika sedang dalam mode scan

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
          if (rssiBuffer[deviceId]!.length > 5) {
            rssiBuffer[deviceId]!.removeAt(0);
          }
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

  /// Logika utama untuk memulai pemindaian beacon.
  void _startScan() {
    if (_isScanning) return;

    rssiBuffer.clear();
    setState(() {
      _isScanning = true;
      _scanFailed = false;
    });

    FlutterBluePlus.startScan(timeout: null);

    // Timer manual untuk menghentikan scan
    Future.delayed(scanDuration, () {
      if (_isScanning) {
        FlutterBluePlus.stopScan();
        if (mounted) {
          setState(() {
            _isScanning = false;
          });
          _processDetectedDevices();
        }
      }
    });
  }

  Future<void> _processDetectedDevices() async {
    // Tambahkan 'async'
    if (rssiBuffer.isEmpty) {
      setState(() {
        _scanFailed = true;
      });
      return;
    }

    String? nearestMacAddress;
    double? highestAverageRssi;

    rssiBuffer.forEach((macAddress, rssiList) {
      final averageRssi = rssiList.reduce((a, b) => a + b) / rssiList.length;
      if (highestAverageRssi == null ||
          averageRssi > (highestAverageRssi ?? double.negativeInfinity)) {
        nearestMacAddress = macAddress;
        highestAverageRssi = averageRssi;
      }
    });

    if (nearestMacAddress != null) {
      // Tunggu hasil dari dialog
      final bool? okPressed = await _showAlert(nearestMacAddress!);

      if (okPressed == true) {
        // Jika OK ditekan, navigasi ke halaman detail
        // Scan ulang akan ditangani oleh _navigateToDetailsPage setelah kembali
        await _navigateToDetailsPage(nearestMacAddress!);
      } else {
        // Jika dialog ditutup dengan cara lain (tombol back),
        // mulai scan ulang segera.
        print("### Dialog ditutup dengan tombol back, memulai scan ulang. ###");
        _startScan();
      }
    } else {
      setState(() {
        _scanFailed = true;
      });
    }
  }

  Future<bool?> _showAlert(String macAddress) async {
    // 'return await' akan menunggu dan meneruskan nilai dari showDialog
    return await showDialog<bool>(
      context: context,
      barrierDismissible: true, // Izinkan dialog ditutup dengan tombol back
      builder:
          (context) => AlertDialog(
            title: const Text("Selamat Datang di Daerah Wisata Goa Puntang"),
            actions: [
              TextButton(
                onPressed: () {
                  // Saat OK ditekan, tutup dialog dan 'kembalikan' nilai 'true'
                  Navigator.of(context).pop(true);
                },
                child: const Text("OK"),
              ),
            ],
          ),
    );
  }

  Future<void> _navigateToDetailsPage(String macAddress) async {
    final Map<String, Map<String, String>> deviceDetails = {
      "D8:06:26:00:06:61": {
        "title": "Sejarah Goa Puntang",
        "description":
            "Di bawah ini adalah video yang menjelaskan mengenai sejarah dari Goa Puntang.",
        "videoPath": "assets/videos/goa_puntang.mp4",
      },
    };
    final deviceData = deviceDetails[macAddress];
    if (deviceData != null) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (context) => DeviceDetailsPage(
                macAddress: macAddress,
                title: deviceData["title"]!,
                description: deviceData["description"]!,
                videoPath: deviceData["videoPath"]!,
              ),
        ),
      );

      // Kode ini berjalan SETELAH pengguna kembali dari halaman detail
      print(
        "### Kembali ke Halaman Utama dari detail, memulai scan ulang. ###",
      );
      _startScan();
    }
  }

  void _showPermissionErrorDialog() {
    // Cek dulu apakah widget masih ada di tree sebelum menggunakan context
    if (!mounted) return;

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text("Permission Error"),
            content: const Text(
              "Izin Bluetooth dan Lokasi diperlukan untuk menjalankan aplikasi.",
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
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/background_puntang.jpeg"),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                const SizedBox(height: 50),
                Card(
                  // OPTIMASI: Menggunakan warna dengan alpha channel lebih efisien
                  color: const Color.fromRGBO(255, 255, 255, 0.8),
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      // OPTIMASI: Menambahkan 'const' karena isinya statis
                      children: const [
                        Text(
                          "Selamat Datang di daerah wisata Goa Puntang",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 8),
                        Text(
                          "Goa Belanda adalah terowongan sepanjang 165 meter yang dibangun dengan tenaga kerja pribumi. Terowongan ini berfungsi melindungi kabel komunikasi dan menyimpan peralatan radio penting. Dindingnya dari batu bata dan semen, masih kokoh hingga kini, dengan beberapa ruangan yang diduga sebagai ruang kontrol dan gudang.",
                          style: TextStyle(fontSize: 16, color: Colors.black87),
                          textAlign: TextAlign.justify,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(child: _buildScannerUI()),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScannerUI() {
    // PRIORITAS 1: Tampilkan jika Bluetooth mati
    if (_isBluetoothOff) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.bluetooth_disabled, color: Colors.blue, size: 60),
            SizedBox(height: 16),
            Text(
              "Bluetooth tidak aktif. Mohon nyalakan Bluetooth Anda untuk melanjutkan.",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    // PRIORITAS 2: Tampilkan jika sedang scan
    if (_isScanning) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          CircularProgressIndicator(),
          SizedBox(height: 20),
          Text(
            "Scanning...",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      );
    }

    // PRIORITAS 3: Tampilkan jika scan gagal
    if (_scanFailed) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 60),
            const SizedBox(height: 16),
            const Text(
              "Scan ulang atau Anda sedang tidak berada di Gunung Puntang.",
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _startScan,
              child: const Text("Scan Ulang"),
            ),
          ],
        ),
      );
    }

    // Tampilan awal sebelum scan pertama selesai
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: const [
        CircularProgressIndicator(),
        SizedBox(height: 20),
        Text(
          "Mempersiapkan...",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
