import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../services/app_data_service.dart';
import '../widgets/app_drawer.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();

  static String _formatDate(DateTime date) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  static String _formatPrice(double price) {
    final digits = price.toStringAsFixed(0);
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final reverseIndex = digits.length - i;
      if (i > 0 && reverseIndex % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[i]);
    }
    return 'Rp $buffer';
  }

  static Color _statusTextColor(String status) {
    switch (status) {
      case 'Selesai':
        return const Color(0xFF059669);
      case 'Perlu Diantar':
        return const Color(0xFFD97706);
      default:
        return const Color(0xFF4F46E5);
    }
  }

  static Color _statusBgColor(String status) {
    switch (status) {
      case 'Selesai':
        return const Color(0xFFECFDF5);
      case 'Perlu Diantar':
        return const Color(0xFFFFFBEB);
      default:
        return const Color(0xFFEEF2FF);
    }
  }
}

class _DashboardPageState extends State<DashboardPage> {
  final AppDataService _appDataService = AppDataService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadOrders();
    });
  }

  Future<void> _loadOrders() async {
    await _appDataService.loadOrders();
  }

  void _showOrderDetailModal(BuildContext context, OrderModel order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _OrderDetailBottomSheet(orderId: order.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF4F46E5);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: const Text(
          'Dashboard',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF1E293B)),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            tooltip: 'Notifikasi',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Tidak ada notifikasi baru'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: const AppDrawer(currentPage: 'dashboard'),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _appDataService,
          builder: (context, _) {
            final activeCount = _appDataService.pesananAktifCount;
            final completedCount = _appDataService.pesananSelesaiCount;
            final deliveryCount = _appDataService.pesananPerluDiantarCount;
            final priorityOrders = _appDataService.getPriorityOrders();
            final now = DateTime.now();
            final today = DateTime(now.year, now.month, now.day);

            return RefreshIndicator(
              onRefresh: _loadOrders,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20.0),
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Bagian Sapaan Admin
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF4F46E5), Color(0xFF6366F1)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: primaryColor.withValues(alpha: 0.25),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Halo, Admin Buket! 👋',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Selamat bertugas! Kelola dan pantau seluruh pesanan pelanggan dari WhatsApp di sini.',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontSize: 13,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.storefront_rounded,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Judul Ringkasan Pesanan
                  const Text(
                    'Ringkasan Pesanan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Tiga Kartu Informasi Ringkasan (Berasal dari data aktual)
                  _InfoCard(
                    title: 'Pesanan Aktif',
                    value: '$activeCount',
                    subtitle: 'Dalam proses perangkaian',
                    icon: Icons.hourglass_top_rounded,
                    iconColor: const Color(0xFF4F46E5),
                    backgroundColor: const Color(0xFFEEF2FF),
                    onTap: () => Navigator.pushReplacementNamed(context, '/pesanan'),
                  ),
                  const SizedBox(height: 12),

                  _InfoCard(
                    title: 'Pesanan Selesai',
                    value: '$completedCount',
                    subtitle: 'Sudah diterima oleh pelanggan',
                    icon: Icons.check_circle_outline_rounded,
                    iconColor: const Color(0xFF10B981),
                    backgroundColor: const Color(0xFFECFDF5),
                    onTap: () => Navigator.pushReplacementNamed(context, '/pesanan'),
                  ),
                  const SizedBox(height: 12),

                  _InfoCard(
                    title: 'Pesanan Perlu Diantar',
                    value: '$deliveryCount',
                    subtitle: 'Menunggu kurir & siap kirim',
                    icon: Icons.local_shipping_outlined,
                    iconColor: const Color(0xFFF59E0B),
                    backgroundColor: const Color(0xFFFFFBEB),
                    onTap: () => Navigator.pushReplacementNamed(context, '/pesanan'),
                  ),

                  const SizedBox(height: 28),

                  // Pesanan Prioritas (Belum selesai, diurutkan dari paling mendesak)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Pesanan Prioritas',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      if (priorityOrders.isNotEmpty)
                        Text(
                          '${priorityOrders.length} pesanan',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (priorityOrders.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 36,
                        horizontal: 20,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFF1F5F9)),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            _appDataService.orders.isEmpty
                                ? Icons.inbox_outlined
                                : Icons.task_alt_rounded,
                            size: 44,
                            color: _appDataService.orders.isEmpty
                                ? Colors.grey.shade400
                                : const Color(0xFF10B981),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _appDataService.orders.isEmpty
                                ? 'Belum Ada Pesanan Prioritas'
                                : 'Semua Pesanan Sudah Selesai',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF475569),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _appDataService.orders.isEmpty
                                ? 'Pesanan yang ditambahkan melalui halaman Pesanan akan otomatis muncul di sini.'
                                : 'Tidak ada pesanan yang masih dalam proses atau menunggu pengantaran.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: List.generate(priorityOrders.length, (index) {
                          final order = priorityOrders[index];
                          final isLast = index == priorityOrders.length - 1;
                          final deliveryDate = DateTime(
                            order.orderDate.year,
                            order.orderDate.month,
                            order.orderDate.day,
                          );
                          final isOverdue = deliveryDate.isBefore(today);
                          final isToday = deliveryDate.isAtSameMomentAs(today);

                          return _PriorityOrderItem(
                            customerName: order.customerName,
                            bouquetType: order.orderName,
                            deliveryDateLabel:
                                DashboardPage._formatDate(order.orderDate),
                            isOverdue: isOverdue,
                            isToday: isToday,
                            status: order.status,
                            statusColor:
                                DashboardPage._statusTextColor(order.status),
                            statusBgColor:
                                DashboardPage._statusBgColor(order.status),
                            isLast: isLast,
                            onTap: () => _showOrderDetailModal(context, order),
                          );
                        }),
                      ),
                    ),
                ],
              ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final VoidCallback onTap;

  const _InfoCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF1F5F9)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 26,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF475569),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: iconColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PriorityOrderItem extends StatelessWidget {
  final String customerName;
  final String bouquetType;
  final String deliveryDateLabel;
  final bool isOverdue;
  final bool isToday;
  final String status;
  final Color statusColor;
  final Color statusBgColor;
  final bool isLast;
  final VoidCallback onTap;

  const _PriorityOrderItem({
    required this.customerName,
    required this.bouquetType,
    required this.deliveryDateLabel,
    required this.isOverdue,
    required this.isToday,
    required this.status,
    required this.statusColor,
    required this.statusBgColor,
    required this.isLast,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final iconBgColor = isOverdue
        ? const Color(0xFFFEF2F2)
        : isToday
            ? const Color(0xFFFFFBEB)
            : const Color(0xFFF8FAFC);
    final iconColor = isOverdue
        ? const Color(0xFFDC2626)
        : isToday
            ? const Color(0xFFD97706)
            : const Color(0xFF64748B);

    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isOverdue
                        ? Icons.priority_high_rounded
                        : Icons.card_giftcard_rounded,
                    size: 20,
                    color: iconColor,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customerName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        bouquetType,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.calendar_today_outlined,
                                size: 12,
                                color: isOverdue
                                    ? const Color(0xFFDC2626)
                                    : const Color(0xFF94A3B8),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                deliveryDateLabel,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: isOverdue
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                  color: isOverdue
                                      ? const Color(0xFFDC2626)
                                      : const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                          if (isOverdue)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF2F2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Terlambat',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFDC2626),
                                ),
                              ),
                            )
                          else if (isToday)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFFBEB),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Hari Ini',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFD97706),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusBgColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: Color(0xFF94A3B8),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (!isLast)
          const Divider(
            height: 1,
            indent: 16,
            endIndent: 16,
            color: Color(0xFFF1F5F9),
          ),
      ],
    );
  }
}

