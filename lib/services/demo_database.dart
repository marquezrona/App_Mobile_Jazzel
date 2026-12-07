import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/account.dart';
import '../models/demo_product.dart';
import '../models/demo_transaction.dart';

class DemoStoreSnapshot {
  const DemoStoreSnapshot({required this.products, required this.transactions});

  final List<DemoProduct> products;
  final List<DemoTransaction> transactions;
}

class DuplicateAccountException implements Exception {
  const DuplicateAccountException();

  @override
  String toString() => 'Email sudah terdaftar';
}

class DemoDatabase {
  DemoDatabase._();

  static const String _storageKey = 'jazzel_demo_database_v1';
  static const Account _demoAccount = Account(
    name: 'Akun Demo',
    email: 'akes@id',
    password: '1234567',
    address: 'Toko Demo Jazzel',
  );

  static Future<void> registerAccount(Account account) async {
    final database = await _readDatabase();
    await _ensureDemoAccount(database);
    final accounts = database['accounts'] as List<dynamic>;
    final email = account.email.trim().toLowerCase();
    final alreadyRegistered = accounts.any(
      (entry) =>
          (entry as Map<String, dynamic>)['email']
              .toString()
              .trim()
              .toLowerCase() ==
          email,
    );
    if (alreadyRegistered) throw const DuplicateAccountException();

    accounts.add(account.toJson());
    await _writeDatabase(database);
  }

  static Future<Account?> login(String email, String password) async {
    final database = await _readDatabase();
    await _ensureDemoAccount(database);
    final normalizedEmail = email.trim().toLowerCase();
    for (final entry in database['accounts'] as List<dynamic>) {
      final account = Account.fromJson(Map<String, dynamic>.from(entry as Map));
      if (account.email.trim().toLowerCase() == normalizedEmail &&
          account.password == password) {
        return account;
      }
    }
    return null;
  }

  static Future<void> _ensureDemoAccount(Map<String, dynamic> database) async {
    final accounts = database['accounts'] as List<dynamic>;
    final hasDemoAccount = accounts.any(
      (entry) =>
          (entry as Map<String, dynamic>)['email']
              .toString()
              .trim()
              .toLowerCase() ==
          _demoAccount.email,
    );
    if (hasDemoAccount) return;

    accounts.add(_demoAccount.toJson());
    await _writeDatabase(database);
  }

  static Future<DemoStoreSnapshot> loadStore({
    required String accountEmail,
    required List<DemoProduct> initialProducts,
  }) async {
    final database = await _readDatabase();
    final stores = Map<String, dynamic>.from(database['stores'] as Map);
    final key = _accountKey(accountEmail);
    final store = Map<String, dynamic>.from(
      stores[key] as Map? ?? <String, dynamic>{},
    );

    var changed = false;
    if (!store.containsKey('products')) {
      store['products'] = initialProducts
          .map((product) => product.toJson())
          .toList();
      changed = true;
    }
    if (!store.containsKey('transactions')) {
      store['transactions'] = <Map<String, Object>>[];
      changed = true;
    }
    if (changed) {
      stores[key] = store;
      database['stores'] = stores;
      await _writeDatabase(database);
    }

    return DemoStoreSnapshot(
      products: (store['products'] as List<dynamic>)
          .map(
            (product) =>
                DemoProduct.fromJson(Map<String, dynamic>.from(product as Map)),
          )
          .toList(),
      transactions: (store['transactions'] as List<dynamic>)
          .map(
            (transaction) => DemoTransaction.fromJson(
              Map<String, dynamic>.from(transaction as Map),
            ),
          )
          .toList(),
    );
  }

  static Future<void> saveStore({
    required String accountEmail,
    required List<DemoProduct> products,
    required List<DemoTransaction> transactions,
  }) async {
    final database = await _readDatabase();
    final stores = Map<String, dynamic>.from(database['stores'] as Map);
    stores[_accountKey(accountEmail)] = {
      'products': products.map((product) => product.toJson()).toList(),
      'transactions': transactions
          .map((transaction) => transaction.toJson())
          .toList(),
    };
    database['stores'] = stores;
    await _writeDatabase(database);
  }

  static Future<Map<String, dynamic>> _readDatabase() async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getString(_storageKey);
    if (stored == null) {
      return {'accounts': <dynamic>[], 'stores': <String, dynamic>{}};
    }

    final decoded = jsonDecode(stored);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Data demo lokal tidak valid');
    }
    decoded.putIfAbsent('accounts', () => <dynamic>[]);
    decoded.putIfAbsent('stores', () => <String, dynamic>{});
    return decoded;
  }

  static Future<void> _writeDatabase(Map<String, dynamic> database) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _storageKey,
      jsonEncode(database),
    );
    if (!saved) throw Exception('Data demo lokal gagal disimpan');
  }

  static String _accountKey(String email) => email.trim().toLowerCase();
}
