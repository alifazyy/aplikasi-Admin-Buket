import 'order_model.dart';

class TransactionModel {
  final int id;
  final int orderId;
  final double totalAmount;
  final double paidAmount;
  final String paymentStatus;
  final String? paymentMethod;
  final DateTime? paymentDate;
  final String? notes;
  final OrderModel? order;

  const TransactionModel({
    required this.id,
    required this.orderId,
    required this.totalAmount,
    this.paidAmount = 0,
    this.paymentStatus = 'belum_bayar',
    this.paymentMethod,
    this.paymentDate,
    this.notes,
    this.order,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    final rawOrder = json['order'];
    return TransactionModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      orderId: int.tryParse(json['order_id']?.toString() ?? '') ?? 0,
      totalAmount:
          double.tryParse(json['total_amount']?.toString() ?? '') ?? 0,
      paidAmount: double.tryParse(json['paid_amount']?.toString() ?? '') ?? 0,
      paymentStatus: json['payment_status']?.toString() ?? 'belum_bayar',
      paymentMethod: json['payment_method']?.toString(),
      paymentDate: DateTime.tryParse(json['payment_date']?.toString() ?? ''),
      notes: json['notes']?.toString(),
      order: rawOrder is Map<String, dynamic>
          ? OrderModel.fromJson(rawOrder)
          : null,
    );
  }
}
