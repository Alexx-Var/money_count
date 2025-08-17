import 'dart:math';

class NlpResult {
  final int? amount;
  final String? type; // 'income' | 'expense'
  final String? category;
  final String cleanedText;
  NlpResult({this.amount, this.type, this.category, required this.cleanedText});
}

class NlpClassifier {
  /// Извлекает сумму, тип и категорию из свободного текста на русском.
  /// Пример: "я был в магазине и потратил 200 рублей на продукты"
  NlpResult parseFreeformText(String input) {
    final text = input.toLowerCase().trim();

    final int? amount = _extractAmount(text);
    final String? type = _inferType(text);
    final String? category = _inferCategory(text, type);

    return NlpResult(
      amount: amount,
      type: type,
      category: category,
      cleanedText: text,
    );
  }

  int? _extractAmount(String text) {
    // Ищем первую целую сумму (поддержка "200", "200р", "200 руб", "200 рублей")
    final regex = RegExp(r'(\d{1,7})\s*(р|руб|рублей)?');
    final match = regex.firstMatch(text);
    if (match != null) {
      final value = int.tryParse(match.group(1)!);
      return value;
    }
    return null;
    // (Расширяемость: искать десятичные, валюты, несколько сумм и т.д.)
  }

  String? _inferType(String text) {
    final incomeKw = [
      'получил', 'получила', 'зарплата', 'зарплату', 'зарплатой',
      'заработал', 'заработала', 'перевод', 'поступление', 'вернули',
      'вернулось', 'доход', 'премия', 'подработка', 'фриланс', 'продал', 'продажа'
    ];
    final expenseKw = [
      'потратил','потратила','заплатил','заплатила','купил','купила','оплатил','оплатила',
      'списали','покупка','расход','снял','сняла','в магазине','кафе','такси','проезд','коммуналка'
    ];

    if (incomeKw.any((k) => text.contains(k))) return 'income';
    if (expenseKw.any((k) => text.contains(k))) return 'expense';

    // Эвристика: если есть "на ... рублей" без явных доходных слов — считаем расход
    final hasAmount = RegExp(r'\d').hasMatch(text);
    if (hasAmount) return 'expense';
    return null;
  }

  String? _inferCategory(String text, String? type) {
    final Map<String, List<String>> cat = {
      'продукты': ['продукт', 'еда', 'магазин', 'продукты', 'пятёрочк', 'магнит', 'перекрёсток'],
      'транспорт': ['такси', 'проезд', 'автобус', 'метро', 'бензин', 'топливо'],
      'кафе/рестораны': ['кафе', 'ресторан', 'кофе', 'обед', 'ужин'],
      'жильё': ['квартира', 'аренда', 'ипотека', 'жильё'],
      'коммуналка': ['коммуналк', 'жку', 'электричеств', 'вода', 'газ', 'интернет'],
      'здоровье': ['аптека', 'лекарств', 'врач', 'стоматолог'],
      'развлечения': ['кино', 'игры', 'подписка', 'spotify', 'netflix', 'кинотеатр'],
      'одежда': ['одежд', 'куртка', 'обувь', 'кроссовк'],
      'подарки': ['подар', 'поздрав', 'цветы'],
      'образование': ['курс', 'учёба', 'университет', 'школа'],
      'прочее': []
    };

    final Map<String, List<String>> incomeCat = {
      'зарплата': ['зарплат'],
      'фриланс/подработка': ['фриланс', 'подработ', 'заказ'],
      'премия/бонус': ['преми', 'бонус'],
      'продажа': ['продал', 'продаж'],
      'возврат': ['вернули', 'возврат'],
      'прочее': []
    };

    if (type == 'income') {
      for (final entry in incomeCat.entries) {
        if (entry.value.any((k) => text.contains(k))) return entry.key;
      }
      return 'прочее';
    }

    // Расходы
    for (final entry in cat.entries) {
      if (entry.value.any((k) => text.contains(k))) return entry.key;
    }
    return 'прочее';
  }
}
