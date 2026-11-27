import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/models.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/brand_widgets.dart';

enum _Mode { choose, create, join, ai }

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  _Mode _mode = _Mode.choose;
  bool _busy = false;
  String? _error;

  final _houseName = TextEditingController();
  final _code = TextEditingController();
  final _key = TextEditingController();
  CountryOption? _country;
  CityOption? _city;
  String _language = 'en';
  final Map<String, int> _profile = {
    'adults': 2,
    'children': 0,
    'babies': 0,
    'pets': 0,
  };
  final Set<String> _diet = {};
  Map<String, dynamic>? _preview;
  String? _createdHouseId;
  String? _inviteCode;

  static const _diets = [
    'halal',
    'kosher',
    'vegetarian',
    'vegan',
    'gluten-free',
    'lactose-free',
    'nut-free',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final pending = await ref
          .read(databaseProvider)
          .getSetting('pendingJoinCode');
      if (pending != null && pending.isNotEmpty && mounted) {
        final code = pending
            .replaceAll(RegExp('[^A-Za-z0-9]'), '')
            .toUpperCase();
        _code.text = code.length == 8
            ? '${code.substring(0, 4)}-${code.substring(4)}'
            : pending;
        setState(() => _mode = _Mode.join);
        await _loadPreview();
      }
    });
  }

  @override
  void dispose() {
    _houseName.dispose();
    _code.dispose();
    _key.dispose();
    super.dispose();
  }

  Future<void> _pickCountry() async {
    final countries = await ref.read(countriesProvider.future);
    if (!mounted) return;
    final selected = await showModalBottomSheet<CountryOption>(
      context: context,
      isScrollControlled: true,
      builder: (context) =>
          _CountryPicker(countries: countries, language: _language),
    );
    if (selected != null) {
      setState(() {
        _country = selected;
        _city = null;
        _language =
            selected.languages.contains('ar') &&
                selected.languages.first == 'ar'
            ? 'ar'
            : 'en';
      });
    }
  }

  Future<void> _pickCity() async {
    final country = _country;
    if (country == null) return;
    final selected = await showModalBottomSheet<CityOption>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _CityPicker(country: country.iso2),
    );
    if (selected != null) setState(() => _city = selected);
  }

  Future<void> _create() async {
    final l10n = AppLocalizations.of(context);
    if (_houseName.text.trim().isEmpty || _country == null || _city == null) {
      setState(() => _error = l10n.chooseNameCountryCity);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final data = await ref
          .read(apiClientProvider)
          .createHouse(
            name: _houseName.text.trim(),
            countryCode: _country!.iso2,
            cityGeonameId: _city!.geonameId,
            language: _language,
            profile: _profile,
            diet: _diet.toList(),
          );
      final house = (data['house'] as Map).cast<String, dynamic>();
      _createdHouseId = house['id'] as String;
      _inviteCode = data['inviteCode'] as String?;
      await ref.read(sessionControllerProvider.notifier).refresh();
      await ref.read(activeHouseIdProvider.notifier).select(_createdHouseId!);
      if (!mounted) return;
      setState(() => _mode = _Mode.ai);
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (_error != null) {
      // keep the message visible
      debugPrint(l10n.error);
    }
  }

  Future<void> _loadPreview() async {
    setState(() {
      _busy = true;
      _error = null;
      _preview = null;
    });
    try {
      final data = await ref
          .read(apiClientProvider)
          .joinPreview(_code.text.replaceAll('-', ''));
      setState(() => _preview = data);
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _join() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final data = await ref
          .read(apiClientProvider)
          .joinHouse(_code.text.replaceAll('-', ''));
      final house = (data['house'] as Map).cast<String, dynamic>();
      await ref.read(databaseProvider).deleteSetting('pendingJoinCode');
      await ref.read(sessionControllerProvider.notifier).refresh();
      await ref
          .read(activeHouseIdProvider.notifier)
          .select(house['id'] as String);
      if (!mounted) return;
      context.go('/house/${house['id']}/lists');
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verifyKey() async {
    final houseId = _createdHouseId;
    if (houseId == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(apiClientProvider).setAiKey(houseId, _key.text.trim());
      if (!mounted) return;
      context.go('/house/$houseId/lists');
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackdrop(
        dark: Theme.of(context).brightness == Brightness.dark,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            gradient: AppGradients.hero,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Icon(
                            Icons.shopping_bag_rounded,
                            color: AppColors.lime,
                            size: 23,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Text(
                          l10n.appName.toLowerCase(),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    switch (_mode) {
                      _Mode.choose => _choose(l10n),
                      _Mode.create => _createForm(l10n),
                      _Mode.join => _joinForm(l10n),
                      _Mode.ai => _aiForm(l10n),
                    },
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _choose(AppLocalizations l10n) {
    return BrandCard(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Theme.of(context).colorScheme.primaryContainer
              .withValues(alpha: 0.75),
          Theme.of(context).colorScheme.surfaceContainerLow,
        ],
      ),
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 68,
            height: 68,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.55),
              shape: BoxShape.circle,
            ),
            child: const Text('🏡', style: TextStyle(fontSize: 34)),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.house,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.yourKitchenInSync,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => setState(() => _mode = _Mode.create),
            icon: const Icon(Icons.add_home_outlined),
            label: Text(l10n.createHouse),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => setState(() => _mode = _Mode.join),
            icon: const Icon(Icons.group_add_outlined),
            label: Text(l10n.joinHouse),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () =>
                ref.read(sessionControllerProvider.notifier).logout(),
            child: Text(l10n.signOut),
          ),
        ],
      ),
    );
  }

  Widget _createForm(AppLocalizations l10n) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.createHouse,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _houseName,
              decoration: InputDecoration(labelText: l10n.houseName),
            ),
            const SizedBox(height: 12),
            _PickerTile(
              icon: Icons.public,
              label: l10n.country,
              value: _country == null
                  ? null
                  : '${_country!.flag}  ${_country!.displayName(_language)}',
              onTap: _pickCountry,
            ),
            const SizedBox(height: 12),
            _PickerTile(
              icon: Icons.location_city,
              label: l10n.city,
              value: _city?.name,
              onTap: _country == null ? null : _pickCity,
            ),
            const SizedBox(height: 12),
            if (_country != null)
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'en', label: Text('English')),
                  ButtonSegment(value: 'ar', label: Text('العربية')),
                ],
                selected: {_language},
                onSelectionChanged: (value) =>
                    setState(() => _language = value.first),
              ),
            const SizedBox(height: 20),
            Text(
              l10n.household,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final entry in _profile.entries)
                  _StepperChip(
                    label: switch (entry.key) {
                      'adults' => l10n.adults,
                      'children' => l10n.children,
                      'babies' => l10n.babies,
                      _ => l10n.pets,
                    },
                    value: entry.value,
                    onChange: (value) =>
                        setState(() => _profile[entry.key] = value),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(l10n.diet, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final diet in _diets)
                  FilterChip(
                    label: Text(diet),
                    selected: _diet.contains(diet),
                    onSelected: (value) => setState(() {
                      if (value) {
                        _diet.add(diet);
                      } else {
                        _diet.remove(diet);
                      }
                    }),
                  ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _busy ? null : _create,
              child: _busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.continueLabel),
            ),
            TextButton(
              onPressed: () => setState(() => _mode = _Mode.choose),
              child: Text(l10n.cancel),
            ),
          ],
        ),
      ),
    );
  }

  Widget _joinForm(AppLocalizations l10n) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.joinTitle,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _code,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                labelText: l10n.inviteCode,
                hintText: l10n.codeHint,
              ),
              onChanged: (_) => setState(() => _preview = null),
            ),
            const SizedBox(height: 12),
            if (_preview != null)
              Card(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    l10n.joinPreview(
                      _preview!['houseName']?.toString() ?? '',
                      (_preview!['memberCount'] as num?)?.toInt() ?? 1,
                    ),
                  ),
                ),
              ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy
                  ? null
                  : (_preview == null ? _loadPreview : _join),
              child: _busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_preview == null ? l10n.continueLabel : l10n.join),
            ),
            TextButton(
              onPressed: () => setState(() => _mode = _Mode.choose),
              child: Text(l10n.cancel),
            ),
          ],
        ),
      ),
    );
  }

  Widget _aiForm(AppLocalizations l10n) {
    final houseId = _createdHouseId;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.auto_awesome,
              size: 52,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.aiSetupTitle,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.aiSetupBody,
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(height: 1.5),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _key,
              obscureText: true,
              decoration: InputDecoration(
                labelText: l10n.pasteKey,
                prefixIcon: const Icon(Icons.key),
              ),
            ),
            const SizedBox(height: 12),
            Text(l10n.disclosure, style: Theme.of(context).textTheme.bodySmall),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _busy ? null : _verifyKey,
              child: _busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.verify),
            ),
            TextButton(
              onPressed: houseId == null
                  ? null
                  : () => context.go('/house/$houseId/lists'),
              child: Text(l10n.skipForNow),
            ),
            if (_inviteCode != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: SelectableText(
                  '${l10n.inviteCode}: $_inviteCode',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });
  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
        child: Text(
          value ?? '—',
          style: value == null
              ? TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)
              : null,
        ),
      ),
    );
  }
}

