import 'package:flutter/material.dart';
import 'package:notekar/models/activity_tag.dart';

/// A single category definition included inside a [CategoryTemplatePack].
class CategoryTemplateItem {
  const CategoryTemplateItem({
    required this.label,
    required this.iconCodePoint,
    required this.colorValue,
  });

  final String label;
  final int iconCodePoint;
  final int colorValue;

  IconData get icon => ActivityTag.iconForCodePoint(iconCodePoint);
}

/// A curated, community-shaped starter pack of activity categories.
class CategoryTemplatePack {
  const CategoryTemplatePack({
    required this.id,
    required this.name,
    required this.description,
    required this.iconCodePoint,
    required this.colorValue,
    required this.categories,
  });

  final String id;
  final String name;
  final String description;
  final int iconCodePoint;
  final int colorValue;
  final List<CategoryTemplateItem> categories;

  IconData get icon => ActivityTag.iconForCodePoint(iconCodePoint);
}

/// Built-in community-shaped category template packs for onboarding and setup.
abstract final class CategoryTemplatePacks {
  static final CategoryTemplatePack studentPack = CategoryTemplatePack(
    id: 'student_pack',
    name: 'Student Pack',
    description: 'Lectures, deep study, assignments, and exam prep.',
    iconCodePoint: Icons.menu_book_rounded.codePoint,
    colorValue: 0xFF0A84FF,
    categories: [
      CategoryTemplateItem(
        label: 'Lectures',
        iconCodePoint: Icons.menu_book_rounded.codePoint,
        colorValue: 0xFF0A84FF,
      ),
      CategoryTemplateItem(
        label: 'Study',
        iconCodePoint: Icons.auto_awesome_rounded.codePoint,
        colorValue: 0xFF5E5CE6,
      ),
      CategoryTemplateItem(
        label: 'Assignments',
        iconCodePoint: Icons.description_rounded.codePoint,
        colorValue: 0xFFFF9F0A,
      ),
      CategoryTemplateItem(
        label: 'Exams',
        iconCodePoint: Icons.local_fire_department_rounded.codePoint,
        colorValue: 0xFFFF453A,
      ),
      CategoryTemplateItem(
        label: 'Break',
        iconCodePoint: Icons.park_rounded.codePoint,
        colorValue: 0xFF30D158,
      ),
    ],
  );

  static final CategoryTemplatePack remoteWorker = CategoryTemplatePack(
    id: 'remote_worker',
    name: 'Remote Worker',
    description: 'Deep work, meetings, async comms, and intentional breaks.',
    iconCodePoint: Icons.laptop_mac_rounded.codePoint,
    colorValue: 0xFF5E5CE6,
    categories: [
      CategoryTemplateItem(
        label: 'Deep Work',
        iconCodePoint: Icons.laptop_mac_rounded.codePoint,
        colorValue: 0xFF5E5CE6,
      ),
      CategoryTemplateItem(
        label: 'Meetings',
        iconCodePoint: Icons.people_rounded.codePoint,
        colorValue: 0xFF0A84FF,
      ),
      CategoryTemplateItem(
        label: 'Comms',
        iconCodePoint: Icons.description_rounded.codePoint,
        colorValue: 0xFFFF9F0A,
      ),
      CategoryTemplateItem(
        label: 'Admin',
        iconCodePoint: Icons.label_rounded.codePoint,
        colorValue: 0xFF8E8E93,
      ),
      CategoryTemplateItem(
        label: 'Break',
        iconCodePoint: Icons.park_rounded.codePoint,
        colorValue: 0xFF30D158,
      ),
    ],
  );

  static final CategoryTemplatePack creatorPack = CategoryTemplatePack(
    id: 'creator_pack',
    name: 'Creator Pack',
    description: 'Ideation, production, editing, and community engagement.',
    iconCodePoint: Icons.auto_awesome_rounded.codePoint,
    colorValue: 0xFFFF9F0A,
    categories: [
      CategoryTemplateItem(
        label: 'Ideation',
        iconCodePoint: Icons.explore_rounded.codePoint,
        colorValue: 0xFFFF9F0A,
      ),
      CategoryTemplateItem(
        label: 'Production',
        iconCodePoint: Icons.local_fire_department_rounded.codePoint,
        colorValue: 0xFFFF453A,
      ),
      CategoryTemplateItem(
        label: 'Editing',
        iconCodePoint: Icons.laptop_mac_rounded.codePoint,
        colorValue: 0xFF5E5CE6,
      ),
      CategoryTemplateItem(
        label: 'Publishing',
        iconCodePoint: Icons.auto_awesome_rounded.codePoint,
        colorValue: 0xFF0A84FF,
      ),
      CategoryTemplateItem(
        label: 'Community',
        iconCodePoint: Icons.people_rounded.codePoint,
        colorValue: 0xFF30D158,
      ),
    ],
  );

  static final CategoryTemplatePack healthJourney = CategoryTemplatePack(
    id: 'health_journey',
    name: 'Health Journey',
    description: 'Workouts, mindfulness, hydration, and restorative sleep.',
    iconCodePoint: Icons.favorite_rounded.codePoint,
    colorValue: 0xFF30D158,
    categories: [
      CategoryTemplateItem(
        label: 'Workout',
        iconCodePoint: Icons.local_fire_department_rounded.codePoint,
        colorValue: 0xFFFF453A,
      ),
      CategoryTemplateItem(
        label: 'Meditation',
        iconCodePoint: Icons.self_improvement_rounded.codePoint,
        colorValue: 0xFF5E5CE6,
      ),
      CategoryTemplateItem(
        label: 'Hydration',
        iconCodePoint: Icons.water_drop_rounded.codePoint,
        colorValue: 0xFF0A84FF,
      ),
      CategoryTemplateItem(
        label: 'Outdoors',
        iconCodePoint: Icons.park_rounded.codePoint,
        colorValue: 0xFF30D158,
      ),
      CategoryTemplateItem(
        label: 'Sleep',
        iconCodePoint: Icons.dark_mode_rounded.codePoint,
        colorValue: 0xFF64D2FF,
      ),
    ],
  );

  static final CategoryTemplatePack minimalist = CategoryTemplatePack(
    id: 'minimalist',
    name: 'Minimalist',
    description: 'Three essential buckets: Focus, Rest, and Personal.',
    iconCodePoint: Icons.explore_rounded.codePoint,
    colorValue: 0xFF8E8E93,
    categories: [
      CategoryTemplateItem(
        label: 'Focus',
        iconCodePoint: Icons.local_fire_department_rounded.codePoint,
        colorValue: 0xFF0A84FF,
      ),
      CategoryTemplateItem(
        label: 'Rest',
        iconCodePoint: Icons.dark_mode_rounded.codePoint,
        colorValue: 0xFF5E5CE6,
      ),
      CategoryTemplateItem(
        label: 'Personal',
        iconCodePoint: Icons.favorite_rounded.codePoint,
        colorValue: 0xFF30D158,
      ),
    ],
  );

  static final List<CategoryTemplatePack> all =
      List<CategoryTemplatePack>.unmodifiable([
        studentPack,
        remoteWorker,
        creatorPack,
        healthJourney,
        minimalist,
      ]);

  static CategoryTemplatePack? findById(String id) {
    for (final pack in all) {
      if (pack.id == id) return pack;
    }
    return null;
  }
}