class _OrderDetailBottomSheet extends StatefulWidget {
  final String orderId;

  const _OrderDetailBottomSheet({required this.orderId});

  @override
  State<_OrderDetailBottomSheet> createState() =>
      _OrderDetailBottomSheetState();
}

class _OrderDetailBottomSheetState extends State<_OrderDetailBottomSheet> {
  late String _selectedStatus;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final currentOrder = _findOrder();
    _selectedStatus = currentOrder?.status ?? AppDataService.orderStatuses.first;
  }

  OrderModel? _findOrder() {
    for (final order in AppDataService().orders) {
      if (order.id == widget.orderId) {
        return order;
      }
    }
    return null;
  }

  Future<void> _saveStatus(OrderModel order) async {
    if (_isSaving) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final result = await AppDataService().updateOrderStatusCloud(
      order,
      _selectedStatus,
    );

    if (!mounted) return;

    if (result['success'] == true) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message']?.toString() ??
                'Status pesanan ${order.id} diperbarui menjadi $_selectedStatus',
          ),
          backgroundColor: const Color(0xFF10B981),
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      setState(() {
        _isSaving = false;
        _errorMessage =
            result['message']?.toString() ?? 'Gagal memperbarui status pesanan.';
      });
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'Selesai':
        return Icons.check_circle_outline_rounded;
      case 'Perlu Diantar':
        return Icons.local_shipping_outlined;
      default:
        return Icons.hourglass_top_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appDataService = AppDataService();
    const primaryColor = Color(0xFF4F46E5);

    return ListenableBuilder(
      listenable: appDataService,
      builder: (context, _) {
        final order = _findOrder();
        if (order == null) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Text('Data pesanan tidak ditemukan.'),
          );
        }

        final statusColor = DashboardPage._statusTextColor(order.status);
        final statusBgColor = DashboardPage._statusBgColor(order.status);

        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Detail Pesanan',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${order.id} • ${order.orderType}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const Divider(color: Color(0xFFF1F5F9)),
                const SizedBox(height: 10),

                // Status Saat Ini
                Row(
                  children: [
                    const Text(
                      'Status saat ini:',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusBgColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        order.status,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Kartu Informasi Customer & Pengantaran
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      _DetailRow(
                        icon: Icons.person_outline_rounded,
                        label: 'Nama Customer',
                        value: order.customerName,
                      ),
                      const SizedBox(height: 10),
                      _DetailRow(
                        icon: Icons.phone_outlined,
                        label: 'Nomor Telepon',
                        value: order.phoneNumber,
                      ),
                      const SizedBox(height: 10),
                      _DetailRow(
                        icon: Icons.location_on_outlined,
                        label: 'Alamat',
                        value: order.address,
                      ),
                      const SizedBox(height: 10),
                      _DetailRow(
                        icon: Icons.calendar_today_outlined,
                        label: 'Tanggal Pengantaran',
                        value: DashboardPage._formatDate(order.orderDate),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Kartu Informasi Produk / Detail Buket
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      _DetailRow(
                        icon: Icons.local_florist_outlined,
                        label: 'Produk / Detail Buket',
                        value: order.orderName,
                      ),
                      const SizedBox(height: 10),
                      _DetailRow(
                        icon: Icons.payments_outlined,
                        label: 'Harga',
                        value: order.price != null
                            ? DashboardPage._formatPrice(order.price!)
                            : '-',
                        valueColor: primaryColor,
                      ),
                      if (order.bouquetColor != null &&
                          order.bouquetColor!.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _DetailRow(
                          icon: Icons.palette_outlined,
                          label: 'Warna Buket',
                          value: order.bouquetColor!,
                        ),
                      ],
                      if (order.notes != null && order.notes!.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _DetailRow(
                          icon: Icons.notes_rounded,
                          label: 'Catatan / Deskripsi',
                          value: order.notes!,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Aksi Ubah Status
                const Text(
                  'Ubah Status Pesanan',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF334155),
                  ),
                ),
                const SizedBox(height: 8),
                ...AppDataService.orderStatuses.map((statusOption) {
                  final isSelected = _selectedStatus == statusOption;
                  final optionColor = DashboardPage._statusTextColor(
                    statusOption,
                  );
                  final optionBg = DashboardPage._statusBgColor(statusOption);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _selectedStatus = statusOption;
                        });
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected ? optionBg : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? optionColor
                                : const Color(0xFFE2E8F0),
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _statusIcon(statusOption),
                              size: 18,
                              color: isSelected
                                  ? optionColor
                                  : const Color(0xFF64748B),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                statusOption,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? optionColor
                                      : const Color(0xFF334155),
                                ),
                              ),
                            ),
                            Icon(
                              isSelected
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_off_rounded,
                              size: 20,
                              color: isSelected
                                  ? optionColor
                                  : const Color(0xFF94A3B8),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFFECACA)),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFFB91C1C),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed:
                            _isSaving ? null : () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Tutup',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: (_isSaving || _selectedStatus == order.status)
                            ? null
                            : () => _saveStatus(order),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Simpan Status',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: const Color(0xFF64748B)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? const Color(0xFF1E293B),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
