import '../models/account.dart';
import 'demo_database.dart';

class AccountStore {
  AccountStore._();

  static Future<void> register(Account account) =>
      DemoDatabase.registerAccount(account);

  static Future<Account?> login(String email, String password) =>
      DemoDatabase.login(email, password);
}
