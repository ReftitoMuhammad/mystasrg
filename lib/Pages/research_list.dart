import 'package:flutter/material.dart';
import 'device_details_page.dart';
import 'welcome_page.dart';

class ResearchItem {
  final String title;
  final String description;
  final String videoPath;
  final List<String> sensors;
  final String? partnerLogoPath;
  final String? architectureImagePath;

  ResearchItem({
    required this.title,
    required this.description,
    required this.videoPath,
    required this.sensors,
    this.partnerLogoPath,
    this.architectureImagePath,
  });
}

final List<ResearchItem> researchList = [
  ResearchItem(
    title: 'Smart Mannequin',
    description:
        'Boneka pintar dengan anthopometry prajurit Indonesia untuk mengukur faktor kenyamanan dan keselamatan penumpang pada kendaraan tempur. Sistem keseluruhan dibuat dengan menanam sensor-sensor yang diperlukan sesuai dengan parameter yang akan diukur, seluruh informasi kemudian dapat dilihat melalui berbagai macam platform (domain) dengan pemanfaatan teknologi IoT.',
    videoPath: 'assets/videos/manekin_profile.mp4',
    sensors: [
      'Sensor Tekanan',
      'Sensor Suhu',
      'Sensor Kelembaban',
      'Sensor Gaya',
    ],
    partnerLogoPath: 'assets/images/partner/logo-pindad.png',
    // architectureImagePath: 'assets/images/arch/manekin_arch.png',
  ),
  ResearchItem(
    title: 'Automation Weapon Rack',
    description:
        'Lemari senjata di Gudang Yonzipur 3 Pangalengan dilengkapi sistem penguncian berbasis RFID serta fitur pencatatan pemakaian senjata pada database dan papan informasi. Sensor load cell ditambahkan untuk mendeteksi berat senjata guna meningkatkan akurasi pemantauan. Selain itu, tersedia tombol emergency forcing yang memungkinkan pembukaan seluruh rak secara simultan dalam keadaan darurat.',
    videoPath: 'assets/videos/senjata_profile.mp4',
    sensors: ['Sensor RFID', 'Sensor Load Cell', 'Tombol Emergency'],
    partnerLogoPath: 'assets/images/partner/yonzipur.jpg',
  ),
  ResearchItem(
    title: 'Modern Farming',
    description:
        'Penerapan Teknologi pada peternakan bertujuan untuk memantau dan meningkatkan akurasi dalam penanganan pakan secara real-time, berat badan, tingkah laku serta kondisi lingkungan kandang yang berpengaruh pada kesehatan hewan ternak pada era modern.',
    videoPath: 'assets/videos/Farming_profile.mp4',
    sensors: [
      'Sensor Suhu',
      'Sensor Kelembaban',
      'Sensor Berat',
      'Sensor Pakan',
    ],
  ),
  // ...
  ResearchItem(
    title: 'Intellimice Classifier',
    description:
        'Alat ini merupakan sistem pemilah hewan laboratory dengan menggunakan computer vision untuk klasifikasi jenis kelamin, penyakit dan berat',
    videoPath: 'assets/videos/intellimice_profile.mp4',
    sensors: ['Kamera', 'Sensor Berat'],
    partnerLogoPath: 'assets/images/partner/biofarma.jpg',
  ),
  ResearchItem(
    title: 'Smart Vest',
    description:
        'Sebuah rompi pintar yang dilengkapi dengan sensor-sensor untuk memantau kondisi kesehatan prajurit berdasarkan area tembakan. Data yang dikumpulkan dapat diakses secara real-time melalui website.',
    videoPath: 'assets/videos/vest_profile.mp4',
    sensors: [
      'Sensor Detak Jantung',
      'Sensor Suhu Tubuh',
      'Sensor Kelembaban',
      'Sensor Gaya',
    ],
    partnerLogoPath: 'assets/images/partner/logo-pindad.png',
  ),
  ResearchItem(
    title: 'Toksisitas Danau',
    description:
        'Alat peringatan dini kualitas air danau berbasis IoT yang berhubungkan dengan pengukuran suhu, pH, dan DO pada permukaan dan kedalaman air. Dengan menggunakan GPS sebagai titik penentuan alat dan komunikasi LoRa agar dapat memantauan hasil pengukuran dengan jarak jauh. Toksisitas Danau menggunakan Algoritma Logika Fuzzy guna mengklasifikasikan kualitas air normal, rendah dan tinggi sehingga memberikan peringatan. Dashboard website dan aplikasi mobile yang menampilkan hasil deteksi dari sensor-sensor. ',
    videoPath: 'assets/videos/danau_profile.mp4',
    sensors: ['Sensor Suhu', 'Sensor pH', 'Sensor DO', 'GPS'],
  ),
  ResearchItem(
    title: 'E-Sniffer',
    description:
        'Alat deteksi kesegaran daging mentah berbasis sensor gas yang berhubungan dengan pembusukan daging seperti gas TVOC, Ammonia, Hidrogen Sulfida, dan gas Trimethylamine, serta suhu dan kelembaban di sekitar daging mentah. Jenis daging yang dideteksi ialah sapi, ayam, dan ikan. Esniffer menggunakan Algoritma Logika Fuzzy Mamdani guna mengklasifikasikan kesegaran daging menjadi segar, agak busuk dan busuk. Nextion Touch Display dan Aplikasi Mobile berbasis Flutter eguna menampilkan hasil deteksi dari sensor-sensor gas.',
    videoPath: 'assets/videos/sniffer_profile.mp4',
    sensors: [
      'Sensor TVOC',
      'Sensor Ammonia',
      'Sensor Hidrogen Sulfida',
      'Sensor Trimethylamine',
      'Sensor Suhu',
      'Sensor Kelembaban',
    ],
  ),
  ResearchItem(
    title: 'Vehicle Maintenance System',
    description:
        'Sebuah riset yang bekerja sama dengan PT. Indotrans Teknologi dengan tujuan membuat sensor untuk memberikan peringatan dini pada driver terhadap kualitas ban dan juga kampas rem pada mobil.',
    videoPath: 'assets/videos/vehicle_profile.mp4',
    sensors: ['Sensor MS58103-14BA', 'Sensor RFID UHF', 'Sensor LiDAR'],
    partnerLogoPath: 'assets/images/partner/logo-tt.png',
    architectureImagePath: 'assets/images/diagram/ews.png',
  ),
  ResearchItem(
    title: 'Smart Skin',
    description:
        'Pengembangan sistem kulit cerdas pada Smart Mannequin yang dapat mendeteksi tekanan dan gaya eksternal. Sistem ini bertujuan untuk meningkatkan kenyamanan dan keselamatan penumpang pada kendaraan tempur dengan memberikan informasi real-time tentang kondisi kulit.',
    videoPath: 'assets/videos/skin_profile.mp4',
    sensors: ['Sensor Tekanan', 'Sensor Gaya', 'Sensor Suhu'],
    partnerLogoPath: 'assets/images/partner/brin.png',
  ),
  ResearchItem(
    title: 'HI-US Incenerator',
    description:
        'Riset incinerator ini hadir tanpa bahan bakar konvensional, memanfaatkan air, pemantik awal, dan sampah sebagai energi. Dirancang efisien dan ramah lingkungan, alat ini dilengkapi sensor suhu dan kontrol aliran udara, mampu membakar sampah secara konsisten mulai 15kg/jam hingga 300-1000kg/jam.',
    videoPath: 'assets/videos/Incenerator_profile.mp4',
    sensors: ['Sensor Suhu', 'Sensor Aliran Udara'],
  ),
  ResearchItem(
    title: 'Intercropping',
    description:
        'Alat ini dirancang untuk mengukur kelembaban tanah, suhu udara, dan kelembaban udara pada lahan pertanian. Dengan memanfaatkan teknologi IoT, data yang dikumpulkan dapat diakses secara real-time melalui website.',
    videoPath: 'assets/videos/cropping_profile.mp4',
    sensors: [
      'Sensor Kelembaban Tanah',
      'Sensor Suhu Udara',
      'Sensor Kelembaban Udara',
    ],
  ),
];

