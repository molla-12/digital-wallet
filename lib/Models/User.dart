// --------------------------- Models ---------------------------------
class User {
  final String id;
  final String name;
  final String token;
  User({required this.id, required this.name, required this.token});
}

class Account {
  final String accountNumber;
  double balance;
  Account({required this.accountNumber, required this.balance});
}

class TransactionModel {
  final String id;
  final String from;
  final String to;
  final double amount;
  final DateTime date;
  final String note;


  TransactionModel({
    required this.id,
    required this.from,
    required this.to,
    required this.amount,
    required this.date,
    this.note = '',
  });

  get status => null;
}