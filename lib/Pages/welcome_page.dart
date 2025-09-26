import 'package:flutter/material.dart';
import 'research_list.dart'; // Impor untuk menggunakan AppDrawer

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Selamat Datang"),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      // Kita gunakan AppDrawer yang sudah dimodernisasi
      drawer: const AppDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Ikon untuk menambah sentuhan visual
              Icon(Icons.hub_outlined, size: 80, color: Colors.green[700]),
              const SizedBox(height: 24),
              // Teks sambutan
              const Text(
                "Selamat Datang di STAS-RG",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              // Deskripsi singkat
              const Text(
                "Aplikasi ini memberikan gambaran interaktif mengenai aktivitas riset di laboratorium kami.",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              // Arahan untuk pengguna
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.menu_open, color: Colors.green),
                    SizedBox(width: 12),
                    Text(
                      "Buka menu untuk melihat daftar riset",
                      style: TextStyle(fontSize: 15),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
