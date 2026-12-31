import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/layout/catalog_columns_provider.dart';
import '../../core/localization/app_language.dart';
import '../../core/settings/table_management_provider.dart';
import '../../core/localization/app_strings.dart';
import '../../core/localization/locale_provider.dart';
import '../../core/theme/pos_theme.dart';
import '../../core/theme/theme_provider.dart';

/// Polished Settings screen with live preview, theme color swatches,
/// language cards, and visual POS grid column selectors.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTheme = ref.watch(themeColorProvider);
    final selectedLanguage = ref.watch(appLocaleProvider);
    final selectedColumns = ref.watch(catalogColumnsProvider);
    final tr = context.tr;
    final primary = Theme.of(context).colorScheme.primary;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Active configuration summary banner
              _ActiveSummaryBanner(
                primary: primary,
                themeLabel: selectedTheme.label,
                languageLabel: selectedLanguage.label,
                columnsLabel: selectedColumns.fixedColumns == null
                    ? tr.autoColumnsLabel
                    : tr.columnsCountLabel(selectedColumns.fixedColumns!),
              ),
              const SizedBox(height: 18),

              // 1. Appearance / Theme Color
              _SettingsSectionCard(
                icon: Icons.palette_outlined,
                title: tr.appearance,
                subtitle: tr.appearanceSubtitle,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final cardWidth = constraints.maxWidth >= 560
                        ? (constraints.maxWidth - 36) / 4
                        : (constraints.maxWidth - 12) / 2;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final color in AppThemeColor.values)
                          SizedBox(
                            width: cardWidth,
                            child: _ThemeColorCard(
                              themeColor: color,
                              selected: selectedTheme == color,
                              onTap: () => ref
                                  .read(themeColorProvider.notifier)
                                  .select(color),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // 2. Language
              _SettingsSectionCard(
                icon: Icons.translate_rounded,
                title: tr.languageTitle,
                subtitle: tr.languageSubtitle,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final cardWidth = constraints.maxWidth >= 560
                        ? (constraints.maxWidth - 24) / 3
                        : constraints.maxWidth;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final language in AppLanguage.values)
                          SizedBox(
                            width: cardWidth,
                            child: _LanguageCard(
                              language: language,
                              selected: selectedLanguage == language,
                              onTap: () => ref
                                  .read(appLocaleProvider.notifier)
                                  .select(language),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // 3. POS Grid Columns
              _SettingsSectionCard(
                icon: Icons.grid_view_rounded,
                title: tr.posGridColumns,
                subtitle: tr.posGridColumnsSubtitle,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final cardWidth = constraints.maxWidth >= 560
                        ? (constraints.maxWidth - 24) / 3
                        : (constraints.maxWidth - 12) / 2;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final option in CatalogColumnsOption.values)
                          SizedBox(
                            width: cardWidth,
                            child: _GridColumnsCard(
                              option: option,
                              label: option.fixedColumns == null
                                  ? tr.autoColumnsLabel
                                  : tr.columnsCountLabel(option.fixedColumns!),
                              selected: selectedColumns == option,
                              onTap: () => ref
                                  .read(catalogColumnsProvider.notifier)
                                  .select(option),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // 4. Table Management
              _SettingsSectionCard(
                icon: Icons.table_restaurant_rounded,
                title: tr.tableManagement,
                subtitle: tr.tableManagementSubtitle,
                child: Consumer(
                  builder: (context, ref, _) {
                    final enabled = ref.watch(tableManagementEnabledProvider);
                    return Material(
                      color: Colors.transparent,
                      child: SwitchListTile(
                        value: enabled,
                        title: Text(enabled ? tr.tableManagementEnabled : tr.tableManagementDisabled),
                        onChanged: (v) => ref.read(tableManagementEnabledProvider.notifier).setEnabled(v),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActiveSummaryBanner extends StatelessWidget {
  const _ActiveSummaryBanner({
    required this.primary,
    required this.themeLabel,
    required this.languageLabel,
    required this.columnsLabel,
  });

  final Color primary;
  final String themeLabel;
  final String languageLabel;
  final String columnsLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            primary.withValues(alpha: 0.10),
            primary.withValues(alpha: 0.03),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: primary.withValues(alpha: 0.22)),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _SummaryPill(
            icon: Icons.palette_rounded,
            label: themeLabel,
            primary: primary,
          ),
          _SummaryPill(
            icon: Icons.language_rounded,
            label: languageLabel,
            primary: primary,
          ),
          _SummaryPill(
            icon: Icons.grid_view_rounded,
            label: columnsLabel,
            primary: primary,
          ),
        ],
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({
    required this.icon,
    required this.label,
    required this.primary,
  });

  final IconData icon;
  final String label;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: primary),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: PosTheme.ink,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _SettingsSectionCard extends StatelessWidget {
  const _SettingsSectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PosTheme.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 20, color: primary),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: PosTheme.ink,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: PosTheme.muted,
                          fontSize: 13,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: PosTheme.line),
          Padding(
            padding: const EdgeInsets.all(20),
            child: child,
          ),
        ],
      ),
    );
  }
}

class _ThemeColorCard extends StatelessWidget {
  const _ThemeColorCard({
    required this.themeColor,
    required this.selected,
    required this.onTap,
  });

  final AppThemeColor themeColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? themeColor.primary.withValues(alpha: 0.06)
          : PosTheme.canvas,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? themeColor.primary : PosTheme.line,
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Mini UI swatch preview bar
              Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: themeColor.primary,
                      shape: BoxShape.circle,
                    ),
                    child: selected
                        ? const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 14,
                          )
                        : null,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: themeColor.primary.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                themeColor.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? themeColor.primary : PosTheme.ink,
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.language,
    required this.selected,
    required this.onTap,
  });

  final AppLanguage language;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Material(
      color: selected ? primary.withValues(alpha: 0.06) : PosTheme.canvas,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? primary : PosTheme.line,
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: selected
                      ? primary
                      : primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  language.shortCode,
                  style: TextStyle(
                    color: selected ? Colors.white : primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  language.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected ? primary : PosTheme.ink,
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
              if (selected)
                Icon(Icons.check_circle_rounded, size: 18, color: primary),
            ],
          ),
        ),
      ),
    );
  }
}

class _GridColumnsCard extends StatelessWidget {
  const _GridColumnsCard({
    required this.option,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final CatalogColumnsOption option;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final previewCount = option.fixedColumns ?? 4;

    return Material(
      color: selected ? primary.withValues(alpha: 0.06) : PosTheme.canvas,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? primary : PosTheme.line,
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Row(
            children: [
              // Mini visual column bars
              SizedBox(
                width: 34,
                height: 18,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < previewCount; i++) ...[
                      Expanded(
                        child: Container(
                          height: 14,
                          decoration: BoxDecoration(
                            color: selected
                                ? primary
                                : PosTheme.muted.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      if (i < previewCount - 1) const SizedBox(width: 2),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected ? primary : PosTheme.ink,
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
              if (selected)
                Icon(Icons.check_circle_rounded, size: 18, color: primary),
            ],
          ),
        ),
      ),
    );
  }
}
