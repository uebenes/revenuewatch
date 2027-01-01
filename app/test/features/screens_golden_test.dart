// Goldens hell/dunkel für Screens außerhalb des Mockups (redesign-v2 Task 2.5).
import 'package:flutter/material.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/features/customers/customer_detail_page.dart';
import 'package:revenuewatch/features/customers/customers_page.dart';
import 'package:revenuewatch/sources/demo/demo_generator.dart';
import 'package:revenuewatch/features/onboarding/onboarding.dart';
import 'package:revenuewatch/features/premium/premium.dart';
import 'package:revenuewatch/features/premium/premium_page.dart';

import '../helpers/fake_http.dart';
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

    // Kundensicht im Demo-Modus (customer-lifecycle-view 5.6).
    Future<void> settle(WidgetTester t) async {
      for (var i = 0; i < 5; i++) {
        await t.pumpAndSettle();
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
      }
      await t.pumpAndSettle();
    }

    Future<void> customers(WidgetTester t, Widget page, String name, {double height = 1400}) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await t.binding.setSurfaceSize(Size(400, height));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        themed(
          page,
          brightness: b,
          demo: true,
          scroll: false,
          overrides: [
            databaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(FakeClock(DateTime.utc(2026, 12, 9, 14))),
          ],
        ),
      );
      await settle(t);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/${name}_${b.name}.png'));
    }

    testWidgets('Golden Kunden ${b.name}', (t) => customers(t, const CustomersPage(), 'customers'));

    testWidgets(
      'Golden Kundendetail ${b.name}',
      (t) => customers(
        t,
        CustomerDetailPage(project: 'demo-tracker', appUserId: demoCustomerId(6)),
        'customer_detail',
        height: 1900,
      ),
    );
  }
}
