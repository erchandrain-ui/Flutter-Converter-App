# 💱 Flutter Currency Converter App

A beautiful and responsive **Currency Converter application** built with **Flutter**. The application allows users to convert between multiple currencies with an easy-to-use interface.

## 📱 Features

- 💰 Convert between multiple currencies
- 🔄 Swap source and target currencies instantly
- 🧮 Automatic conversion calculation
- 💵 Easy amount input
- ✨ Modern and responsive Material Design UI
- 🌐 Supports Web, Windows, Android, and other Flutter platforms
- 🔢 Results formatted to 2 decimal places

## 🌍 Supported Currencies

Currently, the application supports the following currencies:

| Currency | Description |
|----------|-------------|
| USD | US Dollar |
| INR | Indian Rupee |
| EUR | Euro |
| GBP | British Pound |
| AED | UAE Dirham |
| CHF | Swiss Franc |
| JPY | Japanese Yen |
| CAD | Canadian Dollar |

> **Note:** The current version uses demo exchange rates for learning and development purposes.

## 🛠️ Technologies Used

- **Flutter**
- **Dart**
- **Material Design 3**

## 📂 Project Structure

```text
Flutter-Converter-App/
│
├── lib/
│   └── main.dart          # Main application and converter logic
│
├── test/
│   └── widget_test.dart   # Flutter widget tests
│
├── web/                   # Web platform configuration
├── windows/               # Windows platform configuration
│
├── pubspec.yaml           # Project dependencies
└── README.md              # Project documentation
🔄 How Currency Conversion Works

The application converts the selected currency through a common USD-based exchange rate system:

Source Currency → USD → Target Currency

For example:

INR → USD → EUR

This approach makes it easy to support multiple currencies with simple conversion logic.

📸 Application Preview

The application includes:

Currency amount input
From currency selection
To currency selection
Swap currencies button
Convert button
Conversion result card
🔮 Future Improvements
 Live exchange rates API
 Support for 150+ currencies
 Currency flags and symbols
 Conversion history
 Favorite currencies
 Dark mode
 Offline support
 Unit converter
 Temperature converter
 Data storage converter
🤝 Contributing

Contributions, issues, and feature requests are welcome!

Fork the repository
Create a new feature branch
Make your changes
Commit your changes
Push to your branch
Create a Pull Request
📄 License

This project is created for educational and learning purposes.