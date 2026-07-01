import 'package:flutter/material.dart';
import '../../../core/theme/color.dart';

class StoryAvatar extends StatelessWidget {
  final String imageUrl;
  final String label;
  final bool isViewed; // true = border abu-abu, false = border gradient
  final VoidCallback onTap;

  const StoryAvatar({
    super.key,
    required this.imageUrl,
    required this.label,
    required this.isViewed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 90,
        child: Column(
          children: [
            Container(
              width: 90,
              height: 90,
              padding: const EdgeInsets.all(2.5), // jarak ring ke foto
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: isViewed
                    ? null
                    : const LinearGradient(
                        colors: igGradient, // <- fix: tanpa "AppColors."
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                color: isViewed ? cardBorder : null, // <- fix: tanpa "AppColors."
              ),
              child: Container(
                padding: const EdgeInsets.all(0), // jarak putih antara ring & foto
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
                child: ClipOval(
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: placeholder, // <- fix: bukan "igGra.placeholder"
                      child: const Icon(Icons.person, color: Colors.grey),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}