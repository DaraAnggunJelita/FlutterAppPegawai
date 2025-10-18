import 'package:flutter/material.dart';
import 'package:flutter_pegawai/model/model_pegawai.dart';


class DetailPegawaiPage extends StatelessWidget {
  final Datum pegawai;

  const DetailPegawaiPage({super.key, required this.pegawai});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Detail Pegawai")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 4,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pegawai.name,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text("Jabatan: ${pegawai.position}",
                    style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 5),
                Text("Telepon: ${pegawai.phone}",
                    style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 5),
                Text("Email: ${pegawai.email}",
                    style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 5),
                Text("Alamat: ${pegawai.address}",
                    style: const TextStyle(fontSize: 18)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
