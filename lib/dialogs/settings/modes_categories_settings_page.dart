import 'dart:math' as math;

import 'package:flutter/cupertino.dart'
    show
        CupertinoAlertDialog,
        CupertinoDialogAction,
        CupertinoIcons,
        CupertinoTextField,
        CupertinoTheme,
        CupertinoThemeData;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:notekar/models/history_timeline_models.dart';
import 'package:notekar/models/moment.dart';
import 'package:notekar/models/palette.dart';
import 'package:notekar/utils/app_utils.dart';
import 'package:notekar/utils/category_service.dart';
import 'package:notekar/utils/l10n_utils.dart';
import 'package:notekar/widgets/ios_emoji_text.dart';
import 'package:notekar/widgets/pressable_scale.dart';
import 'package:notekar/widgets/settings_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ModesCategoriesSettingsPage extends StatefulWidget {
  const ModesCategoriesSettingsPage({
    super.key,
    required this.p,
    required this.entries,
    this.onCategoriesChanged,
    this.onOpenCategory,
    this.onLearnMoreBeta,
    this.onAdaptiveColorChanged,
    this.onResetModeOnCloseChanged,
  });

  final Palette p;
  final List<Moment> entries;
  final VoidCallback? onCategoriesChanged;
  final void Function(String category, {String? parent})? onOpenCategory;
  final VoidCallback? onLearnMoreBeta;
  final ValueChanged<bool>? onAdaptiveColorChanged;
  final ValueChanged<bool>? onResetModeOnCloseChanged;

  @override
  State<ModesCategoriesSettingsPage> createState() =>
      _ModesCategoriesSettingsPageState();
}