class ResearchListPage extends StatelessWidget {
  const ResearchListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Riset STAS'),
        backgroundColor: Colors.blue.shade700,
      ),
      drawer: AppDrawer(),
      body: ListView.builder(
        itemCount: researchList.length,
        itemBuilder: (context, index) {
          final item = researchList[index];
          return ListTile(
            leading: const Icon(Icons.science),
            title: Text(item.title),
            subtitle: Text(
              item.description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => DeviceDetailsPage(
                        macAddress: '',
                        title: item.title,
                        description: item.description,
                        videoPath: item.videoPath,
                        sensors: item.sensors,
                      ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// Drawer widget agar bisa dipakai di semua page
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Header Drawer yang dimodernisasi
          DrawerHeader(
            decoration: const BoxDecoration(
              color: Colors.white, // Background putih
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/stas.jpg',
                  height: 100,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 12),
                // const Text(
                //   "",
                //   style: TextStyle(
                //     color: Colors.black87,
                //     fontSize: 20,
                //     fontWeight: FontWeight.bold,
                //   ),
                // ),
              ],
            ),
          ),
          // Menu kembali ke halaman utama (WelcomePage)
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text('Halaman Utama'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const WelcomePage()),
              );
            },
          ),
          const Divider(),
          // Judul untuk daftar riset
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Text(
              "DAFTAR RISET",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 1.2,
              ),
            ),
          ),
          // Daftar riset dengan tampilan yang lebih modern
          ...List.generate(researchList.length, (index) {
            final item = researchList[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.green.withOpacity(0.1),
                child: Text(
                  "${index + 1}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ),
              title: Text(item.title),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) => DeviceDetailsPage(
                          macAddress: '',
                          title: item.title,
                          description: item.description,
                          videoPath: item.videoPath,
                          sensors: item.sensors,
                          partnerLogoPath: item.partnerLogoPath,
                          architectureImagePath: item.architectureImagePath,
                        ),
                  ),
                );
              },
            );
          }),
        ],
      ),
    );
  }
}
