import 'package:flutter/material.dart';
import 'package:mywallet/models/transaction.dart';  // Ubah ini
import 'package:mywallet/utils/database_helper.dart';  // Ubah ini

class TransactionProvider with ChangeNotifier {
  List<Transaction> _transactions = [];
  double _totalIncome = 0;
  double _totalExpense = 0;
  double _balance = 0;
  bool _isLoading = false;

  List<Transaction> get transactions => _transactions;
  double get totalIncome => _totalIncome;
  double get totalExpense => _totalExpense;
  double get balance => _balance;
  bool get isLoading => _isLoading;

  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Load semua transaksi dari database
  Future<void> loadTransactions() async {
    _isLoading = true;
    notifyListeners();

    try {
      List<Transaction> loadedTransactions = await _dbHelper.getAllTransactions();
      _transactions = loadedTransactions;
      _calculateTotals();
    } catch (e) {
      // ignore: avoid_print
      print('Error loading transactions: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Tambah transaksi baru
  Future<void> addTransaction(Transaction transaction) async {
    try {
      await _dbHelper.insertTransaction(transaction);
      await loadTransactions(); // Reload data
    } catch (e) {
      // ignore: avoid_print
      print('Error adding transaction: $e');
      rethrow;
    }
  }

  // Update transaksi
  Future<void> updateTransaction(Transaction transaction) async {
    try {
      if (transaction.id != null) {
        await _dbHelper.updateTransaction(transaction);
        await loadTransactions();
      }
    } catch (e) {
      // ignore: avoid_print
      print('Error updating transaction: $e');
      rethrow;
    }
  }

  // Hapus transaksi
  Future<void> deleteTransaction(int id) async {
    try {
      await _dbHelper.deleteTransaction(id);
      await loadTransactions();
    } catch (e) {
      // ignore: avoid_print
      print('Error deleting transaction: $e');
      rethrow;
    }
  }

  // Filter transaksi berdasarkan bulan
  List<Transaction> getTransactionsByMonth(int month, int year) {
    return _transactions.where((transaction) {
      return transaction.date.month == month && 
             transaction.date.year == year;
    }).toList();
  }

  // Get expenses by category untuk chart
  Map<String, double> getExpensesByCategory() {
    Map<String, double> categoryTotals = {};
    
    for (var transaction in _transactions) {
      if (transaction.type == TransactionType.expense) {
        String category = transaction.category;
        double amount = transaction.amount;
        
        categoryTotals.update(
          category,
          (value) => value + amount,
          ifAbsent: () => amount,
        );
      }
    }
    
    return categoryTotals;
  }

  // Calculate totals
  void _calculateTotals() {
    _totalIncome = 0;
    _totalExpense = 0;
    
    for (var transaction in _transactions) {
      if (transaction.type == TransactionType.income) {
        _totalIncome += transaction.amount;
      } else {
        _totalExpense += transaction.amount;
      }
    }
    
    _balance = _totalIncome - _totalExpense;
  }

  // Clear semua data (untuk testing)
  Future<void> clearAllData() async {
    await _dbHelper.clearAllData();
    _transactions.clear();
    _totalIncome = 0;
    _totalExpense = 0;
    _balance = 0;
    notifyListeners();
  }

  // Initialize provider
  Future<void> initialize() async {
    await loadTransactions();
  }
}