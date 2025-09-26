// import 'package:flutter/material.dart';
// import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'dart:async';
// import 'pages/device_details_page.dart'; // Import file baru

// void main() => runApp(const MyApp());

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Desa A - Welcome',
//       theme: ThemeData(
//         primarySwatch: Colors.blue,
//         visualDensity: VisualDensity.adaptivePlatformDensity,
//       ),
//       home: const HomePage(),
//     );
//   }
// }

// class HomePage extends StatefulWidget {
//   const HomePage({super.key});
//   @override
//   State<HomePage> createState() => _HomePageState();
// }

// class _HomePageState extends State<HomePage> {
//   final FlutterReactiveBle _ble = FlutterReactiveBle();
//   final List<String> targetMacAddresses = [
//     "FD:2B:02:FD:3F:09", // Device 1
//     "E0:2C:31:47:AA:F9", // Device 2
//     "EE:74:C6:A0:DE:F1", // Device 3
//   ]; // List of target MAC Addresses
//   bool _isScanning = false;
//   StreamSubscription? _scanSubscription;

//   @override
//   void initState() {
//     super.initState();
//     _checkPermissions();
//   }

//   Future<void> _checkPermissions() async {
//     // Check and request permissions
//     final bluetoothScanPermission = await Permission.bluetoothScan.request();
//     final bluetoothConnectPermission = await Permission.bluetoothConnect.request();
//     final locationPermission = await Permission.locationWhenInUse.request();

//     if (!bluetoothScanPermission.isGranted ||
//         !bluetoothConnectPermission.isGranted ||
//         !locationPermission.isGranted) {
//       _showPermissionErrorDialog();
//     }
//   }

//   void _startScan() {
//     setState(() {
//       _isScanning = true;
//     });

//     _scanSubscription = _ble.scanForDevices(withServices: []).listen((device) {
//       print("Device found: ${device.name} (${device.id}), RSSI: ${device.rssi}");

//       // Check if the device is in the target list and RSSI is within the range
//       if (targetMacAddresses.contains(device.id) && device.rssi >= -80 && device.rssi <= -30) {
//         _stopScan();
//         _showAlert(device.id);
//       }
//     }, onDone: () {
//       print("Scanning completed.");
//       setState(() {
//         _isScanning = false;
//       });
//     }, onError: (err) {
//       print("Scan Error: $err");
//       _stopScan();
//     });
//   }

//   void _stopScan() {
//     _scanSubscription?.cancel();
//     setState(() {
//       _isScanning = false;
//     });
//   }

//   void _showAlert(String macAddress) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text("Device Found!"),
//         content: Text("MAC Address: $macAddress"),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.of(context).pop();
//               _navigateToDetailsPage(macAddress);
//             },
//             child: const Text("OK"),
//           ),
//         ],
//       ),
//     );
//   }

//   void _navigateToDetailsPage(String macAddress) {
//     // Data dinamis berdasarkan MAC Address
//     final Map<String, Map<String, String>> deviceDetails = {
//       "FD:2B:02:FD:3F:09": {
//         "title": "Device 1 Details",
//         "description": "This is the description for Device 1.",
//       },
//       "E0:2C:31:47:AA:F9": {
//         "title": "Device 2 Details",
//         "description": "This is the description for Device 2.",
//       },
//       "EE:74:C6:A0:DE:F1": {
//         "title": "Device 3 Details",
//         "description": "This is the description for Device 3.",
//       },
//     };

//     // Ambil data berdasarkan MAC Address
//     final deviceData = deviceDetails[macAddress];

//     if (deviceData != null) {
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (context) => DeviceDetailsPage(
//             macAddress: macAddress,
//             title: deviceData["title"]!,
//             description: deviceData["description"]!,
//           ),
//         ),
//       );
//     }
//   }

//   void _showPermissionErrorDialog() {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text("Permission Error"),
//         content: const Text("Bluetooth and Location permissions are required to scan for BLE devices."),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(context).pop(),
//             child: const Text("OK"),
//           )
//         ],
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _scanSubscription?.cancel();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Stack(
//         children: [
//           // Background Image
//           Container(
//             decoration: const BoxDecoration(
//               image: DecorationImage(
//                 image: AssetImage("assets/images/DesaWisata.jpg"), // Replace with your image
//                 fit: BoxFit.cover,
//               ),
//             ),
//           ),
//           // Content
//           Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Column(
//               children: [
//                 const SizedBox(height: 50),
//                 // Welcome Text
//                 Card(
//                   color: Colors.white.withOpacity(0.8),
//                   elevation: 4,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Padding(
//                     padding: const EdgeInsets.all(16.0),
//                     child: Column(
//                       children: const [
//                         Text(
//                           "Selamat Datang di Desa A",
//                           style: TextStyle(
//                             fontSize: 24,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.black,
//                           ),
//                           textAlign: TextAlign.center,
//                         ),
//                         SizedBox(height: 8),
//                         Text(
//                           "Desa A adalah destinasi wisata unik yang menawarkan keindahan alam, budaya lokal, dan pengalaman tak terlupakan. Jelajahi keunikan desa ini dengan teknologi BLE Scanner untuk menemukan informasi menarik di sekitar Anda.",
//                           style: TextStyle(fontSize: 16, color: Colors.black87),
//                           textAlign: TextAlign.center,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 // BLE Scanner Section
//                 Expanded(
//                   child: Card(
//                     elevation: 4,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Center(
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           if (_isScanning)
//                             Column(
//                               children: const [
//                                 CircularProgressIndicator(),
//                                 SizedBox(height: 16),
//                                 Text(
//                                   "Scanning for BLE devices...",
//                                   style: TextStyle(fontSize: 16),
//                                 ),
//                               ],
//                             ),
//                           const SizedBox(height: 8),
//                           const Text(
//                             "Pastikan Bluetooth Anda aktif untuk memulai scanning.",
//                             style: TextStyle(
//                               fontSize: 14,
//                               color: Colors.red,
//                               fontWeight: FontWeight.bold,
//                             ),
//                             textAlign: TextAlign.center,
//                           ),
//                           const SizedBox(height: 20),
//                           const Text("Press Start to scan.", style: TextStyle(fontSize: 16)),
//                           const SizedBox(height: 20),
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                             children: [
//                               ElevatedButton.icon(
//                                 onPressed: _isScanning ? null : _startScan,
//                                 icon: const Icon(Icons.play_arrow),
//                                 label: const Text("Start Scan"),
//                                 style: ElevatedButton.styleFrom(
//                                   padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//                                 ),
//                               ),
//                               ElevatedButton.icon(
//                                 onPressed: _isScanning ? _stopScan : null,
//                                 icon: const Icon(Icons.stop),
//                                 label: const Text("Stop Scan"),
//                                 style: ElevatedButton.styleFrom(
//                                   padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }