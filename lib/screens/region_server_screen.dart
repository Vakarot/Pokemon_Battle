import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import '../controllers/auth_controller.dart';

class RegionServerScreen extends StatefulWidget {
  const RegionServerScreen({super.key});

  @override
  State<RegionServerScreen> createState() => _RegionServerScreenState();
}

class _RegionServerScreenState extends State<RegionServerScreen> {
  Timer? _timer;

  final List<Map<String, dynamic>> _regions = [
    {
      'id': 'kanto',
      'name': 'Kanto Region',
      'timezone': 'Asia/Jakarta',
      'offset': 7,
      'code': 'WIB',
      'flag': '🇮🇩',
      'description': 'Western Indonesia - Home of legendary trainers',
      'color': Colors.red,
      'icon': Icons.wb_sunny,
      'players': 12847,
    },
    {
      'id': 'johto',
      'name': 'Johto Region',
      'timezone': 'Asia/Makassar',
      'offset': 8,
      'code': 'WITA',
      'flag': '🇮🇩',
      'description': 'Central Indonesia - Land of mystic Pokemon',
      'color': Colors.orange,
      'icon': Icons.nights_stay,
      'players': 8923,
    },
    {
      'id': 'hoenn',
      'name': 'Hoenn Region',
      'timezone': 'Asia/Jayapura',
      'offset': 9,
      'code': 'WIT',
      'flag': '🇮🇩',
      'description': 'Eastern Indonesia - Tropical paradise',
      'color': Colors.green,
      'icon': Icons.water,
      'players': 6234,
    },
    {
      'id': 'galar',
      'name': 'Galar Region',
      'timezone': 'Europe/London',
      'offset': 0,
      'code': 'GMT',
      'flag': '🇬🇧',
      'description': 'United Kingdom - Historic battlegrounds',
      'color': Colors.blue,
      'icon': Icons.castle,
      'players': 15692,
    },
  ];

  String? _selectedRegion;

  @override
  void initState() {
    super.initState();
    // menampilkan region dari user saat ini
    final authController = context.read<AuthController>();
    _selectedRegion = authController.currentUser?.region ?? 'kanto';

    // perbarui waktu setiap detik
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  DateTime _getRegionTime(int offset) {
    final utcNow = DateTime.now().toUtc();
    return utcNow.add(Duration(hours: offset));
  }

  String _formatTime(DateTime time) {
    return DateFormat('HH:mm:ss').format(time);
  }

  String _formatDate(DateTime time) {
    return DateFormat('EEEE, dd MMMM yyyy').format(time);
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
                    children: [
                      _buildCurrentRegionCard(),
                      const SizedBox(height: 24),
                      _buildTimeComparison(),
                      const SizedBox(height: 24),
                      _buildRegionsList(),
                      const SizedBox(height: 24),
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
          bottom: BorderSide(color: Colors.cyan.withOpacity(0.3), width: 2),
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
                    Icon(Icons.public, color: Colors.cyan, size: 28),
                    const SizedBox(width: 8),
                    Text(
                      'REGION SERVER',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Choose your battle region',
                  style: TextStyle(fontSize: 13, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentRegionCard() {
    final currentRegion = _regions.firstWhere(
      (r) => r['id'] == _selectedRegion,
      orElse: () => _regions[0],
    );
    final regionTime = _getRegionTime(currentRegion['offset']);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            currentRegion['color'].withOpacity(0.4),
            currentRegion['color'].withOpacity(0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: currentRegion['color'].withOpacity(0.5),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: currentRegion['color'].withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  currentRegion['flag'],
                  style: TextStyle(fontSize: 40),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Region',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white70,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      currentRegion['name'],
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      currentRegion['code'],
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green, width: 2),
                ),
                child: Icon(Icons.check_circle, color: Colors.green, size: 24),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.access_time, color: Colors.cyan, size: 24),
                    const SizedBox(width: 8),
                    Text(
                      _formatTime(regionTime),
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _formatDate(regionTime),
                  style: TextStyle(fontSize: 14, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(Icons.people, color: Colors.white70, size: 16),
              const SizedBox(width: 6),
              Text(
                '${currentRegion['players']} trainers online',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeComparison() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.compare_arrows, color: Colors.cyan, size: 20),
              const SizedBox(width: 8),
              Text(
                'TIME ZONES',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ..._regions.map((region) {
            final time = _getRegionTime(region['offset']);
            final isSelected = region['id'] == _selectedRegion;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color:
                    isSelected
                        ? region['color'].withOpacity(0.2)
                        : Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color:
                      isSelected
                          ? region['color'].withOpacity(0.5)
                          : Colors.white.withOpacity(0.1),
                ),
              ),
              child: Row(
                children: [
                  Text(region['flag'], style: TextStyle(fontSize: 24)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          region['code'],
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          region['name'],
                          style: TextStyle(fontSize: 11, color: Colors.white60),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    _formatTime(time),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.cyan,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildRegionsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.explore, color: Colors.amber, size: 20),
            const SizedBox(width: 8),
            Text(
              'AVAILABLE REGIONS',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ..._regions.map((region) {
          final isSelected = region['id'] == _selectedRegion;

          return GestureDetector(
            onTap: () => _showRegionChangeDialog(region),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    region['color'].withOpacity(0.3),
                    region['color'].withOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color:
                      isSelected
                          ? region['color']
                          : region['color'].withOpacity(0.3),
                  width: isSelected ? 3 : 2,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Text(region['flag'], style: TextStyle(fontSize: 32)),
                        const SizedBox(height: 4),
                        Text(
                          region['code'],
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          region['name'],
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          region['description'],
                          style: TextStyle(fontSize: 12, color: Colors.white70),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.people, color: Colors.white60, size: 14),
                            const SizedBox(width: 4),
                            Text(
                              '${region['players']} online',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white60,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (isSelected)
                    Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.check, color: Colors.green, size: 24),
                    )
                  else
                    Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.white54,
                      size: 20,
                    ),
                ],
              ),
            ),
          );
        }).toList(),
      ],
    );
  }

  void _showRegionChangeDialog(Map<String, dynamic> region) {
    final isCurrentRegion = region['id'] == _selectedRegion;

    if (isCurrentRegion) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('You are already in ${region['name']}'),
          backgroundColor: Colors.blue,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: Color(0xFF1a1a2e),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(
                color: region['color'].withOpacity(0.5),
                width: 2,
              ),
            ),
            title: Row(
              children: [
                Text(region['flag'], style: TextStyle(fontSize: 32)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Switch Region?',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'You are about to switch to:',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Text(
                  region['name'],
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  region['description'],
                  style: TextStyle(color: Colors.white60, fontSize: 13),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.amber.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.amber.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber, color: Colors.amber, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Your daily reset time will change',
                          style: TextStyle(
                            color: Colors.amber.shade200,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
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
                  _switchRegion(region['id']);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: region['color'],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text('CONFIRM'),
              ),
            ],
          ),
    );
  }

  void _switchRegion(String regionId) {
    setState(() {
      _selectedRegion = regionId;
    });

    // memperbarui region di AuthController
    final authController = context.read<AuthController>();
    authController.updateRegion(regionId);

    // Tampilkan sukses message
    final region = _regions.firstWhere((r) => r['id'] == regionId);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Text(region['flag'], style: TextStyle(fontSize: 24)),
            const SizedBox(width: 12),
            Expanded(child: Text('Switched to ${region['name']}!')),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
