import 'package:flutter/widgets.dart';
import 'package:notekar/utils/nk_icons.dart';

/// A single navigable or configurable entry within a [SettingsCategory].
class SettingsItem {
  const SettingsItem({
    required this.id,
    required this.label,
    required this.icon,
    this.subtitle,
    this.routeKey,
  });

  /// Stable identifier for this setting item.
  final String id;

  /// Human-voiced primary label shown in the settings list.
  final String label;

  /// Optional concise helper text explaining what this setting controls.
  final String? subtitle;

  /// Semantic icon from [NkIcons].
  final IconData icon;

  /// Optional route or page key for navigation.
  final String? routeKey;
}

/// A top-level category in the 7-category NoteKar Settings Information Architecture.
class SettingsCategory {
  const SettingsCategory({
    required this.id,
    required this.title,
    required this.icon,
    required this.items,
    this.description,
  });

  /// Stable identifier for this category.
  final String id;

  /// Human-voiced category title.
  final String title;

  /// Optional short description of what lives in this category.
  final String? description;

  /// Semantic icon from [NkIcons].
  final IconData icon;

  /// Ordered list of items belonging to this category.
  final List<SettingsItem> items;
}

/// Canonical 7-category Information Architecture for NoteKar Settings.
abstract final class SettingsIA {
  static List<SettingsCategory> get categories => <SettingsCategory>[
    SettingsCategory(
      id: 'appearance',
      title: 'Appearance',
      description: 'Themes, app icon, typography, and visual comfort.',
      icon: NkIcons.insights,
      items: <SettingsItem>[
        SettingsItem(
          id: 'theme_display',
          label: 'Theme & Display',
          subtitle: 'Light, dark, AMOLED, and contrast',
          icon: NkIcons.insights,
          routeKey: 'display',
        ),
        SettingsItem(
          id: 'app_icon',
          label: 'App Icon',
          subtitle: 'Choose your home screen icon',
          icon: NkIcons.star,
          routeKey: 'app_icons',
        ),
        SettingsItem(
          id: 'personalization',
          label: 'Personalization',
          subtitle: 'Accent colors and layout density',
          icon: NkIcons.edit,
          routeKey: 'personalization',
        ),
      ],
    ),
    SettingsCategory(
      id: 'sounds_haptics',
      title: 'Sounds & Haptics',
      description: 'Tactile feedback and audio cues for timers and actions.',
      icon: NkIcons.bell,
      items: <SettingsItem>[
        SettingsItem(
          id: 'haptic_feedback',
          label: 'Haptic Feedback',
          subtitle: 'Subtle taps for buttons and milestones',
          icon: NkIcons.checkCircle,
          routeKey: 'personalization',
        ),
        SettingsItem(
          id: 'timer_chimes',
          label: 'Timer Chimes',
          subtitle: 'Gentle sounds when a session wraps up',
          icon: NkIcons.bell,
          routeKey: 'reminders',
        ),
      ],
    ),
    SettingsCategory(
      id: 'sessions_tracking',
      title: 'Sessions & Tracking',
      description: 'Timers, activity tags, targets, and reflection.',
      icon: NkIcons.timer,
      items: <SettingsItem>[
        SettingsItem(
          id: 'logging_capture',
          label: 'Quick Capture & Logging',
          subtitle: 'How fast notes and sessions start',
          icon: NkIcons.play,
          routeKey: 'logging',
        ),
        SettingsItem(
          id: 'activity_tags',
          label: 'Activity Tags',
          subtitle: 'Organize time with custom labels',
          icon: NkIcons.tag,
          routeKey: 'activity_tags',
        ),
        SettingsItem(
          id: 'targets_projects',
          label: 'Targets & Projects',
          subtitle: 'Set daily or weekly focus goals',
          icon: NkIcons.target,
          routeKey: 'targets_projects',
        ),
        SettingsItem(
          id: 'time_reflection',
          label: 'Time Reflection',
          subtitle: 'Daily summaries and timeline insights',
          icon: NkIcons.history,
          routeKey: 'time_reflection',
        ),
      ],
    ),
    SettingsCategory(
      id: 'notifications',
      title: 'Notifications',
      description: 'Reminders, check-ins, and quiet hours.',
      icon: NkIcons.bell,
      items: <SettingsItem>[
        SettingsItem(
          id: 'reminders',
          label: 'Reminders & Check-ins',
          subtitle: 'Stay on track without noisy alerts',
          icon: NkIcons.bell,
          routeKey: 'reminders',
        ),
        SettingsItem(
          id: 'quiet_hours',
          label: 'Quiet Hours',
          subtitle: 'Pause notifications when you need focus',
          icon: NkIcons.bellSlash,
          routeKey: 'reminders',
        ),
      ],
    ),
    SettingsCategory(
      id: 'data_privacy',
      title: 'Data & Privacy',
      description: 'Offline-first storage, encrypted backups, and app lock.',
      icon: NkIcons.lock,
      items: <SettingsItem>[
        SettingsItem(
          id: 'app_lock',
          label: 'App Lock',
          subtitle: 'Protect NoteKar with biometrics or PIN',
          icon: NkIcons.lock,
          routeKey: 'app_lock',
        ),
        SettingsItem(
          id: 'backup_export',
          label: 'Backups & Export',
          subtitle: 'Encrypted .notekar-vault and CSV/JSON',
          icon: NkIcons.share,
          routeKey: 'data_backup',
        ),
        SettingsItem(
          id: 'privacy_security',
          label: 'Privacy & Permissions',
          subtitle: 'Zero telemetry, 100% on-device data',
          icon: NkIcons.check,
          routeKey: 'privacy_security',
        ),
        SettingsItem(
          id: 'trash_bin',
          label: 'Trash Bin',
          subtitle: 'Recover or permanently delete items',
          icon: NkIcons.delete,
          routeKey: 'trash_bin',
        ),
      ],
    ),
    SettingsCategory(
      id: 'language_region',
      title: 'Language & Region',
      description: 'App language, date formats, and week start day.',
      icon: NkIcons.flag,
      items: <SettingsItem>[
        SettingsItem(
          id: 'language',
          label: 'App Language',
          subtitle: 'Follow system or pick your language',
          icon: NkIcons.flag,
          routeKey: 'personalization',
        ),
        SettingsItem(
          id: 'date_time_format',
          label: 'Date & Time Format',
          subtitle: '24-hour clock and first day of week',
          icon: NkIcons.history,
          routeKey: 'personalization',
        ),
      ],
    ),
    SettingsCategory(
      id: 'about_notekar',
      title: 'About NoteKar',
      description: 'Philosophy, changelog, help, and legal info.',
      icon: NkIcons.info,
      items: <SettingsItem>[
        SettingsItem(
          id: 'philosophy',
          label: 'Our Philosophy',
          subtitle: 'Calm, offline-first, and built for focus',
          icon: NkIcons.note,
          routeKey: 'app_philosophy',
        ),
        SettingsItem(
          id: 'changelog_updates',
          label: 'What’s New',
          subtitle: 'Release notes and version history',
          icon: NkIcons.info,
          routeKey: 'feedback_changelog',
        ),
        SettingsItem(
          id: 'help_guides',
          label: 'Help & Guides',
          subtitle: 'Tips, shortcuts, and troubleshooting',
          icon: NkIcons.search,
          routeKey: 'help_guides',
        ),
        SettingsItem(
          id: 'legal_about',
          label: 'Legal & Licenses',
          subtitle: 'Open-source notices and privacy pledge',
          icon: NkIcons.info,
          routeKey: 'legal_about',
        ),
      ],
    ),
  ];
}
