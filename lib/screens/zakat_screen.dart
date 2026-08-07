import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../controllers/theme_controller.dart';
import '../l10n/gen/app_localizations.dart';
import '../services/ummah_api.dart';
import '../theme/badr.dart';
import '../widgets/live_sky_background.dart';

/// Zakat: the nisab thresholds at today's metal prices, and 2.5% of whatever
/// the user enters above them.
///
/// The arithmetic is done here, not by the API -- it is one multiplication,
/// and doing it locally means a cached price quote still produces a working
/// calculator with no network. The only thing fetched is the gold/silver
/// price, and the last fetched quote is kept and shown with its date.
class ZakatScreen extends StatefulWidget {
  const ZakatScreen({super.key});

  @override
  State<ZakatScreen> createState() => _ZakatScreenState();
}

class _ZakatScreenState extends State<ZakatScreen> {
  /// The currencies ummahapi quotes. Kept short deliberately.
  static const _currencies = ['USD', 'EUR', 'GBP', 'RUB', 'KZT', 'SAR', 'AED'];

  static const _zakatRate = 0.025;

  final _assetsController = TextEditingController();
  final _liabilitiesController = TextEditingController();

  String _currency = 'USD';
  late Future<NisabQuote?> _quote;

  /// Which metal's threshold decides whether zakat is due. Silver is the lower
  /// bar, so it captures more wealth -- the majority position for cash.
  bool _useSilverNisab = true;

  @override
  void initState() {
    super.initState();
    _quote = UmmahApi().nisab(_currency);
  }

  @override
  void dispose() {
    _assetsController.dispose();
    _liabilitiesController.dispose();
    super.dispose();
  }

  void _setCurrency(String currency) => setState(() {
    _currency = currency;
    _quote = UmmahApi().nisab(currency);
  });

