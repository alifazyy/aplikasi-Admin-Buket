class OrderModel {
  final int? backendId;
  final String id;
  final int? customerId;
  final String customerName;
  final String phoneNumber;
  final String orderName;
  final String address;
  final DateTime orderDate;
  final DateTime? deliveryDate;
  final String status;
  final String orderType;
  final int? productId;
  final int quantity;
  final double? price;
  final String? bouquetColor;
  final String? notes;

  const OrderModel({
    this.backendId,
    required this.id,
    this.customerId,
    required this.customerName,
    required this.phoneNumber,
    required this.orderName,
    required this.address,
    required this.orderDate,
    this.deliveryDate,
    this.status = 'Dalam Proses',
    this.orderType = 'Custom',
    this.productId,
    this.quantity = 1,
    this.price,
    this.bouquetColor,
    this.notes,
  });

  static String uiStatusFromBackend(String? rawStatus) {
    switch ((rawStatus ?? '').trim().toLowerCase()) {
      case 'selesai':
        return 'Selesai';
      case 'diproses':
      case 'perlu_diantar':
      case 'perlu diantar':
        return 'Perlu Diantar';
      case 'dibatalkan':
        return 'Dibatalkan';
      case 'menunggu':
      case 'dalam_proses':
      case 'dalam proses':
      default:
        return 'Dalam Proses';
    }
  }

  static String backendStatusFromUi(String uiStatus) {
    switch (uiStatus) {
      case 'Selesai':
        return 'selesai';
      case 'Perlu Diantar':
        return 'diproses';
      case 'Dibatalkan':
        return 'dibatalkan';
      case 'Dalam Proses':
      default:
        return 'menunggu';
    }
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final backendId = json['id'] == null
        ? null
        : int.tryParse(json['id'].toString());
    final orderCode = json['order_code']?.toString();
    final customerJson = json['customer'] is Map<String, dynamic>
        ? json['customer'] as Map<String, dynamic>
        : null;
    final rawDetails = json['order_details'];
    final details = rawDetails is List
        ? rawDetails.whereType<Map<String, dynamic>>().toList()
        : <Map<String, dynamic>>[];
    final firstDetail = details.isNotEmpty ? details.first : null;

    final parsedDeliveryDate = DateTime.tryParse(
      json['delivery_date']?.toString() ?? '',
    );
    final parsedOrderDate = DateTime.tryParse(
      json['order_date']?.toString() ?? '',
    );
    final effectiveDate =
        parsedDeliveryDate ?? parsedOrderDate ?? DateTime.now();

    final rawType = firstDetail?['product_type']?.toString().toLowerCase();
    final orderType = rawType == 'default' ? 'Produk Default' : 'Custom';

    final orderName = details.isEmpty
        ? 'Pesanan Buket'
        : details
              .map((d) => d['product_name']?.toString() ?? '')
              .where((name) => name.isNotEmpty)
              .join(', ');

    final totalAmount = double.tryParse(
      json['total_amount']?.toString() ?? '',
    );
    final detailPrice = double.tryParse(
      firstDetail?['price']?.toString() ?? '',
    );

    final rawDescription = firstDetail?['description']?.toString().trim();
    String? bouquetColor;
    String? extractedNotes = json['notes']?.toString().trim();

    if (rawDescription != null && rawDescription.isNotEmpty) {
      if (rawType != 'default' && rawDescription.startsWith('Warna:')) {
        final lines = rawDescription.split('\n');
        final colorLine = lines.first.replaceFirst('Warna:', '').trim();
        if (colorLine.isNotEmpty) {
          bouquetColor = colorLine;
        }
        if ((extractedNotes == null || extractedNotes.isEmpty) &&
            lines.length > 1) {
          extractedNotes = lines.sublist(1).join('\n').trim();
        }
      } else if (extractedNotes == null || extractedNotes.isEmpty) {
        extractedNotes = rawDescription;
      }
    }

    if (extractedNotes != null && extractedNotes.isEmpty) {
      extractedNotes = null;
    }

    final deliveryAddress = json['delivery_address']?.toString().trim();
    final customerAddress = customerJson?['address']?.toString().trim();

    return OrderModel(
      backendId: backendId,
      id: (orderCode != null && orderCode.isNotEmpty)
          ? orderCode
          : (backendId != null ? '#BKT-$backendId' : ''),
      customerId: json['customer_id'] == null
          ? null
          : int.tryParse(json['customer_id'].toString()),
      customerName: customerJson?['name']?.toString() ?? '-',
      phoneNumber: customerJson?['phone']?.toString() ?? '-',
      orderName: orderName.isEmpty ? 'Pesanan Buket' : orderName,
      address: (deliveryAddress != null && deliveryAddress.isNotEmpty)
          ? deliveryAddress
          : (customerAddress ?? '-'),
      orderDate: effectiveDate,
      deliveryDate: parsedDeliveryDate,
      status: uiStatusFromBackend(json['status']?.toString()),
      orderType: orderType,
      productId: firstDetail?['product_id'] == null
          ? null
          : int.tryParse(firstDetail!['product_id'].toString()),
      quantity:
          int.tryParse(firstDetail?['quantity']?.toString() ?? '') ?? 1,
      price: totalAmount ?? detailPrice,
      bouquetColor: bouquetColor,
      notes: extractedNotes,
    );
  }

  OrderModel copyWith({
    int? backendId,
    String? id,
    int? customerId,
    String? customerName,
    String? phoneNumber,
    String? orderName,
    String? address,
    DateTime? orderDate,
    DateTime? deliveryDate,
    String? status,
    String? orderType,
    int? productId,
    int? quantity,
    double? price,
    String? bouquetColor,
    String? notes,
  }) {
    return OrderModel(
      backendId: backendId ?? this.backendId,
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      orderName: orderName ?? this.orderName,
      address: address ?? this.address,
      orderDate: orderDate ?? this.orderDate,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      status: status ?? this.status,
      orderType: orderType ?? this.orderType,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      bouquetColor: bouquetColor ?? this.bouquetColor,
      notes: notes ?? this.notes,
    );
  }
}
