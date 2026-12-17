/// Kaufseite: Store-Preis, Einmalkauf-Erklärung, Kaufen, Wiederherstellen.
/// Keine Werbung auf dieser Seite (der Banner liegt nur in der Shell).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import 'premium.dart';
import '../common/glass.dart';

class PremiumPage extends ConsumerStatefulWidget {
  const PremiumPage({super.key});

  @override
  ConsumerState<PremiumPage> createState() => _PremiumPageState();
}

class _PremiumPageState extends ConsumerState<PremiumPage> {
  PremiumProduct? _product;
  bool _loadingProduct = true;
  bool _busy = false;
  bool _pending = false;

  @override
  void initState() {
    super.initState();
    _loadProduct();
  }

  Future<void> _loadProduct() async {
    final p = await ref.read(purchasesGatewayProvider).product();
    if (!mounted) return;
    setState(() {
      _product = p;
      _loadingProduct = false;
    });
  }

  Future<void> _run(Future<PurchaseOutcome> Function() action) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final r = await action();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _pending = r == PurchaseOutcome.pending;
    });
    final text = switch (r) {
      PurchaseOutcome.purchased => l.purchaseThanks,
      PurchaseOutcome.pending => l.purchasePending,
      PurchaseOutcome.nothingToRestore => l.nothingToRestore,
      PurchaseOutcome.failed => l.purchaseError,
      PurchaseOutcome.cancelled => null, // Abbruch: still
    };
    if (text != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final premium = ref.watch(premiumProvider);
    final service = ref.read(premiumServiceProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.premiumTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GlassCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(Icons.workspace_premium_outlined, size: 48, color: context.rw.text),
                const SizedBox(height: 12),
                Text(l.premiumBody, textAlign: TextAlign.center),
                const SizedBox(height: 20),
                if (premium)
                  Text(
                    l.premiumActive,
                    key: const ValueKey('premium-active'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.rw.upText, fontWeight: FontWeight.w600),
                  )
                else ...[
                  if (_pending)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        l.purchasePending,
                        key: const ValueKey('premium-pending'),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  if (_loadingProduct)
                    const Center(child: CircularProgressIndicator())
                  else if (_product == null)
                    Text(l.priceUnavailable, key: const ValueKey('premium-no-price'), textAlign: TextAlign.center)
                  else
                    FilledButton(
                      key: const ValueKey('premium-buy'),
                      onPressed: _busy ? null : () => _run(service.buy),
                      child: Text(l.buy(_product!.priceString)),
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (!premium)
            TextButton(
              key: const ValueKey('premium-restore'),
              onPressed: _busy ? null : () => _run(service.restore),
              child: Text(l.restorePurchases),
            ),
        ],
      ),
    );
  }
}

/// Über den Root-Navigator, damit die Kaufseite Banner und Tab-Leiste der
/// Shell überdeckt (keine Werbung auf der Kaufseite).
Future<void> openPremium(BuildContext context) =>
    Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(builder: (_) => const PremiumPage()));
