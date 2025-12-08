import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mywallet/providers/transaction_provider.dart';
import 'package:mywallet/widgets/balance_card.dart';
import 'package:mywallet/widgets/transaction_card.dart';
import 'package:mywallet/screens/add_transaction_screen.dart';
import 'package:mywallet/utils/constants.dart';
import 'package:mywallet/models/transaction.dart'; // <-- TAMBAHKAN INI!

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Load data ketika screen pertama kali dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<TransactionProvider>(context, listen: false);
      provider.initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MyWallet'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              final provider = Provider.of<TransactionProvider>(context, listen: false);
              provider.loadTransactions();
            },
          ),
        ],
      ),
      body: Consumer<TransactionProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              await provider.loadTransactions();
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome Text
                  const Text(
                    'Selamat Datang!',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Kelola keuangan Anda dengan mudah',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Balance Card
                  BalanceCard(
                    balance: provider.balance,
                    income: provider.totalIncome,
                    expense: provider.totalExpense,
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Quick Stats Row
                  _buildQuickStats(provider),
                  
                  const SizedBox(height: 20),
                  
                  // Recent Transactions Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Transaksi Terbaru',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          // Navigate ke history screen
                        },
                        child: const Text('Lihat Semua'),
                      ),
                    ],
                  ),
                  
                  // Transactions List
                  if (provider.transactions.isEmpty)
                    _buildEmptyState()
                  else
                    _buildTransactionList(provider),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddTransactionScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildQuickStats(TransactionProvider provider) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            title: 'Hari Ini',
            value: _calculateTodayTotal(provider),
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            title: 'Minggu Ini',
            value: _calculateWeekTotal(provider),
            color: AppColors.success,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            title: 'Bulan Ini',
            value: _calculateMonthTotal(provider),
            color: AppColors.warning,
          ),
        ),
      ],
    );
  }

  String _calculateTodayTotal(TransactionProvider provider) {
    DateTime today = DateTime.now();
    double total = 0;
    
    for (var transaction in provider.transactions) {
      if (transaction.date.year == today.year &&
          transaction.date.month == today.month &&
          transaction.date.day == today.day) {
        total += transaction.type == TransactionType.expense
            ? -transaction.amount
            : transaction.amount;
      }
    }
    
    return 'Rp ${total.toStringAsFixed(0)}';
  }

  String _calculateWeekTotal(TransactionProvider provider) {
    DateTime now = DateTime.now();
    DateTime weekStart = now.subtract(Duration(days: now.weekday - 1));
    double total = 0;
    
    for (var transaction in provider.transactions) {
      if (transaction.date.isAfter(weekStart.subtract(const Duration(days: 1)))) {
        total += transaction.type == TransactionType.expense
            ? -transaction.amount
            : transaction.amount;
      }
    }
    
    return 'Rp ${total.toStringAsFixed(0)}';
  }

  String _calculateMonthTotal(TransactionProvider provider) {
    DateTime now = DateTime.now();
    double total = 0;
    
    for (var transaction in provider.transactions) {
      if (transaction.date.year == now.year &&
          transaction.date.month == now.month) {
        total += transaction.type == TransactionType.expense
            ? -transaction.amount
            : transaction.amount;
      }
    }
    
    return 'Rp ${total.toStringAsFixed(0)}';
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Icon(
            Icons.money_off,
            size: 60,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 20),
          const Text(
            'Belum ada transaksi',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Tambahkan transaksi pertama Anda!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionList(TransactionProvider provider) {
    // Ambil 5 transaksi terbaru
    final recentTransactions = provider.transactions.take(5).toList();
    
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: recentTransactions.length,
      itemBuilder: (context, index) {
        final transaction = recentTransactions[index];
        return TransactionCard(
          transaction: transaction,
          onDelete: () {
            if (transaction.id != null) {
              provider.deleteTransaction(transaction.id!);
            }
          },
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}