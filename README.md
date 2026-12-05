# Firebase in Flutter

**Русский** · [English](README.en.md)

Демонстрационное Flutter-приложение и материалы доклада о Firebase. На примере списка задач показаны вход в приложение, хранение задач в Cloud Firestore и отправка диагностических событий в Crashlytics.

## Что посмотреть

- [Материалы доклада](FIREBASE_PRESENTATION.md) — обзор Firebase и примеры интеграции.
- [Экран входа](lib/auth/login_screen.dart) — пример работы с Firebase Authentication.
- [Список задач](lib/tasks/tasks_screen.dart) — добавление и удаление задач, изменение статуса и приоритета, примеры логирования.

## Запуск со своим Firebase

Создайте тестовый проект Firebase, включите способ входа по email и паролю и настройте Cloud Firestore. Сгенерируйте конфигурацию FlutterFire для выбранной платформы.

```bash
flutter pub get
flutterfire configure
flutter run
```

Команда `flutter devices` покажет доступные устройства. Для проверки Crashlytics используйте тестовый проект и поддерживаемую платформу.
