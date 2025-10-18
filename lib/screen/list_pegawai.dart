import 'package:flutter/material.dart';
import 'package:flutter_pegawai/model/model_pegawai.dart';
import 'package:flutter_pegawai/screen/create_pegawai.dart';
import 'package:flutter_pegawai/screen/detail_pegawai.dart';
import 'package:flutter_pegawai/screen/edit_pegawai.dart';

class ListPegawaiPage extends StatefulWidget {
  final List<Datum> pegawaiList;

  const ListPegawaiPage({super.key, required this.pegawaiList});

  @override
  State<ListPegawaiPage> createState() => _ListPegawaiPageState();
}

class _ListPegawaiPageState extends State<ListPegawaiPage> {
  late List<Datum> list;

  @override
  void initState() {
    super.initState();
    list = widget.pegawaiList;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("List Pegawai"),
        backgroundColor: Colors.blue[800],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // Buka halaman AddPegawai dan tunggu hasilnya
          final newPegawai = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddPegawaiSekolah()),
          );

          // Jika berhasil ditambahkan, masukkan ke list
          if (newPegawai != null && newPegawai is Datum) {
            setState(() {
              list.add(newPegawai);
            });
          }
        },
        backgroundColor: Colors.blue[800],
        child: const Icon(Icons.add),
      ),
      body: list.isEmpty
          ? const Center(child: Text("Belum ada data pegawai"))
          : ListView.builder(
              itemCount: list.length,
              itemBuilder: (context, index) {
                final pegawai = list[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    title: Text(pegawai.name),
                    subtitle: Text("${pegawai.position} - ${pegawai.phone}"),
                    onTap: () async {
                      // Buka detail pegawai
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailPegawaiPage(pegawai: pegawai),
                        ),
                      );
                    },
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () async {
                            final updated = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EditPegawaiPage(pegawai: pegawai),
                              ),
                            );
                            if (updated != null && updated is Datum) {
                              setState(() {
                                list[index] = updated;
                              });
                            }
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text("Konfirmasi Hapus"),
                                content: Text(
                                    "Apakah Anda yakin ingin menghapus ${pegawai.name}?"),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx),
                                    child: const Text("Batal"),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      setState(() {
                                        list.removeAt(index);
                                      });
                                      Navigator.pop(ctx);
                                    },
                                    child: const Text("Hapus"),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
