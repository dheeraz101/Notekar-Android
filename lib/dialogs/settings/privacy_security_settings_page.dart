import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/utils/app_utils.dart';
import 'package:notekar/utils/l10n_utils.dart';
import 'package:notekar/widgets/common_elements.dart';
import 'package:notekar/widgets/design_system/design_system.dart';

class DataSafetySettingsPage extends StatelessWidget {
  const DataSafetySettingsPage({
    super.key,
    required this.p,
    required this.vtRatio,
    required this.vtStatus,
    required this.vtScanDate,
    required this.vtUrl,
    required this.privacyLock,
    required this.obfuscateInRecents,
    required this.onObfuscateInRecentsChanged,
    required this.onOpenCategory,
    this.onLearnMoreBeta,
  });

  final Palette p;
  final String vtRatio;
  final String vtStatus;
  final String vtScanDate;
  final String vtUrl;
  final bool privacyLock;
  final bool obfuscateInRecents;
  final ValueChanged<bool> onObfuscateInRecentsChanged;
  final void Function(String category, {required String parent}) onOpenCategory;
  final VoidCallback? onLearnMoreBeta;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: spacing8),

        // 1. Apple App Privacy Label-inspired Data Safety Card
        NkCard.container(
          p: p,
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: p.surface3,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: p.border.withValues(alpha: 0.45),
                        width: 0.75,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      CupertinoIcons.checkmark_shield_fill,
                      color: p.text,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'APP PRIVACY LABEL'.localized(context),
                          style: NkTokens.typography
                              .caption2(p.text3)
                              .copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.0,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Data Safety Disclosures'.localized(context),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: NkTokens.typography.headline(p.text),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: p.green.withValues(alpha: 0.14),
                      borderRadius: NkTokens.radii.pill,
                      border: Border.all(
                        color: p.green.withValues(alpha: 0.3),
                        width: 0.6,
                      ),
                    ),
                    child: Text(
                      '100% On-Device'.localized(context),
                      style: NkTokens.typography
                          .caption(p.green)
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Divider(
                height: 0.5,
                color: p.border.withValues(
                  alpha: p.name == 'amoled' ? 0.35 : 0.25,
                ),
              ),
              const SizedBox(height: 14),
              _buildSafetyMetricRow(
                context: context,
                icon: CupertinoIcons.tray_arrow_down,
                title: 'Data Collected',
                value: '0 KB (None)',
                description: 'No personal, identity, or financial data logged'
                    .localized(context),
              ),
              const SizedBox(height: 14),
              _buildSafetyMetricRow(
                context: context,
                icon: CupertinoIcons.person_2,
                title: 'Data Shared',
                value: 'None',
                description: 'Zero analytics pings, ads, or third-party brokers'
                    .localized(context),
              ),
              const SizedBox(height: 14),
              _buildSafetyMetricRow(
                context: context,
                icon: CupertinoIcons.lock_shield,
                title: 'Security Practices',
                value: 'Local Isar Encrypted',
                description:
                    'Encrypted on-device storage with one-tap instant erase'
                        .localized(context),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // 2. Regulatory & Hardware Compliance Links
        SettingsGroup(
          p: p,
          title: 'Standards & Permissions'.localized(context),
          insetDividers: true,
          children: [
            SettingsRow(
              p: p,
              icon: CupertinoIcons.square_stack_3d_up_fill,
              title: 'App Permissions'.localized(context),
              subtitle: 'Microphone, camera, notifications & timers',
              color: p.accent,
              softIcon: true,
              onTap: () =>
                  onOpenCategory('App Permissions', parent: 'Data safety'),
            ),
            SettingsRow(
              p: p,
              icon: CupertinoIcons.checkmark_shield_fill,
              title: 'Content Rating'.localized(context),
              subtitle: 'Certified clean for all ages (IARC 3+, ESRB E)',
              color: p.green,
              status: 'Everyone 3+',
              softIcon: true,
              onTap: () =>
                  onOpenCategory('Content Rating', parent: 'Data safety'),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // 3. VirusTotal & Release Hashes Verification
        SettingsGroup(
          p: p,
          title: 'Integrity Verification'.localized(context),
          children: [
            SettingsRow(
              p: p,
              title: 'Safety Verified',
              subtitle: 'Verified clean of malicious activity',
              color: p.green,
              status: vtStatus,
              onTap: () => openExternalLinkSafely(context, p: p, url: vtUrl),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Row(
                children: [
                  Expanded(
                    child: NkButton.secondary(
                      p: p,
                      label: 'VT Report'.localized(context),
                      icon: CupertinoIcons.shield,
                      isPill: true,
                      onPressed: () =>
                          openExternalLinkSafely(context, p: p, url: vtUrl),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: NkButton.secondary(
                      p: p,
                      label: 'SHA-256'.localized(context),
                      icon: CupertinoIcons.lock,
                      isPill: true,
                      onPressed: () => openExternalLinkSafely(
                        context,
                        p: p,
                        url:
                            'https://github.com/dheeraz101/Notekar-Android/releases/latest',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // 4. Telemetry & Network Policies
        SettingsGroup(
          p: p,
          title: 'Data & Privacy',
          insetDividers: true,
          children: [
            SettingsRow(
              p: p,
              icon: CupertinoIcons.chart_bar,
              title: 'No Analytics',
              color: p.green,
              status: 'None',
            ),
            SettingsRow(
              p: p,
              icon: CupertinoIcons.wifi_slash,
              title: 'Network Use',
              color: p.accent,
              status: 'Limited',
              trailing: Icon(
                CupertinoIcons.chevron_forward,
                color: p.text3,
                size: 20,
              ),
              onTap: () => onOpenCategory(
                'Network Monitor',
                parent: 'Developer Options',
              ),
            ),
          ],
        ),
        SettingsPageDescription(
          p: p,
          text:
              'NoteKar contains zero third-party telemetry. Network access is restricted strictly to update checks and announcement fetching.'
                  .localized(context),
        ),

        // 5. Biometric Lock
        SettingsGroup(
          p: p,
          children: [
            SettingsRow(
              p: p,
              icon: CupertinoIcons.lock,
              title: 'App Lock',
              color: p.orange,
              status: privacyLock ? 'On' : 'Off',
              onTap: () => onOpenCategory('App Lock', parent: 'Data safety'),
            ),
          ],
        ),
        SettingsPageDescription(
          p: p,
          text:
              'Protect your saved history using device biometric authentication or system PIN.'
                  .localized(context),
        ),

        // 6. Recents Screen Obfuscation
        SettingsGroup(
          p: p,
          children: [
            SettingsSwitchRow(
              p: p,
              title: 'Hide App Content',
              subtitle:
                  'Obfuscate application screens and block screenshots in the system recents switcher.',
              value: obfuscateInRecents,
              color: p.green,
              onChanged: onObfuscateInRecentsChanged,
            ),
          ],
        ),
        SettingsPageDescription(
          p: p,
          text:
              'Requires user consent. When enabled, your sensitive moments and notes cannot be viewed from the app switcher.'
                  .localized(context),
        ),
        const SizedBox(height: spacing48),
      ],
    );
  }

  Widget _buildSafetyMetricRow({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String value,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 1),
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: p.surface3,
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Icon(icon, color: p.text, size: 14),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 5,
                    child: Text(
                      title.localized(context),
                      style: NkTokens.typography
                          .subheadline(p.text)
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    flex: 4,
                    child: Text(
                      value.localized(context),
                      textAlign: TextAlign.end,
                      style: NkTokens.typography
                          .caption(p.green)
                          .copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                description.localized(context),
                style: NkTokens.typography.footnote(p.text3),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Backwards compatibility alias for existing routes and test suites
typedef PrivacySecuritySettingsPage = DataSafetySettingsPage;