class _ModesCategoriesSettingsPageState
    extends State<ModesCategoriesSettingsPage> {
  final CategoryService _categoryService = CategoryService();
  List<String> _categories = ['Work', 'Deep Focus'];
  bool _loading = true;
  bool _adaptiveColor = true;
  String _adaptiveColorStyle = 'full_session';
  bool _resetModeOnClose = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _loadAdaptiveColor();
  }

  Future<void> _loadAdaptiveColor() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _adaptiveColor =
            prefs.getBool('m-adaptive-color') ??
            prefs.getBool('adaptive_mode_color') ??
            true;
        _adaptiveColorStyle =
            prefs.getString('m-adaptive-color-style') ?? 'full_session';
        _resetModeOnClose = prefs.getBool('m-reset-mode-on-close') ?? false;
      });
    }
  }

  Future<void> _loadCategories() async {
    final list = await _categoryService.getCategories();
    if (mounted) {
      setState(() {
        _categories = list;
        _loading = false;
      });
    }
  }

  String _formatDuration(Duration d) {
    final totalMinutes = d.inMinutes;
    if (totalMinutes <= 0) return '0m';
    final hours = totalMinutes ~/ 60;
    final mins = totalMinutes % 60;
    if (hours > 0 && mins > 0) {
      return '${hours}h ${mins}m';
    } else if (hours > 0) {
      return '${hours}h';
    } else {
      return '${mins}m';
    }
  }

  Future<void> _showAddCategoryDialog() async {
    HapticFeedback.lightImpact();
    final textController = TextEditingController();
    Color selectedColor = CategoryService.appleHigColors[0];
    IconData selectedIcon = CategoryService.minimalGlyphIcons[0];

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoTheme(
        data: CupertinoThemeData(
          brightness: widget.p.name == 'light'
              ? Brightness.light
              : Brightness.dark,
          primaryColor: widget.p.accent,
        ),
        child: StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            return CupertinoAlertDialog(
              title: Text('New Mode'.localized(ctx)),
              content: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CupertinoTextField(
                      controller: textController,
                      autofocus: true,
                      placeholder: 'Mode Name (e.g. Study, Gym)',
                      placeholderStyle: TextStyle(color: widget.p.text3),
                      textCapitalization: TextCapitalization.words,
                      maxLength: 15,
                      inputFormatters: [LengthLimitingTextInputFormatter(15)],
                      style: TextStyle(color: widget.p.text),
                      decoration: BoxDecoration(
                        color: widget.p.name == 'light'
                            ? const Color(0xFFE5E5EA)
                            : (widget.p.name == 'amoled'
                                  ? const Color(0xFF161616)
                                  : widget.p.surface3),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: widget.p.border.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (final col in CategoryService.appleHigColors) ...[
                            GestureDetector(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setDialogState(() => selectedColor = col);
                              },
                              child: Container(
                                width: 28,
                                height: 28,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: col,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: selectedColor == col
                                        ? Colors.white
                                        : Colors.transparent,
                                    width: 2.5,
                                  ),
                                  boxShadow: selectedColor == col
                                      ? [
                                          BoxShadow(
                                            color: col.withValues(alpha: 0.5),
                                            blurRadius: 6,
                                            spreadRadius: 1,
                                          ),
                                        ]
                                      : null,
                                ),
                                child: selectedColor == col
                                    ? const Icon(
                                        CupertinoIcons.checkmark,
                                        size: 15,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final ic
                              in CategoryService.minimalGlyphIcons) ...[
                            GestureDetector(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setDialogState(() => selectedIcon = ic);
                              },
                              child: Container(
                                width: 30,
                                height: 30,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 2.5,
                                ),
                                decoration: BoxDecoration(
                                  color: selectedIcon == ic
                                      ? selectedColor.withValues(alpha: 0.22)
                                      : widget.p.surface3,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: selectedIcon == ic
                                        ? selectedColor
                                        : Colors.transparent,
                                    width: 1.5,
                                  ),
                                ),
                                child: Icon(
                                  ic,
                                  size: 15,
                                  color: selectedIcon == ic
                                      ? selectedColor
                                      : widget.p.text2,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                CupertinoDialogAction(
                  child: Text('Cancel'.localized(ctx)),
                  onPressed: () => Navigator.pop(ctx, false),
                ),
                CupertinoDialogAction(
                  isDefaultAction: true,
                  child: Text('Create'.localized(ctx)),
                  onPressed: () => Navigator.pop(ctx, true),
                ),
              ],
            );
          },
        ),
      ),
    );

    if (created == true) {
      final name = textController.text.trim();
      if (name.isNotEmpty) {
        final success = await _categoryService.addCategory(
          name,
          color: selectedColor,
          icon: selectedIcon,
        );
        if (success) {
          HapticFeedback.mediumImpact();
          await _loadCategories();
          widget.onCategoriesChanged?.call();
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(24.0),
        child: Center(child: CircularProgressIndicator.adaptive()),
      );
    }

    final daySections = buildTimelineDaySections(widget.entries);
    final allTimelineItems = <TimelineItem>[];
    for (final sec in daySections) {
      allTimelineItems.addAll(sec.items);
    }
    final durationsMap = CategoryService.computeCategoryDurations(
      allTimelineItems,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: spacing8),

        // Hero Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: widget.p.surface2,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: widget.p.border.withValues(alpha: 0.6)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: widget.p.accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  CupertinoIcons.square_grid_2x2,
                  color: widget.p.accent,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Modes'.localized(context),
                      style: TextStyle(
                        color: widget.p.text,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Categorize life moments into dedicated modes. Tap any mode to review its history and insights.'
                          .localized(context),
                      style: TextStyle(
                        color: widget.p.text2,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: spacing16),

        // Action: Add Category Button
        PressableScale(
          onTap: _showAddCategoryDialog,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: widget.p.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: widget.p.accent.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  CupertinoIcons.plus_circle_fill,
                  size: 18,
                  color: widget.p.accent,
                ),
                const SizedBox(width: 8),
                Text(
                  'Create New Mode'.localized(context),
                  style: TextStyle(
                    color: widget.p.accent,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: spacing16),

        // Categories List
        SettingsGroup(
          p: widget.p,
          title: 'ACTIVE & CUSTOM MODES'.localized(context),
          footer:
              'Tap any mode to inspect its timeline breakdown and customize its Apple HIG accent color and glyph.'
                  .localized(context),
          insetDividers: true,
          children: [
            for (final category in _categories) ...[
              _buildCategoryRow(
                category: category,
                duration: durationsMap[category] ?? Duration.zero,
              ),
            ],
          ],
        ),

        const SizedBox(height: spacing16),

        // Mode Behavior & Theming
        SettingsGroup(
          p: widget.p,
          title: 'MODE BEHAVIOR'.localized(context),
          footer:
              'Full-Color Session Canvas paints the entire home screen in your mode or habit color during active sessions. Opting into Accent Only preserves dark surfaces with an accent tint.'
                  .localized(context),
          insetDividers: true,
          children: [
            SettingsSwitchRow(
              p: widget.p,
              title: 'Adaptive Color'.localized(context),
              subtitle: 'Match theme to active mode'.localized(context),
              value: _adaptiveColor,
              onChanged: (val) async {
                HapticFeedback.selectionClick();
                setState(() => _adaptiveColor = val);
                final prefs = await SharedPreferences.getInstance();
                await prefs.setBool('m-adaptive-color', val);
                await prefs.setBool('adaptive_mode_color', val);
                widget.onAdaptiveColorChanged?.call(val);
              },
            ),
            if (_adaptiveColor)
              SettingsSwitchRow(
                p: widget.p,
                title: 'Full-Color Session Canvas'.localized(context),
                subtitle: _adaptiveColorStyle == 'full_session'
                    ? 'Immersive full-screen session canvas (default)'
                          .localized(context)
                    : 'Accent tint only on surfaces'.localized(context),
                value: _adaptiveColorStyle == 'full_session',
                onChanged: (val) async {
                  HapticFeedback.selectionClick();
                  final newStyle = val ? 'full_session' : 'accent_only';
                  setState(() => _adaptiveColorStyle = newStyle);
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setString('m-adaptive-color-style', newStyle);
                  widget.onAdaptiveColorChanged?.call(true);
                },
              ),
            SettingsSwitchRow(
              p: widget.p,
              title: 'Default Mode on App Close'.localized(context),
              subtitle:
                  'Return to All mode on exit when no active session is running'
                      .localized(context),
              value: _resetModeOnClose,
              onChanged: (val) async {
                HapticFeedback.selectionClick();
                setState(() => _resetModeOnClose = val);
                final prefs = await SharedPreferences.getInstance();
                await prefs.setBool('m-reset-mode-on-close', val);
                widget.onResetModeOnCloseChanged?.call(val);
              },
            ),
          ],
        ),

        // Beta Page Note
        if (widget.onLearnMoreBeta != null) ...[
          const SizedBox(height: spacing12),
          SettingsBetaNote(p: widget.p, onLearnMore: widget.onLearnMoreBeta!),
        ],
        const SizedBox(height: spacing16),
      ],
    );
  }

  Future<void> _showChangeColorDialog(String category) async {
    HapticFeedback.selectionClick();
    final currentMeta = getCategoryMeta(category, widget.p);
    Color selectedColor = currentMeta.color;
    IconData selectedIcon = currentMeta.icon;

    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => CupertinoTheme(
          data: CupertinoThemeData(
            brightness: widget.p.name == 'light'
                ? Brightness.light
                : Brightness.dark,
            primaryColor: selectedColor,
          ),
          child: CupertinoAlertDialog(
            title: Text('Mode Appearance'.localized(ctx)),
            content: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Choose color and icon for "$category"'.localized(ctx),
                    style: TextStyle(fontSize: 13, color: widget.p.text2),
                  ),
                  const SizedBox(height: 14),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (final col in CategoryService.appleHigColors) ...[
                          GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setDialogState(() => selectedColor = col);
                            },
                            child: Container(
                              width: 28,
                              height: 28,
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              decoration: BoxDecoration(
                                color: col,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: selectedColor == col
                                      ? Colors.white
                                      : Colors.transparent,
                                  width: 2.5,
                                ),
                                boxShadow: selectedColor == col
                                    ? [
                                        BoxShadow(
                                          color: col.withValues(alpha: 0.5),
                                          blurRadius: 6,
                                          spreadRadius: 1,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: selectedColor == col
                                  ? const Icon(
                                      CupertinoIcons.checkmark,
                                      size: 15,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final ic in CategoryService.minimalGlyphIcons) ...[
                          GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setDialogState(() => selectedIcon = ic);
                            },
                            child: Container(
                              width: 30,
                              height: 30,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 2.5,
                              ),
                              decoration: BoxDecoration(
                                color: selectedIcon == ic
                                    ? selectedColor.withValues(alpha: 0.22)
                                    : widget.p.surface3,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: selectedIcon == ic
                                      ? selectedColor
                                      : Colors.transparent,
                                  width: 1.5,
                                ),
                              ),
                              child: Icon(
                                ic,
                                size: 15,
                                color: selectedIcon == ic
                                    ? selectedColor
                                    : widget.p.text2,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              CupertinoDialogAction(
                child: Text('Reset to Default'.localized(ctx)),
                onPressed: () => Navigator.pop(ctx, 'reset'),
              ),
              CupertinoDialogAction(
                child: Text('Cancel'.localized(ctx)),
                onPressed: () => Navigator.pop(ctx, 'cancel'),
              ),
              CupertinoDialogAction(
                isDefaultAction: true,
                child: Text('Save'.localized(ctx)),
                onPressed: () => Navigator.pop(ctx, 'save'),
              ),
            ],
          ),
        ),
      ),
    );

    if (result == 'reset') {
      await _categoryService.resetCategoryColor(category);
      await _categoryService.resetCategoryIcon(category);
      HapticFeedback.mediumImpact();
      await _loadCategories();
      widget.onCategoriesChanged?.call();
    } else if (result == 'save') {
      await _categoryService.setCategoryColor(category, selectedColor);
      await _categoryService.setCategoryIcon(category, selectedIcon);
      HapticFeedback.mediumImpact();
      await _loadCategories();
      widget.onCategoriesChanged?.call();
    }
  }

  Widget _buildCategoryRow({
    required String category,
    required Duration duration,
  }) {
    final meta = getCategoryMeta(category, widget.p);
    final durStr = _formatDuration(duration);

    return SettingsRow(
      p: widget.p,
      icon: meta.icon,
      color: meta.color,
      title: category,
      status: durStr,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => _showChangeColorDialog(category),
            child: Container(
              width: 10,
              height: 10,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: meta.color,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Icon(CupertinoIcons.chevron_forward, color: widget.p.text3, size: 18),
        ],
      ),
      onTap: () {
        HapticFeedback.selectionClick();
        widget.onOpenCategory?.call('Mode: $category', parent: 'Modes');
      },
    );
  }
}

