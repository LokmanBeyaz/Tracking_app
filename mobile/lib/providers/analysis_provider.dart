import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:tracking_app/models/product_model.dart';
import 'package:tracking_app/providers/product_provider.dart';

class AnalysisState {
  final List<ProductModel> allProducts;
  final List<ProductModel> opportunities;
  final List<ProductModel> trackingOnly;
  final double totalSavings;
  final double maxDropPercent;
  final List<MapEntry<String, int>> sortedPlatforms;

  AnalysisState({
    required this.allProducts,
    required this.opportunities,
    required this.trackingOnly,
    required this.totalSavings,
    required this.maxDropPercent,
    required this.sortedPlatforms,
  });

  factory AnalysisState.initial() {
    return AnalysisState(
      allProducts: [],
      opportunities: [],
      trackingOnly: [],
      totalSavings: 0,
      maxDropPercent: 0,
      sortedPlatforms: [],
    );
  }
}

class AnalysisController extends StateNotifier<AnalysisState> {
  AnalysisController(List<ProductModel> products)
    : super(AnalysisState.initial()) {
    updateData(products);
  }

  void updateData(List<ProductModel> products) {
    final opportunities = products
        .where((p) => p.currentPrice < p.targetPrice)
        .toList();
    final trackingOnly = products
        .where((p) => p.currentPrice >= p.targetPrice)
        .toList();

    double totalSavings = 0;
    double maxDropPercent = 0;

    for (var p in opportunities) {
      totalSavings += (p.targetPrice - p.currentPrice);
      double dropPercent =
          ((p.targetPrice - p.currentPrice) / p.targetPrice) * 100;
      if (dropPercent > maxDropPercent) maxDropPercent = dropPercent;
    }

    final platformMap = <String, int>{};
    for (var p in products) {
      final site = p.sellerName;
      platformMap[site] = (platformMap[site] ?? 0) + 1;
    }

    final sortedPlatforms = platformMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    state = AnalysisState(
      allProducts: products,
      opportunities: opportunities,
      trackingOnly: trackingOnly,
      totalSavings: totalSavings,
      maxDropPercent: maxDropPercent,
      sortedPlatforms: sortedPlatforms,
    );
  }

  Color getPlatformColor(String platform) {
    if (platform.contains("Trendyol")) return Colors.orange;
    if (platform.contains("Amazon")) return Colors.amber;
    if (platform.contains("Hepsiburada")) return Colors.deepOrange;
    if (platform.contains("N11")) return Colors.purple;
    return const Color(0xFF2563EB); // AppTheme.primaryBlue default
  }
}

final analysisProvider =
    StateNotifierProvider<AnalysisController, AnalysisState>((ref) {
      final products = ref.watch(productProvider).products;
      return AnalysisController(products);
    });
