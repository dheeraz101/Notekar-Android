// Sobriety Milestone Data
//
// 21 milestones from 1 to 3650 days (10 years), rooted in addiction
// neuroscience, PAWS research, fMRI studies, and behavioural psychology.
//
// Curated core milestone themes: Classic, Stoic, Minimalist.
// Legacy theme IDs are mapped transparently to preserve backward compatibility.

library;

class SobrietyMilestone {
  const SobrietyMilestone({
    required this.days,
    required this.dayLabel,
    required this.whyItMatters,
  });

  final int days;
  final String dayLabel;
  final String whyItMatters;
}

class ThemedMilestone {
  const ThemedMilestone({required this.name, required this.flavor});

  final String name;
  final String flavor;
}

class SobrietyMilestoneEntry {
  const SobrietyMilestoneEntry({
    required this.days,
    required this.dayLabel,
    required this.whyItMatters,
  });

  final int days;
  final String dayLabel;
  final String whyItMatters;
}

class MilestoneTheme {
  const MilestoneTheme({
    required this.id,
    required this.name,
    required this.emoji,
    required this.description,
  });

  final String id;
  final String name;
  final String emoji;
  final String description;
}

/// Curated core milestone themes.
const List<MilestoneTheme> kMilestoneThemes = [
  MilestoneTheme(
    id: 'classic',
    name: 'Classic',
    emoji: '🔬',
    description: 'Clinical neuroscience milestones. Clear, grounded, honest.',
  ),
  MilestoneTheme(
    id: 'stoic',
    name: 'Stoic',
    emoji: '🏛️',
    description:
        'Ancient discipline and self-mastery. Quiet strength, day by day.',
  ),
  MilestoneTheme(
    id: 'minimalist',
    name: 'Minimalist',
    emoji: '✨',
    description: 'Pure time-based milestones without narrative framing.',
  ),
];

/// Maps legacy saved theme keys to one of the 3 curated core themes.
String resolveMilestoneThemeId(String themeId) {
  if (kThemeMilestones.containsKey(themeId)) return themeId;
  switch (themeId) {
    case 'ancient':
    case 'monk':
    case 'samurai':
    case 'warrior':
    case 'clan':
    case 'kingdom':
      return 'stoic';
    case 'tech':
    case 'chess':
    case 'space':
      return 'minimalist';
    case 'science':
    default:
      return 'classic';
  }
}

