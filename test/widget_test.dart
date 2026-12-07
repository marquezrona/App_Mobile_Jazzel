import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app_jazzel/main.dart';
import 'package:mobile_app_jazzel/models/account.dart';
import 'package:mobile_app_jazzel/pages/dashboard.page.dart';
import 'package:mobile_app_jazzel/services/account_store.dart';
import 'package:mobile_app_jazzel/services/demo_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Login page shows authentication form', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Selamat Datang'), findsOneWidget);
    expect(find.text('Silakan login ke akun anda'), findsOneWidget);
    expect(find.textContaining('Akun demo: akes@id'), findsNothing);
    expect(find.text('Lupa Password?'), findsNothing);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(
      find.textContaining('Belum punya akun?', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('Register page keeps existing account fields', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(
      find.textContaining('Belum punya akun?', findRichText: true),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kembali ke login'), findsOneWidget);
    expect(find.text('Nama Lengkap'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Tanggal Lahir'), findsOneWidget);
    expect(find.text('Jenis Kelamin'), findsOneWidget);
    expect(find.text('Alamat'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });

  testWidgets('Successful registration welcomes the new account by name', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(
      find.textContaining('Belum punya akun?', findRichText: true),
    );
    await tester.pumpAndSettle();

    final nameField = find.byType(TextFormField).at(0);
    await tester.ensureVisible(nameField);
    await tester.enterText(nameField, 'akes');
    final emailField = find.byType(TextFormField).at(1);
    await tester.ensureVisible(emailField);
    await tester.enterText(emailField, 'akes@example.com');
    final birthDateField = find.byType(TextFormField).at(2);
    await tester.ensureVisible(birthDateField);
    await tester.tap(birthDateField);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    final genderField = find.byType(DropdownButtonFormField<String>);
    await tester.ensureVisible(genderField);
    await tester.tap(genderField);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Laki-laki').last);
    await tester.pumpAndSettle();

    final addressField = find.byType(TextFormField).at(3);
    await tester.ensureVisible(addressField);
    await tester.enterText(addressField, 'Menia');
    final passwordField = find.byType(TextFormField).at(4);
    await tester.ensureVisible(passwordField);
    await tester.enterText(passwordField, 'rahasia');
    await tester.ensureVisible(find.text('Daftar'));
    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    final banner = tester.widget<MaterialBanner>(find.byType(MaterialBanner));
    expect(
      find.text('Akun berhasil dibuat. Selamat bergabung, akes!'),
      findsOneWidget,
    );
    expect(banner.backgroundColor, const Color(0xFFE8F5E9));
  });

  testWidgets('Dashboard shows website inventory summary', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DashboardPage(
          account: Account(
            name: 'Budi',
            email: 'budi@example.com',
            password: 'rahasia',
            address: 'Menia',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Toko Jazzel'), findsOneWidget);
    expect(find.text('Dashboard Admin'), findsOneWidget);
    expect(find.text('NILAI PERSEDIAAN'), findsOneWidget);
    expect(find.text('Rp 2.910.000'), findsOneWidget);
    expect(find.text('Aktivitas Penjualan'), findsOneWidget);
    expect(find.byType(CircleAvatar), findsNothing);
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Barang'), findsOneWidget);
    expect(find.text('Transaksi'), findsOneWidget);
    expect(find.text('Stok Rendah'), findsOneWidget);
    expect(find.text('Laporan'), findsOneWidget);
  });

  testWidgets('Dashboard navigation opens the app menus', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DashboardPage(
          account: Account(
            name: 'Budi',
            email: 'budi@example.com',
            password: 'rahasia',
            address: 'Menia',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Barang'));
    await tester.pumpAndSettle();
    expect(find.text('Kelola Barang'), findsOneWidget);
    expect(find.text('Daftar Barang'), findsOneWidget);

    await tester.tap(find.byTooltip('Stok Rendah'));
    await tester.pumpAndSettle();
    expect(find.text('Daftar Barang Stok Rendah'), findsOneWidget);
    expect(
      find.text('Tidak ada barang dengan stok di bawah 10.'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Transaksi'));
    await tester.pumpAndSettle();
    expect(find.text('Transaksi Baru'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(find.text('Ringkasan Pembayaran'), findsOneWidget);

    await tester.tap(find.byTooltip('Laporan'));
    await tester.pumpAndSettle();
    expect(find.text('Laporan Penjualan'), findsOneWidget);
    await tester.ensureVisible(find.text('Pilih Pengelompokan Transaksi'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih Pengelompokan Transaksi'), findsOneWidget);
    await tester.ensureVisible(
      find.text('Belum ada transaksi pada periode ini.'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Belum ada transaksi pada periode ini.'), findsOneWidget);
  });

  testWidgets('A completed sale updates stock, dashboard, and report', (
    WidgetTester tester,
  ) async {
    const account = Account(
      name: 'Demo',
      email: 'demo@example.com',
      password: 'rahasia',
      address: 'Menia',
    );

    await tester.pumpWidget(MaterialApp(home: DashboardPage(account: account)));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Transaksi'));
    await tester.pumpAndSettle();
    final addButtons = find.byTooltip('Tambah ke keranjang');
    await tester.ensureVisible(addButtons.at(4));
    await tester.pumpAndSettle();
    await tester.tap(addButtons.at(4));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Ringkasan Pembayaran'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Uang Dibayar'),
      '8000',
    );
    await tester.ensureVisible(find.text('BAYAR & CETAK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('BAYAR & CETAK'));
    await tester.pumpAndSettle();
    expect(find.text('Transaksi Berhasil'), findsOneWidget);

    await tester.tap(find.byTooltip('Notifikasi'));
    await tester.pumpAndSettle();
    expect(find.text('Notifikasi Stok Rendah'), findsOneWidget);
    expect(find.text('Masako Ayam'), findsOneWidget);
    expect(find.text('9 stok tersisa'), findsOneWidget);
    await tester.tap(find.text('Lihat stok rendah'));
    await tester.pumpAndSettle();

    expect(find.text('Daftar Barang Stok Rendah'), findsOneWidget);
    expect(find.text('Masako Ayam'), findsOneWidget);
    expect(find.text('9 stok'), findsOneWidget);

    await tester.tap(find.byTooltip('Stok Rendah'));
    await tester.pumpAndSettle();
    expect(find.text('Masako Ayam'), findsOneWidget);
    expect(find.text('9 stok'), findsOneWidget);

    await tester.tap(find.byTooltip('Dashboard'));
    await tester.pumpAndSettle();
    expect(find.text('7 hari terakhir - Rp 8.000'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Transaksi Terbaru'),
      400,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Transaksi Terbaru'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Masako Ayam x1'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Masako Ayam x1'), findsOneWidget);

    await tester.tap(find.byTooltip('Laporan'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('1 transaksi'));
    await tester.pumpAndSettle();
    expect(find.text('1 transaksi'), findsOneWidget);
    expect(find.text('Penjualan periode ini: Rp 8.000'), findsOneWidget);

    await tester.pumpWidget(MaterialApp(home: DashboardPage(account: account)));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Stok Rendah'));
    await tester.pumpAndSettle();
    expect(find.text('Masako Ayam'), findsOneWidget);
    expect(find.text('9 stok'), findsOneWidget);
    await tester.tap(find.byTooltip('Laporan'));
    await tester.pumpAndSettle();
    expect(find.text('1 transaksi'), findsOneWidget);
    expect(find.text('Penjualan periode ini: Rp 8.000'), findsOneWidget);
  });

  testWidgets('A newly added product is kept in the local demo database', (
    WidgetTester tester,
  ) async {
    const account = Account(
      name: 'Produk Demo',
      email: 'produk@example.com',
      password: 'rahasia',
      address: 'Menia',
    );

    await tester.pumpWidget(MaterialApp(home: DashboardPage(account: account)));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Barang'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tambah Barang'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Kopi Demo');
    await tester.enterText(fields.at(2), 'KOPI-DEMO');
    await tester.enterText(fields.at(3), 'Minuman');
    await tester.enterText(fields.at(4), '2500');
    await tester.enterText(fields.at(5), '3');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Kopi Demo'), findsOneWidget);

    await tester.pumpWidget(MaterialApp(home: DashboardPage(account: account)));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Barang'));
    await tester.pumpAndSettle();
    expect(find.text('Kopi Demo'), findsOneWidget);
    expect(find.text('7 barang'), findsOneWidget);
  });

  test('Registered account persists and duplicate email is rejected', () async {
    const account = Account(
      name: 'Budi',
      email: 'budi@example.com',
      password: 'rahasia',
      address: 'Kupang',
    );

    await AccountStore.register(account);
    final storedAccount = await AccountStore.login(
      'budi@example.com',
      'rahasia',
    );

    expect(storedAccount?.name, 'Budi');
    expect(await AccountStore.login('budi@example.com', 'salah'), isNull);
    await expectLater(
      AccountStore.register(account),
      throwsA(isA<DuplicateAccountException>()),
    );
  });

  test('Demo credentials can log in without registering first', () async {
    final demoAccount = await AccountStore.login('akes@id', '1234567');

    expect(demoAccount?.name, 'Akun Demo');
    expect(await AccountStore.login('akes@id', 'wrong-password'), isNull);
  });
}
