import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qibla/core/constants/app_constants.dart';
import 'package:qibla/core/theme/app_theme.dart';
import 'package:qibla/providers/location_provider.dart';
import 'package:qibla/providers/prayer_times_provider.dart';
import 'package:qibla/providers/settings_provider.dart';
import 'package:qibla/shared/widgets/neumorphic_container.dart';
import 'package:qibla/shared/widgets/neumorphic_toggle.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final loc = ref.watch(locationProvider);

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Settings',
                style: TextStyle(
                  color: context.colors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 24),

              // ─── Location ───
              _SectionTitle(title: 'Location'),
              SizedBox(height: 10),
              NeuContainer(
                shape: NeuShape.raised,
                depth: 4,
                child: Column(
                  children: [
                    _SettingsRow(
                      icon: Icons.location_on_rounded,
                      iconColor: context.colors.accentPrimary,
                      title: loc.locationName ?? 'Unknown',
                      subtitle:
                          loc.hasLocation
                              ? '${loc.latitude!.toStringAsFixed(4)}, ${loc.longitude!.toStringAsFixed(4)}'
                              : 'No location set',
                    ),
                    Divider(color: context.colors.glassBorder, height: 1),
                    _SettingsTapRow(
                      icon: Icons.my_location_rounded,
                      title: 'Update Location',
                      onTap: () {
                        ref.read(locationProvider.notifier).requestLocation();
                      },
                    ),
                    Divider(color: context.colors.glassBorder, height: 1),
                    _SettingsTapRow(
                      icon: Icons.edit_location_alt_rounded,
                      title: 'Enter Manually',
                      onTap: () => _showManualLocationDialog(context, ref),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24),

              // ─── Theme ───
              _SectionTitle(title: 'Appearance'),
              SizedBox(height: 10),
              NeuContainer(
                shape: NeuShape.raised,
                depth: 4,
                child: _SettingsTapRow(
                  icon: Icons.palette_rounded,
                  title: _getThemeName(settings.themeMode),
                  onTap: () => _showThemePicker(context, ref, settings),
                ),
              ),

              SizedBox(height: 24),

              // ─── Notifications ───
              _SectionTitle(title: 'Notifications'),
              SizedBox(height: 10),
              NeuContainer(
                shape: NeuShape.raised,
                depth: 4,
                child: Column(
                  children: [
                    _SettingsToggleRow(
                      icon: Icons.notifications_rounded,
                      iconColor: context.colors.info,
                      title: 'Prayer Notifications',
                      value: settings.notificationsEnabled,
                      onChanged: (v) {
                        ref
                            .read(settingsProvider.notifier)
                            .setNotificationsEnabled(v);
                      },
                    ),
                    if (settings.notificationsEnabled) ...[
                      Divider(color: context.colors.glassBorder, height: 1),
                      ...List.generate(6, (i) {
                        return Column(
                          children: [
                            _SettingsToggleRow(
                              icon: Icons.circle,
                              iconColor: context.colors.prayerColor(i),
                              title: kPrayerNames[i],
                              value: settings.prayerNotifications[i],
                              onChanged: (_) {
                                ref
                                    .read(settingsProvider.notifier)
                                    .togglePrayerNotification(i);
                              },
                              compact: true,
                            ),
                            if (i < 5)
                              Divider(
                                color: context.colors.glassBorder,
                                height: 1,
                                indent: 48,
                              ),
                          ],
                        );
                      }),
                      Divider(color: context.colors.glassBorder, height: 1),
                      _SettingsTapRow(
                        icon: Icons.timer_rounded,
                        title:
                            'Pre-prayer reminder: ${settings.prePrayerMinutes} min',
                        onTap:
                            () => _showPrePrayerPicker(context, ref, settings),
                      ),
                    ],
                  ],
                ),
              ),

              SizedBox(height: 24),

              // ─── Custom Adhan ───
              _SectionTitle(title: 'Prayer Sound'),
              SizedBox(height: 10),
              NeuContainer(
                shape: NeuShape.raised,
                depth: 4,
                child: _SettingsTapRow(
                  icon: Icons.music_note_rounded,
                  title: _getAdhanName(settings.selectedAdhan),
                  onTap: () => _showAdhanPicker(context, ref, settings),
                ),
              ),

              SizedBox(height: 24),

              // ─── Auto-Silence (Android only) ───
              if (Platform.isAndroid) ...[
                _SectionTitle(title: 'Auto-Silence'),
                SizedBox(height: 4),
                Text(
                  'Automatically silence your device during prayer',
                  style: TextStyle(color: context.colors.textDimmed, fontSize: 12),
                ),
                SizedBox(height: 10),
                NeuContainer(
                  shape: NeuShape.raised,
                  depth: 4,
                  child: Column(
                    children: [
                      _SettingsToggleRow(
                        icon: Icons.do_not_disturb_on_rounded,
                        iconColor: context.colors.warning,
                        title: 'Enable Auto-Silence',
                        value: settings.autoSilenceEnabled,
                        onChanged: (v) {
                          ref
                              .read(settingsProvider.notifier)
                              .setAutoSilenceEnabled(v);
                        },
                      ),
                      if (settings.autoSilenceEnabled) ...[
                        Divider(color: context.colors.glassBorder, height: 1),
                        _SettingsTapRow(
                          icon: Icons.timelapse_rounded,
                          title:
                              'Duration: ${settings.autoSilenceDuration} min',
                          onTap:
                              () => _showDurationPicker(context, ref, settings),
                        ),
                        _SettingsRow(
                          icon: Icons.verified_user_rounded,
                          iconColor:
                              settings.hasDndPermission
                                  ? context.colors.success
                                  : context.colors.error,
                          title: 'DND Permission',
                          subtitle:
                              settings.hasDndPermission
                                  ? 'Granted'
                                  : 'Required for auto-silence',
                          trailing:
                              settings.hasDndPermission
                                  ? null
                                  : TextButton(
                                    onPressed: () {
                                      ref
                                          .read(settingsProvider.notifier)
                                          .openDndSettings();
                                    },
                                    child: Text(
                                      'Grant',
                                      style: TextStyle(
                                        color: context.colors.accentPrimary,
                                      ),
                                    ),
                                  ),
                        ),
                        if (settings.hasDndPermission) ...[
                          Divider(
                            color: context.colors.glassBorder,
                            height: 1,
                          ),
                          _SettingsToggleRow(
                            icon: Icons.bug_report_rounded,
                            iconColor: context.colors.info,
                            title: 'Test Silence Mode',
                            value: settings.isTestSilenceActive,
                            onChanged: (_) {
                              ref
                                  .read(settingsProvider.notifier)
                                  .toggleTestSilence();
                            },
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ],

              SizedBox(height: 24),

              // ─── About ───
              _SectionTitle(title: 'About'),
              SizedBox(height: 10),
              NeuContainer(
                shape: NeuShape.raised,
                depth: 4,
                child: _SettingsRow(
                  icon: Icons.info_outline_rounded,
                  iconColor: context.colors.textDimmed,
                  title: 'Qibla & Prayer Times',
                  subtitle: 'Version 1.0.0',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showManualLocationDialog(BuildContext context, WidgetRef ref) {
    final latCtrl = TextEditingController();
    final lngCtrl = TextEditingController();

    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            backgroundColor: context.colors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text(
              'Enter Coordinates',
              style: TextStyle(color: context.colors.textPrimary),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: latCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  style: TextStyle(color: context.colors.textPrimary),
                  decoration: InputDecoration(
                    labelText: 'Latitude',
                    labelStyle: TextStyle(color: context.colors.textSecondary),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: context.colors.glassBorder,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: context.colors.accentPrimary,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 12),
                TextField(
                  controller: lngCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  style: TextStyle(color: context.colors.textPrimary),
                  decoration: InputDecoration(
                    labelText: 'Longitude',
                    labelStyle: TextStyle(color: context.colors.textSecondary),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: context.colors.glassBorder,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: context.colors.accentPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  'Cancel',
                  style: TextStyle(color: context.colors.textSecondary),
                ),
              ),
              TextButton(
                onPressed: () {
                  final lat = double.tryParse(latCtrl.text);
                  final lng = double.tryParse(lngCtrl.text);
                  if (lat != null && lng != null) {
                    ref
                        .read(locationProvider.notifier)
                        .setManualLocation(lat, lng);
                    // Recalculate prayer times
                    ref.read(prayerTimesProvider.notifier).calculate(lat, lng);
                    Navigator.pop(ctx);
                  }
                },
                child: Text(
                  'Save',
                  style: TextStyle(color: context.colors.accentPrimary),
                ),
              ),
            ],
          ),
    );
  }

  void _showPrePrayerPicker(
    BuildContext context,
    WidgetRef ref,
    SettingsState settings,
  ) {
    final options = [0, 5, 10, 15, 20, 30];
    showModalBottomSheet(
      context: context,
      backgroundColor: context.colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder:
          (ctx) => Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: context.colors.textDimmed,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  'Pre-prayer Reminder',
                  style: TextStyle(
                    color: context.colors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 12),
                ...options.map((m) {
                  final isSelected = m == settings.prePrayerMinutes;
                  return ListTile(
                    onTap: () {
                      ref
                          .read(settingsProvider.notifier)
                          .setPrePrayerMinutes(m);
                      Navigator.pop(ctx);
                    },
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    selected: isSelected,
                    selectedTileColor: context.colors.accentPrimary.withValues(
                      alpha: 0.1,
                    ),
                    leading: Icon(
                      isSelected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color:
                          isSelected
                              ? context.colors.accentPrimary
                              : context.colors.textDimmed,
                    ),
                    title: Text(
                      m == 0 ? 'Disabled' : '$m minutes before',
                      style: TextStyle(
                        color:
                            isSelected
                                ? context.colors.accentPrimary
                                : context.colors.textPrimary,
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
    );
  }

  void _showDurationPicker(
    BuildContext context,
    WidgetRef ref,
    SettingsState settings,
  ) {
    final options = [10, 15, 20, 25, 30, 45, 60];
    showModalBottomSheet(
      context: context,
      backgroundColor: context.colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder:
          (ctx) => Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: context.colors.textDimmed,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  'Silence Duration',
                  style: TextStyle(
                    color: context.colors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 12),
                ...options.map((m) {
                  final isSelected = m == settings.autoSilenceDuration;
                  return ListTile(
                    onTap: () {
                      ref
                          .read(settingsProvider.notifier)
                          .setAutoSilenceDuration(m);
                      Navigator.pop(ctx);
                    },
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    selected: isSelected,
                    selectedTileColor: context.colors.accentPrimary.withValues(
                      alpha: 0.1,
                    ),
                    leading: Icon(
                      isSelected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color:
                          isSelected
                              ? context.colors.accentPrimary
                              : context.colors.textDimmed,
                    ),
                    title: Text(
                      '$m minutes',
                      style: TextStyle(
                        color:
                            isSelected
                                ? context.colors.accentPrimary
                                : context.colors.textPrimary,
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
    );
  }

  String _getAdhanName(String id) {
    for (final adhan in kAvailableAdhans) {
      if (adhan['id'] == id) return adhan['name']!;
    }
    return 'Default Beep';
  }

  void _showAdhanPicker(
    BuildContext context,
    WidgetRef ref,
    SettingsState settings,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder:
          (ctx) => Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: context.colors.textDimmed,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  'Select Adhan Sound',
                  style: TextStyle(
                    color: context.colors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 12),
                ...kAvailableAdhans.map((adhan) {
                  final isSelected = adhan['id'] == settings.selectedAdhan;
                  return ListTile(
                    onTap: () {
                      ref
                          .read(settingsProvider.notifier)
                          .setSelectedAdhan(adhan['id']!);
                      Navigator.pop(ctx);
                    },
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    selected: isSelected,
                    selectedTileColor: context.colors.accentPrimary.withValues(
                      alpha: 0.1,
                    ),
                    leading: Icon(
                      isSelected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color:
                          isSelected
                              ? context.colors.accentPrimary
                              : context.colors.textDimmed,
                    ),
                    title: Text(
                      adhan['name']!,
                      style: TextStyle(
                        color:
                            isSelected
                                ? context.colors.accentPrimary
                                : context.colors.textPrimary,
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
    );
  }
  String _getThemeName(String id) {
    switch (id) {
      case 'dark':
        return 'Neo Dark';
      case 'light':
        return 'Neo Light';
      case 'emerald':
        return 'Emerald Gold';
      case 'ocean':
        return 'Ocean Blue';
      case 'desert':
        return 'Desert Sand';
      case 'amethyst':
        return 'Amethyst Purple';
      case 'crimson':
        return 'Crimson Sunrise';
      case 'system':
        return 'System Default';
      default:
        return 'System Default';
    }
  }

  void _showThemePicker(
    BuildContext context,
    WidgetRef ref,
    SettingsState settings,
  ) {
    final options = [
      {'id': 'system', 'name': 'System Default'},
      {'id': 'dark', 'name': 'Neo Dark'},
      {'id': 'light', 'name': 'Neo Light'},
      {'id': 'emerald', 'name': 'Emerald Gold'},
      {'id': 'ocean', 'name': 'Ocean Blue'},
      {'id': 'desert', 'name': 'Desert Sand'},
      {'id': 'amethyst', 'name': 'Amethyst Purple'},
      {'id': 'crimson', 'name': 'Crimson Sunrise'},
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: context.colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder:
          (ctx) => Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: context.colors.textDimmed,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  'Select Theme',
                  style: TextStyle(
                    color: context.colors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 12),
                ...options.map((theme) {
                  final isSelected = theme['id'] == settings.themeMode;
                  return ListTile(
                    onTap: () {
                      ref
                          .read(settingsProvider.notifier)
                          .setThemeMode(theme['id']!);
                      Navigator.pop(ctx);
                    },
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    selected: isSelected,
                    selectedTileColor: context.colors.accentPrimary.withValues(
                      alpha: 0.1,
                    ),
                    leading: Icon(
                      isSelected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color:
                          isSelected
                              ? context.colors.accentPrimary
                              : context.colors.textDimmed,
                    ),
                    title: Text(
                      theme['name']!,
                      style: TextStyle(
                        color:
                            isSelected
                                ? context.colors.accentPrimary
                                : context.colors.textPrimary,
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
    );
  }
}

// ─── Reusable Settings Rows ───

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        color: context.colors.accentPrimary,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const _SettingsRow({
    required this.icon,
    this.iconColor,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: iconColor ?? context.colors.textSecondary, size: 22),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: context.colors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: TextStyle(
                      color: context.colors.textDimmed,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class _SettingsTapRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _SettingsTapRow({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: context.colors.textSecondary, size: 22),
            SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: context.colors.textPrimary,
                  fontSize: 15,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: context.colors.textDimmed,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsToggleRow extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool compact;

  const _SettingsToggleRow({
    required this.icon,
    this.iconColor,
    required this.title,
    required this.value,
    required this.onChanged,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: compact ? 6 : 10),
      child: Row(
        children: [
          Icon(icon, color: iconColor ?? context.colors.textSecondary, size: compact ? 12 : 22),
          SizedBox(width: compact ? 10 : 14),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: context.colors.textPrimary,
                fontSize: compact ? 14 : 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          NeuToggle(
            value: value,
            onChanged: onChanged,
            width: compact ? 46 : 56,
            height: compact ? 26 : 30,
          ),
        ],
      ),
    );
  }
}
