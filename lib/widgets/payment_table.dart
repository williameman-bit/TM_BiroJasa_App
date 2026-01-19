import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class PaymentTable extends StatelessWidget {
  const PaymentTable({super.key});

  @override
  Widget build(BuildContext context) {
    // Data contoh (Nanti bisa dihubungkan ke SheetsService)
    final List<Map<String, String>> payments = [
      {
        "no": "001",
        "nama": "Budi Santoso",
        "layanan": "STNK",
        "tagihan": "Rp 550.000",
        "status": "Lunas",
      },
      {
        "no": "002",
        "nama": "Siti Aminah",
        "layanan": "Paspor",
        "tagihan": "Rp 1.200.000",
        "status": "Pending",
      },
      {
        "no": "003",
        "nama": "Andi Wijaya",
        "layanan": "Sertifikat",
        "tagihan": "Rp 2.500.000",
        "status": "Proses",
      },
    ];

    return Padding(
      padding: const EdgeInsets.all(30),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Daftar Pembayaran & Tagihan",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    // Logika export atau cetak laporan
                  },
                  icon: const Icon(Icons.print, size: 18),
                  label: const Text("Cetak Laporan"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryLight,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: MaterialStateProperty.all(
                  AppColors.backgroundGray,
                ),
                columns: const [
                  DataColumn(label: Text('No')),
                  DataColumn(label: Text('Nama Klien')),
                  DataColumn(label: Text('Layanan')),
                  DataColumn(label: Text('Total Tagihan')),
                  DataColumn(label: Text('Status')),
                  DataColumn(label: Text('Aksi')),
                ],
                rows: payments.map((data) {
                  return DataRow(
                    cells: [
                      DataCell(Text(data["no"]!)),
                      DataCell(Text(data["nama"]!)),
                      DataCell(Text(data["layanan"]!)),
                      DataCell(
                        Text(
                          data["tagihan"]!,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataCell(_buildStatusChip(data["status"]!)),
                      DataCell(
                        IconButton(
                          icon: const Icon(
                            Icons.picture_as_pdf,
                            color: AppColors.errorRed,
                          ),
                          onPressed: () =>
                              _showInvoiceDialog(context, data["nama"]!),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget kecil untuk badge status
  Widget _buildStatusChip(String status) {
    Color color = status == "Lunas"
        ? Colors.green
        : (status == "Pending" ? Colors.orange : Colors.blue);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // Pop-up simulasi invoice
  void _showInvoiceDialog(BuildContext context, String nama) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Cetak Invoice"),
        content: Text("Apakah Anda ingin mengunduh invoice atas nama $nama?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Download PDF"),
          ),
        ],
      ),
    );
  }
}
