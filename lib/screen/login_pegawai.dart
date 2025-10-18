import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_pegawai/model/mode_login.dart';

import 'package:flutter_pegawai/model/model_pegawai.dart';
import 'package:flutter_pegawai/screen/list_pegawai.dart';
import 'register_pegawai.dart';
import 'package:http/http.dart' as http;

class LoginPegawai extends StatefulWidget {
  const LoginPegawai({super.key});

  @override
  State<LoginPegawai> createState() => _LoginPegawaiState();
}

class _LoginPegawaiState extends State<LoginPegawai> {
  final TextEditingController emailC = TextEditingController();
  final TextEditingController passC = TextEditingController();
  bool isLoading = false;

  Future<void> login() async {
    if (emailC.text.isEmpty || passC.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Email dan password wajib diisi")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final url = Uri.parse("http://192.168.18.178:8086/pegawai/login.php");
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: {
          "email": emailC.text.trim(),
          "password": passC.text.trim(),
        },
      );

      if (response.statusCode == 200) {
        final modelLogin = modelLoginFromJson(response.body);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(modelLogin.message)),
        );

        if (modelLogin.isSuccess) {
          // 🔹 Fetch data pegawai setelah login sukses
          final pegawaiList = await fetchPegawai();

          // 🔹 Navigasi ke list pegawai
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => ListPegawaiPage(pegawaiList: pegawaiList),
              ),
            );
          }
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Gagal terhubung ke server")),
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

  // 🔹 Fungsi fetch data pegawai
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
    return Scaffold(
      backgroundColor: Colors.blue[50],
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text(
                "Login Pegawai",
                style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[800]),
              ),
              const SizedBox(height: 20),
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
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
                        controller: passC,
                        obscureText: true,
                        decoration: const InputDecoration(
                          hintText: "Password",
                          prefixIcon: Icon(Icons.lock),
                        ),
                      ),
                      const SizedBox(height: 25),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue[800],
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                          child: isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white)
                              : const Text(
                                  "Login",
                                  style: TextStyle(fontSize: 16),
                                ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Belum punya akun? "),
                          GestureDetector(
                            onTap: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const RegisterPegawai()),
                              );
                            },
                            child: Text(
                              "Daftar di sini",
                              style: TextStyle(
                                  color: Colors.blue[800],
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
