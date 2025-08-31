// screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';
import '../services/database_helper.dart';
import '../services/prefs_service.dart';
import 'edit_expense_screen.dart'; // <-- 1. Importar a nova tela
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final dbHelper = DatabaseHelper();
  List<Expense> _expenses = [];
  double _dailyLimit = 0.0;
  String _currency = 'R\$';
  double _todayExpenses = 0.0;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  Future<void> _refreshData() async {
    final expenses = await dbHelper.getExpenses();
    final dailyLimit = await PrefsService.getDailyLimit();
    final currency = await PrefsService.getCurrency();

    final today = DateTime.now();
    final todayExpensesValue = expenses
        .where((exp) =>
            exp.date.year == today.year &&
            exp.date.month == today.month &&
            exp.date.day == today.day)
        .fold(0.0, (sum, item) => sum + item.value);

    if (mounted) {
      setState(() {
        _expenses = expenses;
        _dailyLimit = dailyLimit;
        _currency = currency;
        _todayExpenses = todayExpensesValue;
      });
    }
  }

  void _showAddExpenseDialog() {
    final descriptionController = TextEditingController();
    final valueController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Adicionar Despesa'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Descrição')),
            TextField(
                controller: valueController,
                decoration: InputDecoration(labelText: 'Valor ($_currency)'),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true)),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              final description = descriptionController.text;
              final textValue = valueController.text.replaceAll(',', '.');
              final value = double.tryParse(textValue);

              if (description.isNotEmpty && value != null && value > 0) {
                final newExpense = Expense(
                    description: description,
                    value: value,
                    date: DateTime.now());
                await dbHelper.insertExpense(newExpense);
                await _refreshData();
                if (mounted) Navigator.of(context).pop();
              }
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final balance = _dailyLimit - _todayExpenses;
    final balanceColor = balance >= 0 ? Colors.green : Colors.red;
    final currencyFormat = NumberFormat.currency(symbol: _currency);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Controle de Gastos'),
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () async {
              final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const SettingsScreen()));
              if (result == true) {
                await _refreshData();
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSummaryCard(currencyFormat, balance, balanceColor),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Histórico de Despesas',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
          ),
          Expanded(
            child: _expenses.isEmpty
                ? const Center(child: Text('Nenhuma despesa registrada.'))
                : ListView.builder(
                    itemCount: _expenses.length,
                    itemBuilder: (context, index) {
                      final expense = _expenses[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 4),
                        child: ListTile(
                          title: Text(expense.description),
                          subtitle: Text(
                              DateFormat('dd/MM/yyyy HH:mm').format(expense.date)),
                          // --- 2. LÓGICA DE EDIÇÃO (AO TOCAR NO ITEM) ---
                          onTap: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    EditExpenseScreen(expense: expense),
                              ),
                            );
                            if (result == true) {
                              await _refreshData();
                            }
                          },
                          // --- 3. BOTÃO DE EXCLUSÃO ---
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                currencyFormat.format(expense.value),
                                style: const TextStyle(
                                    color: Colors.red, fontWeight: FontWeight.bold),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.grey),
                                onPressed: () async {
                                  // Confirmação antes de deletar
                                  final confirmDelete = await showDialog<bool>(
                                    context: context,
                                    builder: (BuildContext context) => AlertDialog(
                                      title: const Text('Confirmar Exclusão'),
                                      content: const Text('Deseja realmente excluir esta despesa?'),
                                      actions: <Widget>[
                                        TextButton(
                                          onPressed: () => Navigator.of(context).pop(false),
                                          child: const Text('Cancelar'),
                                        ),
                                        TextButton(
                                          onPressed: () => Navigator.of(context).pop(true),
                                          child: const Text('Excluir'),
                                        ),
                                      ],
                                    ),
                                  );

                                  if (confirmDelete == true) {
                                    await dbHelper.deleteExpense(expense.id!);
                                    if(mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Despesa excluída!')),
                                      );
                                    }
                                    await _refreshData();
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddExpenseDialog,
        backgroundColor: Colors.teal,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildSummaryCard(
      NumberFormat currencyFormat, double balance, Color balanceColor) {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('Resumo do Dia',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Limite Diário:'),
              Text(currencyFormat.format(_dailyLimit))
            ]),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Gasto Hoje:'),
              Text(currencyFormat.format(_todayExpenses),
                  style: const TextStyle(color: Colors.red))
            ]),
            const Divider(height: 24),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Saldo:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text(currencyFormat.format(balance),
                  style:
                      TextStyle(color: balanceColor, fontWeight: FontWeight.bold))
            ]),
          ],
        ),
      ),
    );
  }
}