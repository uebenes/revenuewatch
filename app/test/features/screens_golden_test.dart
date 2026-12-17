// Goldens hell/dunkel für Screens außerhalb des Mockups (redesign-v2 Task 2.5).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/features/onboarding/onboarding.dart';
import 'package:revenuewatch/features/premium/premium.dart';
import 'package:revenuewatch/features/premium/premium_page.dart';

import '../helpers/themed.dart';

class _Purchases implements PurchasesGateway {
  @override
  bool get available => true;
  @override
  Future<void> configure() async {}
  @override
  Future<bool> fetchPremium() async => false;
  @override
  Stream<bool> get changes => const Stream.empty();
  @override
  Future<PremiumProduct?> product() async => const PremiumProduct(priceString: '4,99 €');
  @override
  Future<PurchaseOutcome> buy() async => PurchaseOutcome.purchased;
  @override
  Future<PurchaseOutcome> restore() async => PurchaseOutcome.nothingToRestore;
}

void main() {
  for (final b in Brightness.values) {
    testWidgets('Golden Onboarding ${b.name}', (t) async {
      await t.binding.setSurfaceSize(const Size(400, 800));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(themed(const OnboardingFlow(), brightness: b, scroll: false));
      await t.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/onboarding_${b.name}.png'));
    });

    testWidgets('Golden Premium ${b.name}', (t) async {
      await t.binding.setSurfaceSize(const Size(400, 800));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        themed(
          const PremiumPage(),
          brightness: b,
          scroll: false,
          overrides: [purchasesGatewayProvider.overrideWithValue(_Purchases())],
        ),
      );
      await t.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/premium_${b.name}.png'));
    });
  }
}
