import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../db/database_helper.dart';
import '../models/transaction_entry.dart';
import '../services/nlp_classifier.dart';

class AddEntryScreen extends StatefulWidget {
  const AddEntryScreen({super.key});

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  final _textController = TextEditingController();
  final _amountController = TextEditingController();
  String _type = 'expense';
  String _category = 'прочее';
  DateTime _date = DateTime.now();
  final _clf = NlpClassifier();

  late stt.SpeechToText _speech;
  bool _speechAvailable = false;
  bool _listening = false;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _initSpeech();
  }

  Future<void> _initSpeech() async {
    _speechAvailable = await _speech.initialize(
      onStatus: (s) {},
      onError: (e) {},
      debugLogging: false,
    );
    setState(() {});
  }

  void _startListen() async {
    if (!_speechAvailable) return;
    setState(() => _listening = true);
    await _speech.listen(
      localeId: 'ru_RU',
      onResult: (res) {
        setState(() {
          _textController.text = res.recognizedWords;
        });
        _applyNlp();
      },
    );
  }

  void _stopListen() async {
    await _speech.stop();
    setState(() => _listening = false);
  }

  void _applyNlp() {
    final res = _clf.parseFreeformText(_textController.text);
    if (res.amount != null) _amountController.text = res.amount.toString();
    if (res.type != null) _type = res.type!;
    if (res.category != null) _category = res.category!;
    setState(() {});
  }

  Future<void> _save() async {
    final amount = int.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Укажите корректную сумму')),
      );
      return;
    }
    final entry = TransactionEntry(
      date: _date,
      type: _type,
      category: _category,
      amount: amount,
      description: _textController.text.isEmpty ? 'Без описания' : _textController.text,
    );
    await DatabaseHelper.instance.insertEntry(entry);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('dd.MM.yyyy HH:mm');
    return Scaffold(
      appBar: AppBar(title: const Text('Добавить запись')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _textController,
              minLines: 2,
              maxLines: 5,
              decoration: InputDecoration(
                labelText: 'Опишите трату/доход (текст или голос)',
                suffixIcon: IconButton(
                  icon: Icon(_listening ? Icons.mic_off : Icons.mic),
                  onPressed: _listening ? _stopListen : _startListen,
                ),
              ),
              onChanged: (_) => _applyNlp(),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Сумма, ₽'),
                  ),
                ),
                const SizedBox(width: 12),
                DropdownButton<String>(
                  value: _type,
                  items: const [
                    DropdownMenuItem(value: 'expense', child: Text('Расход')),
                    DropdownMenuItem(value: 'income', child: Text('Доход')),
                  ],
                  onChanged: (v) => setState(() => _type = v!),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Категория: $_category'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final c in [
                  'продукты','транспорт','кафе/рестораны','жильё','коммуналка','здоровье','развлечения','одежда','подарки','образование','прочее',
                  'зарплата','фриланс/подработка','премия/бонус','продажа','возврат'
                ])
                  ChoiceChip(
                    label: Text(c),
                    selected: _category == c,
                    onSelected: (_) => setState(() => _category = c),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Дата и время'),
              subtitle: Text(df.format(_date)),
              trailing: IconButton(
                icon: const Icon(Icons.calendar_today),
                onPressed: () async {
                  final d = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                    initialDate: _date,
                  );
                  if (d != null) {
                    final t = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(_date),
                    );
                    setState(() {
                      _date = DateTime(
                        d.year, d.month, d.day,
                        t?.hour ?? _date.hour,
                        t?.minute ?? _date.minute,
                      );
                    });
                  }
                },
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.save),
                label: const Text('Сохранить'),
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
