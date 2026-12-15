import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme_extension.dart';
import '../../../../core/theme/theme_mode_provider.dart';
import '../../domain/repositories/notices_debug_controls.dart';

class NoticesOptionsSheet extends ConsumerStatefulWidget {
  const NoticesOptionsSheet({super.key, required this.onResetComplete});

  final VoidCallback onResetComplete;

  @override
  ConsumerState<NoticesOptionsSheet> createState() =>
      _NoticesOptionsSheetState();
}

class _NoticesOptionsSheetState extends ConsumerState<NoticesOptionsSheet> {
  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final spacing = context.appSpacing;
    final debugControls = ref.watch(noticesDebugControlsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isBangla = context.locale.languageCode == 'bn';

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          spacing.lg,
          spacing.sm,
          spacing.lg,
          spacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: EdgeInsets.only(bottom: spacing.lg),
                decoration: BoxDecoration(
                  color: colors.border,
                  borderRadius: BorderRadius.circular(spacing.xs),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      context.setLocale(
                        isBangla ? const Locale('en') : const Locale('bn'),
                      );
                    },
                    icon: const Icon(Icons.translate_rounded, size: 18),
                    label: Text('settings.language_toggle_label'.tr()),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.ink,
                      side: BorderSide(color: colors.border),
                      padding: EdgeInsets.symmetric(vertical: spacing.md),
                    ),
                  ),
                ),
                SizedBox(width: spacing.md),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ref
                          .read(appThemeModeProvider.notifier)
                          .toggle(Theme.of(context).brightness);
                      Navigator.of(context).pop();
                    },
                    icon: Icon(
                      isDark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                      size: 18,
                    ),
                    label: Text('settings.toggle_theme'.tr()),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.ink,
                      side: BorderSide(color: colors.border),
                      padding: EdgeInsets.symmetric(vertical: spacing.md),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: spacing.xl),
            Text(
              'debug.menu_title'.tr(),
              style: context.textTheme.titleMedium?.copyWith(fontSize: 15),
            ),
            SizedBox(height: spacing.xs),
            Text(
              'debug.menu_subtitle'.tr(),
              style: context.textTheme.bodySmall,
            ),
            SizedBox(height: spacing.sm),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: colors.brand,
              title: Text(
                'debug.fail_next_load'.tr(),
                style: context.textTheme.bodyMedium,
              ),
              value: debugControls.failNextLoadOnce,
              onChanged: (value) {
                setState(() => debugControls.failNextLoadOnce = value);
              },
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: colors.brand,
              title: Text(
                'debug.fail_next_save'.tr(),
                style: context.textTheme.bodyMedium,
              ),
              value: debugControls.failNextSaveOnce,
              onChanged: (value) {
                setState(() => debugControls.failNextSaveOnce = value);
              },
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: colors.brand,
              title: Text(
                'debug.empty_next_load'.tr(),
                style: context.textTheme.bodyMedium,
              ),
              value: debugControls.emptyNextLoadOnce,
              onChanged: (value) {
                setState(() => debugControls.emptyNextLoadOnce = value);
              },
            ),
            SizedBox(height: spacing.sm),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: () async {
                  await debugControls.resetSavedReadState();
                  if (context.mounted) {
                    Navigator.of(context).pop();
                    widget.onResetComplete();
                  }
                },
                icon: Icon(Icons.restart_alt_rounded, color: colors.danger),
                label: Text(
                  'debug.reset_read_state'.tr(),
                  style: context.textTheme.labelLarge?.copyWith(
                    color: colors.danger,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
