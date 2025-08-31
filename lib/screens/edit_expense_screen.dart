// screens/edit_expense_screen.dart

import 'package:flutter/material.dart';
import '../models/expense.dart';
import '../services/database_helper.dart';

class EditExpenseScreen extends StatefulWidget {
  final Expense expense;

  const EditExpenseScreen({super.key, required this.expense});

  @override
  _EditExpenseScreenState createState() => _EditExpenseScreenState();
}

class _EditExpenseScreenState extends State<EditExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _descriptionController;
  late TextEditingController _valueController;
  final dbHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController(text: widget.expense.description);
    _valueController = TextEditingController(text: widget.expense.value.toStringAsFixed(2));
  }

  Future<void> _saveExpense() async {
    if (_formKey.currentState!.validate()) {
      final textValue = _valueController.text.replaceAll(',', '.');
      final value = double.tryParse(textValue);

      if (value != null) {
        final updatedExpense = Expense(
          id: widget.expense.id, // Mantém o ID original!
          description: _descriptionController.text,
          value: value,
          date: widget.expense.date, // Mantém a data original
        );
        await dbHelper.updateExpense(updatedExpense);
        if (mounted) {
          Navigator.of(context).pop(true); // Retorna 'true' para indicar que houve mudança
        }
      }
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _valueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Despesa'),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Descrição'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, insira uma descrição.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _valueController,
                decoration: const InputDecoration(labelText: 'Valor'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || double.tryParse(value.replaceAll(',', '.')) == null) {
                    return 'Por favor, insira um valor válido.';
                  }
                  return null;
                },
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: _saveExpense,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('Salvar Alterações', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}