import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

import '../services/khata_store.dart';

class PinLockScreen extends StatefulWidget {
  const PinLockScreen({super.key});

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  final LocalAuthentication _localAuth = LocalAuthentication();
  String _pin = '';
  String _error = '';

  void _addDigit(String d) {
    if (_pin.length >= 4) return;
    final store = KhataScope.of(context);
    setState(() {
      _pin += d;
      _error = '';
    });
    if (_pin.length == 4) {
      if (_pin == store.settings.pinCode) {
        store.unlockApp();
      } else {
        setState(() {
          _pin = '';
          _error = store.t('pinWrong');
        });
      }
    }
  }

  void _backspace() {
    if (_pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  Future<void> _tryBiometric() async {
    final store = KhataScope.of(context);
    try {
      final supported =
          await _localAuth.canCheckBiometrics || await _localAuth.isDeviceSupported();
      if (!supported) return;
      final ok = await _localAuth.authenticate(
        localizedReason: 'Unlock Khata Pro',
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
      if (ok && mounted) store.unlockApp();
    } on LocalAuthException catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Biometric unavailable (${e.code.name})');
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Biometric unlock unavailable on this device.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = KhataScope.of(context);
    final accent = Theme.of(context).colorScheme.primary;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: accent.withValues(alpha: 0.16),
                child: Icon(Icons.lock_rounded, color: accent, size: 34),
              ),
              const SizedBox(height: 16),
              Text(
                store.t('pinEnter'),
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                store.t('pinHint'),
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (i) {
                  final filled = i < _pin.length;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled ? accent : Colors.transparent,
                      border: Border.all(
                        color: filled ? accent : Colors.grey,
                        width: 2,
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 20,
                child: Text(
                  _error,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: 260,
                child: GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.25,
                  children: [
                    ...['1', '2', '3', '4', '5', '6', '7', '8', '9'].map(
                      (d) => FilledButton.tonal(
                        onPressed: () => _addDigit(d),
                        child: Text(
                          d,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: store.settings.biometricEnabled
                          ? _tryBiometric
                          : null,
                      icon: Icon(Icons.fingerprint_rounded, color: accent),
                      iconSize: 30,
                    ),
                    FilledButton.tonal(
                      onPressed: () => _addDigit('0'),
                      child: const Text(
                        '0',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _backspace,
                      icon: const Icon(Icons.backspace_outlined),
                    ),
                  ],
                ),
              ),
              if (store.settings.biometricEnabled) ...[
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: _tryBiometric,
                  icon: const Icon(Icons.fingerprint_rounded),
                  label: Text(store.t('unlockBio')),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
