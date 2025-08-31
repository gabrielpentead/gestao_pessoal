// screens/settings_screen.dart

import 'package:flutter/material.dart';
import '../services/prefs_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _limitController;
  String _selectedCurrency = 'R\$';
  final List<String> _currencies = ['R\$', '€', '\$'];

  @override
  void initState() {
    super.initState();
    _limitController = TextEditingController();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final currency = await PrefsService.getCurrency();
    final limit = await PrefsService.getDailyLimit();
    if (mounted) {
      setState(() {
        _selectedCurrency = currency;
        _limitController.text = limit.toStringAsFixed(2).replaceAll('.', ',');
      });
    }
  }

  Future<void> _savePreferences() async {
    final textValue = _limitController.text.replaceAll(',', '.');
    final limit = double.tryParse(textValue) ?? 0.0;
    await PrefsService.saveSettings(_selectedCurrency, limit);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Configurações salvas com sucesso!')),
      );
      Navigator.of(context).pop(true);
    }
  }

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurações'),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Moeda Padrão',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedCurrency,
              items: _currencies
                  .map((currency) =>
                      DropdownMenuItem(value: currency, child: Text(currency)))
                  .toList(),
              onChanged: (newValue) {
                if (newValue != null) {
                  setState(() => _selectedCurrency = newValue);
                }
              },
              decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12)),
            ),
            const SizedBox(height: 24),
            const Text('Limite Diário de Gastos',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _limitController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  prefixText: '$_selectedCurrency '),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _savePreferences,
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))),
                child: const Text('Salvar',
                    style: TextStyle(color: Colors.white, fontSize: 18)),
              ),
            )
          ],
        ),
      ),
    );
  }
}