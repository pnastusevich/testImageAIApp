# TestImageAIApp

Простое iOS приложение для загрузки и сохранения изображений из Unsplash с функционалом подписки и профиля пользователя.

## Функционал

### 1. Онбординг
- 3 экрана с описанием функционала приложения
- Кнопки "Продолжить" и "Назад" для навигации между слайдами
- Автоматический переход на экран подписки после завершения

### 2. Экран Paywall (Подписка)
- Простой и современный дизайн экрана подписки
- Два варианта подписки:
  - **Месяц**: 299 ₽
  - **Год**: 1999 ₽ (скидка 44%)
- Кнопки выбора подписки с градиентом и бордером
- Кнопка "Продолжить" для покупки выбранной подписки
- Сервис для работы с тестовыми продуктами (симуляция покупки)

### 3. Главный экран
Tab Bar с двумя вкладками:

#### Вкладка "Изображения"
- Кнопка "Загрузить изображение" для получения случайного изображения из Unsplash API
- Отображение загруженного изображения
- Кнопка "Сохранить" для сохранения изображения в локальное хранилище
- Сетка сохранённых изображений (3 колонки)
- Ограничение на 2 бесплатные загрузки (для пользователей без подписки)
- Сохранение изображений в FileManager

#### Вкладка "Профиль"
- Выбор фото профиля из галереи или камеры
- Поле ввода имени
- Поле ввода email
- Выбор цвета темы (Синий, Зелёный, Фиолетовый, Оранжевый, Розовый)
- Все данные сохраняются в UserDefaults и FileManager

### 4. Сохранение состояния
- Если пользователь купил подписку, при следующем запуске приложения сразу открывается главный экран
- Все данные профиля сохраняются в UserDefaults
- Фото профиля сохраняется в FileManager
- Сохранённые изображения загружаются при запуске приложения

## Архитектура

Приложение использует архитектуру **MVVM+C** (Model-View-ViewModel + Coordinator):
- **Models**: Модели данных (User, SubscriptionType, UnsplashImage, OnboardingPage)
- **Views**: SwiftUI представления (OnboardingView, PaywallView, MainTabView, ImageLoaderView, ProfileView)
- **ViewModels**: Бизнес-логика и состояние (OnboardingViewModel, PaywallViewModel, ImageLoaderViewModel, ProfileViewModel, AppViewModel)
- **Services**: Сервисы для работы с данными:
  - `UserDefaultsService`: Работа с UserDefaults
  - `FileManagerService`: Работа с файловой системой
  - `NetworkService`: Работа с Unsplash API
  - `SubscriptionService`: Работа с подписками (тестовые продукты)

## Технологии

- **SwiftUI**: Для создания пользовательского интерфейса
- **Combine**: Для реактивного программирования и работы с асинхронными операциями
- **UIKit**: Для работы с ImagePicker (камера и галерея)
- **Unsplash API**: Для загрузки случайных изображений

## Дизайн

- Простой и юзабельный дизайн
- Использование системных иконок (SF Symbols)
- Использование системных шрифтов
- Градиенты и бордеры для кнопок подписки
- Адаптивная вёрстка

## Ограничения

- Бесплатные пользователи могут загрузить только 2 изображения
- Для неограниченного доступа требуется подписка
- Подписка симулируется (в реальном приложении требуется интеграция с StoreKit)

## Структура проекта

```
TestImageAIApp/
├── Models/
│   ├── SubscriptionType.swift
│   ├── User.swift
│   ├── OnboardingPage.swift
│   └── UnsplashImage.swift
├── Services/
│   ├── UserDefaultsService.swift
│   ├── FileManagerService.swift
│   ├── NetworkService.swift
│   └── SubscriptionService.swift
├── ViewModels/
│   ├── AppViewModel.swift
│   ├── OnboardingViewModel.swift
│   ├── PaywallViewModel.swift
│   ├── ImageLoaderViewModel.swift
│   └── ProfileViewModel.swift
├── Views/
│   ├── Onboarding/
│   │   └── OnboardingView.swift
│   ├── Paywall/
│   │   └── PaywallView.swift
│   └── Main/
│       ├── MainTabView.swift
│       ├── ImageLoaderView.swift
│       └── ProfileView.swift
├── ContentView.swift
└── TestImageAIAppApp.swift
```

## Требования

- iOS 15.0+
- Xcode 14.0+
- Swift 5.0+
