import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/customer_model.dart';
import '../services/app_data_service.dart';
import '../widgets/app_drawer.dart';
import 'produk_page.dart';

class PesananPage extends StatefulWidget {
  const PesananPage({super.key});

  @override
  State<PesananPage> createState() => _PesananPageState();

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
}

class _PesananPageState extends State<PesananPage> {
  final AppDataService _appDataService = AppDataService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadOrders();
    });
  }

  Future<void> _loadOrders() async {
    final result = await _appDataService.loadOrders();
    if (!mounted) return;
    if (result['success'] != true && _appDataService.orders.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message']?.toString() ?? 'Gagal memuat data pesanan.',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _showAddOrderModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => const _AddOrderBottomSheet(),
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
        title: const Text(
          'Pesanan',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF1E293B)),
      ),
      drawer: const AppDrawer(currentPage: 'pesanan'),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _appDataService,
          builder: (context, _) {
            final orders = _appDataService.orders;
            final isLoading = _appDataService.isLoadingOrders;
            final errorMessage = _appDataService.ordersError;

            return RefreshIndicator(
              onRefresh: _loadOrders,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20.0),
                children: [
                  // Tombol Tambah Pesanan (Menggantikan Search)
                  ElevatedButton.icon(
                    onPressed: () => _showAddOrderModal(context),
                    icon: const Icon(Icons.add_rounded, size: 20),
                    label: const Text(
                      'Tambah Pesanan',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  if (isLoading && orders.isNotEmpty) ...[
                    const LinearProgressIndicator(),
                    const SizedBox(height: 12),
                  ],

                  // Daftar Pesanan, Loading, Error, atau Tampilan Kosong
                  if (isLoading && orders.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 50,
                        horizontal: 24,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFF1F5F9)),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text(
                            'Memuat pesanan dari cloud...',
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF475569),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (errorMessage != null && orders.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 40,
                        horizontal: 24,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFF1F5F9)),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.cloud_off_outlined,
                            size: 44,
                            color: Colors.redAccent,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Gagal Memuat Pesanan',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            errorMessage,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade500,
                            ),
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton.icon(
                            onPressed: _loadOrders,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    )
                  else if (orders.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 50,
                        horizontal: 24,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFF1F5F9)),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: const BoxDecoration(
                              color: Color(0xFFEEF2FF),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.shopping_bag_outlined,
                              size: 40,
                              color: primaryColor,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Belum Ada Pesanan',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Tekan tombol "Tambah Pesanan" di atas untuk mencatat pesanan buket baru dari pelanggan WhatsApp.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade500,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...orders.map(
                      (order) => Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: _OrderCard(
                          orderId: order.id,
                          customerName: order.customerName,
                          phoneNumber: order.phoneNumber,
                          orderName: order.orderName,
                          orderType: order.orderType,
                          price: order.price,
                          bouquetColor: order.bouquetColor,
                          notes: order.notes,
                          address: order.address,
                          date: PesananPage._formatDate(order.orderDate),
                          status: order.status,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

enum _OrderType { custom, defaultProduct }

class _AddOrderBottomSheet extends StatefulWidget {
  const _AddOrderBottomSheet();

  @override
  State<_AddOrderBottomSheet> createState() => _AddOrderBottomSheetState();
}

class _AddOrderBottomSheetState extends State<_AddOrderBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  // Field khusus pesanan Custom
  final _customThemeController = TextEditingController();
  final _customBudgetController = TextEditingController();
  final _customColorController = TextEditingController();
  final _customNotesController = TextEditingController();

  CustomerModel? _selectedCustomer;
  _OrderType _orderType = _OrderType.custom;
  ProductItem? _selectedProduct;
  DateTime? _selectedDate;
  String? _dateError;
  bool _isSubmitting = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final service = AppDataService();
      if (service.customers.isEmpty) {
        service.loadCustomers();
      }
      if (service.products.isEmpty) {
        service.loadProducts();
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _customThemeController.dispose();
    _customBudgetController.dispose();
    _customColorController.dispose();
    _customNotesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateError = null;
      });
    }
  }

  void _onCustomerSelected(CustomerModel? customer) {
    setState(() {
      _selectedCustomer = customer;
      if (customer != null) {
        _nameController.text = customer.name;
        _phoneController.text = customer.phoneNumber;
        _addressController.text = customer.address;
      } else {
        _nameController.clear();
        _phoneController.clear();
        _addressController.clear();
      }
    });
  }

  Future<void> _saveOrder() async {
    if (_isSubmitting) return;

    final isFormValid = _formKey.currentState?.validate() ?? false;
    final isDateValid = _selectedDate != null;

    setState(() {
      _dateError = isDateValid ? null : 'Tanggal pengantaran wajib dipilih';
      _submitError = null;
    });

    if (!isFormValid || !isDateValid) {
      return;
    }

    final isCustom = _orderType == _OrderType.custom;
    final availableProducts = AppDataService().products
        .where((product) => product.isActive && product.stock > 0)
        .toList();
    final selectedProduct = availableProducts.contains(_selectedProduct)
        ? _selectedProduct
        : null;

    if (!isCustom && selectedProduct == null) {
      return;
    }

    final String orderName = isCustom
        ? _customThemeController.text.trim()
        : selectedProduct!.name;
    final double? price = isCustom
        ? double.tryParse(_customBudgetController.text.trim())
        : selectedProduct!.price;
    final String? bouquetColor = isCustom
        ? _customColorController.text.trim()
        : null;
    final String notes = isCustom
        ? _customNotesController.text.trim()
        : selectedProduct!.description.trim();

    final selectedCustomer = _findMatchingCustomer(
      AppDataService().customers,
      _selectedCustomer,
    );

    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    final result = await AppDataService().createOrderCloud(
      selectedCustomerId: selectedCustomer?.id,
      customerName: _nameController.text,
      phoneNumber: _phoneController.text,
      orderName: orderName,
      address: _addressController.text,
      deliveryDate: _selectedDate!,
      orderType: isCustom ? 'Custom' : 'Produk Default',
      productId: selectedProduct?.id,
      price: price,
      bouquetColor: bouquetColor,
      notes: notes,
    );

    if (!mounted) return;

    if (result['success'] == true) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message']?.toString() ?? 'Pesanan berhasil ditambahkan!',
          ),
          backgroundColor: const Color(0xFF10B981),
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      final errorMsg =
          result['message']?.toString() ?? 'Gagal menyimpan pesanan.';
      setState(() {
        _isSubmitting = false;
        _submitError = errorMsg;
      });
    }
  }

  CustomerModel? _findMatchingCustomer(
    List<CustomerModel> customers,
    CustomerModel? target,
  ) {
    if (target == null) return null;
    for (final customer in customers) {
      if (target.id != null && customer.id == target.id) {
        return customer;
      }
      final targetPhone = AppDataService.normalizePhoneNumber(
        target.phoneNumber,
      );
      if (targetPhone.isNotEmpty &&
          AppDataService.normalizePhoneNumber(customer.phoneNumber) ==
              targetPhone) {
        return customer;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF4F46E5);
    final appDataService = AppDataService();

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Modal
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Tambah Pesanan Baru',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(color: Color(0xFFF1F5F9)),
              const SizedBox(height: 12),

              // 1. Data Pelanggan (Terhubung dengan Data Customer)
              ListenableBuilder(
                listenable: appDataService,
                builder: (context, _) {
                  final customers = appDataService.customers;
                  final selectedCustomerValue = _findMatchingCustomer(
                    customers,
                    _selectedCustomer,
                  );
                  final isCustomerLocked = selectedCustomerValue != null;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildFieldLabel('Pilih Pelanggan (Data Customer)'),
                      DropdownButtonFormField<CustomerModel?>(
                        initialValue: selectedCustomerValue,
                        isExpanded: true,
                        decoration: _inputDecoration(
                          hint: 'Pilih pelanggan atau input manual',
                          prefixIcon: Icons.people_outline_rounded,
                        ),
                        items: [
                          const DropdownMenuItem<CustomerModel?>(
                            value: null,
                            child: Text(
                              'Pelanggan Baru (Input Manual)',
                              style: TextStyle(
                                fontSize: 14,
                                color: Color(0xFF475569),
                              ),
                            ),
                          ),
                          ...customers.map(
                            (customer) => DropdownMenuItem<CustomerModel?>(
                              value: customer,
                              child: Text(
                                '${customer.name} (${customer.phoneNumber})',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                            ),
                          ),
                        ],
                        onChanged: _onCustomerSelected,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isCustomerLocked
                            ? 'Nama, nomor telepon, dan alamat mengikuti data Customer terpilih.'
                            : customers.isEmpty
                            ? 'Belum ada data Customer tersimpan. Isi manual untuk mencatat pelanggan baru.'
                            : 'Pilih pelanggan di atas untuk mengisi otomatis, atau isi manual untuk pelanggan baru.',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: isCustomerLocked
                              ? primaryColor
                              : const Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Nama Pelanggan
                      _buildFieldLabel('Nama Pelanggan'),
                      TextFormField(
                        controller: _nameController,
                        readOnly: isCustomerLocked,
                        decoration: _inputDecoration(
                          hint: 'Contoh: Siti Rahma',
                          prefixIcon: Icons.person_outline_rounded,
                          fillColor: isCustomerLocked
                              ? const Color(0xFFF1F5F9)
                              : const Color(0xFFF8FAFC),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Nama pelanggan wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      // Nomor Telepon
                      _buildFieldLabel('Nomor Telepon'),
                      TextFormField(
                        controller: _phoneController,
                        readOnly: isCustomerLocked,
                        keyboardType: TextInputType.phone,
                        decoration: _inputDecoration(
                          hint: 'Contoh: 081234567890',
                          prefixIcon: Icons.phone_outlined,
                          fillColor: isCustomerLocked
                              ? const Color(0xFFF1F5F9)
                              : const Color(0xFFF8FAFC),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Nomor telepon wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      // Alamat
                      _buildFieldLabel('Alamat'),
                      TextFormField(
                        controller: _addressController,
                        readOnly: isCustomerLocked,
                        maxLines: 2,
                        decoration: _inputDecoration(
                          hint: 'Alamat lengkap pengantaran atau toko',
                          prefixIcon: Icons.location_on_outlined,
                          fillColor: isCustomerLocked
                              ? const Color(0xFFF1F5F9)
                              : const Color(0xFFF8FAFC),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Alamat wajib diisi';
                          }
                          return null;
                        },
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),

              // 2. Jenis Pesanan (Custom / Produk Default)
              _buildFieldLabel('Jenis Pesanan'),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _OrderTypeTab(
                        label: 'Custom',
                        icon: Icons.tune_rounded,
                        isSelected: _orderType == _OrderType.custom,
                        onTap: () {
                          setState(() {
                            _orderType = _OrderType.custom;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: _OrderTypeTab(
                        label: 'Produk Default',
                        icon: Icons.storefront_outlined,
                        isSelected: _orderType == _OrderType.defaultProduct,
                        onTap: () {
                          setState(() {
                            _orderType = _OrderType.defaultProduct;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 3. Form Detail Berdasarkan Jenis Pesanan
              if (_orderType == _OrderType.custom)
                _buildCustomOrderFields()
              else
                _buildDefaultProductFields(),
              const SizedBox(height: 14),

              // 4. Tanggal Pengantaran (Date Picker)
              _buildFieldLabel('Tanggal Pengantaran'),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _dateError != null
                          ? Colors.redAccent
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 20,
                        color: Color(0xFF64748B),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _selectedDate == null
                              ? 'Pilih tanggal pengantaran'
                              : PesananPage._formatDate(_selectedDate!),
                          style: TextStyle(
                            fontSize: 14,
                            color: _selectedDate == null
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFF1E293B),
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.arrow_drop_down_rounded,
                        color: Color(0xFF64748B),
                      ),
                    ],
                  ),
                ),
              ),
              if (_dateError != null) ...[
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Text(
                    _dateError!,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],

              if (_submitError != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFFECACA)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 18,
                        color: Colors.redAccent,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _submitError!,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFFB91C1C),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // Tombol Simpan dan Batal
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Batal',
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
                      onPressed: _isSubmitting ? null : _saveOrder,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Simpan',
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
      ),
    );
  }

  Widget _buildCustomOrderFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildFieldLabel('Nama / Tema Buket'),
        TextFormField(
          controller: _customThemeController,
          decoration: _inputDecoration(
            hint: 'Contoh: Graduation, Anniversary, Ulang Tahun',
            prefixIcon: Icons.local_florist_outlined,
          ),
          validator: (val) {
            if (_orderType != _OrderType.custom) return null;
            if (val == null || val.trim().isEmpty) {
              return 'Nama atau tema buket wajib diisi';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),
        _buildFieldLabel('Budget / Harga yang Disepakati'),
        TextFormField(
          controller: _customBudgetController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: _inputDecoration(
            hint: 'Contoh: 150000',
            prefixIcon: Icons.payments_outlined,
            prefixText: 'Rp ',
          ),
          validator: (val) {
            if (_orderType != _OrderType.custom) return null;
            final nominal = double.tryParse((val ?? '').trim());
            if (nominal == null || nominal <= 0) {
              return 'Budget atau harga wajib diisi dengan nominal valid';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),
        _buildFieldLabel('Warna Buket'),
        TextFormField(
          controller: _customColorController,
          decoration: _inputDecoration(
            hint: 'Contoh: Merah Marun & Cream, Pastel Pink',
            prefixIcon: Icons.palette_outlined,
          ),
          validator: (val) {
            if (_orderType != _OrderType.custom) return null;
            if (val == null || val.trim().isEmpty) {
              return 'Warna buket wajib diisi';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),
        _buildFieldLabel('Detail / Catatan Tambahan'),
        TextFormField(
          controller: _customNotesController,
          maxLines: 3,
          decoration: _inputDecoration(
            hint:
                'Contoh: Mawar 10 tangkai, wrapping hitam, kartu ucapan wisuda',
            prefixIcon: Icons.notes_rounded,
          ),
        ),
      ],
    );
  }

  Widget _buildDefaultProductFields() {
    final appDataService = AppDataService();

    return ListenableBuilder(
      listenable: appDataService,
      builder: (context, _) {
        final allProducts = appDataService.products;
        final availableProducts = allProducts
            .where((product) => product.isActive && product.stock > 0)
            .toList();
        final selectedProductValue =
            availableProducts.contains(_selectedProduct)
            ? _selectedProduct
            : null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildFieldLabel('Pilih Produk dari Katalog'),
            DropdownButtonFormField<ProductItem>(
              key: ValueKey(selectedProductValue),
              initialValue: selectedProductValue,
              isExpanded: true,
              decoration: _inputDecoration(
                hint: availableProducts.isEmpty
                    ? 'Belum ada produk tersedia'
                    : 'Pilih produk etalase toko',
                prefixIcon: Icons.inventory_2_outlined,
              ),
              items: availableProducts
                  .map(
                    (product) => DropdownMenuItem<ProductItem>(
                      value: product,
                      child: Text(
                        '${product.name} - ${PesananPage._formatPrice(product.price)} (Stok: ${product.stock})',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: availableProducts.isEmpty
                  ? null
                  : (product) {
                      setState(() {
                        _selectedProduct = product;
                      });
                    },
              validator: (_) {
                if (_orderType != _OrderType.defaultProduct) return null;
                if (selectedProductValue == null) {
                  return 'Pilih produk dari katalog terlebih dahulu';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            if (availableProducts.isEmpty)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 20,
                      color: Color(0xFFD97706),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            allProducts.isEmpty
                                ? 'Belum Ada Produk di Katalog'
                                : 'Tidak Ada Produk Tersedia',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF92400E),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            allProducts.isEmpty
                                ? 'Tambahkan produk terlebih dahulu melalui menu Produk agar dapat dipilih pada pesanan Produk Default.'
                                : 'Semua produk di katalog saat ini berstatus nonaktif atau stoknya 0. Aktifkan produk atau tambah stok di menu Produk.',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF78350F),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else if (selectedProductValue != null)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF2FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.local_florist_rounded,
                        color: Color(0xFF4F46E5),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            selectedProductValue.name,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                PesananPage._formatPrice(
                                  selectedProductValue.price,
                                ),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF4F46E5),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFECFDF5),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'Stok: ${selectedProductValue.stock}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF059669),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            selectedProductValue.description.trim().isNotEmpty
                                ? selectedProductValue.description
                                : 'Tidak ada deskripsi produk.',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF64748B),
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF334155),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData prefixIcon,
    String? prefixText,
    Color fillColor = const Color(0xFFF8FAFC),
  }) {
    const primaryColor = Color(0xFF4F46E5);
    return InputDecoration(
      hintText: hint,
      prefixText: prefixText,
      prefixStyle: const TextStyle(
        color: Color(0xFF1E293B),
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
      prefixIcon: Icon(prefixIcon, color: const Color(0xFF64748B), size: 20),
      filled: true,
      fillColor: fillColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primaryColor, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }
}

class _OrderTypeTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _OrderTypeTab({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF4F46E5);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? primaryColor : const Color(0xFF64748B),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? primaryColor : const Color(0xFF64748B),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final String orderId;
  final String customerName;
  final String phoneNumber;
  final String orderName;
  final String orderType;
  final double? price;
  final String? bouquetColor;
  final String? notes;
  final String address;
  final String date;
  final String status;

  const _OrderCard({
    required this.orderId,
    required this.customerName,
    required this.phoneNumber,
    required this.orderName,
    required this.orderType,
    this.price,
    this.bouquetColor,
    this.notes,
    required this.address,
    required this.date,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF4F46E5);

    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        orderId,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          orderType,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            customerName,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              const Icon(
                Icons.phone_outlined,
                size: 14,
                color: Color(0xFF64748B),
              ),
              const SizedBox(width: 4),
              Text(
                phoneNumber,
                style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.local_florist_outlined,
                      size: 16,
                      color: primaryColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        orderName,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF334155),
                        ),
                      ),
                    ),
                    if (price != null)
                      Text(
                        PesananPage._formatPrice(price!),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                  ],
                ),
                if (bouquetColor != null && bouquetColor!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.palette_outlined,
                        size: 14,
                        color: Color(0xFF64748B),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Warna: $bouquetColor',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                if (notes != null && notes!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.notes_rounded,
                        size: 14,
                        color: Color(0xFF64748B),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          notes!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 14,
                color: Color(0xFF94A3B8),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  address,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 13,
                color: Color(0xFF94A3B8),
              ),
              const SizedBox(width: 4),
              Text(
                'Tanggal Pengantaran: $date',
                style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
