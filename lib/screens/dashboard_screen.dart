import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../config/app_config.dart';
import '../models/coupon.dart';
import '../services/api_service.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Coupon> _coupons = [];
  Map<String, dynamic>? _user;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final token = await ApiService.getToken();
    if (token == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    final user    = await ApiService.getMe();
    final coupons = await ApiService.getMyCoupons();
    if (mounted) setState(() { _user = user; _coupons = coupons; _loading = false; });
  }

  Future<void> _logout() async {
    await ApiService.logout();
    if (mounted) {
      Navigator.pushAndRemoveUntil(context,
          MaterialPageRoute(builder: (_) => const HomeScreen()), (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    if (_user == null) return const LoginScreen();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: const Color(AppConfig.colorDark),
        title: const Text('Mon Compte', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: _logout,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Profil
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(AppConfig.colorDark), Color(AppConfig.colorTeal)],
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    width: 56, height: 56,
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
                    child: const Icon(Icons.person, color: Colors.white, size: 30),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_user!['name'] ?? '', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                      Text(_user!['email'] ?? '', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Stats
            Row(
              children: [
                _statCard('${_coupons.length}', 'Total coupons', Icons.confirmation_number),
                const SizedBox(width: 12),
                _statCard(
                  '${_coupons.where((c) => c.status == 'active').length}',
                  'Actifs',
                  Icons.check_circle_outline,
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Mes Coupons', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(AppConfig.colorDark))),
            const SizedBox(height: 12),
            if (_coupons.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    children: [
                      const Icon(Icons.confirmation_number_outlined, size: 60, color: Colors.grey),
                      const SizedBox(height: 12),
                      const Text('Aucun coupon pour l\'instant', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
              )
            else
              ..._coupons.map((c) => _couponTile(c)),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String value, String label, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8)]),
        child: Row(
          children: [
            Icon(icon, color: const Color(AppConfig.colorTeal), size: 28),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(AppConfig.colorDark))),
                Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showQrCode(Coupon c) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(
                color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            Text(c.deal?['title'] ?? 'Coupon',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold,
                    color: Color(AppConfig.colorDark)),
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text('Montrez ce QR code en boutique',
                style: TextStyle(fontSize: 13, color: Colors.grey[600])),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(AppConfig.colorTeal), width: 2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: QrImageView(
                data: c.code,
                version: QrVersions.auto,
                size: 220,
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: Color(AppConfig.colorDark),
                ),
                dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: Color(AppConfig.colorDark),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(c.code,
                style: const TextStyle(
                    fontFamily: 'monospace', fontSize: 22, fontWeight: FontWeight.bold,
                    color: Color(AppConfig.colorTeal), letterSpacing: 3)),
            const SizedBox(height: 8),
            Text('\$${c.paidPrice.toStringAsFixed(2)} CAD payé',
                style: TextStyle(fontSize: 13, color: Colors.grey[600])),
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }

  Widget _couponTile(Coupon c) {
    final isActive = c.status == 'active';
    return GestureDetector(
      onTap: isActive ? () => _showQrCode(c) : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6)],
          border: isActive ? Border.all(color: const Color(AppConfig.colorTeal).withOpacity(0.3)) : null,
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: c.deal?['image'] != null
                  ? CachedNetworkImage(
                      imageUrl: c.deal!['image'],
                      width: 56, height: 56, fit: BoxFit.cover,
                      placeholder: (_, __) => Container(width: 56, height: 56, color: const Color(0xFFE9ECEF)),
                      errorWidget: (_, __, ___) => Container(width: 56, height: 56,
                          color: const Color(0xFFE9ECEF),
                          child: const Icon(Icons.image_not_supported, color: Colors.grey, size: 24)),
                    )
                  : Container(width: 56, height: 56,
                      decoration: BoxDecoration(
                        color: isActive ? const Color(0xFFD4EDDA) : const Color(0xFFE2E3E5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.confirmation_number,
                          color: isActive ? const Color(0xFF155724) : Colors.grey, size: 24)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.deal?['title'] ?? 'Offre', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(c.code, style: const TextStyle(fontFamily: 'monospace', fontSize: 13, fontWeight: FontWeight.bold, color: Color(AppConfig.colorTeal))),
                  Text('\$${c.paidPrice.toStringAsFixed(2)} CAD payé', style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                ],
              ),
            ),
            if (isActive)
              Container(
                margin: const EdgeInsets.only(left: 8),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(AppConfig.colorTeal).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.qr_code, color: Color(AppConfig.colorTeal), size: 22),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E3E5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('Utilisé', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey[700])),
              ),
          ],
        ),
      ),
    );
  }
}
