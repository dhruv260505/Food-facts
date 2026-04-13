import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:openfoodfacts/openfoodfacts.dart';
import '../../providers/app_provider.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final product = provider.currentProduct;

    if (product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('No product found!')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Details'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (product.imageFrontUrl != null)
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: CachedNetworkImage(
                    imageUrl: product.imageFrontUrl!,
                    height: 200,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => const CircularProgressIndicator(),
                    errorWidget: (context, url, error) => const Icon(Icons.image_not_supported, size: 100),
                  ),
                ),
              ),
            const SizedBox(height: 20),

            Text(
              product.productName ?? 'Unknown Product',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            if (provider.allergyWarning != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  border: Border.all(color: Colors.red, width: 2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 30),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        provider.allergyWarning!,
                        style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            if (product.nutriscore != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: _getNutriscoreColor(product.nutriscore!),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Nutriscore: ${product.nutriscore!.toUpperCase()}',
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            const SizedBox(height: 20),

            if (product.nutriments != null) ...[
              const Row(
                children: [
                  Icon(Icons.pie_chart, color: Colors.blue),
                  SizedBox(width: 8),
                  Text(
                    'Nutrition Facts (per 100g)',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  // FIXED: surfaceContainerHighest used instead of surfaceVariant
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                  // FIXED: withValues used instead of withOpacity
                  border: Border.all(color: Colors.blue.withValues(alpha: 0.5)),
                ),
                child: Column(
                  children: [
                    _buildNutrientRow(product, '⚡ Energy', Nutrient.energyKCal, 'kcal'),
                    const Divider(),
                    _buildNutrientRow(product, '🥩 Proteins', Nutrient.proteins, 'g'),
                    _buildNutrientRow(product, '🍞 Carbohydrates', Nutrient.carbohydrates, 'g'),
                    _buildNutrientRow(product, '🍬 Sugars', Nutrient.sugars, 'g'),
                    const Divider(),
                    _buildNutrientRow(product, '🧈 Total Fat', Nutrient.fat, 'g'),
                    _buildNutrientRow(product, '🥓 Saturated Fat', Nutrient.saturatedFat, 'g'),
                    const Divider(),
                    _buildNutrientRow(product, '🌾 Fiber', Nutrient.fiber, 'g'),
                    _buildNutrientRow(product, '🧂 Salt', Nutrient.salt, 'g'),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            if (product.ingredientsText != null && product.ingredientsText!.isNotEmpty) ...[
              const Text(
                '📝 Ingredients',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                product.ingredientsText!,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNutrientRow(Product product, String label, Nutrient nutrient, String unit) {
    final double? value = product.nutriments?.getValue(nutrient, PerSize.oneHundredGrams);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(
            value == null ? '-' : '${value.toStringAsFixed(1)} $unit',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Color _getNutriscoreColor(String score) {
    switch (score.toLowerCase()) {
      case 'a': return Colors.green[800]!;
      case 'b': return Colors.lightGreen;
      case 'c': return Colors.yellow[700]!;
      case 'd': return Colors.orange;
      case 'e': return Colors.red;
      default: return Colors.grey;
    }
  }
}