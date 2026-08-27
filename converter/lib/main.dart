import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const ConverterApp());
}

class ConverterApp extends StatelessWidget {
  const ConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Currency Converter',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Arial',
        scaffoldBackgroundColor: const Color(0xFFF5F7FB),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1769FF),
        ),
      ),
      home: const ConverterHome(),
    );
  }
}

class ConversionHistory {
  final double amount;
  final String from;
  final String to;
  final double result;
  final double rate;

  ConversionHistory({
    required this.amount,
    required this.from,
    required this.to,
    required this.result,
    required this.rate,
  });
}

class _ConverterHomeState extends State<ConverterHome> {
  final TextEditingController amountController =
      TextEditingController(text: '100');

  final List<String> currencies = [
    'USD',
    'EUR',
    'GBP',
    'INR',
    'JPY',
    'AED',
    'CHF',
  ];

  String fromCurrency = 'USD';
  String toCurrency = 'INR';

  double result = 0;
  double currentRate = 0;

  bool isLoading = false;

  String errorMessage = '';

  final List<ConversionHistory> history = [];

  @override
  void initState() {
    super.initState();

    // Automatically load first conversion.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      convert();
    });
  }

  Future<void> convert() async {
    FocusManager.instance.primaryFocus?.unfocus();

    final amount = double.tryParse(
          amountController.text.trim(),
        ) ??
        0;

    if (amount <= 0) {
      setState(() {
        errorMessage = 'Please enter a valid amount.';
        result = 0;
      });
      return;
    }

    // Same currency doesn't need API call.
    if (fromCurrency == toCurrency) {
      setState(() {
        currentRate = 1;
        result = amount;
        errorMessage = '';
      });

      addHistory(
        amount: amount,
        result: amount,
        rate: 1,
      );

      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final uri = Uri.parse(
        'https://api.frankfurter.dev/v2/rate/'
        '$fromCurrency/$toCurrency',
      );

      final response = await http.get(uri).timeout(
            const Duration(seconds: 15),
          );

      if (response.statusCode != 200) {
        throw Exception(
          'API returned status ${response.statusCode}',
        );
      }

      final data = jsonDecode(response.body);

      if (data['rate'] == null) {
        throw Exception('Rate not found');
      }

      final rate = (data['rate'] as num).toDouble();
      final convertedAmount = amount * rate;

      if (!mounted) return;

      setState(() {
        currentRate = rate;
        result = convertedAmount;
        isLoading = false;
        errorMessage = '';
      });

      addHistory(
        amount: amount,
        result: convertedAmount,
        rate: rate,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage =
            'Unable to get live exchange rate.\n'
            'Please check your internet connection.';
      });
    }
  }

  void addHistory({
    required double amount,
    required double result,
    required double rate,
  }) {
    if (!mounted) return;

    setState(() {
      history.insert(
        0,
        ConversionHistory(
          amount: amount,
          from: fromCurrency,
          to: toCurrency,
          result: result,
          rate: rate,
        ),
      );

      if (history.length > 10) {
        history.removeLast();
      }
    });
  }

  void swapCurrencies() {
    setState(() {
      final oldFrom = fromCurrency;

      fromCurrency = toCurrency;
      toCurrency = oldFrom;
    });

    convert();
  }

  void clearHistory() {
    setState(() {
      history.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            buildStatusBar(),
            buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  20,
                  10,
                  20,
                  25,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildConverterCard(),
                    const SizedBox(height: 25),
                    buildResultCard(),
                    const SizedBox(height: 25),
                    buildPopularCurrencies(),
                    const SizedBox(height: 25),
                    buildHistorySection(),
                  ],
                ),
              ),
            ),
            buildBottomNavigation(),
          ],
        ),
      ),
    );
  }

  Widget buildStatusBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        24,
        8,
        24,
        4,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            '9:41',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          Row(
            children: const [
              Icon(
                Icons.signal_cellular_alt,
                size: 16,
              ),
              SizedBox(width: 5),
              Icon(
                Icons.wifi,
                size: 17,
              ),
              SizedBox(width: 5),
              Icon(
                Icons.battery_full,
                size: 20,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        24,
        18,
        24,
        12,
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFF1769FF),
              borderRadius: BorderRadius.circular(17),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1769FF)
                      .withOpacity(0.25),
                  blurRadius: 14,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: const Icon(
              Icons.currency_exchange,
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Currency',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),
                Text(
                  'Converter',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildConverterCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF1769FF),
            Color(0xFF1255D6),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1769FF)
                .withOpacity(0.25),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Text(
            'Convert your money',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Fast & Simple',
            style: TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 22),
          buildAmountInput(),
          const SizedBox(height: 13),
          buildCurrencyDropdown(
            label: 'From',
            value: fromCurrency,
            onChanged: (value) {
              if (value == null) return;

              setState(() {
                fromCurrency = value;
              });
            },
          ),
          const SizedBox(height: 8),
          buildSwapButton(),
          const SizedBox(height: 8),
          buildCurrencyDropdown(
            label: 'To',
            value: toCurrency,
            onChanged: (value) {
              if (value == null) return;

              setState(() {
                toCurrency = value;
              });
            },
          ),
          const SizedBox(height: 18),
          buildConvertButton(),
          if (errorMessage.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      errorMessage,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget buildAmountInput() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.13),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Text(
            'Amount',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
          TextField(
            controller: amountController,
            keyboardType:
                const TextInputType.numberWithOptions(
              decimal: true,
            ),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
            cursorColor: Colors.white,
            decoration: const InputDecoration(
              border: InputBorder.none,
              hintText: '0.00',
              hintStyle: TextStyle(
                color: Colors.white54,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildCurrencyDropdown({
    required String label,
    required String value,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                ),
                items: currencies.map(
                  (currency) {
                    return DropdownMenuItem<String>(
                      value: currency,
                      child: Text(
                        currency,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  },
                ).toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSwapButton() {
    return Center(
      child: GestureDetector(
        onTap: isLoading ? null : swapCurrencies,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: const Icon(
            Icons.swap_vert_rounded,
            color: Color(0xFF1769FF),
            size: 27,
          ),
        ),
      ),
    );
  }

  Widget buildConvertButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: isLoading ? null : convert,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF1769FF),
          disabledBackgroundColor: Colors.white70,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 23,
                height: 23,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Color(0xFF1769FF),
                ),
              )
            : const Row(
                mainAxisAlignment:
                    MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.currency_exchange,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Convert Now',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget buildResultCard() {
    final formattedResult =
        result.toStringAsFixed(2);

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        const Text(
          'Conversion Result',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(19),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF1FF),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: Color(0xFF1769FF),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$fromCurrency → $toCurrency',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$formattedResult $toCurrency',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (currentRate > 0)
                      Text(
                        '1 $fromCurrency = '
                        '${currentRate.toStringAsFixed(4)} '
                        '$toCurrency',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 11,
                        ),
                      ),
                  ],
                ),
              ),
              if (!isLoading)
                const Icon(
                  Icons.check_circle_rounded,
                  color: Colors.green,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildPopularCurrencies() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        const Text(
          'Popular Currencies',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 104,
          child: ListView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            children: [
              currencyCard(
                '🇺🇸',
                'USD',
                'US Dollar',
              ),
              currencyCard(
                '🇪🇺',
                'EUR',
                'Euro',
              ),
              currencyCard(
                '🇬🇧',
                'GBP',
                'British Pound',
              ),
              currencyCard(
                '🇮🇳',
                'INR',
                'Indian Rupee',
              ),
              currencyCard(
                '🇯🇵',
                'JPY',
                'Japanese Yen',
              ),
              currencyCard(
                '🇦🇪',
                'AED',
                'UAE Dirham',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget currencyCard(
    String flag,
    String code,
    String name,
  ) {
    return Container(
      width: 135,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            flag,
            style: const TextStyle(
              fontSize: 25,
            ),
          ),
          const Spacer(),
          Text(
            code,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildHistorySection() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Conversions',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (history.isNotEmpty)
              TextButton(
                onPressed: clearHistory,
                child: const Text(
                  'Clear',
                  style: TextStyle(
                    color: Color(0xFF1769FF),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (history.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.history_rounded,
                  color: Colors.grey,
                ),
                SizedBox(width: 10),
                Text(
                  'Your conversions will appear here.',
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          )
        else
          Column(
            children: history.map(
              (item) {
                return historyItem(item);
              },
            ).toList(),
          ),
      ],
    );
  }

  Widget historyItem(ConversionHistory item) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF1FF),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.history_rounded,
              color: Color(0xFF1769FF),
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  '${item.amount.toStringAsFixed(2)} '
                  '${item.from}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '1 ${item.from} = '
                  '${item.rate.toStringAsFixed(4)} '
                  '${item.to}',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${item.result.toStringAsFixed(2)} '
            '${item.to}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildBottomNavigation() {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        20,
        10,
        20,
        15,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment.spaceAround,
        children: [
          bottomItem(
            Icons.home_rounded,
            'Home',
            true,
          ),
          bottomItem(
            Icons.history_rounded,
            'History',
            false,
          ),
          bottomItem(
            Icons.favorite_border_rounded,
            'Saved',
            false,
          ),
          bottomItem(
            Icons.settings_outlined,
            'Settings',
            false,
          ),
        ],
      ),
    );
  }

  Widget bottomItem(
    IconData icon,
    String title,
    bool selected,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: selected
              ? const Color(0xFF1769FF)
              : Colors.grey,
          size: 24,
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: TextStyle(
            color: selected
                ? const Color(0xFF1769FF)
                : Colors.grey,
            fontSize: 10,
            fontWeight: selected
                ? FontWeight.bold
                : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }
}

class ConverterHome extends StatefulWidget {
  const ConverterHome({super.key});

  @override
  State<ConverterHome> createState() =>
      _ConverterHomeState();
}