/// Dedicated Settings Page for an inspected Mode / Category.
class ModeDetailSettingsPage extends StatefulWidget {
  const ModeDetailSettingsPage({
    super.key,
    required this.p,
    required this.category,
    required this.entries,
    this.onDelete,
    this.onCategoriesChanged,
  });

  final Palette p;
  final String category;
  final List<Moment> entries;
  final VoidCallback? onDelete;
  final VoidCallback? onCategoriesChanged;

  @override
  State<ModeDetailSettingsPage> createState() => _ModeDetailSettingsPageState();
}

class _ModeDetailSettingsPageState extends State<ModeDetailSettingsPage> {
  late Color _currentColor;
  late IconData _currentIcon;
  late String _currentCategoryName;

  @override
  void initState() {
    super.initState();
    _currentCategoryName = widget.category;
    final meta = getCategoryMeta(_currentCategoryName, widget.p);
    _currentColor = meta.color;
    _currentIcon = meta.icon;
  }

  @override
  void didUpdateWidget(covariant ModeDetailSettingsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.category != widget.category || oldWidget.p != widget.p) {
      _currentCategoryName = widget.category;
      final meta = getCategoryMeta(_currentCategoryName, widget.p);
      _currentColor = meta.color;
      _currentIcon = meta.icon;
    }
  }

  String _formatDuration(Duration d) {
    final totalMinutes = d.inMinutes;
    if (totalMinutes <= 0) return '0m';
    final hours = totalMinutes ~/ 60;
    final mins = totalMinutes % 60;
    if (hours > 0 && mins > 0) {
      return '${hours}h ${mins}m';
    } else if (hours > 0) {
      return '${hours}h';
    } else {
      return '${mins}m';
    }
  }

  Future<void> _showRenameCategoryDialog() async {
    HapticFeedback.lightImpact();
    final textController = TextEditingController(text: _currentCategoryName);

    final renamed = await showDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoTheme(
        data: CupertinoThemeData(
          brightness: widget.p.name == 'light'
              ? Brightness.light
              : Brightness.dark,
          primaryColor: _currentColor,
        ),
        child: CupertinoAlertDialog(
          title: Text('Rename Mode'.localized(ctx)),
          content: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: CupertinoTextField(
              controller: textController,
              autofocus: true,
              placeholder: 'New Mode Name'.localized(ctx),
              placeholderStyle: TextStyle(color: widget.p.text3),
              textCapitalization: TextCapitalization.words,
              maxLength: 15,
              inputFormatters: [LengthLimitingTextInputFormatter(15)],
              style: TextStyle(color: widget.p.text),
              decoration: BoxDecoration(
                color: widget.p.name == 'light'
                    ? const Color(0xFFE5E5EA)
                    : (widget.p.name == 'amoled'
                          ? const Color(0xFF161616)
                          : widget.p.surface3),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: widget.p.border.withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
          actions: [
            CupertinoDialogAction(
              child: Text('Cancel'.localized(ctx)),
              onPressed: () => Navigator.pop(ctx, false),
            ),
            CupertinoDialogAction(
              isDefaultAction: true,
              child: Text('Save'.localized(ctx)),
              onPressed: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      ),
    );

    if (renamed == true) {
      final newName = textController.text.trim();
      if (newName.isNotEmpty && newName != _currentCategoryName) {
        final success = await CategoryService().renameCategory(
          _currentCategoryName,
          newName,
        );
        if (success) {
          HapticFeedback.mediumImpact();
          setState(() {
            _currentCategoryName = newName;
          });
          widget.onCategoriesChanged?.call();
        }
      }
    }
  }

  Future<void> _confirmDeleteCategory(BuildContext context) async {
    HapticFeedback.heavyImpact();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoTheme(
        data: CupertinoThemeData(
          brightness: widget.p.name == 'light'
              ? Brightness.light
              : Brightness.dark,
          primaryColor: widget.p.accent,
        ),
        child: CupertinoAlertDialog(
          title: Text('Delete Mode?'.localized(ctx)),
          content: Text(
            'Are you sure you want to remove "$_currentCategoryName"? Existing logged moments will retain their history.'
                .localized(ctx),
          ),
          actions: [
            CupertinoDialogAction(
              child: Text('Cancel'.localized(ctx)),
              onPressed: () => Navigator.pop(ctx, false),
            ),
            CupertinoDialogAction(
              isDestructiveAction: true,
              child: Text('Delete'.localized(ctx)),
              onPressed: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      final success = await CategoryService().deleteCategory(
        _currentCategoryName,
      );
      if (success) {
        widget.onCategoriesChanged?.call();
        widget.onDelete?.call();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    final category = widget.category;

    // Build timeline sections filtered to this category
    final allSections = buildTimelineDaySections(widget.entries);
    final List<TimelineDaySection> filteredSections = [];

    int categoryTotalMs = 0;
    int categoryTotalLogs = 0;
    int longestSessionMs = 0;
    final Set<String> activeDays = {};

    for (final sec in allSections) {
      final matchingItems = sec.items.where((it) {
        final cat = it.category;
        return cat != null && cat.toLowerCase() == category.toLowerCase();
      }).toList();

      if (matchingItems.isNotEmpty) {
        activeDays.add(sec.dateKey);
        int dayTrackedMs = 0;
        int dayLogs = 0;
        for (final it in matchingItems) {
          if (it is TimelineSessionItem) {
            final dMs = it.duration.inMilliseconds;
            dayTrackedMs += dMs;
            categoryTotalMs += dMs;
            dayLogs += it.momentIds.length;
            categoryTotalLogs += it.momentIds.length;
            longestSessionMs = math.max(longestSessionMs, dMs);
          } else {
            const singleMs = 15 * 60 * 1000;
            dayTrackedMs += singleMs;
            categoryTotalMs += singleMs;
            dayLogs += 1;
            categoryTotalLogs += 1;
          }
        }

        filteredSections.add(
          TimelineDaySection(
            dateKey: sec.dateKey,
            date: sec.date,
            displayTitle: sec.displayTitle,
            totalTrackedDuration: Duration(milliseconds: dayTrackedMs),
            totalLogs: dayLogs,
            items: matchingItems,
          ),
        );
      }
    }

    // Compute total tracked time across all categories to determine share
    int grandTotalTrackedMs = 0;
    for (final sec in allSections) {
      grandTotalTrackedMs += sec.totalTrackedDuration.inMilliseconds;
    }
    final double focusSharePct = grandTotalTrackedMs > 0
        ? ((categoryTotalMs / grandTotalTrackedMs) * 100).clamp(0.0, 100.0)
        : 0.0;

    final avgSessionMins = categoryTotalLogs > 0
        ? (categoryTotalMs ~/ 1000 ~/ 60 ~/ categoryTotalLogs)
        : 0;

    final isDefault = CategoryService.defaultCategories.any(
      (d) => d.toLowerCase() == category.toLowerCase(),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 4, 0, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Hero Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _currentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _currentColor.withValues(alpha: 0.35)),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _currentColor.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(_currentIcon, color: _currentColor, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              _currentCategoryName,
                              style: TextStyle(
                                color: p.text,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _showRenameCategoryDialog,
                            child: Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: p.surface2,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: p.border.withValues(alpha: 0.5),
                                  width: 0.8,
                                ),
                              ),
                              child: Icon(
                                CupertinoIcons.pencil,
                                size: 13,
                                color: _currentColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${_formatDuration(Duration(milliseconds: categoryTotalMs))} tracked across ${activeDays.length} days',
                        style: TextStyle(
                          color: p.text2,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Apple HIG Color Palette Card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: p.surface2,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.border.withValues(alpha: 0.6)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'MODE COLOR'.localized(context),
                      style: TextStyle(
                        color: p.text3,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () async {
                        HapticFeedback.selectionClick();
                        await CategoryService().resetCategoryColor(
                          _currentCategoryName,
                        );
                        final defaultMeta = getCategoryMeta(
                          _currentCategoryName,
                          widget.p,
                        );
                        setState(() => _currentColor = defaultMeta.color);
                        widget.onCategoriesChanged?.call();
                      },
                      child: Text(
                        'Reset'.localized(context),
                        style: TextStyle(
                          color: p.accent,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: _currentColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final col in CategoryService.appleHigColors) ...[
                      GestureDetector(
                        onTap: () async {
                          HapticFeedback.selectionClick();
                          setState(() => _currentColor = col);
                          await CategoryService().setCategoryColor(
                            _currentCategoryName,
                            col,
                          );
                          widget.onCategoriesChanged?.call();
                        },
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: col,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _currentColor == col
                                  ? Colors.white
                                  : Colors.transparent,
                              width: 2.5,
                            ),
                            boxShadow: _currentColor == col
                                ? [
                                    BoxShadow(
                                      color: col.withValues(alpha: 0.5),
                                      blurRadius: 6,
                                      spreadRadius: 1,
                                    ),
                                  ]
                                : null,
                          ),
                          child: _currentColor == col
                              ? const Icon(
                                  CupertinoIcons.checkmark,
                                  size: 17,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Mode Glyph Icon Card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: p.surface2,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.border.withValues(alpha: 0.6)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'MODE ICON'.localized(context),
                      style: TextStyle(
                        color: p.text3,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const Spacer(),
                    Icon(_currentIcon, size: 16, color: _currentColor),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final ic in CategoryService.minimalGlyphIcons) ...[
                      GestureDetector(
                        onTap: () async {
                          HapticFeedback.selectionClick();
                          setState(() => _currentIcon = ic);
                          await CategoryService().setCategoryIcon(
                            _currentCategoryName,
                            ic,
                          );
                          widget.onCategoriesChanged?.call();
                        },
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: _currentIcon == ic
                                ? _currentColor.withValues(alpha: 0.2)
                                : p.surface3.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _currentIcon == ic
                                  ? _currentColor
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            ic,
                            size: 17,
                            color: _currentIcon == ic ? _currentColor : p.text2,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // 3 Metric Stat Capsules
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  title: 'TOTAL FOCUS',
                  value: _formatDuration(
                    Duration(milliseconds: categoryTotalMs),
                  ),
                  icon: CupertinoIcons.stopwatch,
                  color: _currentColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  title: 'SESSIONS',
                  value: '$categoryTotalLogs',
                  icon: CupertinoIcons.square_stack_3d_up,
                  color: p.accent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  title: 'AVG SESSION',
                  value: '${avgSessionMins}m',
                  icon: CupertinoIcons.gauge,
                  color: p.green,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Section Header: Detailed History
          Text(
            'CATEGORY TIMELINE'.localized(context),
            style: TextStyle(
              color: p.text3,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 8),

          if (filteredSections.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 32),
              alignment: Alignment.center,
              child: Column(
                children: [
                  Icon(
                    CupertinoIcons.clock,
                    size: 36,
                    color: p.text3.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No moments logged in this category yet.'.localized(
                      context,
                    ),
                    style: TextStyle(color: p.text3, fontSize: 13),
                  ),
                ],
              ),
            )
          else
            for (final sec in filteredSections) ...[
              _buildDaySectionCard(sec),
              const SizedBox(height: 10),
            ],

          const SizedBox(height: 20),

          // Bottom Insights Section
          Text(
            'CATEGORY INSIGHTS'.localized(context),
            style: TextStyle(
              color: p.text3,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.surface2,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.border.withValues(alpha: 0.6)),
            ),
            child: Column(
              children: [
                _buildInsightRow(
                  label: 'Focus Time Share',
                  value: '${focusSharePct.toStringAsFixed(1)}%',
                  detail: 'of total conscious tracked duration',
                  icon: CupertinoIcons.chart_pie,
                  color: _currentColor,
                ),
                Divider(color: p.border.withValues(alpha: 0.4), height: 16),
                _buildInsightRow(
                  label: 'Longest Interval',
                  value: _formatDuration(
                    Duration(milliseconds: longestSessionMs),
                  ),
                  detail: 'peak uninterrupted immersion',
                  icon: CupertinoIcons.graph_square,
                  color: p.accent,
                ),
                Divider(color: p.border.withValues(alpha: 0.4), height: 16),
                _buildInsightRow(
                  label: 'Active Logging Days',
                  value: '${activeDays.length}',
                  detail: 'distinct days with this focus mode',
                  icon: CupertinoIcons.calendar,
                  color: p.green,
                ),
              ],
            ),
          ),

          // Dedicated Bottom Delete Button for custom modes
          if (!isDefault) ...[
            const SizedBox(height: spacing24),
            PressableScale(
              onTap: () => _confirmDeleteCategory(context),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: p.red.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: p.red.withValues(alpha: 0.35)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(CupertinoIcons.trash, size: 18, color: p.red),
                    const SizedBox(width: 8),
                    Text(
                      'Delete Mode'.localized(context),
                      style: TextStyle(
                        color: p.red,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: spacing24),
          ],
        ],
      ),
    );
  }

  Widget _buildMetricTile({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    final p = widget.p;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: p.surface2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.border.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 12, color: color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.text3,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                color: p.text,
                fontSize: 15,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDaySectionCard(TimelineDaySection sec) {
    final p = widget.p;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.surface2,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                sec.displayTitle,
                style: TextStyle(
                  color: p.text,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: p.surface3,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  sec.formattedTrackedDuration,
                  style: TextStyle(
                    color: p.green,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final item in sec.items) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: item is TimelineSessionItem ? p.green : p.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (item is TimelineSessionItem) ...[
                    Text(
                      '${timeOnly(item.startTimestamp)} → ${item.endTimestamp != null ? timeOnly(item.endTimestamp!) : "Live"}',
                      style: TextStyle(
                        color: p.text2,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '[ ${_formatDuration(item.duration)} ]',
                      style: TextStyle(
                        color: p.text3,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ] else if (item is TimelineSingleItem) ...[
                    Text(
                      timeOnly(item.moment.timestamp),
                      style: TextStyle(
                        color: p.text2,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                  if (item.note.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: IosEmojiText(
                        item.note,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: p.text3, fontSize: 11),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInsightRow({
    required String label,
    required String value,
    required String detail,
    required IconData icon,
    required Color color,
  }) {
    final p = widget.p;
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: p.text,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(detail, style: TextStyle(color: p.text3, fontSize: 10.5)),
            ],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
