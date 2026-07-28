import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/prayer_settings_controller.dart';
import '../l10n/gen/app_localizations.dart';

/// Lets the user type coordinates directly when automatic (GPS/browser)
/// location isn't available or isn't cooperating -- a real, reproducible
/// failure mode on desktop browsers and expected to also occur inside
/// Telegram's embedded WebView.
class ManualLocationScreen extends StatefulWidget {
  const ManualLocationScreen({super.key});

  @override
  State<ManualLocationScreen> createState() => _ManualLocationScreenState();
}

class _ManualLocationScreenState extends State<ManualLocationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _latController;
  late final TextEditingController _lngController;

  @override
  void initState() {
    super.initState();
    final settings = context.read<PrayerSettingsController>();
    _latController = TextEditingController(
      text: settings.manualLatitude?.toString() ?? '',
    );
    _lngController = TextEditingController(
      text: settings.manualLongitude?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  double? _parseCoordinate(String? value, double min, double max) {
    if (value == null) return null;
    final parsed = double.tryParse(value.trim());
    if (parsed == null || parsed < min || parsed > max) return null;
    return parsed;
  }

  void _save(AppLocalizations l10n) {
    if (!_formKey.currentState!.validate()) return;
    final latitude = _parseCoordinate(_latController.text, -90, 90)!;
    final longitude = _parseCoordinate(_lngController.text, -180, 180)!;
    context.read<PrayerSettingsController>().setManualLocation(
      latitude,
      longitude,
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.manualLocationTitle)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l10n.manualLocationDescription),
            const SizedBox(height: 24),
            TextFormField(
              controller: _latController,
              decoration: InputDecoration(
                labelText: l10n.manualLocationLatitudeLabel,
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              validator: (value) =>
                  _parseCoordinate(value, -90, 90) == null
                      ? l10n.manualLocationInvalidMessage
                      : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _lngController,
              decoration: InputDecoration(
                labelText: l10n.manualLocationLongitudeLabel,
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              validator: (value) =>
                  _parseCoordinate(value, -180, 180) == null
                      ? l10n.manualLocationInvalidMessage
                      : null,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => _save(l10n),
              child: Text(l10n.manualLocationSaveButton),
            ),
          ],
        ),
      ),
    );
  }
}
