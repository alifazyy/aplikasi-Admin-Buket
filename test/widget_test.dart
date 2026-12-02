import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:projek_buket/main.dart';
import 'package:projek_buket/models/order_model.dart';
import 'package:projek_buket/models/transaction_model.dart';
import 'package:projek_buket/pages/produk_page.dart';
import 'package:projek_buket/pages/transaksi_page.dart';
import 'package:projek_buket/services/app_data_service.dart';

void main() {
  setUp(() {
    AppDataService().clear();
  });

  testWidgets('Smoke test: Login Page UI elements', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Memastikan elemen Login Page ada
    expect(find.text('Admin Buket'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Lupa Password?'), findsOneWidget);
    expect(find.text('Login dengan Google'), findsOneWidget);
  });

  testWidgets('Navigasi Login ke Dashboard dan verifikasi angka awal 0',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Tekan tombol Login
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();

    // Verifikasi berada di Dashboard
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Halo, Admin Buket! 👋'), findsOneWidget);

    // Verifikasi tiga kartu ringkasan bernilai 0
    expect(find.text('Pesanan Aktif'), findsOneWidget);
    expect(find.text('Pesanan Selesai'), findsOneWidget);
    expect(find.text('Pesanan Perlu Diantar'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(3));

    // Verifikasi aktivitas pesanan kosong
    expect(find.text('Belum Ada Aktivitas Pesanan'), findsOneWidget);
  });

  test('Unit test AppDataService: Pesanan baru, customer deduplikasi, dan counter', () {
    final service = AppDataService();
    expect(service.pesananAktifCount, 0);
    expect(service.customers.length, 0);

    // Tambah pesanan pertama
    service.addOrder(
      customerName: 'Siti Rahma',
      phoneNumber: '081234567890',
      orderName: 'Buket Mawar',
      address: 'Jl. Mawar No. 1',
      orderDate: DateTime(2026, 11, 10),
    );

    expect(service.orders.length, 1);
    expect(service.orders.first.status, 'Dalam Proses');
    expect(service.pesananAktifCount, 1);
    expect(service.customers.length, 1);
    expect(service.customers.first.name, 'Siti Rahma');

    // Tambah pesanan kedua dengan nomor telepon yang sama (pelanggan sama)
    service.addOrder(
      customerName: 'Siti Rahma',
      phoneNumber: '081234567890',
      orderName: 'Buket Cokelat',
      address: 'Jl. Mawar No. 1',
      orderDate: DateTime(2026, 11, 12),
    );

    expect(service.orders.length, 2);
    expect(service.pesananAktifCount, 2);
    // Data customer TIDAK boleh duplikat
    expect(service.customers.length, 1);

    // Tambah pesanan ketiga dengan pelanggan baru
    service.addOrder(
      customerName: 'Budi Santoso',
      phoneNumber: '085711223344',
      orderName: 'Buket Snack',
      address: 'Jl. Melati No. 5',
      orderDate: DateTime(2026, 11, 15),
    );

    expect(service.orders.length, 3);
    expect(service.pesananAktifCount, 3);
    expect(service.customers.length, 2);
    // Pesanan terbaru berada di urutan paling atas
    expect(service.orders.first.customerName, 'Budi Santoso');
  });

  testWidgets(
      'TransaksiPage read-only menampilkan error sesi saat belum login dan tanpa tombol tambah transaksi',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: TransaksiPage()),
    );
    await tester.pump();

    expect(find.text('Gagal Memuat Transaksi'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);
    expect(find.text('Tambah Transaksi'), findsNothing);
  });

  test('Unit test OrderModel & TransactionModel JSON mapping dari API cloud', () {
    final tx = TransactionModel.fromJson({
      'id': 5,
      'order_id': 9,
      'total_amount': '180000.00',
      'paid_amount': '0.00',
      'payment_status': 'belum_bayar',
      'order': {
        'id': 9,
        'order_code': 'ORD-20261127-ABCD',
        'customer_id': 3,
        'order_date': '2026-11-27',
        'delivery_date': '2026-11-29',
        'delivery_address': 'Jl. Anggrek No. 7',
        'total_amount': '180000.00',
        'status': 'diproses',
        'notes': 'Kartu ucapan wisuda',
        'customer': {
          'id': 3,
          'name': 'Ayu Lestari',
          'phone': '081298765432',
          'address': 'Jl. Anggrek No. 7',
        },
        'order_details': [
          {
            'id': 11,
            'product_id': null,
            'product_type': 'custom',
            'product_name': 'Buket Wisuda Mawar',
            'description': 'Warna: Pastel Pink\nKartu ucapan wisuda',
            'quantity': 1,
            'price': '180000.00',
            'subtotal': '180000.00',
          },
        ],
      },
    });

    expect(tx.id, 5);
    expect(tx.orderId, 9);
    expect(tx.totalAmount, 180000.0);
    expect(tx.order, isNotNull);
    expect(tx.order!.backendId, 9);
    expect(tx.order!.id, 'ORD-20261127-ABCD');
    expect(tx.order!.customerId, 3);
    expect(tx.order!.customerName, 'Ayu Lestari');
    expect(tx.order!.orderType, 'Custom');
    expect(tx.order!.bouquetColor, 'Pastel Pink');
    expect(tx.order!.notes, 'Kartu ucapan wisuda');
    expect(tx.order!.status, 'Perlu Diantar');
    expect(OrderModel.backendStatusFromUi('Perlu Diantar'), 'diproses');
    expect(OrderModel.backendStatusFromUi('Selesai'), 'selesai');
    expect(OrderModel.backendStatusFromUi('Dalam Proses'), 'menunggu');
    expect(AppDataService.normalizePhoneNumber('+62 812-9876-5432'), '081298765432');
  });

  test('Unit test ProductItem JSON mapping dari response API', () {
    final item = ProductItem.fromJson({
      'id': '12',
      'name': 'Buket Mawar Premium',
      'description': null,
      'price': '175000.00',
      'stock': '8',
      'image': 'rose.jpg',
      'is_active': 1,
    });

    expect(item.id, 12);
    expect(item.name, 'Buket Mawar Premium');
    expect(item.description, '');
    expect(item.price, 175000.0);
    expect(item.stock, 8);
    expect(item.image, 'rose.jpg');
    expect(item.isActive, true);

    final jsonOut = item.toJson();
    expect(jsonOut['name'], 'Buket Mawar Premium');
    expect(jsonOut['description'], isNull);
    expect(jsonOut['price'], 175000.0);
    expect(jsonOut['stock'], 8);
    expect(jsonOut['image'], 'rose.jpg');
    expect(jsonOut['is_active'], true);
  });
}
