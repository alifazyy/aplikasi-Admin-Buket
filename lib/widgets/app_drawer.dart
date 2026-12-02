import 'package:flutter/material.dart';
import '../services/app_data_service.dart';
import '../services/auth_service.dart';

class AppDrawer extends StatelessWidget {
  final String currentPage;

  const AppDrawer({super.key, required this.currentPage});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF4F46E5), Color(0xFF6366F1)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    Icons.local_florist_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Admin Buket',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AuthService.user?['name'] ?? 'Kelola Pesanan Pelanggan',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              children: [
                _DrawerItem(
                  icon: Icons.dashboard_rounded,
                  title: 'Dashboard',
                  isSelected: currentPage == 'dashboard',
                  onTap: () {
                    Navigator.pop(context);
                    if (currentPage != 'dashboard') {
                      Navigator.pushReplacementNamed(context, '/dashboard');
                    }
                  },
                ),
                _DrawerItem(
                  icon: Icons.shopping_bag_outlined,
                  title: 'Pesanan',
                  isSelected: currentPage == 'pesanan',
                  onTap: () {
                    Navigator.pop(context);
                    if (currentPage != 'pesanan') {
                      Navigator.pushReplacementNamed(context, '/pesanan');
                    }
                  },
                ),

                _DrawerItem(
                  icon: Icons.inventory_2_outlined,
                  title: 'produk',
                  isSelected: currentPage == 'produk',
                  onTap: () {
                    Navigator.pop(context);
                    if (currentPage != 'produk') {
                      Navigator.pushReplacementNamed(context, '/produk');
                    }
                  },
                ),

                _DrawerItem(
                  icon: Icons.people_outline_rounded,
                  title: 'Customer',
                  isSelected: currentPage == 'customer',
                  onTap: () {
                    Navigator.pop(context);
                    if (currentPage != 'customer') {
                      Navigator.pushReplacementNamed(context, '/customer');
                    }
                  },
                ),
                _DrawerItem(
                  icon: Icons.receipt_long_outlined,
                  title: 'Transaksi',
                  isSelected: currentPage == 'transaksi',
                  onTap: () {
                    Navigator.pop(context);
                    if (currentPage != 'transaksi') {
                      Navigator.pushReplacementNamed(context, '/transaksi');
                    }
                  },
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(),
                ),
                _DrawerItem(
                  icon: Icons.logout_rounded,
                  title: 'Logout',
                  iconColor: Colors.redAccent,
                  textColor: Colors.redAccent,
                  isSelected: false,
                  onTap: () {
                    _confirmLogout(context);
                  },
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            alignment: Alignment.center,
            child: Text(
              'Aplikasi Admin Buket v1.0.0',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text('Apakah Anda yakin ingin keluar dari akun admin?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              AuthService.logout();
              AppDataService().clear();

              Navigator.of(
                ctx,
              ).pushNamedAndRemoveUntil('/login', (route) => false);
            },
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? textColor;

  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.isSelected,
    required this.onTap,
    this.iconColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF4F46E5);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        color: isSelected
            ? primaryColor.withValues(alpha: 0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Icon(
          icon,
          color: isSelected
              ? primaryColor
              : (iconColor ?? Colors.grey.shade700),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            color: isSelected
                ? primaryColor
                : (textColor ?? Colors.grey.shade800),
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
