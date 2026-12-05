import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../providers/settings_provider.dart';

Future<void> showPersonalizeSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      final isDark = theme.brightness == Brightness.dark;
      final maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.85;

      return SafeArea(
        top: false,
        child: Container(
          constraints: BoxConstraints(maxHeight: maxHeight),
          margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF151B19) : const Color(0xFFF6F7FA),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.white.withValues(alpha: 0.9),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 14, 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Personalize App',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Choose your vibe, colors & backgrounds',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.pop(sheetContext),
                      style: IconButton.styleFrom(
                        backgroundColor: isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : Colors.white,
                      ),
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                  ],
                ),
              ),
              const Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20, 10, 20, 24),
                  child: PersonalizePanel(),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class PersonalizePanel extends StatelessWidget {
  const PersonalizePanel({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle('Theme Mode', color: scheme.primary),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _ModePill(
                label: 'System',
                icon: Icons.auto_awesome_rounded,
                selected: settings.themeMode == ThemeMode.system,
                onTap: () {
                  HapticFeedback.selectionClick();
                  settings.setThemeMode(ThemeMode.system);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ModePill(
                label: 'Light',
                icon: Icons.light_mode_outlined,
                selected: settings.themeMode == ThemeMode.light,
                onTap: () {
                  HapticFeedback.selectionClick();
                  settings.setThemeMode(ThemeMode.light);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ModePill(
                label: 'Dark',
                icon: Icons.dark_mode_outlined,
                selected: settings.themeMode == ThemeMode.dark,
                onTap: () {
                  HapticFeedback.selectionClick();
                  settings.setThemeMode(ThemeMode.dark);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        _SectionTitle('Theme Color', color: scheme.primary),
        const SizedBox(height: 10),
        Card(
          child: SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            secondary: const Icon(Icons.wallpaper_rounded),
            title: const Text(
              'Dynamic Color',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              settings.dynamicColorEnabled
                  ? 'Uses device wallpaper colors'
                  : 'Uses your selected swatch below',
            ),
            value: settings.dynamicColorEnabled,
            onChanged: (value) {
              HapticFeedback.selectionClick();
              settings.setDynamicColorEnabled(value);
            },
          ),
        ),
        const SizedBox(height: 10),
        AnimatedOpacity(
          opacity: settings.dynamicColorEnabled ? 0.55 : 1,
          duration: const Duration(milliseconds: 180),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: Wrap(
                  spacing: 10,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: MaterialPalette.values.map((item) {
                    return _ColorSwatchCircle(
                      label: item.label,
                      color: item.seed,
                      selected: settings.materialPalette == item,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        settings.setMaterialPalette(item);
                      },
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        _SectionTitle('Backgrounds', color: scheme.primary),
        const SizedBox(height: 10),
        SizedBox(
          height: 118,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: AppBackdrop.values.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final item = AppBackdrop.values[index];
              final selected = settings.appBackdrop == item;
              final colors = item.gradientColors(theme.brightness);

              return Semantics(
                button: true,
                selected: selected,
                label: item.label,
                child: InkWell(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    settings.setAppBackdrop(item);
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 104,
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E2523) : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected
                            ? scheme.primary
                            : (isDark
                                  ? Colors.white.withValues(alpha: 0.08)
                                  : Colors.black.withValues(alpha: 0.06)),
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: colors,
                              ),
                              border: item == AppBackdrop.plain
                                  ? Border.all(
                                      color: isDark
                                          ? Colors.white.withValues(alpha: 0.12)
                                          : Colors.black.withValues(
                                              alpha: 0.08,
                                            ),
                                    )
                                  : null,
                            ),
                            child: selected
                                ? Center(
                                    child: Container(
                                      width: 26,
                                      height: 26,
                                      decoration: BoxDecoration(
                                        color: scheme.primary,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.check_rounded,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: selected
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: selected ? scheme.primary : scheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  final Color color;

  const _SectionTitle(this.text, {required this.color});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        color: color,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _ModePill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ModePill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = selected
        ? scheme.primary
        : (isDark ? const Color(0xFF1F2624) : Colors.white);
    final fg = selected ? scheme.onPrimary : scheme.onSurface;

    return Material(
      color: bg,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: SizedBox(
          height: 48,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: fg),
              const SizedBox(width: 6),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      color: fg,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ColorSwatchCircle extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _ColorSwatchCircle({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 48,
            height: 48,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: selected ? Border.all(color: color, width: 2.2) : null,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                shape: selected ? BoxShape.rectangle : BoxShape.circle,
                borderRadius: selected ? BorderRadius.circular(11) : null,
              ),
              child: selected
                  ? const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 20,
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
