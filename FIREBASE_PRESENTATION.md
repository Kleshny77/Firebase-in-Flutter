# Работа с Firebase

**Михаил Рычагов, Артём Самсонов**

---

# BaaS - Backend as a Service

Облачная модель, которая предоставляет разработчикам готовые серверные функции и инфраструктуру через API, избавляя их от необходимости создавать и управлять бэкендом (серверами, базами данных, аутентификацией) с нуля

## Плюсы

- **Быстрый старт** — позволяет быстро создавать и запускать MVP
- **Масштабируемость** — автоматически расширяет ресурсы
- **Обслуживание** — проблемы инфраструктуры берёт на себя сервис

---

# Firebase

Платформа от Google, предоставляющая комплексное BaaS-решение для мобильной и веб-разработки

## Ключевые сервисы

- **Authentication** — авторизация пользователей
- **Cloud Firestore** — NoSQL база данных
- **Realtime Database** — real-time БД
- **Storage** — хранение файлов
- **Cloud Functions** — серверный код
- **Cloud Messaging** — push-уведомления
- **Analytics** — аналитика
- **Crashlytics** — отслеживание ошибок
- **Remote Config** — удалённая конфигурация

---

# Firebase Authentication

Готовая система авторизации пользователей

## Возможности

- Безопасное хранение паролей (хеширование)
- Верификация email
- Multi-factor Authentication
- Восстановление пароля
- JWT-токены для API
- Управление сессиями

## Провайдеры

- **Native** — Email/Password, Phone, Anonymous
- **Additional** — Google, Apple, Facebook, GitHub, Microsoft, Twitter
- **Custom** — OpenID Connect, SAML

---

# Authentication — Код

## Инициализация

```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

## Регистрация

```dart
await FirebaseAuth.instance.createUserWithEmailAndPassword(
  email: email,
  password: password,
);
```

## Вход

```dart
await FirebaseAuth.instance.signInWithEmailAndPassword(
  email: email,
  password: password,
);
```

---

# Authentication — Провайдеры

## Google Sign-In

```dart
await FirebaseAuth.instance.signInWithProvider(GoogleAuthProvider());
```

## Анонимный вход

```dart
await FirebaseAuth.instance.signInAnonymously();
```

## Выход

```dart
await FirebaseAuth.instance.signOut();
```

## Отслеживание состояния

```dart
FirebaseAuth.instance.authStateChanges().listen((user) {
  // user != null — авторизован
  // user == null — не авторизован
});
```

---

# Cloud Firestore

NoSQL база данных с real-time синхронизацией

## Особенности

- **Real-time** — изменения мгновенно на всех устройствах
- **Офлайн** — работает без интернета, синхронизируется позже
- **Масштабируемость** — автоматическое масштабирование

## Структура данных

```
Firestore
├── users (коллекция)
│   ├── user_001 (документ)
│   │   ├── name: "Иван"
│   │   └── email: "ivan@mail.ru"
│   └── user_002
└── posts (коллекция)
    └── post_001
        ├── title: "Мой пост"
        └── likes: 42
```

---

# Firestore — Код

## Добавление документа

```dart
await FirebaseFirestore.instance.collection('users').add({
  'name': 'Иван',
  'email': 'ivan@mail.ru',
  'createdAt': FieldValue.serverTimestamp(),
});
```

## Получение данных

```dart
final snapshot = await FirebaseFirestore.instance
    .collection('users')
    .where('name', isEqualTo: 'Иван')
    .get();
```

## Real-time подписка

```dart
FirebaseFirestore.instance
    .collection('users')
    .snapshots()
    .listen((snapshot) {
      for (var doc in snapshot.docs) {
        print(doc.data());
      }
    });
```

---

# Firebase Storage

Облачное хранилище для файлов

## Возможности

- Загрузка/скачивание файлов
- Отслеживание прогресса
- Генерация публичных URL
- Интеграция с Security Rules

## Загрузка файла

```dart
final ref = FirebaseStorage.instance.ref('images/photo.jpg');
await ref.putFile(file);
final url = await ref.getDownloadURL();
```

## Удаление файла

```dart
await FirebaseStorage.instance.ref('images/photo.jpg').delete();
```

---

# Firebase Analytics

Бесплатная аналитика поведения пользователей

## Автоматические события

- `first_open` — первый запуск
- `session_start` — начало сессии
- `screen_view` — просмотр экрана
- `app_update` — обновление

## Кастомные события

```dart
await FirebaseAnalytics.instance.logEvent(
  name: 'purchase',
  parameters: {'item': 'premium', 'price': 299},
);
```

## User Properties

```dart
await FirebaseAnalytics.instance.setUserProperty(
  name: 'subscription',
  value: 'premium',
);
```

---

# Firebase Crashlytics

Отслеживание крашей и ошибок в реальном времени

## Что собирается

- Stack trace ошибки
- Модель устройства, версия ОС
- Версия приложения
- Последние действия пользователя

## Настройка

```dart
FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
```

## Логирование ошибок

```dart
try {
  // опасный код
} catch (e, stack) {
  FirebaseCrashlytics.instance.recordError(e, stack);
}
```

---

# Плюсы и минусы

## ✅ Плюсы

| Плюс | Описание |
|------|----------|
| Скорость | MVP за дни, не месяцы |
| Real-time | Синхронизация из коробки |
| Офлайн | Firestore работает без интернета |
| Бесплатный старт | Spark план для MVP |

## ❌ Минусы

| Минус | Описание |
|-------|----------|
| Vendor lock-in | Сложно мигрировать |
| Стоимость | Дорого при большом масштабе |
| NoSQL | Нет JOIN-ов |
| Cold start | Cloud Functions до 10 сек |

---

# Тарифы Firebase

## Spark (бесплатный)

| Сервис | Лимит |
|--------|-------|
| Authentication | Без ограничений |
| Firestore | 1 ГБ, 50K чтений/день |
| Storage | 5 ГБ |
| Cloud Functions | ❌ Недоступны |

## Blaze (pay-as-you-go)

| Сервис | Цена |
|--------|------|
| Firestore чтения | $0.036 / 100K |
| Firestore записи | $0.108 / 100K |
| Storage | $0.026 / ГБ / месяц |

*Бесплатные лимиты Spark сохраняются в Blaze*

---

# Подключение Firebase к Flutter

## 1. Установка FlutterFire CLI

```bash
dart pub global activate flutterfire_cli
```

## 2. Конфигурация проекта

```bash
flutterfire configure --project=your-project-id
```

## 3. Добавление зависимостей

```bash
flutter pub add firebase_core firebase_auth cloud_firestore
```

## 4. Инициализация

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(MyApp());
}
```

---

# Демо

🔥 **Показ приложения**

- Email/Password авторизация
- Google Sign-In
- Анонимный вход

---

# Итоги

## Когда использовать Firebase

✅ Нужен быстрый старт  
✅ Real-time важен  
✅ Команда небольшая  
✅ MVP или стартап

## Когда НЕ использовать

❌ Сложная бизнес-логика  
❌ Требования к локализации данных (GDPR/ФЗ-152)  
❌ Критична стоимость при большом масштабе

---

# Полезные ссылки

- 📚 [Firebase Documentation](https://firebase.google.com/docs)
- 📦 [FlutterFire](https://firebase.flutter.dev/)
- 🎓 [Firebase + Flutter Codelab](https://firebase.google.com/codelabs/firebase-get-to-know-flutter)

---

# Вопросы?

## Спасибо за внимание! 🔥