  double _parse(TextEditingController controller) =>
      double.tryParse(controller.text.replaceAll(',', '.').trim()) ?? 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accent = context.watch<ThemeController>().sky.accent;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const LiveSkyBackground(),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
                  child: Row(
                    children: [
                      BadrBackButton(
                        onTap: () => Navigator.of(context).maybePop(),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Text(
                          l10n.zakatTitle.toUpperCase(),
                          style: Badr.eyebrow(size: 11, tracking: 0.14),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: FutureBuilder<NisabQuote?>(
                    future: _quote,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final quote = snapshot.data;
                      if (quote == null) {
                        // No network and nothing cached: the thresholds are
                        // priced in live metal, so there is no honest number
                        // to show. Say that instead of inventing one.
                        return _NoQuote(
                          message: l10n.zakatNoPricesMessage,
                          retryLabel: l10n.retryLabel,
                          accent: accent,
                          onRetry: () => setState(
                            () => _quote = UmmahApi().nisab(_currency),
                          ),
                        );
                      }
                      return _buildCalculator(l10n, accent, quote);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalculator(
    AppLocalizations l10n,
    Color accent,
    NisabQuote quote,
  ) {
    final money = NumberFormat.currency(
      name: quote.currency,
      symbol: '',
      decimalDigits: 2,
    );

    final assets = _parse(_assetsController);
    final liabilities = _parse(_liabilitiesController);
    final net = assets - liabilities;
    final nisab = _useSilverNisab ? quote.silverNisab : quote.goldNisab;
    final due = net >= nisab && net > 0 ? net * _zakatRate : 0.0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
      children: [
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            for (final currency in _currencies)
              BadrGlass(
                radius: 12,
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 8,
                ),
                active: currency == _currency,
                accent: accent,
                onTap: () => _setCurrency(currency),
                child: Text(
                  currency,
                  style: Badr.label(
                    size: 12,
                    color: currency == _currency
                        ? Colors.white
                        : Badr.textSecondary,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(l10n.zakatNisabHeader.toUpperCase(), style: Badr.eyebrow()),
        const SizedBox(height: 9),
        BadrGlass(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _NisabRow(
                label: l10n.zakatGoldNisab,
                detail: l10n.zakatNisabDetail(
                  85,
                  money.format(quote.goldPerGram),
                ),
                value: money.format(quote.goldNisab),
                selected: !_useSilverNisab,
                accent: accent,
                onTap: () => setState(() => _useSilverNisab = false),
              ),
              Container(height: 1, color: Badr.hairline),
              _NisabRow(
                label: l10n.zakatSilverNisab,
                detail: l10n.zakatNisabDetail(
                  595,
                  money.format(quote.silverPerGram),
                ),
                value: money.format(quote.silverNisab),
                selected: _useSilverNisab,
                accent: accent,
                onTap: () => setState(() => _useSilverNisab = true),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.zakatPricesAsOf(
            DateFormat.yMMMd().add_Hm().format(quote.asOf),
          ),
          style: Badr.sub(size: 10.5),
        ),
        const SizedBox(height: 20),
        Text(l10n.zakatYourWealthHeader.toUpperCase(), style: Badr.eyebrow()),
        const SizedBox(height: 9),
        _MoneyField(
          controller: _assetsController,
          label: l10n.zakatAssetsLabel,
          hint: l10n.zakatAssetsHint,
          onChanged: () => setState(() {}),
        ),
        const SizedBox(height: 9),
        _MoneyField(
          controller: _liabilitiesController,
          label: l10n.zakatLiabilitiesLabel,
          hint: l10n.zakatLiabilitiesHint,
          onChanged: () => setState(() {}),
        ),
        const SizedBox(height: 18),
        BadrGlass(
          active: due > 0,
          accent: accent,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                (net >= nisab && net > 0
                        ? l10n.zakatDueLabel
                        : l10n.zakatNotDueLabel)
                    .toUpperCase(),
                style: Badr.eyebrow().copyWith(color: accent),
              ),
              const SizedBox(height: 8),
              Text(
                '${money.format(due)} ${quote.currency}',
                style: const TextStyle(
                  fontSize: 30,
                  height: 1,
                  fontWeight: FontWeight.w200,
                  letterSpacing: -0.5,
                  color: Badr.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.zakatSummary(
                  money.format(net),
                  money.format(nisab),
                ),
                style: Badr.sub(size: 11.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(l10n.zakatDisclaimer, style: Badr.sub(size: 10.5)),
      ],
    );
  }
}

class _NisabRow extends StatelessWidget {
  final String label;
  final String detail;
  final String value;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _NisabRow({
    required this.label,
    required this.detail,
    required this.value,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(
            selected ? Icons.radio_button_checked : Icons.radio_button_off,
            size: 17,
            color: selected ? accent : Badr.textTertiary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Badr.label(size: 13)),
                const SizedBox(height: 3),
                Text(detail, style: Badr.sub(size: 10.5)),
              ],
            ),
          ),
          Text(value, style: Badr.label(size: 13, weight: FontWeight.w300)),
        ],
      ),
    ),
  );
}

class _MoneyField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final VoidCallback onChanged;

  const _MoneyField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
    style: Badr.label(size: 14),
    onChanged: (_) => onChanged(),
    decoration: InputDecoration(
      isDense: true,
      labelText: label,
      labelStyle: Badr.sub(size: 12),
      hintText: hint,
      hintStyle: Badr.sub(size: 12),
      filled: true,
      fillColor: Badr.glassFill,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Badr.glassBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Badr.glassBorder),
      ),
    ),
  );
}

class _NoQuote extends StatelessWidget {
  final String message;
  final String retryLabel;
  final Color accent;
  final VoidCallback onRetry;

  const _NoQuote({
    required this.message,
    required this.retryLabel,
    required this.accent,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cloud_off_outlined, size: 40, color: Badr.textTertiary),
          const SizedBox(height: 16),
          Text(message, textAlign: TextAlign.center, style: Badr.sub(size: 12.5)),
          const SizedBox(height: 18),
          BadrGlass(
            radius: 15,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            onTap: onRetry,
            child: Text(
              retryLabel.toUpperCase(),
              style: Badr.eyebrow(size: 10.5, tracking: 0.14).copyWith(
                color: accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
