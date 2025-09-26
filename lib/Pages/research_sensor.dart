import 'package:flutter/material.dart';

class SensorListDialog extends StatelessWidget {
  final List<String> sensors;

  const SensorListDialog({super.key, required this.sensors});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      title: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start, // Agar ikon sejajar dengan baris pertama
        children: [
          const Icon(Icons.sensors, color: Colors.green),
          const SizedBox(width: 10),
          // --- PERBAIKAN DI SINI ---
          // Expanded membuat teks mengambil sisa ruang dan wrap jika perlu
          const Expanded(child: Text("Sensor yang Digunakan")),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children:
                sensors.map((sensor) {
                  return ListTile(
                    leading: const Icon(Icons.memory, color: Colors.grey),
                    title: Text(sensor),
                  );
                }).toList(),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("Tutup"),
        ),
      ],
    );
  }
}
