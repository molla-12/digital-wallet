// --------------------------- Services Screen ---------------------------
import 'package:flutter/material.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = [
      {'icon': Icons.phone_android, 'title': 'Mobile Recharge'},
      {'icon': Icons.lightbulb_outline, 'title': 'Electricity Bill'},
      {'icon': Icons.wifi, 'title': 'Internet'},
      {'icon': Icons.account_balance, 'title': 'Bank Transfer'},
      {'icon': Icons.credit_card, 'title': 'Card Payment'},
      {'icon': Icons.water_drop_outlined, 'title': 'Water Bill'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Services'),
        centerTitle: true,
        backgroundColor: const Color(0xFF3949AB),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
        ),
        itemCount: services.length,
        itemBuilder: (context, i) {
          final s = services[i];
          return Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: 5,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {},
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(s['icon'] as IconData, size: 40, color: Colors.indigo),
                  const SizedBox(height: 10),
                  Text(s['title'] as String,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
