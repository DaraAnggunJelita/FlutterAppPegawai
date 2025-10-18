import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_pegawai/model/model_pegawai.dart';
import 'package:flutter_pegawai/screen/list_pegawai.dart';
import 'package:http/http.dart' as http;

class DeletePegawaiPage extends StatefulWidget {
  final Datum pegawai;

  const DeletePegawaiPage({super.key, required this.pegawai});

  @override
  State<DeletePegawaiPage> createState() => _DeletePegawaiPageState();
}

class _DeletePegawaiPageState extends State<DeletePegawaiPage> {
  bool isLoading = false;

  Future<void> deletePegawai() async {
    setState(() => isLoading = true);

    try {
      // Ganti IP sesuai server kamu
      final url = Uri.parse("http://192.168.18.178:8086/pegawai/deletePegawai.php");

      // 🔹 POST form-urlencoded (PHP akan membaca ini)
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: {
          "id": widget.pegawai.id.toString(),
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "Tidak ada pesan")),
        );

        if (data["isSuccess"] == true) {
          // Tunggu sebentar lalu kembali ke ListPegawaiPage
          await Future.delayed(const Duration(milliseconds: 500));
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const ListPegawaiWrapper(),
              ),
            );
          }
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Gagal menghubungi server (${response.statusCode})"),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Terjadi kesalahan: $e")),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Hapus Pegawai"),
        backgroundColor: Colors.redAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Apakah kamu yakin ingin menghapus data ini?",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            Text("Nama: ${widget.pegawai.name}", style: const TextStyle(fontSize: 16)),
            Text("Jabatan: ${widget.pegawai.position}", style: const TextStyle(fontSize: 16)),
            Text("Telepon: ${widget.pegawai.phone}", style: const TextStyle(fontSize: 16)),
            Text("Email: ${widget.pegawai.email}", style: const TextStyle(fontSize: 16)),
            Text("Alamat: ${widget.pegawai.address}", style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 40),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: isLoading ? null : deletePegawai,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("Hapus", style: TextStyle(fontSize: 16)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: Colors.grey),
                    ),
                    child: const Text("Batal", style: TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// 🔹 Wrapper untuk memuat ListPegawaiPage dari server
class ListPegawaiWrapper extends StatefulWidget {
  const ListPegawaiWrapper({super.key});

  @override
  State<ListPegawaiWrapper> createState() => _ListPegawaiWrapperState();
}

class _ListPegawaiWrapperState extends State<ListPegawaiWrapper> {
  late Future<List<Datum>> pegawaiFuture;

  @override
  void initState() {
    super.initState();
    pegawaiFuture = fetchPegawai();
  }

  Future<List<Datum>> fetchPegawai() async {
    try {
      final url = Uri.parse("http://192.168.18.178:8086/pegawai/getPegawai.php");
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        if (jsonData["isSuccess"] == true) {
          return List<Datum>.from(
            jsonData["data"].map((x) => Datum.fromJson(x)),
          );
        }
      }
    } catch (e) {
      print("Fetch Pegawai error: $e");
    }
    return [];
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Datum>>(
      future: pegawaiFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasError) {
          return Scaffold(
              body: Center(child: Text("Error: ${snapshot.error}")));
        }
        return ListPegawaiPage(pegawaiList: snapshot.data ?? []);
      },
    );
  }
}
