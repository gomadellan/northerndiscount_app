import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../config/app_config.dart';
import '../config/translations.dart';
import '../models/deal.dart';
import '../services/api_service.dart';

class DealDetailScreen extends StatefulWidget {
  final String slug;
  const DealDetailScreen({super.key, required this.slug});

  @override
  State<DealDetailScreen> createState() => _DealDetailScreenState();
}

class _DealDetailScreenState extends State<DealDetailScreen> {
  Deal? _deal;
  bool _loading = true;
  int _qty = 1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final deal = await ApiService.getDeal(widget.slug);
    if (mounted) setState(() { _deal = deal; _loading = false; });
  }

  double get _total => (_deal?.discountedPrice ?? 0) * _qty * 1.13;

  void _buy() async {
    final token = await ApiService.getToken();
    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Connectez-vous pour acheter'), backgroundColor: Colors.orange),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Paiement Stripe — bientôt disponible sur mobile'), backgroundColor: Color(AppConfig.colorTeal)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_deal == null) return const Scaffold(body: Center(child: Text('Offre introuvable')));

    final deal = _deal!;
    final maxQty = deal.quantityLeft > 10 ? 10 : deal.quantityLeft;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: const Color(AppConfig.colorDark),
            iconTheme: const IconThemeData(color: Color(AppConfig.colorOrange)),
            flexibleSpace: FlexibleSpaceBar(
              background: deal.image != null
                  ? CachedNetworkImage(imageUrl: deal.image!, fit: BoxFit.cover)
                  : Container(color: const Color(AppConfig.colorDark)),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badge
                  if (deal.companyName != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: const Color(0xFFE3F4F2), borderRadius: BorderRadius.circular(20)),
                      child: Text(deal.companyName!, style: const TextStyle(color: Color(AppConfig.colorTeal), fontWeight: FontWeight.w600, fontSize: 12)),
                    ),
                  const SizedBox(height: 10),
                  Text(deal.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(AppConfig.colorDark))),
                  const SizedBox(height: 8),
                  // Prix
                  Row(
                    children: [
                      Text('\$${deal.discountedPrice.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(AppConfig.colorTeal))),
                      const SizedBox(width: 10),
                      Text('\$${deal.originalPrice.toStringAsFixed(2)}',
                          style: TextStyle(fontSize: 16, color: Colors.grey[500], decoration: TextDecoration.lineThrough)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: const Color(AppConfig.colorOrange), borderRadius: BorderRadius.circular(20)),
                        child: Text('-${deal.discountPercent}%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('${T.savings} \$${deal.savings.toStringAsFixed(2)}', style: TextStyle(color: Colors.green[700], fontSize: 13)),
                  const SizedBox(height: 16),
                  // Description
                  if (deal.shortDescription != null) ...[
                    Text(deal.shortDescription!, style: TextStyle(fontSize: 14, color: Colors.grey[700], height: 1.5)),
                    const SizedBox(height: 16),
                  ],
                  // Localisation
                  if (deal.city != null)
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 16, color: Color(AppConfig.colorTeal)),
                        const SizedBox(width: 4),
                        Text(deal.city!['name'] ?? '', style: const TextStyle(fontSize: 13, color: Color(AppConfig.colorTeal))),
                      ],
                    ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 12),
                  // Quantité
                  Row(
                    children: [
                      const Text('Quantité :', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(width: 12),
                      IconButton(
                        onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                        icon: const Icon(Icons.remove_circle_outline),
                        color: const Color(AppConfig.colorTeal),
                      ),
                      Text('$_qty', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      IconButton(
                        onPressed: _qty < maxQty ? () => setState(() => _qty++) : null,
                        icon: const Icon(Icons.add_circle_outline),
                        color: const Color(AppConfig.colorTeal),
                      ),
                      const Spacer(),
                      Text('${deal.quantityLeft} restant(s)',
                          style: TextStyle(fontSize: 12, color: deal.quantityLeft < 10 ? Colors.red : Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Bouton acheter
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _buy,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(AppConfig.colorTeal),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text('Acheter maintenant — \$${_total.toStringAsFixed(2)} CAD',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Center(child: Text('Taxes 13% incluses', style: TextStyle(fontSize: 11, color: Colors.grey))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
