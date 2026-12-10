import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme_extension.dart';
import '../../../../core/theme/theme_mode_provider.dart';

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.appSpacing;
    final brightness = Theme.of(context).brightness;

    return Scaffold(
      appBar: AppBar(
        title: Text('app_title'.tr()),
        actions: [
          TextButton(
            onPressed: () {
              final nextLocale = context.locale.languageCode == 'en'
                  ? const Locale('bn')
                  : const Locale('en');
              context.setLocale(nextLocale);
            },
            child: Text('settings.language_toggle_label'.tr()),
          ),
          IconButton(
            tooltip: 'settings.toggle_theme'.tr(),
            onPressed: () =>
                ref.read(appThemeModeProvider.notifier).toggle(brightness),
            icon: Icon(
              brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
          SizedBox(width: spacing.xs),
        ],
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(spacing.xl),
          child: Text(
            'empty.no_notices_title'.tr(),
            style: context.textTheme.titleMedium,
          ),
        ),
      ),
    );
  }
}
