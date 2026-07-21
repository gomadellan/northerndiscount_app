import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/deal.dart';
import '../config/app_config.dart';

class DealCard extends StatelessWidget {
  final Deal deal;
  final VoidCallback onTap;

  const DealCard({super.key, required this.deal, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 3))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                  child: deal.image != null
                      ? CachedNetworkImage(
                          imageUrl: deal.image!,
                          height: 160,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(height: 160, color: const Color(0xFFE9ECEF)),
                          errorWidget: (_, __, ___) => Container(height: 160, color: const Color(0xFFE9ECEF),
                              child: const Icon(Icons.image_not_supported, color: Colors.grey)),
                        )
                      : Container(height: 160, color: const Color(0xFFE9ECEF),
                          child: const Icon(Icons.local_offer, color: Colors.grey, size: 40)),
                ),
                // Badge réduction
                Positioned(
                  top: 10, left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(AppConfig.colorOrange),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('-${deal.discountPercent}%',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ),
              ],
            ),
            // Infos
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (deal.companyName != null)
                    Text(deal.companyName!, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                  const SizedBox(height: 4),
                  Text(deal.title,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Color(AppConfig.colorDark)),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Text('\$${deal.discountedPrice.toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(AppConfig.colorTeal))),
                  Text('\$${deal.originalPrice.toStringAsFixed(0)}',
                      style: TextStyle(fontSize: 11, color: Colors.grey[500], decoration: TextDecoration.lineThrough)),
                  if (deal.city != null)
                    Row(children: [
                      const Icon(Icons.location_on, size: 10, color: Color(AppConfig.colorTeal)),
                      const SizedBox(width: 2),
                      Text(deal.city!['name'] ?? '', style: const TextStyle(fontSize: 10, color: Color(AppConfig.colorTeal))),
                    ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
