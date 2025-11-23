import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../controllers/auth_controller.dart';

class PokeCoinExchangeScreen extends StatefulWidget {
  const PokeCoinExchangeScreen({super.key});

  @override
  State<PokeCoinExchangeScreen> createState() => _PokeCoinExchangeScreenState();
}

class _PokeCoinExchangeScreenState extends State<PokeCoinExchangeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;

  String _selectedCurrency = 'IDR';

  final Map<String, double> _exchangeRates = {
    'IDR': 1000.0, // 1000 Rupiah = 1 PokéCoin
    'USD': 0.065, // 0.065 Dollar = 1 PokéCoin
    'JPY': 10.0, // 10 Yen = 1 PokéCoin
  };

  final Map<String, String> _currencySymbols = {
    'IDR': 'Rp',
    'USD': '\$',
    'JPY': '¥',
  };

  final List<Map<String, dynamic>> _packages = [
    {
      'coins': 100,
      'bonus': 0,
      'popular': false,
      'icon': Icons.monetization_on,
      'color': const Color.fromARGB(255, 255, 0, 0),
    },
    {
      'coins': 500,
      'bonus': 50,
      'popular': false,
      'icon': Icons.stars,
      'color': const Color.fromARGB(255, 240, 240, 4),
    },
    {
      'coins': 1000,
      'bonus': 150,
      'popular': true,
      'icon': Icons.workspace_premium,
      'color': const Color.fromARGB(255, 1, 213, 1),
    },
    {
      'coins': 5000,
      'bonus': 1000,
      'popular': false,
      'icon': Icons.diamond,
      'color': const Color.fromARGB(255, 27, 5, 228),
    },
  ];

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  double _calculatePrice(int pokeCoins) {
    return pokeCoins * _exchangeRates[_selectedCurrency]!;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1a0033), Color(0xFF2d1b69), Color(0xFF0f4c5c)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildBalanceCard(),
                      const SizedBox(height: 24),
                      _buildCurrencySelector(),
                      const SizedBox(height: 24),
                      _buildQuickPackages(),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1a0033), Color(0xFF2d1b69).withOpacity(0.8)],
        ),
        border: Border(
          bottom: BorderSide(color: Colors.amber.withOpacity(0.3), width: 2),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white, size: 28),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.monetization_on, color: Colors.amber, size: 28),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'POKÉCOIN EXCHANGE',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Top up your PokéCoins for premium items',
                  style: TextStyle(fontSize: 13, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceCard() {
    return Consumer<AuthController>(
      builder: (context, authController, _) {
        final user = authController.currentUser;
        final balance = user?.pokeCoins ?? 0;

        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.amber.shade700, Colors.orange.shade600],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.amber.withOpacity(0.4),
                blurRadius: 0,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.account_balance_wallet,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your Balance',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.9),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedBuilder(
                          animation: _shimmerController,
                          builder: (context, child) {
                            return ShaderMask(
                              shaderCallback: (bounds) {
                                return LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.white,
                                    Colors.yellow.shade100,
                                    Colors.white,
                                  ],
                                  stops: [
                                    _shimmerController.value - 0.3,
                                    _shimmerController.value,
                                    _shimmerController.value + 0.3,
                                  ],
                                ).createShader(bounds);
                              },
                              child: Text(
                                '${NumberFormat('#,###').format(balance)} 💰',
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            );
                          },
                        ),
                        Text(
                          'PokéCoins',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.9),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCurrencySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.attach_money, color: Colors.cyan, size: 20),
            const SizedBox(width: 8),
            Text(
              'SELECT CURRENCY',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildCurrencyButton('IDR', 'Rupiah', '🇮🇩')),
            const SizedBox(width: 12),
            Expanded(child: _buildCurrencyButton('USD', 'Dollar', '🇺🇸')),
            const SizedBox(width: 12),
            Expanded(child: _buildCurrencyButton('JPY', 'Yen', '🇯🇵')),
          ],
        ),
      ],
    );
  }

  Widget _buildCurrencyButton(String code, String name, String flag) {
    final isSelected = _selectedCurrency == code;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCurrency = code;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient:
              isSelected
                  ? LinearGradient(
                    colors: [Colors.cyan.shade600, Colors.blue.shade600],
                  )
                  : null,
          color: isSelected ? null : Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Colors.cyan : Colors.white.withOpacity(0.3),
            width: isSelected ? 3 : 2,
          ),
        ),
        child: Column(
          children: [
            Text(flag, style: TextStyle(fontSize: 28)),
            const SizedBox(height: 6),
            Text(
              code,
              style: TextStyle(
                color: Colors.white,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 14,
              ),
            ),
            Text(name, style: TextStyle(color: Colors.white70, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickPackages() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.card_giftcard, color: Colors.cyan, size: 20),
            const SizedBox(width: 8),
            Text(
              'QUICK PACKAGES',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.62,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: _packages.length,
          itemBuilder: (context, index) {
            final package = _packages[index];
            return _buildPackageCard(package);
          },
        ),
      ],
    );
  }

  Widget _buildPackageCard(Map<String, dynamic> package) {
    final int coins = package['coins'];
    final int bonus = package['bonus'];
    final bool popular = package['popular'];
    final IconData icon = package['icon'];
    final Color color = package['color'];
    final double price = _calculatePrice(coins);

    return GestureDetector(
      onTap: () => _showPurchaseDialog(coins, bonus, price),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color.withOpacity(0.3), color.withOpacity(0.1)],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: popular ? Colors.amber : color.withOpacity(0.5),
            width: popular ? 3 : 2,
          ),
          boxShadow:
              popular
                  ? [
                    BoxShadow(
                      color: Colors.amber.withOpacity(0.3),
                      blurRadius: 0,
                      spreadRadius: 2,
                    ),
                  ]
                  : [],
        ),
        child: Stack(
          children: [
            if (popular)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.amber, Colors.orange],
                    ),
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(18),
                      bottomLeft: Radius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.local_fire_department,
                        color: Colors.white,
                        size: 14,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'POPULAR',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: color, size: 40),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '$coins',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'PokéCoins',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white70,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (bonus > 0) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green, width: 1),
                      ),
                      child: Text(
                        '+$bonus BONUS',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.greenAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    '${_currencySymbols[_selectedCurrency]}${NumberFormat('#,###.##').format(price)}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPurchaseDialog(int coins, int bonus, double price) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: Color(0xFF1a1a2e),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: Colors.cyan.withOpacity(0.3), width: 2),
            ),
            title: Row(
              children: [
                Icon(Icons.shopping_cart, color: Colors.amber, size: 24),
                const SizedBox(width: 12),
                Text(
                  'Confirm Purchase',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.amber.withOpacity(0.2),
                        Colors.orange.withOpacity(0.2),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '${coins + bonus} 💰',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.amber,
                        ),
                      ),
                      Text(
                        'PokéCoins',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      if (bonus > 0) ...[
                        SizedBox(height: 8),
                        Text(
                          '(+$bonus Bonus)',
                          style: TextStyle(
                            color: Colors.greenAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Amount:', style: TextStyle(color: Colors.white70)),
                    Text(
                      '${_currencySymbols[_selectedCurrency]}${NumberFormat('#,###.##').format(price)}',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('CANCEL', style: TextStyle(color: Colors.white70)),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _processPurchase(coins + bonus);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text('PURCHASE'),
              ),
            ],
          ),
    );
  }

  void _processPurchase(int coins) {
    // menambahkan PokéCoins ke user saat ini
    final authController = context.read<AuthController>();
    authController.addPokeCoins(coins);

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: Color(0xFF1a1a2e),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: Colors.green.withOpacity(0.5), width: 2),
            ),
            title: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 32),
                const SizedBox(width: 12),
                Text('Success!', style: TextStyle(color: Colors.white)),
              ],
            ),
            content: Text(
              'You have successfully purchased $coins PokéCoins!',
              style: TextStyle(color: Colors.white70),
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text('AWESOME!'),
              ),
            ],
          ),
    );
  }
}
