//import 'package:flutter/material.dart';
//import 'package:intl/intl.dart';
//import '../Models/User.dart';

//class TransactionDetailScreen extends StatelessWidget {
//  final TransactionModel tx;
//  const TransactionDetailScreen({super.key, required this.tx});

//  @override
//  Widget build(BuildContext context) {
//    final isOutgoing = !(tx.from.contains('External') || tx.from == tx.to);
//    final sign = isOutgoing ? '-' : '+';
//    final color = isOutgoing ? Colors.red : Colors.green;

//    return Scaffold(
//      appBar: AppBar(
//        title: const Text('Transaction Details'),
//        backgroundColor: Colors.indigo,
//      ),
//      body: Padding(
//        padding: const EdgeInsets.all(20),
//        child: Card(
//          shape:
//              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//          elevation: 4,
//          child: Padding(
//            padding: const EdgeInsets.all(24),
//            child: Column(
//              crossAxisAlignment: CrossAxisAlignment.start,
//              children: [
//                Center(
//                  child: Column(
//                    children: [
//                      Icon(Icons.swap_horiz, color: color, size: 40),
//                      const SizedBox(height: 10),
//                      Text(
//                        '$sign${_formatCurrency(tx.amount)}',
//                        style: TextStyle(
//                          fontSize: 28,
//                          color: color,
//                          fontWeight: FontWeight.bold,
//                        ),
//                      ),
//                      const SizedBox(height: 6),
//                      Text(
//                        DateFormat.yMMMMd().add_jm().format(tx.date),
//                        style:
//                            const TextStyle(color: Colors.grey, fontSize: 14),
//                      ),
//                    ],
//                  ),
//                ),
//                const Divider(height: 40),
//                _detailRow('From', tx.from),
//                _detailRow('To', tx.to),
//                _detailRow('Note', tx.note.isEmpty ? '—' : tx.note),
//                _detailRow('Transaction ID', tx.id),
//                _detailRow('Status', tx.status ?? 'Completed'),
//                const SizedBox(height: 20),
//                Center(
//                  child: ElevatedButton.icon(
//                    onPressed: () => Navigator.pop(context),
//                    icon: const Icon(Icons.arrow_back),
//                    label: const Text('Back to Home'),
//                    style: ElevatedButton.styleFrom(
//                      backgroundColor: Colors.indigo,
//                      shape: const StadiumBorder(),
//                      padding: const EdgeInsets.symmetric(
//                          horizontal: 24, vertical: 12),
//                    ),
//                  ),
//                )
//              ],
//            ),
//          ),
//        ),
//      ),
//    );
//  }

//  Widget _detailRow(String label, String value) {
//    return Padding(
//      padding: const EdgeInsets.symmetric(vertical: 8),
//      child: Row(
//        children: [
//          Expanded(
//            flex: 2,
//            child: Text(label,
//                style: const TextStyle(
//                    color: Colors.grey, fontWeight: FontWeight.w500)),
//          ),
//          Expanded(
//            flex: 3,
//            child: Text(value,
//                textAlign: TextAlign.right,
//                style:
//                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
//          ),
//        ],
//      ),
//    );
//  }
//}

//String _formatCurrency(double value) {
//  final f = NumberFormat.currency(locale: 'en_US', symbol: '\$');
//  return f.format(value);
//}
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../Models/User.dart';

class TransactionDetailScreen extends StatelessWidget {
  final TransactionModel tx;
  const TransactionDetailScreen({super.key, required this.tx});

  @override
  Widget build(BuildContext context) {
    final sign = (tx.from.contains('External')) ? '+' : (tx.from == tx.to ? '' : '-');
    return Scaffold(
      appBar: AppBar(title: const Text('Transaction Details')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: sign == '-' ? Colors.red[50] : Colors.green[50],
                  child: Icon(Icons.swap_horiz,
                      color: sign == '-' ? Colors.red : Colors.green),
                ),
                const SizedBox(width: 12),
                Text(
                  '$sign${_formatCurrency(tx.amount)}',
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: sign == '-' ? Colors.red : Colors.green),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _detailRow('From:', tx.from),
            _detailRow('To:', tx.to),
            _detailRow('Date:', DateFormat.yMMMd().add_jm().format(tx.date)),
            if (tx.note.isNotEmpty) _detailRow('Note:', tx.note),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 80, child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  String _formatCurrency(double value) {
    final f = NumberFormat.currency(locale: 'en_US', symbol: '\$');
    return f.format(value);
  }
}

