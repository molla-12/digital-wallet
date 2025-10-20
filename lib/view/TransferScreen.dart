import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../Providers/AuthProvider.dart';
import '../Providers/WalletProvider.dart';
import '../main.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  _TransferScreenState createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final _toCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _confirming = false;

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final wallet = context.watch<WalletProvider>();
    final balance = wallet.account?.balance ?? 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Send Money'),
        elevation: 0,
        backgroundColor: const Color(0xFF283593),
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF283593), Color(0xFF5C6BC0)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18)),
              elevation: 12,
              margin: const EdgeInsets.only(top: 20),
              child: Padding(
                padding: const EdgeInsets.all(22.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const Text(
                        'Transfer Funds',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your balance: ${_formatCurrency(balance)}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _toCtrl,
                        decoration: InputDecoration(
                          labelText: 'Recipient Account',
                          prefixIcon: const Icon(Icons.account_circle),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          filled: true,
                          fillColor: Colors.grey[100],
                        ),
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'Enter recipient ID'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _amountCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Amount',
                          prefixIcon: const Icon(Icons.attach_money),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          filled: true,
                          fillColor: Colors.grey[100],
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Enter amount';
                          final amount = double.tryParse(v);
                          if (amount == null) return 'Invalid amount';
                          if (amount <= 0) return 'Must be greater than 0';
                          if (amount > balance) return 'Insufficient funds';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _noteCtrl,
                        decoration: InputDecoration(
                          labelText: 'Note (optional)',
                          prefixIcon: const Icon(Icons.edit_note),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          filled: true,
                          fillColor: Colors.grey[100],
                        ),
                      ),
                      const SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.send_rounded),
                          label: Text(
                            wallet.loading
                                ? 'Processing...'
                                : _confirming
                                    ? 'Confirming...'
                                    : 'Send Payment',
                            style: const TextStyle(fontSize: 16),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3949AB),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: wallet.loading
                              ? null
                              : () async {
                                  if (!_formKey.currentState!.validate()) {
                                    return;
                                  }

                                  setState(() => _confirming = true);
                                  await Future.delayed(const Duration(
                                      seconds: 1)); // simulate delay
                                  setState(() => _confirming = false);

                                  final to = _toCtrl.text.trim();
                                  final amount =
                                      double.parse(_amountCtrl.text.trim());
                                  final note = _noteCtrl.text.trim();

                                  final tx = await wallet.sendTransfer(
                                    token: auth.user!.token,
                                    toAccount: to,
                                    amount: amount,
                                    note: note,
                                  );

                                  if (tx != null) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        backgroundColor: Colors.green[600],
                                        content: Text(
                                          '✅ Transfer of ${_formatCurrency(amount)} sent to $to successfully!',
                                        ),
                                      ),
                                    );
                                    await wallet.refresh(auth.user!.token);
                                    // ignore: use_build_context_synchronously
                                    // After transfer, navigate cleanly to Home
                                    Navigator.of(context).pushAndRemoveUntil(
                                      MaterialPageRoute(
                                          builder: (_) => const MyApp()),
                                      (route) => false,
                                    );
                                  } else if (wallet.error != null) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        backgroundColor: Colors.red[600],
                                        content: Text(wallet.error!),
                                      ),
                                    );
                                  }
                                },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _formatCurrency(double value) {
  final f = NumberFormat.currency(locale: 'en_US', symbol: '\$');
  return f.format(value);
}
