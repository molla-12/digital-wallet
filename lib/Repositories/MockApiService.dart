// --------------------------- Mock API Service -----------------------
import '../Models/User.dart';

class MockApiService {
  // In-memory fake database
  User? _user;
  late Account _account;
  final List<TransactionModel> _transactions = [];

  MockApiService() {
    // initialize with demo data
    _account = Account(accountNumber: 'WALLET-001-234', balance: 1250.75);
    _transactions.addAll([
      TransactionModel(
        id: 'tx1',
        from: 'External',
        to: _account.accountNumber,
        amount: 500.00,
        date: DateTime.now().subtract(Duration(days: 3)),
        note: 'Salary top-up',
      ),
      TransactionModel(
        id: 'tx2',
        from: _account.accountNumber,
        to: 'WALLET-009-111',
        amount: 30.50,
        date: DateTime.now().subtract(Duration(days: 2)),
        note: 'Lunch',
      ),
      TransactionModel(
        id: 'tx3',
        from: 'External',
        to: _account.accountNumber,
        amount: 100.25,
        date: DateTime.now().subtract(Duration(days: 1)),
        note: 'Gift',
      ),
    ]);
  }

  // Simulate network delay
  Future<T> _delay<T>(T result, [int ms = 700]) async {
    await Future.delayed(Duration(milliseconds: ms));
    return result;
  }

  Future<User> login(String username, String password) async {
    // accept any username/password for demo
    _user = User(id: 'user_1', name: username, token: 'demo-token-123');
    return _delay(_user!, 800);
  }

  Future<Account> getAccount(String token) async {
    // return account if token ok
    if (token != 'demo-token-123') throw Exception('Unauthorized');
    return _delay(_account, 500);
  }

  Future<List<TransactionModel>> getTransactions(String token) async {
    if (token != 'demo-token-123') throw Exception('Unauthorized');
    // return sorted by date desc
    final sorted = List<TransactionModel>.from(_transactions)
      ..sort((a, b) => b.date.compareTo(a.date));
    return _delay(sorted, 600);
  }

  Future<TransactionModel> transfer({
    required String token,
    required String toAccount,
    required double amount,
    String note = '',
  }) async {
    if (token != 'demo-token-123') throw Exception('Unauthorized');
    if (amount <= 0) throw Exception('Invalid amount');
    if (amount > _account.balance) throw Exception('Insufficient funds');

    // simulate processing
    await Future.delayed(Duration(milliseconds: 900));
    // deduct
    _account.balance -= amount;
    final tx = TransactionModel(
      id: 'tx${_transactions.length + 1}',
      from: _account.accountNumber,
      to: toAccount,
      amount: amount,
      date: DateTime.now(),
      note: note,
    );
    _transactions.add(tx);
    return tx;
  }
}
