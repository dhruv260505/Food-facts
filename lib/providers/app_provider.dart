import 'package:flutter/material.dart';
import 'package:openfoodfacts/openfoodfacts.dart';
import 'package:hive/hive.dart'; //
import 'package:food/models/history_item.dart';
import 'package:food/services/local_database.dart';
import 'package:food/services/gemini_api.dart';

class AppProvider with ChangeNotifier {
  Product? _currentProduct;
  bool _isLoading = false;
  String? _aiAdvice;
  String? _allergyWarning;

  final GeminiService _geminiService = GeminiService();


  List<String> _userAllergies = [];
  final List<String> availableAllergies = [
    'Milk', 'Peanuts', 'Gluten', 'Soy', 'Egg', 'Fish', 'Shellfish', 'Tree Nuts', 'Wheat', 'Yeast'
  ];

  Product? get currentProduct => _currentProduct;
  bool get isLoading => _isLoading;
  String? get aiAdvice => _aiAdvice;
  String? get allergyWarning => _allergyWarning;
  List<String> get userAllergies => _userAllergies;


  AppProvider() {
    _loadAllergies();
  }


  void _loadAllergies() {
    _userAllergies = List<String>.from(
        Hive.box('user_settings').get('allergies', defaultValue: <String>[])
    );
    notifyListeners();
  }

  void toggleAllergy(String allergy) {
    String lowerAllergy = allergy.toLowerCase();
    if (_userAllergies.contains(lowerAllergy)) {
      _userAllergies.remove(lowerAllergy);
    } else {
      _userAllergies.add(lowerAllergy);
    }

    var settingsBox = Hive.box('user_settings');
    settingsBox.put('allergies', _userAllergies);

    notifyListeners();
  }

  Future<void> searchProduct(String barcode) async {
    await _searchProduct(QueryType.barcode, barcode);
  }

  Future<void> scanBarcode(String barcode) async {
    await _searchProduct(QueryType.barcode, barcode);
  }

  Future<void> searchByName(String name) async {
    await _searchProduct(QueryType.name, name);
  }

  Future<void> _searchProduct(QueryType type, String query) async {
    _isLoading = true;
    _currentProduct = null;
    _aiAdvice = "Searching product...";
    _allergyWarning = null;
    notifyListeners();

    try {
      Product? productResult;
      if (type == QueryType.barcode) {
        final config = ProductQueryConfiguration(
          query,
          language: OpenFoodFactsLanguage.ENGLISH,
          version: ProductQueryVersion.v3,
          fields: [
            ProductField.NAME, ProductField.BARCODE, ProductField.IMAGE_FRONT_URL,
            ProductField.INGREDIENTS_TEXT, ProductField.NUTRISCORE, ProductField.NUTRIMENTS,
          ],
        );
        final result = await OpenFoodAPIClient.getProductV3(config);
        productResult = result.product;
      } else {
        final config = ProductSearchQueryConfiguration(
          parametersList: [SearchTerms(terms: [query])],
          language: OpenFoodFactsLanguage.ENGLISH,
          version: ProductQueryVersion.v3,
          fields: [
            ProductField.NAME, ProductField.BARCODE, ProductField.IMAGE_FRONT_URL,
            ProductField.INGREDIENTS_TEXT, ProductField.NUTRISCORE, ProductField.NUTRIMENTS,
          ],
        );
        final result = await OpenFoodAPIClient.searchProducts(null, config);
        if (result.products != null && result.products!.isNotEmpty) {
          productResult = result.products!.first;
        }
      }

      if (productResult != null) {
        _currentProduct = productResult;

        // ALLERGY CHECK logic using the dynamic _userAllergies list
        List<String> foundAllergies = [];
        String ingredients = (_currentProduct!.ingredientsText ?? '').toLowerCase();
        if (ingredients.isNotEmpty) {
          for (String allergy in _userAllergies) {
            if (ingredients.contains(allergy)) {
              foundAllergies.add(allergy);
            }
          }
        }

        if (foundAllergies.isNotEmpty) {
          _allergyWarning = "🚨 WARNING: Contains ${foundAllergies.join(', ')}!";
        }

        _aiAdvice = "Product Found! Getting AI Advice...";
        notifyListeners();

        try {
          _aiAdvice = await _geminiService.getDietaryAdvice(
            productName: _currentProduct!.productName ?? "Unknown Product",
            nutriscore: _currentProduct!.nutriscore ?? "N/A",
            ingredientsText: _currentProduct!.ingredientsText ?? "Ingredients not listed",
          );
        } catch (e) {
          _aiAdvice = "Unable to connect to AI.";
        }

        try {
          final item = HistoryItem(
            barcode: _currentProduct!.barcode ?? query,
            name: _currentProduct!.productName ?? "Unknown",
            imageUrl: _currentProduct!.imageFrontUrl ?? "",
            scannedAt: DateTime.now(),
          );
          await LocalDatabase.saveProduct(item);
        } catch (e) {
          debugPrint("Database Error: $e");
        }
      } else {
        _aiAdvice = "Product not found.";
      }
    } catch (e) {
      _aiAdvice = "Connection Error.";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

enum QueryType { barcode, name }