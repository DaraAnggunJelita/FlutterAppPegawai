import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_pegawai/model/model_pegawai.dart';
import 'package:http/http.dart' as http;


class EditPegawaiPage extends StatefulWidget {
  final Datum pegawai;

  const EditPegawaiPage({super.key, required this.pegawai});

  @override
  State<EditPegawaiPage> createState() => _EditPegawaiPageState();
}

class _EditPegawaiPageState extends State<EditPegawaiPage> {
  late TextEditingController nameC;
  late TextEditingController positionC;
  late TextEditingController phoneC;
  late TextEditingController emailC;
  late TextEditingController addressC;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    nameC = TextEditingController(text: widget.pegawai.name);
    positionC = TextEditingController(text: widget.pegawai.position);
    phoneC = TextEditingController(text: widget.pegawai.phone);
    emailC = TextEditingController(text: widget.pegawai.email);
    addressC = TextEditingController(text: widget.pegawai.address);
  }

  Future<void> updatePegawai() async {
    if (nameC.text.isEmpty ||
        positionC.text.isEmpty ||
        phoneC.text.isEmpty ||
        emailC.text.isEmpty ||
        addressC.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Semua field wajib diisi")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final url =
          Uri.parse("http://192.168.18.178:8086/pegawai/updatePegawai.php");

      final response = await http.put(url, body: {
        "id": widget.pegawai.id,
        "name": nameC.text.trim(),
        "position": positionC.text.trim(),
        "phone": phoneC.text.trim(),
        "email": emailC.text.trim(),
        "address": addressC.text.trim(),
      });

      final data = jsonDecode(response.body);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data["message"] ?? "Gagal update data")),
      );

      if (data["isSuccess"] == true) {
        Datum updatedPegawai = Datum(
          id: widget.pegawai.id,
          name: nameC.text.trim(),
          position: positionC.text.trim(),
          phone: phoneC.text.trim(),
          email: emailC.text.trim(),
          address: addressC.text.trim(),
        );
        Navigator.pop(context, updatedPegawai);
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
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        title: const Text("Edit Pegawai"),
        backgroundColor: Colors.blue[800],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Card(
          elevation: 4,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  "Edit Pegawai",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[800],
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: nameC,
                  decoration: const InputDecoration(
                    hintText: "Nama",
                    prefixIcon: Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: positionC,
                  decoration: const InputDecoration(
                    hintText: "Jabatan",
                    prefixIcon: Icon(Icons.work),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: phoneC,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    hintText: "Telepon",
                    prefixIcon: Icon(Icons.phone),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: emailC,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    hintText: "Email",
                    prefixIcon: Icon(Icons.email),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: addressC,
                  decoration: const InputDecoration(
                    hintText: "Alamat",
                    prefixIcon: Icon(Icons.location_on),
                  ),
                ),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : updatePegawai,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[800],
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            "Update",
                            style: TextStyle(fontSize: 16),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
