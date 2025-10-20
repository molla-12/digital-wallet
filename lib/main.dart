import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'Models/User.dart';
import 'Providers/AuthProvider.dart';
import 'Providers/WalletProvider.dart';
import 'Repositories/MockApiService.dart';
import 'view/LoginScreen.dart';
import 'view/ServicesScreen.dart';
import 'view/TransferScreen.dart';
import 'view/TransactionDetailScreen.dart';

// --------------------------- App UI ---------------------------------
void main() {
  WidgetsFlutterBinding.ensureInitialized(); // important for iOS
  final api = MockApiService();
  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => AuthProvider(api)),
      ChangeNotifierProvider(create: (_) => WalletProvider(api)),
    ],
    child: const MyApp(),
  ));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AEMFI Wallet',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        scaffoldBackgroundColor: const Color(0xFFF6F8FF),
      ),
      home: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          if (auth.user == null) return const LoginScreen();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            context.read<WalletProvider>().refresh(auth.user!.token);
          });
          return const MainScreen();
        },
      ),
    );
  }
}

// --------------------------- Main with Bottom Nav ---------------------------
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;

  final _pages = [
    const HomeScreen(),
    const TransferScreen(),
    const ServicesScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        selectedItemColor: Colors.indigo,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined), label: "Home"),
          BottomNavigationBarItem(
              icon: Icon(Icons.send_outlined), label: "Pay"),
          BottomNavigationBarItem(
              icon: Icon(Icons.grid_view), label: "Services"),
        ],
      ),
    );
  }
}

// --------------------------- Home Screen ---------------------------
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final wallet = context.watch<WalletProvider>();
    final user = auth.user!;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async => wallet.refresh(user.token),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF283593), Color(0xFF5C6BC0)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                padding: const EdgeInsets.only(
                    top: 60, left: 20, right: 20, bottom: 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back, ${user.name} 👋',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 16),
                    BalanceCard(account: wallet.account),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Recent activity',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600)),
                    TextButton(
                      onPressed: () {},
                      child: const Text('See all'),
                    ),
                  ],
                ),
              ),

              if (wallet.loading)
                const Center(child: CircularProgressIndicator())
              else if (wallet.error != null)
                Center(child: Text('Error: ${wallet.error}'))
              else if (wallet.transactions.isEmpty)
                const Center(child: Text('No transactions yet.'))
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: wallet.transactions.length,
                    itemBuilder: (context, idx) {
                      final tx = wallet.transactions[idx];
                      return TransactionTile(tx: tx);
                    },
                  ),
                ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

// --------------------------- Widgets -------------------------------
class BalanceCard extends StatelessWidget {
  final Account? account;
  const BalanceCard({super.key, this.account});

  @override
  Widget build(BuildContext context) {
    final balance = account?.balance ?? 0.0;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 6,
              offset: const Offset(0, 3))
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Available balance',
                    style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 6),
                Text(
                  _formatCurrency(balance),
                  style: const TextStyle(
                      fontSize: 26, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text('Main wallet • ${account?.accountNumber ?? '—'}',
                    style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add),
            label: const Text('Top up'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
            ),
          )
        ],
      ),
    );
  }
}

class TransactionTile extends StatelessWidget {
  final TransactionModel tx;
  const TransactionTile({super.key, required this.tx});

  @override
  Widget build(BuildContext context) {
    final sign =
        (tx.from.contains('External')) ? '+' : (tx.from == tx.to ? '' : '-');

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TransactionDetailScreen(tx: tx),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: sign == '-' ? Colors.red[50] : Colors.green[50],
            child: Icon(Icons.swap_horiz,
                color: sign == '-' ? Colors.red : Colors.green),
          ),
          title: Text(tx.note.isEmpty ? tx.to : tx.note),
          subtitle: Text(DateFormat.yMMMd().add_jm().format(tx.date)),
          trailing: Text(
            '$sign${_formatCurrency(tx.amount)}',
            style: TextStyle(
                color: sign == '-' ? Colors.red : Colors.green,
                fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  String _formatCurrency(double value) {
    final f = NumberFormat.currency(locale: 'en_US', symbol: '\$');
    return f.format(value);
  }
}

//class TransactionTile extends StatelessWidget {
//  final TransactionModel tx;
//  const TransactionTile({super.key, required this.tx});

//  @override
//  Widget build(BuildContext context) {
//    final sign =
//        (tx.from.contains('External')) ? '+' : (tx.from == tx.to ? '' : '-');

//    return InkWell(
//      borderRadius: BorderRadius.circular(12),
//      //onTap: () {
//      //  Navigator.push(
//      //    context,
//      //    MaterialPageRoute(
//      //      builder: (_) => TransactionDetailScreen(tx: tx),
//      //    ),
//      //  );
//      //},
//      child: Card(
//        margin: const EdgeInsets.symmetric(vertical: 6),
//        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//        child: ListTile(
//          leading: CircleAvatar(
//            backgroundColor: sign == '-' ? Colors.red[50] : Colors.green[50],
//            child: Icon(Icons.swap_horiz,
//                color: sign == '-' ? Colors.red : Colors.green),
//          ),
//          title: Text(tx.note.isEmpty ? tx.to : tx.note),
//          subtitle: Text(DateFormat.yMMMd().add_jm().format(tx.date)),
//          trailing: Text(
//            '$sign${_formatCurrency(tx.amount)}',
//            style: TextStyle(
//                color: sign == '-' ? Colors.red : Colors.green,
//                fontWeight: FontWeight.bold),
//          ),
//        ),
//      ),
//    );
//  }
//}

String _formatCurrency(double value) {
  final f = NumberFormat.currency(locale: 'en_US', symbol: '\$');
  return f.format(value);
}
