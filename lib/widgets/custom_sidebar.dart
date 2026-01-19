import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class CustomSidebar extends StatelessWidget {
  final String currentMenu;
  final Function(String) onMenuTap;

  const CustomSidebar({
    super.key,
    required this.currentMenu,
    required this.onMenuTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.backgroundNavy,
      child: Column(
        children: [
          // Bagian Logo/Profil di Sidebar
          Container(
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 35,
                  backgroundColor: Colors.white10,
                  child: Icon(
                    Icons.admin_panel_settings,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  "ADMIN PANEL",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    letterSpacing: 1.2,
                  ),
                ),
                const Text(
                  "Biro Jasa Pro",
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
          ),

          const Divider(
            color: Colors.white10,
            thickness: 1,
            indent: 20,
            endIndent: 20,
          ),
          const SizedBox(height: 10),

          // Daftar Menu
          _buildMenuItem(Icons.dashboard_rounded, "Dashboard"),
          _buildMenuItem(Icons.history_rounded, "Riwayat Pesanan"),
          _buildMenuItem(Icons.description_rounded, "Syarat Dokumen"),
          _buildMenuItem(Icons.payments_rounded, "Pembayaran"),

          const Spacer(), // Mendorong menu logout ke bawah
          // Menu Logout
          _buildMenuItem(Icons.logout_rounded, "Keluar", isLogout: true),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, {bool isLogout = false}) {
    bool isSelected = currentMenu == title;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
      child: ListTile(
        onTap: () => onMenuTap(title),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        tileColor: isSelected
            ? Colors.white.withOpacity(0.1)
            : Colors.transparent,
        leading: Icon(
          icon,
          color: isLogout
              ? Colors.redAccent
              : (isSelected ? Colors.white : Colors.white54),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isLogout
                ? Colors.redAccent
                : (isSelected ? Colors.white : Colors.white54),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        // Indikator garis kecil di samping menu yang aktif
        trailing: isSelected
            ? Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(2),
                ),
              )
            : null,
      ),
    );
  }
}
