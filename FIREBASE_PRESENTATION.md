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
- **Analytics** — аналитика поведения
- **Crashlytics** — отслеживание ошибок
- **Cloud Functions** — серверный код
- **Cloud Messaging** — push-уведомления
- **Remote Config** — удалённая конфигурация
- **Storage** — хранение файлов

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

NoSQL документо-ориентированная база данных

## Ключевые концепции

- **Коллекция** — контейнер для документов (аналог таблицы)
- **Документ** — JSON-объект с данными (аналог строки)
- **Подколлекция** — коллекция внутри документа (вложенность)
- **Поле** — ключ-значение внутри документа

## Особенности

- **Real-time** — изменения мгновенно на всех устройствах
- **Офлайн** — работает без интернета
- **Подколлекции** — бесконечная вложенность данных

---

# Firestore — Структура данных

```
firestore/
├── users/                        ← коллекция
│   └── {userId}/                 ← документ
│       ├── email: "ivan@mail.ru"
│       ├── createdAt: Timestamp
│       ├── tasksCount: 5
│       │
│       └── tasks/                ← подколлекция
│           ├── {taskId}/         ← документ
│           │   ├── title: "Купить молоко"
│           │   ├── completed: false
│           │   ├── priority: "high"
│           │   └── createdAt: Timestamp
│           │
│           └── {taskId}/
│               └── ...
```

**Путь к задаче:** `users/{userId}/tasks/{taskId}`

---

# Firestore — Типы данных

- **String** — `"текст"`
- **Number** — `42`, `3.14`
- **Boolean** — `true`, `false`
- **Timestamp** — дата и время
- **Array** — `["a", "b", "c"]`
- **Map** — `{ "key": "value" }`
- **Reference** — ссылка на другой документ
- **GeoPoint** — координаты
- **null**

---

# Firestore — Код

## Ссылка на подколлекцию

```dart
final tasksRef = FirebaseFirestore.instance
    .collection('users')
    .doc(userId)
    .collection('tasks');
```

## Добавление документа

```dart
await tasksRef.add({
  'title': title,
  'completed': false,
  'createdAt': FieldValue.serverTimestamp(),
});
```

## Обновление документа

```dart
await tasksRef.doc(taskId).update({
  'completed': true,
  'completedAt': FieldValue.serverTimestamp(),
});
```

---

# Firestore — Запросы

## Real-time подписка (Stream)

```dart
tasksRef
    .orderBy('createdAt', descending: true)
    .snapshots()
    .listen((snapshot) {
      for (var doc in snapshot.docs) {
        print(doc.data());
      }
    });
```

## Фильтрация

```dart
tasksRef
    .where('completed', isEqualTo: false)
    .where('priority', isEqualTo: 'high')
    .get();
```

## Инкремент счётчика

```dart
await userRef.update({
  'tasksCount': FieldValue.increment(1),
});
```

---

# Firebase Analytics

Бесплатный инструмент для понимания поведения пользователей

## Зачем нужна аналитика?

- **Понять пользователей** — как используют приложение
- **Найти проблемы** — где пользователи уходят
- **Измерить успех** — конверсии, retention
- **Принимать решения** — на основе данных, а не догадок

## Что даёт Firebase Analytics

- Бесплатно и без ограничений
- Автоматический сбор базовых событий
- Интеграция с другими сервисами Firebase
- Экспорт в BigQuery для глубокого анализа

---

# Analytics — Автоматические события

Firebase собирает без единой строки кода:

- `first_open` — первый запуск приложения
- `session_start` — начало сессии
- `screen_view` — просмотр экрана
- `app_update` — обновление приложения
- `app_remove` — удаление приложения
- `os_update` — обновление ОС
- `app_clear_data` — очистка данных

## Автотрекинг экранов

```dart
MaterialApp(
  navigatorObservers: [
    FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance),
  ],
)
```

---

# Analytics — Кастомные события

## Логирование событий

```dart
analytics.logEvent(
  name: 'task_created',
);

analytics.logEvent(
  name: 'task_completed',
  parameters: {'priority': 'high'},
);
```

## Стандартные события

```dart
analytics.logLogin(loginMethod: 'email');
analytics.logSignUp(signUpMethod: 'google');
analytics.logShare(contentType: 'article', itemId: '123');
```

## User Properties

```dart
analytics.setUserProperty(name: 'plan', value: 'premium');
```

---

# Analytics — Воронки и когорты

## Пример воронки

1. `app_open` — открыли приложение
2. `sign_up` — зарегистрировались
3. `task_created` — создали первую задачу
4. `task_completed` — выполнили задачу

## Что можно узнать

- На каком шаге уходят пользователи
- Какой % доходит до цели
- Как меняется со временем

*Всё это видно в Firebase Console → Analytics*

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
| Analytics | Без ограничений |
| Firestore | 1 ГБ, 50K чтений/день |
| Cloud Functions | ❌ Недоступны |

## Blaze (pay-as-you-go)

| Сервис | Цена |
|--------|------|
| Analytics | Бесплатно |
| Firestore чтения | $0.036 / 100K |
| Firestore записи | $0.108 / 100K |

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
flutter pub add firebase_core firebase_auth cloud_firestore firebase_analytics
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
- Анонимный вход
- Firestore: создание/выполнение/удаление задач
- Analytics: логирование событий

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
