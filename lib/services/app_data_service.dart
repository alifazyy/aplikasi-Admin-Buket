import 'package:flutter/material.dart';
import '../models/customer_model.dart';
import '../models/order_model.dart';
import '../models/transaction_model.dart';
import '../pages/produk_page.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class AppDataService extends ChangeNotifier {
  static final AppDataService _instance = AppDataService._internal();
  factory AppDataService() => _instance;
  AppDataService._internal();

  static String normalizePhoneNumber(String phone) {
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '';

    if (digits.startsWith('0062')) {
      final rest = digits.substring(4);
      return rest.startsWith('0') ? rest : '0$rest';
    }
    if (digits.startsWith('62')) {
      final rest = digits.substring(2);
      return rest.startsWith('0') ? rest : '0$rest';
    }
    if (digits.startsWith('8')) {
      return '0$digits';
    }
    return digits;
  }

  Future<Map<String, dynamic>> loadCustomers() async {
    final token = AuthService.token;
    if (token == null || token.isEmpty) {
      const msg = 'Sesi login tidak valid. Silakan login ulang.';
      _customersError = msg;
      _isLoadingCustomers = false;
      notifyListeners();
      return {'success': false, 'message': msg};
    }

    _isLoadingCustomers = true;
    _customersError = null;
    notifyListeners();

    try {
      final url = '${AuthService.baseUrl}/customers';
      final response = await http
          .get(Uri.parse(url), headers: _authHeaders())
          .timeout(const Duration(seconds: 15));

      debugPrint('GET $url -> ${response.statusCode}: ${response.body}');

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result is Map<String, dynamic> &&
            result['success'] == true &&
            result['data'] is List) {
          final List<dynamic> data = result['data'];
          final cloudCustomers = data
              .whereType<Map<String, dynamic>>()
              .map(CustomerModel.fromJson)
              .toList();

          _customers
            ..clear()
            ..addAll(cloudCustomers);
          _customersError = null;
          _isLoadingCustomers = false;
          notifyListeners();

          return {
            'success': true,
            'message':
                result['message']?.toString() ??
                'Data customer berhasil diambil.',
          };
        }
      }

      final errorMsg = _extractErrorMessage(
        response,
        'Gagal memuat data customer dari server.',
      );
      _customersError = errorMsg;
      _isLoadingCustomers = false;
      notifyListeners();
      return {'success': false, 'message': errorMsg};
    } catch (e) {
      debugPrint('ERROR LOAD CUSTOMER: $e');
      final errorMsg =
          'Tidak dapat terhubung ke server saat memuat customer: $e';
      _customersError = errorMsg;
      _isLoadingCustomers = false;
      notifyListeners();
      return {'success': false, 'message': errorMsg};
    }
  }

  Future<Map<String, dynamic>> ensureCloudCustomer({
    required String customerName,
    required String phoneNumber,
    required String address,
    int? selectedCustomerId,
  }) async {
    final token = AuthService.token;
    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Sesi login tidak valid. Silakan login ulang.',
      };
    }

    final cleanName = customerName.trim();
    final cleanPhone = phoneNumber.trim();
    final cleanAddress = address.trim();
    final normalizedInputPhone = normalizePhoneNumber(cleanPhone);

    CustomerModel? matchExisting() {
      if (normalizedInputPhone.isNotEmpty) {
        for (final c in _customers) {
          if (c.id != null &&
              c.id! > 0 &&
              normalizePhoneNumber(c.phoneNumber) == normalizedInputPhone) {
            return c;
          }
        }
      }
      if (selectedCustomerId != null && selectedCustomerId > 0) {
        for (final c in _customers) {
          if (c.id == selectedCustomerId) {
            return c;
          }
        }
      }
      return null;
    }

    final localMatch = matchExisting();
    if (localMatch != null) {
      return {'success': true, 'customer': localMatch};
    }

    // Pastikan data customer terbaru dari cloud dicek sebelum membuat customer baru.
    final loadResult = await loadCustomers();
    if (loadResult['success'] == true) {
      final cloudMatch = matchExisting();
      if (cloudMatch != null) {
        return {'success': true, 'customer': cloudMatch};
      }
    }

    final phoneToSave = normalizedInputPhone.isNotEmpty
        ? normalizedInputPhone
        : cleanPhone;

    try {
      final url = '${AuthService.baseUrl}/customers';
      final payload = CustomerModel(
        name: cleanName,
        phoneNumber: phoneToSave,
        address: cleanAddress,
      ).toJson();

      final response = await http
          .post(
            Uri.parse(url),
            headers: _authHeaders(jsonContentType: true),
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 15));

      debugPrint('POST $url -> ${response.statusCode}: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final result = jsonDecode(response.body);
        if (result is Map<String, dynamic> &&
            result['success'] == true &&
            result['data'] is Map<String, dynamic>) {
          final createdCustomer = CustomerModel.fromJson(result['data']);
          await loadCustomers();
          return {'success': true, 'customer': createdCustomer};
        }
      }

      // Jika nomor telepon sudah terdaftar di cloud (422 unique), sinkronkan ulang.
      if (response.statusCode == 422) {
        final retryLoad = await loadCustomers();
        if (retryLoad['success'] == true) {
          final matchedAfterRetry = matchExisting();
          if (matchedAfterRetry != null) {
            return {'success': true, 'customer': matchedAfterRetry};
          }
        }
      }

      return {
        'success': false,
        'message': _extractErrorMessage(
          response,
          'Gagal mendaftarkan customer ke server.',
        ),
      };
    } catch (e) {
      debugPrint('ERROR CREATE CUSTOMER: $e');
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server saat menyimpan customer: $e',
      };
    }
  }

  final List<OrderModel> _orders = [];
  final List<CustomerModel> _customers = [];
  final List<ProductItem> _products = [];
  final List<TransactionModel> _transactions = [];

  bool _isLoadingProducts = false;
  String? _productsError;
  bool _isLoadingCustomers = false;
  String? _customersError;
  bool _isLoadingOrders = false;
  String? _ordersError;
  bool _isLoadingTransactions = false;
  String? _transactionsError;

  List<OrderModel> get orders => List.unmodifiable(_orders);
  List<CustomerModel> get customers => List.unmodifiable(_customers);
  List<ProductItem> get products => List.unmodifiable(_products);
  List<TransactionModel> get transactions => List.unmodifiable(_transactions);
  bool get isLoadingProducts => _isLoadingProducts;
  String? get productsError => _productsError;
  bool get isLoadingCustomers => _isLoadingCustomers;
  String? get customersError => _customersError;
  bool get isLoadingOrders => _isLoadingOrders;
  String? get ordersError => _ordersError;
  bool get isLoadingTransactions => _isLoadingTransactions;
  String? get transactionsError => _transactionsError;

  Map<String, String> _authHeaders({bool jsonContentType = false}) {
    return {
      'Accept': 'application/json',
      'Authorization': 'Bearer ${AuthService.token}',
      if (jsonContentType) 'Content-Type': 'application/json',
    };
  }

  String _extractErrorMessage(http.Response response, String fallback) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final message = decoded['message']?.toString().trim();
        if (message != null && message.isNotEmpty) {
          return message;
        }
        final errors = decoded['errors'];
        if (errors is Map) {
          for (final value in errors.values) {
            if (value is List && value.isNotEmpty) {
              return value.first.toString();
            }
            if (value != null && value.toString().trim().isNotEmpty) {
              return value.toString();
            }
          }
        }
        for (final value in decoded.values) {
          if (value is List && value.isNotEmpty) {
            return value.first.toString();
          }
        }
      }
    } catch (_) {
      // Abaikan error parsing dan gunakan fallback message.
    }
    return '$fallback (HTTP ${response.statusCode})';
  }

  Future<Map<String, dynamic>> loadProducts() async {
    final token = AuthService.token;
    if (token == null || token.isEmpty) {
      const msg = 'Sesi login tidak valid. Silakan login ulang.';
      _productsError = msg;
      _isLoadingProducts = false;
      notifyListeners();
      return {'success': false, 'message': msg};
    }

    _isLoadingProducts = true;
    _productsError = null;
    notifyListeners();

    try {
      final url = '${AuthService.baseUrl}/products';
      final response = await http
          .get(
            Uri.parse(url),
            headers: _authHeaders(),
          )
          .timeout(const Duration(seconds: 15));

      debugPrint('GET $url -> ${response.statusCode}: ${response.body}');

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result is Map<String, dynamic> &&
            result['success'] == true &&
            result['data'] is List) {
          final List<dynamic> data = result['data'];
          final cloudProducts = data
              .whereType<Map<String, dynamic>>()
              .map(ProductItem.fromJson)
              .toList();

          _products
            ..clear()
            ..addAll(cloudProducts);
          _productsError = null;
          _isLoadingProducts = false;
          notifyListeners();

          return {
            'success': true,
            'message':
                result['message']?.toString() ?? 'Data produk berhasil diambil.',
          };
        }
      }

      final errorMsg = _extractErrorMessage(
        response,
        'Gagal memuat data produk dari server.',
      );
      _productsError = errorMsg;
      _isLoadingProducts = false;
      notifyListeners();
      return {'success': false, 'message': errorMsg};
    } catch (e) {
      debugPrint('ERROR LOAD PRODUCTS: $e');
      final errorMsg = 'Tidak dapat terhubung ke server saat memuat produk: $e';
      _productsError = errorMsg;
      _isLoadingProducts = false;
      notifyListeners();
      return {'success': false, 'message': errorMsg};
    }
  }

  Future<Map<String, dynamic>> createProduct(ProductItem product) async {
    final token = AuthService.token;
    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Sesi login tidak valid. Silakan login ulang.',
      };
    }

    try {
      final url = '${AuthService.baseUrl}/products';
      final response = await http
          .post(
            Uri.parse(url),
            headers: _authHeaders(jsonContentType: true),
            body: jsonEncode(product.toJson()),
          )
          .timeout(const Duration(seconds: 15));

      debugPrint('POST $url -> ${response.statusCode}: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final result = jsonDecode(response.body);
        if (result is Map<String, dynamic> && result['success'] == true) {
          final refreshResult = await loadProducts();
          if (refreshResult['success'] != true) {
            return {
              'success': false,
              'message':
                  refreshResult['message']?.toString() ??
                  'Produk dikirim, tetapi gagal memuat ulang data dari cloud.',
            };
          }
          return {
            'success': true,
            'message':
                result['message']?.toString() ?? 'Produk berhasil ditambahkan.',
          };
        }
      }

      return {
        'success': false,
        'message': _extractErrorMessage(response, 'Gagal menambahkan produk.'),
      };
    } catch (e) {
      debugPrint('ERROR CREATE PRODUCT: $e');
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server saat menambah produk: $e',
      };
    }
  }

  Future<Map<String, dynamic>> updateProductCloud(ProductItem product) async {
    if (product.id == null) {
      return {
        'success': false,
        'message': 'ID produk tidak ditemukan untuk diperbarui.',
      };
    }

    final token = AuthService.token;
    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Sesi login tidak valid. Silakan login ulang.',
      };
    }

    try {
      final url = '${AuthService.baseUrl}/products/${product.id}';
      final response = await http
          .put(
            Uri.parse(url),
            headers: _authHeaders(jsonContentType: true),
            body: jsonEncode(product.toJson()),
          )
          .timeout(const Duration(seconds: 15));

      debugPrint('PUT $url -> ${response.statusCode}: ${response.body}');

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result is Map<String, dynamic> && result['success'] == true) {
          final refreshResult = await loadProducts();
          if (refreshResult['success'] != true) {
            return {
              'success': false,
              'message':
                  refreshResult['message']?.toString() ??
                  'Produk diperbarui, tetapi gagal memuat ulang data dari cloud.',
            };
          }
          return {
            'success': true,
            'message':
                result['message']?.toString() ?? 'Produk berhasil diperbarui.',
          };
        }
      }

      return {
        'success': false,
        'message': _extractErrorMessage(response, 'Gagal memperbarui produk.'),
      };
    } catch (e) {
      debugPrint('ERROR UPDATE PRODUCT: $e');
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server saat memperbarui produk: $e',
      };
    }
  }

  Future<Map<String, dynamic>> deleteProductCloud(ProductItem product) async {
    if (product.id == null) {
      return {
        'success': false,
        'message': 'ID produk tidak ditemukan untuk dihapus.',
      };
    }

    final token = AuthService.token;
    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Sesi login tidak valid. Silakan login ulang.',
      };
    }

    try {
      final url = '${AuthService.baseUrl}/products/${product.id}';
      final response = await http
          .delete(
            Uri.parse(url),
            headers: _authHeaders(),
          )
          .timeout(const Duration(seconds: 15));

      debugPrint('DELETE $url -> ${response.statusCode}: ${response.body}');

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result is Map<String, dynamic> && result['success'] == true) {
          final refreshResult = await loadProducts();
          if (refreshResult['success'] != true) {
            return {
              'success': false,
              'message':
                  refreshResult['message']?.toString() ??
                  'Produk dihapus, tetapi gagal memuat ulang data dari cloud.',
            };
          }
          return {
            'success': true,
            'message':
                result['message']?.toString() ?? 'Produk berhasil dihapus.',
          };
        }
      }

      return {
        'success': false,
        'message': _extractErrorMessage(response, 'Gagal menghapus produk.'),
      };
    } catch (e) {
      debugPrint('ERROR DELETE PRODUCT: $e');
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server saat menghapus produk: $e',
      };
    }
  }

  void addProduct(ProductItem product) {
    _products.insert(0, product);
    notifyListeners();
  }

  void updateProduct(int index, ProductItem product) {
    if (index < 0 || index >= _products.length) return;
    _products[index] = product;
    notifyListeners();
  }

  void deleteProduct(int index) {
    if (index < 0 || index >= _products.length) return;
    _products.removeAt(index);
    notifyListeners();
  }

  static const List<String> orderStatuses = [
    'Dalam Proses',
    'Perlu Diantar',
    'Selesai',
  ];

  int get pesananAktifCount =>
      _orders.where((o) => o.status == 'Dalam Proses').length;

  int get pesananSelesaiCount =>
      _orders.where((o) => o.status == 'Selesai').length;

  int get pesananPerluDiantarCount =>
      _orders.where((o) => o.status == 'Perlu Diantar').length;

  List<OrderModel> getPriorityOrders({DateTime? referenceDate}) {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final activeOrders = _orders
        .where(
          (order) =>
              order.status != 'Selesai' && order.status != 'Dibatalkan',
        )
        .toList();

    activeOrders.sort((a, b) {
      final aDate = DateTime(
        a.orderDate.year,
        a.orderDate.month,
        a.orderDate.day,
      );
      final bDate = DateTime(
        b.orderDate.year,
        b.orderDate.month,
        b.orderDate.day,
      );

      final aOverdue = aDate.isBefore(today);
      final bOverdue = bDate.isBefore(today);
      if (aOverdue != bOverdue) {
        return aOverdue ? -1 : 1;
      }

      final dateCompare = aDate.compareTo(bDate);
      if (dateCompare != 0) {
        return dateCompare;
      }

      final aNum = _extractOrderNumber(a.id);
      final bNum = _extractOrderNumber(b.id);
      if (aNum != null && bNum != null && aNum != bNum) {
        return aNum.compareTo(bNum);
      }
      return a.id.compareTo(b.id);
    });

    return activeOrders;
  }

  int? _extractOrderNumber(String orderId) {
    final match = RegExp(r'(\d+)$').firstMatch(orderId);
    if (match == null) return null;
    return int.tryParse(match.group(1)!);
  }

  String _formatApiDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  Future<Map<String, dynamic>> loadOrders() async {
    final token = AuthService.token;
    if (token == null || token.isEmpty) {
      const msg = 'Sesi login tidak valid. Silakan login ulang.';
      _ordersError = msg;
      _isLoadingOrders = false;
      notifyListeners();
      return {'success': false, 'message': msg};
    }

    _isLoadingOrders = true;
    _ordersError = null;
    notifyListeners();

    try {
      final url = '${AuthService.baseUrl}/orders';
      final response = await http
          .get(Uri.parse(url), headers: _authHeaders())
          .timeout(const Duration(seconds: 15));

      debugPrint('GET $url -> ${response.statusCode}: ${response.body}');

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result is Map<String, dynamic> &&
            result['success'] == true &&
            result['data'] is List) {
          final List<dynamic> data = result['data'];
          final cloudOrders = data
              .whereType<Map<String, dynamic>>()
              .map(OrderModel.fromJson)
              .toList();

          _orders
            ..clear()
            ..addAll(cloudOrders);
          _ordersError = null;
          _isLoadingOrders = false;
          notifyListeners();

          return {
            'success': true,
            'message':
                result['message']?.toString() ??
                'Data pesanan berhasil diambil.',
          };
        }
      }

      final errorMsg = _extractErrorMessage(
        response,
        'Gagal memuat data pesanan dari server.',
      );
      _ordersError = errorMsg;
      _isLoadingOrders = false;
      notifyListeners();
      return {'success': false, 'message': errorMsg};
    } catch (e) {
      debugPrint('ERROR LOAD ORDERS: $e');
      final errorMsg = 'Tidak dapat terhubung ke server saat memuat pesanan: $e';
      _ordersError = errorMsg;
      _isLoadingOrders = false;
      notifyListeners();
      return {'success': false, 'message': errorMsg};
    }
  }

  Future<Map<String, dynamic>> loadTransactions() async {
    final token = AuthService.token;
    if (token == null || token.isEmpty) {
      const msg = 'Sesi login tidak valid. Silakan login ulang.';
      _transactionsError = msg;
      _isLoadingTransactions = false;
      notifyListeners();
      return {'success': false, 'message': msg};
    }

    _isLoadingTransactions = true;
    _transactionsError = null;
    notifyListeners();

    try {
      final url = '${AuthService.baseUrl}/transactions';
      final response = await http
          .get(Uri.parse(url), headers: _authHeaders())
          .timeout(const Duration(seconds: 15));

      debugPrint('GET $url -> ${response.statusCode}: ${response.body}');

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result is Map<String, dynamic> &&
            result['success'] == true &&
            result['data'] is List) {
          final List<dynamic> data = result['data'];
          final cloudTransactions = data
              .whereType<Map<String, dynamic>>()
              .map(TransactionModel.fromJson)
              .toList();

          _transactions
            ..clear()
            ..addAll(cloudTransactions);
          _transactionsError = null;
          _isLoadingTransactions = false;
          notifyListeners();

          return {
            'success': true,
            'message':
                result['message']?.toString() ??
                'Data transaksi berhasil diambil.',
          };
        }
      }

      final errorMsg = _extractErrorMessage(
        response,
        'Gagal memuat data transaksi dari server.',
      );
      _transactionsError = errorMsg;
      _isLoadingTransactions = false;
      notifyListeners();
      return {'success': false, 'message': errorMsg};
    } catch (e) {
      debugPrint('ERROR LOAD TRANSACTIONS: $e');
      final errorMsg =
          'Tidak dapat terhubung ke server saat memuat transaksi: $e';
      _transactionsError = errorMsg;
      _isLoadingTransactions = false;
      notifyListeners();
      return {'success': false, 'message': errorMsg};
    }
  }

  Future<Map<String, dynamic>> createOrderCloud({
    required String customerName,
    required String phoneNumber,
    required String orderName,
    required String address,
    required DateTime deliveryDate,
    int? selectedCustomerId,
    String orderType = 'Custom',
    int? productId,
    int quantity = 1,
    double? price,
    String? bouquetColor,
    String? notes,
  }) async {
    final token = AuthService.token;
    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Sesi login tidak valid. Silakan login ulang.',
      };
    }

    final isDefaultProduct = orderType == 'Produk Default';
    if (isDefaultProduct && productId == null) {
      return {
        'success': false,
        'message': 'Produk default yang dipilih belum memiliki ID database.',
      };
    }

    final customerResult = await ensureCloudCustomer(
      customerName: customerName,
      phoneNumber: phoneNumber,
      address: address,
      selectedCustomerId: selectedCustomerId,
    );

    if (customerResult['success'] != true ||
        customerResult['customer'] is! CustomerModel) {
      return {
        'success': false,
        'message':
            customerResult['message']?.toString() ??
            'Gagal memproses data customer.',
      };
    }

    final cloudCustomer = customerResult['customer'] as CustomerModel;
    if (cloudCustomer.id == null || cloudCustomer.id! <= 0) {
      return {
        'success': false,
        'message': 'ID customer dari server tidak valid.',
      };
    }

    final cleanAddress = address.trim().isNotEmpty
        ? address.trim()
        : cloudCustomer.address;
    final cleanColor = bouquetColor?.trim() ?? '';
    final cleanNotes = notes?.trim() ?? '';

    late final Map<String, dynamic> itemPayload;
    if (isDefaultProduct) {
      itemPayload = {
        'product_type': 'default',
        'product_id': productId,
        'quantity': quantity,
      };
    } else {
      final descriptionParts = <String>[
        if (cleanColor.isNotEmpty) 'Warna: $cleanColor',
        if (cleanNotes.isNotEmpty) cleanNotes,
      ];
      itemPayload = {
        'product_type': 'custom',
        'product_name': orderName.trim(),
        'description':
            descriptionParts.isEmpty ? null : descriptionParts.join('\n'),
        'price': price ?? 0,
        'quantity': quantity,
      };
    }

    final body = {
      'customer_id': cloudCustomer.id,
      'delivery_date': _formatApiDate(deliveryDate),
      'delivery_address': cleanAddress,
      'notes': cleanNotes.isEmpty ? null : cleanNotes,
      'items': [itemPayload],
    };

    try {
      final url = '${AuthService.baseUrl}/orders';
      final response = await http
          .post(
            Uri.parse(url),
            headers: _authHeaders(jsonContentType: true),
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      debugPrint('POST $url -> ${response.statusCode}: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final result = jsonDecode(response.body);
        if (result is Map<String, dynamic> && result['success'] == true) {
          final ordersRefresh = await loadOrders();
          final txRefresh = await loadTransactions();
          if (isDefaultProduct) {
            await loadProducts();
          }

          if (ordersRefresh['success'] != true || txRefresh['success'] != true) {
            return {
              'success': false,
              'message':
                  ordersRefresh['success'] != true
                  ? (ordersRefresh['message']?.toString() ??
                        'Pesanan tersimpan, tetapi gagal memuat ulang pesanan.')
                  : (txRefresh['message']?.toString() ??
                        'Pesanan tersimpan, tetapi gagal memuat ulang transaksi.'),
            };
          }

          return {
            'success': true,
            'message':
                result['message']?.toString() ?? 'Pesanan berhasil dibuat.',
          };
        }
      }

      return {
        'success': false,
        'message': _extractErrorMessage(response, 'Gagal membuat pesanan.'),
      };
    } catch (e) {
      debugPrint('ERROR CREATE ORDER: $e');
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server saat membuat pesanan: $e',
      };
    }
  }

  Future<Map<String, dynamic>> updateOrderStatusCloud(
    OrderModel order,
    String newUiStatus,
  ) async {
    if (order.backendId == null) {
      return {
        'success': false,
        'message': 'ID pesanan cloud tidak ditemukan untuk diperbarui.',
      };
    }

    final token = AuthService.token;
    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Sesi login tidak valid. Silakan login ulang.',
      };
    }

    final backendStatus = OrderModel.backendStatusFromUi(newUiStatus);

    try {
      final url = '${AuthService.baseUrl}/orders/${order.backendId}/status';
      final response = await http
          .put(
            Uri.parse(url),
            headers: _authHeaders(jsonContentType: true),
            body: jsonEncode({'status': backendStatus}),
          )
          .timeout(const Duration(seconds: 15));

      debugPrint('PUT $url -> ${response.statusCode}: ${response.body}');

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result is Map<String, dynamic> && result['success'] == true) {
          final ordersRefresh = await loadOrders();
          final txRefresh = await loadTransactions();
          if (ordersRefresh['success'] != true || txRefresh['success'] != true) {
            return {
              'success': false,
              'message':
                  ordersRefresh['success'] != true
                  ? (ordersRefresh['message']?.toString() ??
                        'Status diperbarui, tetapi gagal memuat ulang pesanan.')
                  : (txRefresh['message']?.toString() ??
                        'Status diperbarui, tetapi gagal memuat ulang transaksi.'),
            };
          }

          final returnedStatus =
              result['data'] is Map<String, dynamic>
              ? OrderModel.uiStatusFromBackend(
                  result['data']['status']?.toString(),
                )
              : newUiStatus;

          return {
            'success': true,
            'status': returnedStatus,
            'message':
                result['message']?.toString() ??
                'Status pesanan ${order.id} diperbarui menjadi $returnedStatus',
          };
        }
      }

      return {
        'success': false,
        'message': _extractErrorMessage(
          response,
          'Gagal memperbarui status pesanan.',
        ),
      };
    } catch (e) {
      debugPrint('ERROR UPDATE ORDER STATUS: $e');
      return {
        'success': false,
        'message':
            'Tidak dapat terhubung ke server saat memperbarui status: $e',
      };
    }
  }

  bool updateOrderStatus(String orderId, String newStatus) {
    if (!orderStatuses.contains(newStatus)) return false;

    final index = _orders.indexWhere((order) => order.id == orderId);
    if (index == -1) return false;

    if (_orders[index].status == newStatus) return true;

    _orders[index] = _orders[index].copyWith(status: newStatus);
    notifyListeners();
    return true;
  }

  int _nextOrderNumber = 1001;
  int _nextLocalCustomerId = -1;

  int _allocateLocalCustomerId() {
    while (_customers.any((c) => c.id == _nextLocalCustomerId)) {
      _nextLocalCustomerId--;
    }
    final id = _nextLocalCustomerId;
    _nextLocalCustomerId--;
    return id;
  }

  CustomerModel? findCustomerByPhone(String phoneNumber) {
    final normalized = normalizePhoneNumber(phoneNumber);
    if (normalized.isEmpty) return null;
    for (final customer in _customers) {
      if (normalizePhoneNumber(customer.phoneNumber) == normalized) {
        return customer;
      }
    }
    return null;
  }

  int getOrderCountForCustomer(CustomerModel customer) {
    final normalizedCustomerPhone = normalizePhoneNumber(customer.phoneNumber);
    return _orders.where((order) {
      if (customer.id != null && order.customerId != null) {
        return order.customerId == customer.id;
      }
      if (normalizedCustomerPhone.isEmpty) return false;
      return normalizePhoneNumber(order.phoneNumber) == normalizedCustomerPhone;
    }).length;
  }

  void addOrder({
    required String customerName,
    required String phoneNumber,
    required String orderName,
    required String address,
    required DateTime orderDate,
    int? customerId,
    String orderType = 'Custom',
    double? price,
    String? bouquetColor,
    String? notes,
  }) {
    final cleanName = customerName.trim();
    final cleanPhone = phoneNumber.trim();
    final cleanAddress = address.trim();

    // 1. Cari customer berdasarkan nomor telepon yang sudah dinormalisasi
    int existingIndex = -1;
    final normalizedInputPhone = normalizePhoneNumber(cleanPhone);
    if (normalizedInputPhone.isNotEmpty) {
      existingIndex = _customers.indexWhere(
        (c) => normalizePhoneNumber(c.phoneNumber) == normalizedInputPhone,
      );
    }

    // Fallback jika dipilih lewat customer ID tetapi nomor telepon tidak cocok
    if (existingIndex == -1 && customerId != null) {
      existingIndex = _customers.indexWhere((c) => c.id == customerId);
    }

    late final CustomerModel linkedCustomer;
    if (existingIndex != -1) {
      final existing = _customers[existingIndex];
      if (existing.id != null) {
        linkedCustomer = existing;
      } else {
        linkedCustomer = CustomerModel(
          id: _allocateLocalCustomerId(),
          name: existing.name,
          phoneNumber: existing.phoneNumber,
          address: existing.address,
          email: existing.email,
          notes: existing.notes,
        );
        _customers[existingIndex] = linkedCustomer;
      }
    } else {
      linkedCustomer = CustomerModel(
        id: _allocateLocalCustomerId(),
        name: cleanName,
        phoneNumber: cleanPhone,
        address: cleanAddress,
      );
      _customers.add(linkedCustomer);
    }

    final newOrder = OrderModel(
      id: '#BKT-$_nextOrderNumber',
      customerId: linkedCustomer.id,
      customerName: linkedCustomer.name,
      phoneNumber: linkedCustomer.phoneNumber,
      orderName: orderName.trim(),
      address: cleanAddress.isNotEmpty ? cleanAddress : linkedCustomer.address,
      orderDate: orderDate,
      status: 'Dalam Proses',
      orderType: orderType,
      price: price,
      bouquetColor: bouquetColor?.trim().isEmpty == true
          ? null
          : bouquetColor?.trim(),
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
    );
    _nextOrderNumber++;

    // Pesanan baru muncul pada urutan paling atas
    _orders.insert(0, newOrder);

    notifyListeners();
  }

  void clear() {
    _orders.clear();
    _customers.clear();
    _products.clear();
    _transactions.clear();
    _isLoadingProducts = false;
    _productsError = null;
    _isLoadingCustomers = false;
    _customersError = null;
    _isLoadingOrders = false;
    _ordersError = null;
    _isLoadingTransactions = false;
    _transactionsError = null;
    _nextOrderNumber = 1001;
    _nextLocalCustomerId = -1;
    notifyListeners();
  }
}
