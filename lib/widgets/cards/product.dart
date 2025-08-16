import 'package:flutter/material.dart';

class ProductCard extends StatelessWidget {
  final String name;
  final String quantity;
  final String imagePath;
  final bool hasBadge;

  const ProductCard({
    super.key,
    required this.name,
    required this.quantity,
    required this.imagePath,
    this.hasBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black.withOpacity(0.02)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            Text(
              quantity,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
            Expanded(
              child: Center(
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Image.asset(
                      imagePath,
                      fit: BoxFit.contain,
                    ),
                    if (hasBadge)
                      Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          color: Colors.black,
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.add,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check,
                color: Colors.transparent,
                size: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