const List<SobrietyMilestoneEntry> kSobrietyMilestones = [
  SobrietyMilestoneEntry(
    days: 1,
    dayLabel: '1 Day',
    whyItMatters:
        'Acute withdrawal begins. The body starts clearing toxins within the first 24 hours - the hardest window.',
  ),
  SobrietyMilestoneEntry(
    days: 3,
    dayLabel: '3 Days',
    whyItMatters:
        'Physical withdrawal peaks at 72 hours for most substances. Cravings are at their most intense, surviving this is a major neurological victory.',
  ),
  SobrietyMilestoneEntry(
    days: 7,
    dayLabel: '1 Week',
    whyItMatters:
        'The brain resumes baseline dopamine production after 7 days. The first reward-cycle completes, and mood begins to stabilise.',
  ),
  SobrietyMilestoneEntry(
    days: 14,
    dayLabel: '2 Weeks',
    whyItMatters:
        'REM sleep architecture normalises after 14 days, deep sleep returns. Mood swings reduce significantly as serotonin stabilises.',
  ),
  SobrietyMilestoneEntry(
    days: 21,
    dayLabel: '21 Days',
    whyItMatters:
        'Neural plasticity research identifies 21 days as the threshold where cortical grooves begin rewiring. Old pathways weaken, new ones are forming.',
  ),
  SobrietyMilestoneEntry(
    days: 30,
    dayLabel: '30 Days',
    whyItMatters:
        'The liver completes a full detox cycle. The prefrontal cortex, the seat of willpower, begins measurable structural recovery.',
  ),
  SobrietyMilestoneEntry(
    days: 45,
    dayLabel: '45 Days',
    whyItMatters:
        'Post-Acute Withdrawal Syndrome (PAWS), the wave of cravings, anxiety and insomnia after physical detox, begins fading noticeably at 45 days.',
  ),
  SobrietyMilestoneEntry(
    days: 60,
    dayLabel: '2 Months',
    whyItMatters:
        'Neuroimaging (fMRI) studies show measurable grey-matter regrowth in the prefrontal cortex at the 60-day mark, physical brain healing you can scan.',
  ),
  SobrietyMilestoneEntry(
    days: 90,
    dayLabel: '90 Days',
    whyItMatters:
        'The clinical gold standard. Most residential treatment programmes are 90 days for a reason: dopamine pathways show visible healing on fMRI at this point.',
  ),
  SobrietyMilestoneEntry(
    days: 100,
    dayLabel: '100 Days',
    whyItMatters:
        'A psychologically powerful round number. Three complete monthly hormonal cycles have passed, reinforcing the psychological identity of someone who stays clean.',
  ),
  SobrietyMilestoneEntry(
    days: 180,
    dayLabel: '6 Months',
    whyItMatters:
        'Emotional regulation returns to pre-addiction baseline at 6 months. Anger, anxiety, and impulsivity are measurably reduced. You feel like yourself again.',
  ),
  SobrietyMilestoneEntry(
    days: 270,
    dayLabel: '9 Months',
    whyItMatters:
        '9 months mirrors the gestational period, a full neuroplasticity cycle has completed. Your brain has, in a very real sense, rebuilt itself from scratch.',
  ),
  SobrietyMilestoneEntry(
    days: 365,
    dayLabel: '1 Year',
    whyItMatters:
        'A full year means you have experienced every seasonal trigger (holidays, anniversaries, seasons) at least once and stayed clean. PAWS is typically gone.',
  ),
  SobrietyMilestoneEntry(
    days: 500,
    dayLabel: '500 Days',
    whyItMatters:
        'Relapse rate drops sharply between year one and year two. At 500 days, research shows most recoveries have crossed into stable long-term remission territory.',
  ),
  SobrietyMilestoneEntry(
    days: 548,
    dayLabel: '18 Months',
    whyItMatters:
        'Research shows PAWS is completely resolved in 95% of individuals at 18 months. Your baseline brain chemistry is now functionally normal.',
  ),
  SobrietyMilestoneEntry(
    days: 730,
    dayLabel: '2 Years',
    whyItMatters:
        'Long-term recovery officially begins at 2 years. Dopamine pathways are fully rebuilt. The Journal of Substance Abuse Treatment classifies 2+ years as the stable recovery phase.',
  ),
  SobrietyMilestoneEntry(
    days: 1095,
    dayLabel: '3 Years',
    whyItMatters:
        'At 3 years, neuroimaging shows structural brain changes comparable to individuals who never used. Recovery is no longer an exception, it is your baseline.',
  ),
  SobrietyMilestoneEntry(
    days: 1460,
    dayLabel: '4 Years',
    whyItMatters:
        'Chronic stress response normalises at 4 years. Cortisol dysregulation, a core driver of relapse, is no longer a significant physiological risk factor.',
  ),
  SobrietyMilestoneEntry(
    days: 1825,
    dayLabel: '5 Years',
    whyItMatters:
        'At 5 years, population studies show your statistical risk of relapse is equal to that of someone who was never addicted. You are, by every measure, recovered.',
  ),
  SobrietyMilestoneEntry(
    days: 2555,
    dayLabel: '7 Years',
    whyItMatters:
        'Every cell in the human body is replaced within 7 years. You are, at a cellular level, a completely different person from the one who last used.',
  ),
  SobrietyMilestoneEntry(
    days: 3650,
    dayLabel: '10 Years',
    whyItMatters:
        'A decade clean. Complete physiological and psychological transformation. You are living proof that the brain can heal, an irreversible achievement.',
  ),
];

