# AI Finance Tracker (Flutter)
Дата: 2025-08-17

## Что это
Минималистичное приложение для Android: учёт доходов и расходов, голосовой и текстовый ввод на русском,
автокатегоризация (простой ИИ-классификатор), локальная БД (SQLite), статистика и графики.

## Быстрый старт
1) Установите Flutter SDK и Android Studio.
2) Создайте проект:  
   ```bash
   flutter create ai_finance_tracker
   ```
3) Замените файлы `lib/` и `pubspec.yaml` в созданном проекте файлами из этого архива.
4) В `android/app/src/main/AndroidManifest.xml` добавьте разрешение:
   ```xml
   <uses-permission android:name="android.permission.RECORD_AUDIO" />
   ```
5) Запустите:
   ```bash
   flutter pub get
   flutter run
   ```
6) Соберите APK (release):
   ```bash
   flutter build apk --release
   ```
   Готовый файл будет: `build/app/outputs/flutter-apk/app-release.apk`.

## Возможности
- Две кнопки на главном экране: «Добавить запись», «Статистика».
- Добавление записи: ввод текстом или голосом (например: «я был в магазине и потратил 200 рублей на продукты»).
- ИИ-классификатор извлекает сумму, тип (доход/расход), категорию (продукты, транспорт, жильё и др.).
- Статистика по диапазонам: день/неделя/месяц/6 мес/год/произвольный диапазон.
- Диаграммы: распределение по категориям и динамика.

## Структура
- `lib/main.dart` — точка входа и маршрутизация.
- `lib/models/transaction_entry.dart` — модель записи.
- `lib/db/database_helper.dart` — SQLite.
- `lib/services/nlp_classifier.dart` — ИИ-классификатор.
- `lib/screens/home_screen.dart` — главная.
- `lib/screens/add_entry_screen.dart` — добавление записи (текст/голос).
- `lib/screens/stats_screen.dart` — фильтры и графики.

## Заметки по ИИ
Классификатор реализован локально и оффлайн (правила + ключевые слова). Его легко заменить на облачный LLM/API.
Смотрите `NlpClassifier` и методы `parseFreeformText`/`inferCategoryAndType`.
