import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class SheetsService {
  // Ganti dengan URL Web App dari Google Apps Script Anda
  final String _baseUrl =
      "https://script.google.com/macros/s/ID_SCRIPT_ANDA/exec";

  // 1. FUNGSI UNTUK MENGAMBIL STATUS (LACAK)
  Future<String> getStatus(String nama) async {
    try {
      final response = await http.get(
        Uri.parse("$_baseUrl?action=getStatus&nama=$nama"),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['status'] ?? "Data tidak ditemukan";
      } else {
        return "Gagal terhubung ke server";
      }
    } catch (e) {
      return "Terjadi kesalahan koneksi";
    }
  }

  // 2. FUNGSI UNTUK MENGIRIM PESANAN BARU
  Future<bool> kirimPesanan(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        body: json.encode(data),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // 3. FUNGSI UNTUK MENAMPILKAN FORM PESANAN (POP-UP)
  void showOrderForm(BuildContext context, String jenisLayanan) {
    final TextEditingController namaController = TextEditingController();
    final TextEditingController telpController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Pesan Layanan: $jenisLayanan"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: namaController,
              decoration: const InputDecoration(labelText: "Nama Lengkap"),
            ),
            TextField(
              controller: telpController,
              decoration: const InputDecoration(labelText: "Nomor WhatsApp"),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("BATAL"),
          ),
          ElevatedButton(
            onPressed: () async {
              // Logika kirim data
              bool sukses = await kirimPesanan({
                "nama": namaController.text,
                "whatsapp": telpController.text,
                "layanan": jenisLayanan,
                "tanggal": DateTime.now().toString(),
              });

              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      sukses
                          ? "Pesanan berhasil dikirim!"
                          : "Gagal mengirim pesanan",
                    ),
                    backgroundColor: sukses ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            child: const Text("KIRIM PESANAN"),
          ),
        ],
      ),
    );
  }
}
