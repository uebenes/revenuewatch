/// App-Sperre (local-cache/secure-credentials, 13.2): Face ID, Fingerabdruck
/// oder Geräte-Code beim Start und nach mehr als 5 Minuten im Hintergrund;
/// verdeckte Vorschau im App-Umschalter.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../../app/providers.dart';
import '../../core/log.dart';
import '../../core/logo.dart';
import '../../core/theme.dart';
import '../../l10n/generated/app_localizations.dart';

/// Sperre greift nach mehr als dieser Zeit im Hintergrund.
const appLockGrace = Duration(minutes: 5);

abstract class DeviceAuth {
  Future<bool> isSupported();
  Future<bool> authenticate(String reason);
}

class LocalDeviceAuth implements DeviceAuth {
  final _auth = LocalAuthentication();

  @override
  Future<bool> isSupported() async {
    try {
      return await _auth.isDeviceSupported();
    } catch (e) {
      AppLog.error('Geräte-Authentifizierung prüfen', e.runtimeType);
      return false;
    }
  }

  @override
  Future<bool> authenticate(String reason) async {
    try {
      // Biometrie oder Geräte-Code (biometricOnly: false).
      return await _auth.authenticate(localizedReason: reason, persistAcrossBackgrounding: true);
    } catch (e) {
      AppLog.error('Entsperren', e.runtimeType);
      return false;
    }
  }
}

final deviceAuthProvider = Provider<DeviceAuth>((ref) => LocalDeviceAuth());

/// Entscheidet, ob nach der Rückkehr gesperrt werden muss.
bool shouldLockOnResume({required bool enabled, required DateTime? backgroundedAt, required DateTime now}) =>
    enabled && backgroundedAt != null && now.difference(backgroundedAt) > appLockGrace;

class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate> with WidgetsBindingObserver {
  late bool _locked = ref.read(settingsProvider).appLock;
  bool _obscured = false;
  bool _authenticating = false;
  DateTime? _backgroundedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (_locked) WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Der eigene Entsperrdialog löst inactive/resumed aus: nicht neu sperren.
    if (_authenticating) return;
    final enabled = ref.read(settingsProvider).appLock;
    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        if (enabled && !_obscured) setState(() => _obscured = true);
        if (state != AppLifecycleState.inactive) _backgroundedAt ??= ref.read(clockProvider).now();
      case AppLifecycleState.resumed:
        final lock = shouldLockOnResume(
          enabled: enabled,
          backgroundedAt: _backgroundedAt,
          now: ref.read(clockProvider).now(),
        );
        _backgroundedAt = null;
        setState(() {
          _obscured = false;
          if (lock) _locked = true;
        });
        if (lock) _unlock();
      case AppLifecycleState.detached:
        break;
    }
  }

  Future<void> _unlock() async {
    if (_authenticating || !mounted) return;
    final l = AppLocalizations.of(context);
    _authenticating = true;
    final ok = await ref.read(deviceAuthProvider).authenticate(l.unlockReason);
    _authenticating = false;
    if (ok && mounted) setState(() => _locked = false);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = ref.watch(settingsProvider.select((s) => s.appLock));
    final l = AppLocalizations.of(context);
    final locked = enabled && _locked;
    return Stack(
      fit: StackFit.expand,
      children: [
        // Gesperrte Inhalte sind weder sichtbar noch für Screenreader erreichbar.
        ExcludeSemantics(
          excluding: locked,
          child: Offstage(offstage: locked, child: widget.child),
        ),
        if (locked)
          _LockScreen(onUnlock: _unlock, title: l.lockedTitle, unlock: l.unlock)
        else if (enabled && _obscured)
          const _PrivacyCover(),
      ],
    );
  }
}

class _PrivacyCover extends StatelessWidget {
  const _PrivacyCover();

  @override
  Widget build(BuildContext context) => ColoredBox(
    key: const ValueKey('privacy-cover'),
    color: context.rw.bg,
    child: const Center(child: LogoMark(size: 72)),
  );
}

class _LockScreen extends StatelessWidget {
  const _LockScreen({required this.onUnlock, required this.title, required this.unlock});
  final VoidCallback onUnlock;
  final String title;
  final String unlock;

  @override
  Widget build(BuildContext context) => Material(
    key: const ValueKey('lock-screen'),
    color: context.rw.bg,
    child: SafeArea(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const LogoMark(size: 72),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 24),
            FilledButton.icon(onPressed: onUnlock, icon: const Icon(Icons.lock_open), label: Text(unlock)),
          ],
        ),
      ),
    ),
  );
}
