import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../config/translations.dart';
import '../models/deal.dart';
import '../services/api_service.dart';
import '../widgets/deal_card.dart';
import 'deal_detail_screen.dart';
import 'deals_screen.dart';
import 'login_screen.dart';
import 'dashboard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Deal> _featured  = [];
  List<Deal> _hot       = [];
  List<Deal> _nearby    = [];
  String?    _nearbyCity;
  bool       _loading   = true;
  int        _currentIndex = 0;
  bool       _isLoggedIn   = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final token = await ApiService.getToken();
    setState(() => _isLoggedIn = token != null);

    final featured = await ApiService.getFeaturedDeals();
    final hot      = await ApiService.getHotDeals();
    final nearby   = await _loadNearby();

    if (mounted) setState(() {
      _featured  = featured;
      _hot       = hot;
      _nearby    = nearby.$1;
      _nearbyCity = nearby.$2;
      _loading   = false;
    });
  }

  Future<(List<Deal>, String?)> _loadNearby() async {
    try {
      final geo = await http.get(Uri.parse('http://ip-api.com/json/?fields=regionName'));
      if (geo.statusCode == 200) {
        final region = jsonDecode(geo.body)['regionName'] as String?;
        if (region != null) {
          final deals = await ApiService.getDeals(search: region);
          if (deals.isNotEmpty) return (deals.take(6).toList(), region);
        }
      }
    } catch (_) {}
    return (<Deal>[], null);
  }

  void _toggleLanguage() => setState(() => T.isFrench = !T.isFrench);

  void _goToDeal(Deal deal) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => DealDetailScreen(slug: deal.slug)));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHome(),
      const DealsScreen(),
      _isLoggedIn ? const DashboardScreen() : const LoginScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        selectedItemColor: const Color(AppConfig.colorTeal),
        unselectedItemColor: Colors.grey,
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.home),         label: T.home),
          BottomNavigationBarItem(icon: const Icon(Icons.local_offer),  label: T.offers),
          BottomNavigationBarItem(icon: const Icon(Icons.person),       label: T.account),
        ],
      ),
    );
  }

  Widget _buildHome() {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 180,
          floating: false,
          pinned: true,
          backgroundColor: const Color(AppConfig.colorDark),
          actions: [
            // Bouton langue
            GestureDetector(
              onTap: _toggleLanguage,
              child: Container(
                margin: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white30),
                ),
                child: Text(
                  T.isFrench ? '🇬🇧 EN' : '🇫🇷 FR',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            title: Text(T.appName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            background: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(AppConfig.colorDark), Color(AppConfig.colorTeal)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 30),
                    const Text('🍁', style: TextStyle(fontSize: 40)),
                    Text(T.tagline, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (_loading)
          const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
        else ...[
          // Near You
          if (_nearby.isNotEmpty && _nearbyCity != null) ...[
            _sectionHeader('📍 ${T.isFrench ? 'Près de' : 'Near'} $_nearbyCity'),
            _dealsGrid(_nearby),
          ],
          // Hot Deals
          if (_hot.isNotEmpty) ...[
            _sectionHeader(T.hotDeals),
            _dealsGrid(_hot),
          ],
          // Featured Deals
          if (_featured.isNotEmpty) ...[
            _sectionHeader(T.featuredDeals),
            _dealsGrid(_featured),
          ],
          const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
        ],
      ],
    );
  }

  SliverToBoxAdapter _sectionHeader(String title) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
        child: Text(title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(AppConfig.colorDark))),
      ),
    );
  }

  SliverPadding _dealsGrid(List<Deal> deals) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate(
          (_, i) => DealCard(deal: deals[i], onTap: () => _goToDeal(deals[i])),
          childCount: deals.length,
        ),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, childAspectRatio: 0.62, crossAxisSpacing: 12, mainAxisSpacing: 12,
        ),
      ),
    );
  }
}
