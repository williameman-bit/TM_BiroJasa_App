import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  // --- TAMBAHAN PARAMETER AGAR BISA MEMBEDAKAN USER & ADMIN ---
  final bool isAdmin;
  final String userName;

  const HomePage({super.key, required this.isAdmin, required this.userName});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _selectedMenu = 'Dashboard';
  List<Map<String, String>> _orders = [];
  bool _isLoading = false;

  final String scriptUrl =
      "https://script.google.com/macros/s/AKfycbw2uJksBB3SfPozAnyPaMuewLke7n25_bp40p5KsaM7rEhcNz77jPi6Q-9ntCJjDajRGg/exec";

  final List<Map<String, dynamic>> services = [
    {
      "title": "STNK & Pajak",
      "desc": "Perpanjangan STNK tahunan & ganti plat 5 tahunan.",
      "price": "Rp 50.000",
      "icon": Icons.assignment_rounded,
      "color": const Color(0xFFFFEBEE),
      "accent": Colors.red.shade700,
      "requirements": "1. KTP Asli sesuai nama di STNK.\n"
          "2. STNK Asli (bukan fotokopi).\n"
          "3. BPKB Asli untuk cek fisik 5 tahunan.\n"
          "4. Kendaraan wajib dibawa jika ganti plat.\n"
          "5. Pajak tidak boleh mati lebih dari 2 tahun.\n"
          "6. Biaya belum termasuk nilai pajak kendaraan."
    },
    {
      "title": "Balik Nama",
      "desc": "Pengurusan balik nama kendaraan bermotor (BBN-KB).",
      "price": "Rp 500.000",
      "icon": Icons.cached_rounded,
      "color": const Color(0xFFE8F5E9),
      "accent": Colors.green.shade700,
      "requirements": "1. Kwitansi jual beli asli bermaterai.\n"
          "2. KTP asli pemilik baru (pembeli).\n"
          "3. BPKB & STNK asli kendaraan.\n"
          "4. Hasil cek fisik nomor rangka & mesin.\n"
          "5. Surat pelepasan hak (jika eks-perusahaan).\n"
          "6. Estimasi proses adalah 14 hari kerja."
    },
    {
      "title": "Izin Usaha",
      "desc": "Pembuatan NIB, IUMK, dan legalitas usaha lainnya.",
      "price": "Rp 1.500.000",
      "icon": Icons.business_center_rounded,
      "color": const Color(0xFFE3F2FD),
      "accent": Colors.blue.shade700,
      "requirements": "1. Fotokopi KTP & NPWP pengurus/pemilik.\n"
          "2. Akta pendirian perusahaan (jika PT/CV).\n"
          "3. Alamat email perusahaan yang aktif.\n"
          "4. Foto lokasi usaha tampak depan & dalam.\n"
          "5. Surat keterangan domisili dari kelurahan.\n"
          "6. Penjelasan singkat mengenai bidang usaha."
    },
    {
      "title": "Paspor / Visa",
      "desc": "Bantuan pengurusan paspor baru atau perpanjangan.",
      "price": "Rp 350.000",
      "icon": Icons.flight_takeoff_rounded,
      "color": const Color(0xFFFFF3E0),
      "accent": Colors.orange.shade700,
      "requirements": "1. Kartu Keluarga (KK) & KTP Elektronik.\n"
          "2. Akta Kelahiran atau Ijazah asli.\n"
          "3. Paspor lama (bagi yang perpanjangan).\n"
          "4. Memakai kemeja berkerah saat foto.\n"
          "5. Tidak menggunakan softlens saat wawancara.\n"
          "6. Wajib hadir saat jadwal pengambilan foto."
    },
    {
      "title": "Sertifikat Tanah",
      "desc": "Pengecekan sertifikat, balik nama, atau roya.",
      "price": "Rp 2.000.000",
      "icon": Icons.landscape_rounded,
      "color": const Color(0xFFE0F7FA),
      "accent": Colors.cyan.shade700,
      "requirements": "1. Sertifikat tanah asli (SHM/SHGB).\n"
          "2. Fotokopi SPPT PBB tahun berjalan.\n"
          "3. KTP & KK penjual serta pembeli.\n"
          "4. Surat Roya asli jika dari tanggungan bank.\n"
          "5. Dokumen AJB dari Notaris/PPAT.\n"
          "6. Tanah tidak dalam sengketa hukum."
    },
    {
      "title": "Layanan Hukum",
      "desc": "Konsultasi dokumen hukum, notaris, dan pengacara.",
      "price": "Rp 750.000",
      "icon": Icons.gavel_rounded,
      "color": const Color(0xFFF3E5F5),
      "accent": Colors.purple.shade700,
      "requirements": "1. Identitas diri pemohon yang sah.\n"
          "2. Ringkasan kasus atau tujuan konsultasi.\n"
          "3. Melampirkan bukti-bukti dokumen terkait.\n"
          "4. Membuat janji temu melalui admin.\n"
          "5. Biaya per sesi konsultasi (60 menit).\n"
          "6. Menjaga kerahasiaan informasi kedua belah pihak."
    },
  ];

  @override
  void initState() {
    super.initState();
    // LOGIKA: Hanya admin yang tarik data otomatis saat buka aplikasi
    if (widget.isAdmin) _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final response = await http.get(Uri.parse(scriptUrl));
      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _orders = data.map((item) {
            return {
              "date": (item.length > 0 && item[0] != null)
                  ? item[0].toString()
                  : "-",
              "name": (item.length > 1 && item[1] != null)
                  ? item[1].toString()
                  : "-",
              "service": (item.length > 2 && item[2] != null)
                  ? item[2].toString()
                  : "-",
              "phone": (item.length > 3 && item[3] != null)
                  ? item[3].toString()
                  : "-",
              "status_bayar": (item.length > 4 && item[4] != null)
                  ? item[4].toString()
                  : "Pending",
              "status_layanan": (item.length > 5 && item[5] != null)
                  ? item[5].toString()
                  : "Proses",
            };
          }).toList();
        });
      }
    } catch (e) {
      debugPrint("Error Fetching Data: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _sendDataToSheet(Map<String, String> data) async {
    try {
      await http.post(Uri.parse(scriptUrl), body: jsonEncode(data));
    } catch (e) {
      debugPrint("Error Sending Data: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0D47A1), Color(0xFF1A237E), Color(0xFF311B92)],
          ),
        ),
        child: Row(
          children: [
            _buildSidebar(),
            Expanded(
              child: Column(
                children: [
                  _buildHeader(),
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.92),
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 20)
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: _isLoading
                            ? const Center(child: CircularProgressIndicator())
                            : _buildBodyContent(),
                      ),
                    ),
                  ),
                  _buildFooter(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBodyContent() {
    switch (_selectedMenu) {
      case 'Dashboard':
        return _buildDashboardContent();
      case 'Riwayat Pesanan':
        return _buildTableContainer("Riwayat Layanan",
            ["Tanggal", "Nama", "Layanan", "No. HP", "Status Layanan"], false);
      case 'Pembayaran':
        return _buildTableContainer("Status Pembayaran",
            ["Tanggal", "Nama", "Layanan", "No. HP", "Status Bayar"], true);
      case 'Syarat dan Ketentuan':
        return _buildTermsContent();
      default:
        return const Center(child: Text("Halaman Tidak Ditemukan"));
    }
  }

  Widget _buildTermsContent() {
    return Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Syarat & Ketentuan Per Layanan",
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A237E))),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 20,
                childAspectRatio: 0.85,
              ),
              itemCount: services.length,
              itemBuilder: (context, index) {
                final item = services[index];
                return Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: (item['accent'] as Color).withOpacity(0.2)),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.05), blurRadius: 10)
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(item['icon'] as IconData,
                          color: item['accent'] as Color, size: 30),
                      const SizedBox(height: 10),
                      Text(item['title'],
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: item['accent'] as Color)),
                      const Divider(height: 25),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Text(item['requirements'],
                              style: const TextStyle(
                                  fontSize: 11,
                                  height: 1.5,
                                  color: Colors.black87)),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardContent() {
    return GridView.builder(
      padding: const EdgeInsets.all(30),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 25,
        mainAxisSpacing: 25,
        childAspectRatio: 0.95,
      ),
      itemCount: services.length,
      itemBuilder: (context, index) {
        final item = services[index];
        final Color accentColor = item['accent'] as Color? ?? Colors.indigo;
        return Container(
          decoration: BoxDecoration(
            color: item['color'] as Color? ?? Colors.white,
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: accentColor.withOpacity(0.3), width: 2),
          ),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.1),
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(23))),
                child: Icon(item['icon'] as IconData?,
                    color: accentColor, size: 45),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    children: [
                      Text(item['title'] ?? "",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: accentColor)),
                      const SizedBox(height: 5),
                      Text(item['desc'] ?? "",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.black87, fontSize: 11)),
                      const Spacer(),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(item['price'] ?? "",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: accentColor,
                                  fontSize: 14)),
                          ElevatedButton(
                              onPressed: () => _showOrderDialog(item),
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: accentColor,
                                  foregroundColor: Colors.white),
                              child: const Text("Pesan",
                                  style: TextStyle(fontSize: 12))),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(15)),
      child: Row(
        children: [
          Icon(Icons.dashboard_customize_rounded,
              color: Colors.indigo.shade900),
          const SizedBox(width: 15),
          Text("Menu: $_selectedMenu",
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(widget.userName,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14)),
              Text(widget.isAdmin ? "Administrator" : "Customer",
                  style: TextStyle(
                      color:
                          widget.isAdmin ? Colors.red.shade900 : Colors.indigo,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1)),
            ],
          ),
          const SizedBox(width: 15),
          CircleAvatar(
              backgroundColor: widget.isAdmin
                  ? Colors.red.shade900
                  : const Color(0xFF1A237E),
              child: const Icon(Icons.person, color: Colors.white)),
          IconButton(
            onPressed: () => Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (context) => const LoginPage())),
            icon: const Icon(Icons.logout, color: Colors.redAccent),
          ),
        ],
      ),
    );
  }

  Widget _buildTableContainer(
      String title, List<String> columns, bool isPaymentPage) {
    // PROTEKSI: Jika user biasa mencoba masuk ke menu ini
    if (!widget.isAdmin) {
      return const Center(
          child: Text("Maaf, akses ini hanya untuk Administrator."));
    }

    return Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A237E))),
              IconButton(
                  onPressed: _fetchOrders,
                  icon: const Icon(Icons.refresh, color: Colors.indigo)),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: _orders.isEmpty
                ? const Center(child: Text("Belum ada data"))
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor:
                          MaterialStateProperty.all(Colors.indigo.shade50),
                      columns: columns
                          .map((c) => DataColumn(
                              label: Text(c,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold))))
                          .toList(),
                      rows: _orders
                          .map((order) => DataRow(cells: [
                                DataCell(Text(order['date'] ?? "-")),
                                DataCell(Text(order['name'] ?? "-")),
                                DataCell(Text(order['service'] ?? "-")),
                                DataCell(Text(order['phone'] ?? "-")),
                                DataCell(Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                      color: isPaymentPage
                                          ? Colors.orange.shade100
                                          : Colors.blue.shade100,
                                      borderRadius: BorderRadius.circular(10)),
                                  child: Text(
                                    isPaymentPage
                                        ? (order['status_bayar'] ?? "-")
                                        : (order['status_layanan'] ?? "-"),
                                    style: TextStyle(
                                        color: isPaymentPage
                                            ? Colors.orange.shade900
                                            : Colors.blue.shade900,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 11),
                                  ),
                                )),
                              ]))
                          .toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // --- SHOW ORDER DIALOG & SUCCESS DIALOG TETAP SAMA ---
  void _showOrderDialog(Map<String, dynamic> service) {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    String? selectedBank;
    bool isAgreed = false;
    final Color accentColor = service['accent'] as Color? ?? Colors.indigo;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text("Pesan: ${service['title']}"),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                        labelText: "Nama Lengkap",
                        prefixIcon: Icon(Icons.person))),
                TextField(
                    controller: phoneController,
                    decoration: const InputDecoration(
                        labelText: "Nomor HP", prefixIcon: Icon(Icons.phone))),
                const SizedBox(height: 15),
                DropdownButton<String>(
                  isExpanded: true,
                  hint: const Text("Pilih Metode Pembayaran"),
                  value: selectedBank,
                  items: const [
                    DropdownMenuItem(
                        value: "BNI", child: Text("BNI - 123456789")),
                    DropdownMenuItem(
                        value: "BCA", child: Text("BCA - 987654321")),
                  ],
                  onChanged: (val) => setDialogState(() => selectedBank = val),
                ),
                const SizedBox(height: 15),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade300)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Syarat Pemesanan:",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 12)),
                      const SizedBox(height: 5),
                      Text(service['requirements'],
                          style: const TextStyle(
                              fontSize: 10, color: Colors.black54)),
                    ],
                  ),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text("Saya setuju dengan syarat di atas",
                      style: TextStyle(fontSize: 12)),
                  value: isAgreed,
                  onChanged: (val) => setDialogState(() => isAgreed = val!),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Batal")),
            ElevatedButton(
              onPressed: isAgreed &&
                      nameController.text.isNotEmpty &&
                      phoneController.text.isNotEmpty &&
                      selectedBank != null
                  ? () async {
                      await _sendDataToSheet({
                        "name": nameController.text,
                        "service": service['title'],
                        "phone": phoneController.text,
                        "status_bayar": "Menunggu Konfirmasi",
                      });
                      if (context.mounted) Navigator.pop(context);
                      if (widget.isAdmin) _fetchOrders();
                      _showSuccessDialog();
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                  backgroundColor: accentColor, foregroundColor: Colors.white),
              child: const Text("Pesan Sekarang"),
            ),
          ],
        ),
      ),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        Timer(const Duration(seconds: 3), () {
          if (ctx.mounted) Navigator.of(ctx).pop();
        });
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 80),
              SizedBox(height: 20),
              Text("Proses Selesai",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text("Pesanan Anda telah masuk ke sistem.",
                  textAlign: TextAlign.center),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 260,
      color: Colors.black.withOpacity(0.4),
      child: Column(
        children: [
          const SizedBox(height: 60),
          const Icon(Icons.verified_user_rounded,
              color: Colors.orange, size: 70),
          const SizedBox(height: 15),
          const Text("BIRO JASA PRO",
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                  letterSpacing: 1.5)),
          const SizedBox(height: 50),
          _buildMenuItem(Icons.grid_view_rounded, "Dashboard"),

          // --- LOGIKA SEMBUNYIKAN MENU JIKA BUKAN ADMIN ---
          if (widget.isAdmin) ...[
            _buildMenuItem(Icons.history_rounded, "Riwayat Pesanan"),
            _buildMenuItem(Icons.payment_rounded, "Pembayaran"),
          ],

          _buildMenuItem(Icons.gavel_rounded, "Syarat dan Ketentuan"),
          const Spacer(),
          const Divider(color: Colors.white24),
          _buildMenuItem(Icons.settings, "Pengaturan Akun"),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title) {
    bool isSelected = _selectedMenu == title;
    return ListTile(
      onTap: () => setState(() => _selectedMenu = title),
      leading: Icon(icon, color: isSelected ? Colors.orange : Colors.white70),
      title: Text(title,
          style: TextStyle(
              color: isSelected ? Colors.white : Colors.white70,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      selected: isSelected,
      selectedTileColor: Colors.white10,
    );
  }

  Widget _buildFooter() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 40, vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("© 2026 BIRO JASA PRO - OFFICIAL",
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text("Jl. Jend. Sudirman No. 123, Jakarta Selatan",
                  style: TextStyle(color: Colors.white70, fontSize: 10)),
              Text("WhatsApp: +62 812-3456-7890",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}
