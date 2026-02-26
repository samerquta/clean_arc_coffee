/// CoffeeShop Card Widget
///
/// Displays a single coffee shop in a card format.
///
/// **Performance Optimizations:**
/// - Uses const constructor where possible
/// - CachedNetworkImage for efficient image loading
/// - Minimal rebuilds with proper widget structure
library;

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../domain/entities/coffee_shop.dart';

/// A card widget displaying coffee shop information.
///
/// **Usage:**
/// ```dart
/// CoffeeShopCard(
///   shop: coffeeShop,
///   onTap: () => Navigator.pushNamed(context, '/shop/${coffeeShop.id}'),
/// )
/// ```
class CoffeeShopCard extends StatelessWidget {
  /// The coffee shop to display.
  final CoffeeShop shop;

  /// Callback when the card is tapped.
  final VoidCallback onTap;

  const CoffeeShopCard({
    super.key,
    required this.shop,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Shop image with 16:9 aspect ratio
            AspectRatio(
              aspectRatio: 16 / 9,
              child: _buildShopImage(),
            ),

            // Shop info
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Shop name
                  Text(
                    shop.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 8),

                  // Rating and delivery time row
                  Row(
                    children: [
                      // Rating
                      _buildRatingBadge(theme),

                      const SizedBox(width: 16),

                      // Delivery time
                      _buildDeliveryTime(theme),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the shop image with loading and error states.
  Widget _buildShopImage() {
    return CachedNetworkImage(
      imageUrl: shop.imageUrl,
      fit: BoxFit.cover,
      placeholder: (context, url) => Container(
        color: Colors.grey[200],
        child: const Center(
          child: CircularProgressIndicator.adaptive(),
        ),
      ),
      errorWidget: (context, url, error) => Container(
        color: Colors.grey[200],
        child: const Icon(
          Icons.storefront,
          size: 48,
          color: Colors.grey,
        ),
      ),
    );
  }

  /// Builds the rating badge with star icon.
  Widget _buildRatingBadge(ThemeData theme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.star,
          size: 18,
          color: Colors.amber,
        ),
        const SizedBox(width: 4),
        Text(
          shop.rating.toStringAsFixed(1),
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  /// Builds the delivery time indicator.
  Widget _buildDeliveryTime(ThemeData theme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.access_time,
          size: 18,
          color: theme.colorScheme.secondary,
        ),
        const SizedBox(width: 4),
        Text(
          '${shop.deliveryTimeMinutes} min',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.secondary,
          ),
        ),
      ],
    );
  }
}