class _StepperChip extends StatelessWidget {
  const _StepperChip({
    required this.label,
    required this.value,
    required this.onChange,
  });
  final String label;
  final int value;
  final ValueChanged<int> onChange;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: value > 0 ? () => onChange(value - 1) : null,
            icon: const Icon(Icons.remove, size: 18),
          ),
          Text('$value', style: const TextStyle(fontWeight: FontWeight.w700)),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: value < 20 ? () => onChange(value + 1) : null,
            icon: const Icon(Icons.add, size: 18),
          ),
        ],
      ),
    );
  }
}

class _CountryPicker extends StatefulWidget {
  const _CountryPicker({required this.countries, required this.language});
  final List<CountryOption> countries;
  final String language;

  @override
  State<_CountryPicker> createState() => _CountryPickerState();
}

class _CountryPickerState extends State<_CountryPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final filtered = widget.countries
        .where(
          (c) =>
              c.name.toLowerCase().contains(_query.toLowerCase()) ||
              (c.nameAr?.toLowerCase().contains(_query.toLowerCase()) ??
                  false) ||
              c.iso2.toLowerCase() == _query.toLowerCase(),
        )
        .toList();
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      builder: (context, controller) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              autofocus: true,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                labelText: AppLocalizations.of(context).country,
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: controller,
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final country = filtered[index];
                return ListTile(
                  leading: Text(
                    country.flag,
                    style: const TextStyle(fontSize: 22),
                  ),
                  title: Text(country.displayName(widget.language)),
                  subtitle: Text('${country.currency} · ${country.timezone}'),
                  onTap: () => Navigator.pop(context, country),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CityPicker extends StatefulWidget {
  const _CityPicker({required this.country});
  final String country;

  @override
  State<_CityPicker> createState() => _CityPickerState();
}

class _CityPickerState extends State<_CityPicker> {
  final _query = TextEditingController();
  Timer? _debounce;
  List<CityOption> _cities = const [];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _search('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _search(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      setState(() {
        _loading = true;
        _error = null;
      });
      try {
        final provider = ProviderScope.containerOf(context, listen: false);
        final api = provider.read(apiClientProvider);
        final cities = await api.cities(widget.country, value);
        if (!mounted) return;
        setState(() => _cities = cities);
      } on ApiException catch (e) {
        if (mounted) setState(() => _error = e.message);
      } finally {
        if (mounted) setState(() => _loading = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      builder: (context, controller) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _query,
              autofocus: true,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                labelText: AppLocalizations.of(context).city,
              ),
              onChanged: _search,
            ),
          ),
          if (_loading) const LinearProgressIndicator(),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          Expanded(
            child: ListView.builder(
              controller: controller,
              itemCount: _cities.length,
              itemBuilder: (context, index) {
                final city = _cities[index];
                return ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: Text(city.name),
                  subtitle: city.admin1 == null ? null : Text(city.admin1!),
                  onTap: () => Navigator.pop(context, city),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Deep-link target `/join/ABCD-EFGH`.
class JoinScreen extends ConsumerStatefulWidget {
  const JoinScreen({super.key, required this.code});
  final String code;

  @override
  ConsumerState<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends ConsumerState<JoinScreen> {
  Map<String, dynamic>? _preview;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final session = ref.read(sessionControllerProvider).value;
    final normalized = widget.code
        .replaceAll(RegExp('[^A-Za-z0-9]'), '')
        .toUpperCase();
    if (session?.signedIn != true) {
      await ref
          .read(databaseProvider)
          .setSetting('pendingJoinCode', normalized);
      return;
    }
    setState(() => _busy = true);
    try {
      final preview = await ref.read(apiClientProvider).joinPreview(normalized);
      setState(() => _preview = preview);
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _join() async {
    final normalized = widget.code
        .replaceAll(RegExp('[^A-Za-z0-9]'), '')
        .toUpperCase();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final data = await ref.read(apiClientProvider).joinHouse(normalized);
      final house = (data['house'] as Map).cast<String, dynamic>();
      await ref.read(databaseProvider).deleteSetting('pendingJoinCode');
      await ref.read(sessionControllerProvider.notifier).refresh();
      await ref
          .read(activeHouseIdProvider.notifier)
          .select(house['id'] as String);
      if (!mounted) return;
      context.go('/house/${house['id']}/lists');
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(sessionControllerProvider).value;
    final signedIn = session?.signedIn ?? false;
    return Scaffold(
      body: Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.group_add_outlined, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    l10n.joinTitle,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 12),
                  SelectableText(
                    widget.code,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  if (!signedIn) ...[
                    const SizedBox(height: 16),
                    Text(
                      l10n.signIn,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => context.go('/welcome'),
                      child: Text(l10n.signIn),
                    ),
                  ] else if (_preview != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      l10n.joinPreview(
                        _preview!['houseName']?.toString() ?? '',
                        (_preview!['memberCount'] as num?)?.toInt() ?? 1,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _busy ? null : _join,
                      child: Text(l10n.join),
                    ),
                  ] else if (_busy)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