const Map<String, List<ThemedMilestone>> kThemeMilestones = {
  'classic': [
    ThemedMilestone(
      name: 'First Sunrise',
      flavor: 'Acute toxin clearance begins. Every hour now counts.',
    ),
    ThemedMilestone(
      name: 'Peak Storm',
      flavor: 'Withdrawal at its worst. Your brain chemistry is fighting back.',
    ),
    ThemedMilestone(
      name: 'First Week',
      flavor: 'Dopamine baseline restored. The reward system is rebooting.',
    ),
    ThemedMilestone(
      name: 'Neural Thaw',
      flavor: 'REM sleep returns. Your brain is thawing from the freeze.',
    ),
    ThemedMilestone(
      name: 'Habit Horizon',
      flavor:
          'Cortical rewiring threshold crossed. Old pathways are losing power.',
    ),
    ThemedMilestone(
      name: 'One Month',
      flavor:
          'Liver detox complete. Prefrontal cortex structural recovery begins.',
    ),
    ThemedMilestone(
      name: 'Turning Point',
      flavor: 'PAWS symptoms begin fading. The fog is lifting.',
    ),
    ThemedMilestone(
      name: 'Two Months',
      flavor: 'fMRI-detectable grey-matter regrowth. Your brain is rebuilding.',
    ),
    ThemedMilestone(
      name: 'The 90',
      flavor:
          'Clinical gold standard. Dopamine pathways visibly healed on fMRI.',
    ),
    ThemedMilestone(
      name: 'Century',
      flavor: 'Three full monthly cycles. Your identity is rewriting itself.',
    ),
    ThemedMilestone(
      name: 'Half Year',
      flavor:
          'Emotional regulation back at baseline. You feel like yourself again.',
    ),
    ThemedMilestone(
      name: 'Gestation',
      flavor: 'A full neuroplasticity cycle. Your brain is effectively new.',
    ),
    ThemedMilestone(
      name: 'Full Orbit',
      flavor: 'Every seasonal trigger faced once. PAWS resolved for most.',
    ),
    ThemedMilestone(
      name: '500 Days',
      flavor:
          'Relapse risk drops sharply. Stable long-term remission territory.',
    ),
    ThemedMilestone(
      name: 'Year & Half',
      flavor: 'PAWS resolved in 95% of cases. Brain chemistry normal.',
    ),
    ThemedMilestone(
      name: 'Two Years',
      flavor:
          'Long-term recovery phase begins. Dopamine pathways fully rebuilt.',
    ),
    ThemedMilestone(
      name: 'Three Years',
      flavor: 'Brain structure on scans comparable to someone who never used.',
    ),
    ThemedMilestone(
      name: 'Four Years',
      flavor:
          'Cortisol stress response normalised. A core relapse driver gone.',
    ),
    ThemedMilestone(
      name: 'Five Years',
      flavor: 'Statistical relapse risk matches someone never addicted.',
    ),
    ThemedMilestone(
      name: 'Seven Years',
      flavor: 'Cellular renewal complete. A completely new person.',
    ),
    ThemedMilestone(
      name: 'Decade',
      flavor: 'Ten years clean. Irreversible transformation.',
    ),
  ],
  'stoic': [
    ThemedMilestone(
      name: 'The First Stand',
      flavor: 'You chose command over impulse for one full day.',
    ),
    ThemedMilestone(
      name: 'Through the Fire',
      flavor: 'Enduring discomfort without yielding builds the inner citadel.',
    ),
    ThemedMilestone(
      name: 'Seven Dawns',
      flavor: 'A week of deliberate restraint. The mind begins to settle.',
    ),
    ThemedMilestone(
      name: 'Quiet Night',
      flavor: 'Rest returns to the disciplined spirit.',
    ),
    ThemedMilestone(
      name: 'New Groove',
      flavor: 'Habit is forged by repetition, not wishful thinking.',
    ),
    ThemedMilestone(
      name: 'First Moon',
      flavor: 'Thirty days of keeping your word to yourself.',
    ),
    ThemedMilestone(
      name: 'Steady Helmsman',
      flavor: 'The waves still rise, yet your course does not waver.',
    ),
    ThemedMilestone(
      name: 'Inner Citadel',
      flavor: 'Reason reclaims territory once ruled by craving.',
    ),
    ThemedMilestone(
      name: 'Season of Resolve',
      flavor: 'Ninety days of clarity. Discipline has become character.',
    ),
    ThemedMilestone(
      name: 'Centurion',
      flavor: 'One hundred days of quiet, unshakeable accountability.',
    ),
    ThemedMilestone(
      name: 'Equanimity',
      flavor:
          'Half a year. External storms no longer dictate internal weather.',
    ),
    ThemedMilestone(
      name: 'Full Measure',
      flavor: 'Patience and daily practice have reshaped your baseline.',
    ),
    ThemedMilestone(
      name: 'Solar Return',
      flavor: 'All four seasons met with clear eyes and steady hands.',
    ),
    ThemedMilestone(
      name: 'Five Hundred',
      flavor: 'Endurance turns into effortless composure.',
    ),
    ThemedMilestone(
      name: 'Tempered Steel',
      flavor: 'Eighteen months. Nothing impulsive commands you.',
    ),
    ThemedMilestone(
      name: 'Twin Years',
      flavor: 'Two years of deliberate living and self-governance.',
    ),
    ThemedMilestone(
      name: 'Philosopher',
      flavor: 'Three years. Freedom is the reward of self-mastery.',
    ),
    ThemedMilestone(
      name: 'Unmoved',
      flavor: 'Four years. Calmness under pressure is your default.',
    ),
    ThemedMilestone(
      name: 'Sovereign',
      flavor: 'Five years. You rule your attention and your days.',
    ),
    ThemedMilestone(
      name: 'Renewed',
      flavor: 'Seven years. Every habit, cell, and standard rebuilt.',
    ),
    ThemedMilestone(
      name: 'The Decade',
      flavor: 'Ten years of lived philosophy.',
    ),
  ],
  'minimalist': [
    ThemedMilestone(name: 'Day 1', flavor: '24 hours logged.'),
    ThemedMilestone(name: 'Day 3', flavor: '72 hours logged.'),
    ThemedMilestone(name: '1 Week', flavor: '7 days logged.'),
    ThemedMilestone(name: '2 Weeks', flavor: '14 days logged.'),
    ThemedMilestone(name: '3 Weeks', flavor: '21 days logged.'),
    ThemedMilestone(name: '1 Month', flavor: '30 days logged.'),
    ThemedMilestone(name: '45 Days', flavor: '45 days logged.'),
    ThemedMilestone(name: '2 Months', flavor: '60 days logged.'),
    ThemedMilestone(name: '90 Days', flavor: '90 days logged.'),
    ThemedMilestone(name: '100 Days', flavor: '100 days logged.'),
    ThemedMilestone(name: '6 Months', flavor: '180 days logged.'),
    ThemedMilestone(name: '9 Months', flavor: '270 days logged.'),
    ThemedMilestone(name: '1 Year', flavor: '365 days logged.'),
    ThemedMilestone(name: '500 Days', flavor: '500 days logged.'),
    ThemedMilestone(name: '18 Months', flavor: '548 days logged.'),
    ThemedMilestone(name: '2 Years', flavor: '730 days logged.'),
    ThemedMilestone(name: '3 Years', flavor: '1,095 days logged.'),
    ThemedMilestone(name: '4 Years', flavor: '1,460 days logged.'),
    ThemedMilestone(name: '5 Years', flavor: '1,825 days logged.'),
    ThemedMilestone(name: '7 Years', flavor: '2,555 days logged.'),
    ThemedMilestone(name: '10 Years', flavor: '3,650 days logged.'),
  ],
};

