import 'package:flutter/material.dart';
import 'dart:html' as html;
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'main.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // 1. STATE & CONTROLLERS
  String _currentMenu = "Dashboard";
  final TextEditingController _trackController = TextEditingController();
  String _searchResult = "";
  bool _isChecking = false;
  bool _isOrdering = false;

  final String urlSheets =
      "https://script.google.com/macros/s/AKfycbz6dRVkCskGDDUgYLJMeGA5sRkVZd0aThptqNdNv_dXm937xEsa2jsqus43LIj48Rx2YA/exec";

  // Data State - Sekarang mencakup metode pembayaran
  final List<Map<String, String>> _pesananLayanan = [
    {
      "tgl": "14-01-2024",
      "nama": "Andi Wijaya",
      "layanan": "STNK (BCA)",
      "status": "Proses",
    },
    {
      "tgl": "10-01-2024",
      "nama": "Budi Santoso",
      "layanan": "Paspor (Mandiri)",
      "status": "Selesai",
    },
  ];

  // WARNA TEMA KHUSUS (Satu Warna untuk Header, Sidebar, Footer)
  final Color _primaryDark = const Color(0xFF1A237E); // Indigo Deep
  final Color _backgroundNavy = const Color(
    0xFF0D1424,
  ); // Dark Navy untuk Footer

  // 2. LOGIKA CETAK INVOICE (ADMIN)
  void _printInvoice(String nama, String layanan) {
    final String invoiceContent =
        """
      <html>
        <head>
          <title>Invoice - $nama</title>
          <style>
            body { font-family: sans-serif; padding: 50px; }
            .header { text-align: center; border-bottom: 2px solid #1A237E; padding-bottom: 20px; }
            .content { margin-top: 30px; }
            table { width: 100%; border-collapse: collapse; }
            th, td { padding: 10px; border: 1px solid #ddd; text-align: left; }
          </style>
        </head>
        <body onload="window.print()">
          <div class="header"><h1>BIRO JASA PRO</h1><p>Invoice Resmi Layanan</p></div>
          <div class="content">
            <p>Nama Pelanggan: <b>$nama</b></p>
            <p>Layanan: $layanan</p>
            <table><tr><th>Deskripsi</th><th>Total Biaya</th></tr>
            <tr><td>Biaya Jasa & Administrasi</td><td>Estimasi: Cek WhatsApp</td></tr></table>
          </div>
        </body>
      </html>
    """;
    final html.Blob blob = html.Blob([invoiceContent], 'text/html');
    final String url = html.Url.createObjectUrlFromBlob(blob);
    html.window.open(url, "_blank");
    html.Url.revokeObjectUrl(url);
  }

  // 3. MAIN LAYOUT
  @override
  Widget build(BuildContext context) {
    bool isMobile = MediaQuery.of(context).size.width < 900;
    return Scaffold(
      backgroundColor: const Color(
        0xFFE8EAF6,
      ), // Background soft indigo (bukan putih polos)
      drawer: isMobile ? Drawer(child: _buildSidebarContent()) : null,
      body: Row(
        children: [
          if (!isMobile) Container(width: 260, child: _buildSidebarContent()),
          Expanded(
            child: Column(
              children: [
                _buildHeader(isMobile),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(children: [_getContent(), _buildFooter()]),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 4. HEADER & SIDEBAR (WARNA SERAGAM)
  Widget _buildHeader(bool isMobile) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
      decoration: BoxDecoration(color: _primaryDark), // Header satu warna
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (isMobile)
            IconButton(
              onPressed: () => Scaffold.of(context).openDrawer(),
              icon: const Icon(Icons.menu, color: Colors.white),
            ),
          const Text(
            "PANEL ADMINISTRASI",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: Colors.white24,
                child: Icon(Icons.person, color: Colors.white),
              ),
              const SizedBox(width: 10),
              if (!isMobile)
                const Text(
                  "William Emanuel",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarContent() {
    return Container(
      color: _primaryDark, // Sidebar satu warna
      child: Column(
        children: [
          const SizedBox(height: 50),
          const Icon(Icons.verified_user, color: Colors.orange, size: 50),
          const SizedBox(height: 10),
          const Text(
            "BIRO JASA PRO",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 40),
          _menuItem(Icons.dashboard, "Dashboard"),
          _menuItem(Icons.history, "Riwayat Pesanan"),
          _menuItem(Icons.description, "Syarat Dokumen"),
          _menuItem(
            Icons.payments,
            "Pembayaran",
          ), // Diubah dari 'Metode Pembayaran'
          const Spacer(),
          _menuItem(Icons.logout, "Logout", isExit: true),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _menuItem(IconData icon, String title, {bool isExit = false}) {
    bool isActive = _currentMenu == title;
    return ListTile(
      leading: Icon(
        icon,
        color: isExit
            ? Colors.redAccent
            : (isActive ? Colors.orange : Colors.white60),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isExit
              ? Colors.redAccent
              : (isActive ? Colors.white : Colors.white60),
        ),
      ),
      onTap: () {
        if (isExit)
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LoginPage()),
          );
        else
          setState(() => _currentMenu = title);
      },
    );
  }

  // 5. DASHBOARD DENGAN GRID WARNA-WARNI
  Widget _buildDashboard() {
    return Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTrackSection(),
          const SizedBox(height: 30),
          const Text(
            "Layanan Kami",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: MediaQuery.of(context).size.width > 900 ? 3 : 1,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
            childAspectRatio: 1.3,
            children: [
              _serviceCard(
                "STNK & Pajak",
                Icons.drive_eta,
                const Color(0xFFE63946),
              ), // Merah
              _serviceCard(
                "Paspor & Visa",
                Icons.public,
                const Color(0xFF457B9D),
              ), // Biru
              _serviceCard(
                "Sertifikat Tanah",
                Icons.home_work,
                const Color(0xFF2A9D8F),
              ), // Hijau Toska
              _serviceCard(
                "Pendirian PT/CV",
                Icons.business,
                const Color(0xFFF4A261),
              ), // Orange
              _serviceCard(
                "Izin Bangunan",
                Icons.architecture,
                const Color(0xFF6D597A),
              ), // Ungu
              _serviceCard(
                "Jasa Hukum",
                Icons.gavel,
                const Color(0xFF344E41),
              ), // Deep Green
            ],
          ),
        ],
      ),
    );
  }

  Widget _serviceCard(String title, IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 40),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 15),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: color,
            ),
            onPressed: () => _showOrderForm(title),
            child: const Text("PESAN SEKARANG"),
          ),
        ],
      ),
    );
  }

  // 6. PEMBAYARAN (ADMIN VIEW DENGAN LIST TAGIHAN)
  Widget _buildPembayaran() {
    return Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Daftar Tagihan & Status Bayar",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Nama')),
                DataColumn(label: Text('Layanan')),
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('Aksi')),
              ],
              rows: _pesananLayanan
                  .map(
                    (e) => DataRow(
                      cells: [
                        DataCell(Text(e['nama']!)),
                        DataCell(Text(e['layanan']!)),
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: e['status'] == "Selesai"
                                  ? Colors.green.shade100
                                  : Colors.red.shade100,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              e['status'] == "Selesai"
                                  ? "Lunas"
                                  : "Belum Lunas",
                              style: TextStyle(
                                color: e['status'] == "Selesai"
                                    ? Colors.green
                                    : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        DataCell(
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.print,
                                  color: Colors.blue,
                                ),
                                onPressed: () =>
                                    _printInvoice(e['nama']!, e['layanan']!),
                              ),
                              if (e['status'] != "Selesai")
                                IconButton(
                                  icon: const Icon(
                                    Icons.check_circle,
                                    color: Colors.green,
                                  ),
                                  onPressed: () {
                                    setState(() => e['status'] = "Selesai");
                                  },
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  // 7. FOOTER (WARNA SENADA HEADER)
  Widget _buildFooter() {
    return Container(
      width: double.infinity,
      color: _backgroundNavy,
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          const Text(
            "BIRO JASA PRO",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "Sistem Manajemen Layanan & Administrasi Terpadu",
            style: TextStyle(color: Colors.white54),
          ),
          const Divider(color: Colors.white10, height: 40),
          const Text(
            "© 2026 William Emanuel. All rights reserved.",
            style: TextStyle(color: Colors.white24, fontSize: 11),
          ),
        ],
      ),
    );
  }

  // 8. FORM PESANAN DENGAN PILIHAN PEMBAYARAN
  void _showOrderForm(String serviceName) {
    String selectedPay = "Transfer BCA";
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Pesan $serviceName"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: "Nama Lengkap"),
            ),
            TextField(
              controller: phoneCtrl,
              decoration: const InputDecoration(labelText: "WhatsApp"),
            ),
            const SizedBox(height: 20),
            const Text(
              "Pilih Jenis Pembayaran:",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
            DropdownButton<String>(
              isExpanded: true,
              value: selectedPay,
              items: [
                "Transfer BCA",
                "Transfer Mandiri",
                "Tunai di Kantor",
              ].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
              onChanged: (val) {
                selectedPay = val!;
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _prosesPesanan(
                nameCtrl.text,
                "$serviceName ($selectedPay)",
                phoneCtrl.text,
              );
            },
            child: const Text("PROSES"),
          ),
        ],
      ),
    );
  }

  // ... (Gunakan _buildTrackSection, _cekStatus, _prosesPesanan dari kode lama Anda)
  Widget _buildTrackSection() {
    return Container();
  } // Sederhanakan untuk contoh

  Future<void> _cekStatus() async {}
  Future<void> _prosesPesanan(String n, String l, String h) async {}
  Widget _buildRiwayat() {
    return Container();
  }

  Widget _buildSyarat() {
    return Container();
  }

  void _handleLogout() {}
  void _showSuccessDialog(String n, String l, String h) {}
  Widget _getContent() {
    switch (_currentMenu) {
      case "Dashboard":
        return _buildDashboard();
      case "Pembayaran":
        return _buildPembayaran();
      case "Syarat Dokumen":
        return _buildSyarat();
      case "Riwayat Pesanan":
        return _buildRiwayat();
      default:
        return _buildDashboard();
    }
  }
}