int getMilestoneIndex(SobrietyMilestoneEntry entry) {
  return kSobrietyMilestones.indexOf(entry);
}

String getMilestoneName(SobrietyMilestoneEntry entry, String themeId) {
  final idx = getMilestoneIndex(entry);
  if (idx == -1) return entry.dayLabel;
  final resolvedId = resolveMilestoneThemeId(themeId);
  final list = kThemeMilestones[resolvedId] ?? kThemeMilestones['classic']!;
  if (idx >= list.length) return entry.dayLabel;
  return list[idx].name;
}

String getMilestoneFlavor(SobrietyMilestoneEntry entry, String themeId) {
  final idx = getMilestoneIndex(entry);
  if (idx == -1) return '';
  final resolvedId = resolveMilestoneThemeId(themeId);
  final list = kThemeMilestones[resolvedId] ?? kThemeMilestones['classic']!;
  if (idx >= list.length) return '';
  return list[idx].flavor;
}

/// Returns the current and next milestone entries for the given duration.
({
  SobrietyMilestoneEntry? current,
  SobrietyMilestoneEntry? next,
  double progress,
  String remainingLabel,
})
getMilestoneProgress(Duration duration) {
  final days = duration.inDays;
  final hours = duration.inHours;

  SobrietyMilestoneEntry? current;
  SobrietyMilestoneEntry? next;

  for (final m in kSobrietyMilestones) {
    if (days >= m.days) {
      current = m;
    } else {
      next = m;
      break;
    }
  }

  if (current == null) {
    final targetHours = kSobrietyMilestones.first.days * 24;
    final progress = (hours / targetHours).clamp(0.0, 1.0);
    final hoursLeft = targetHours - hours;
    return (
      current: null,
      next: kSobrietyMilestones.first,
      progress: progress,
      remainingLabel: hoursLeft > 0
          ? '${hoursLeft}h to ${kSobrietyMilestones.first.dayLabel}'
          : '',
    );
  }

  if (next == null) {
    return (
      current: current,
      next: null,
      progress: 1.0,
      remainingLabel: 'All milestones achieved',
    );
  }

  final currentHours = current.days * 24;
  final nextHours = next.days * 24;
  final progress = ((hours - currentHours) / (nextHours - currentHours)).clamp(
    0.0,
    1.0,
  );
  final hoursLeft = nextHours - hours;
  final remainingLabel = hoursLeft >= 24
      ? '${(hoursLeft / 24).ceil()}d to ${next.dayLabel}'
      : '${hoursLeft}h to ${next.dayLabel}';

  return (
    current: current,
    next: next,
    progress: progress,
    remainingLabel: remainingLabel,
  );
}
