enum AchievementId {
  firstClear,
  level10,
  level25,
  level50,
  reverseStarter,
  speedStarter,
  dailyClear,
  dailyStreak3,
  perfectLevel,
}

class AchievementDefinition {
  const AchievementDefinition({
    required this.id,
    required this.title,
    required this.description,
  });

  final AchievementId id;
  final String title;
  final String description;
}

const List<AchievementDefinition> kAchievements = [
  AchievementDefinition(
    id: AchievementId.firstClear,
    title: 'First Clear',
    description: 'Complete your first level.',
  ),
  AchievementDefinition(
    id: AchievementId.level10,
    title: 'Level 10',
    description: 'Reach level 10 in Classic mode.',
  ),
  AchievementDefinition(
    id: AchievementId.level25,
    title: 'Level 25',
    description: 'Reach level 25 in Classic mode.',
  ),
  AchievementDefinition(
    id: AchievementId.level50,
    title: 'Level 50',
    description: 'Clear all 50 Classic levels.',
  ),
  AchievementDefinition(
    id: AchievementId.reverseStarter,
    title: 'Reverse Starter',
    description: 'Clear a Reverse mode level.',
  ),
  AchievementDefinition(
    id: AchievementId.speedStarter,
    title: 'Speed Starter',
    description: 'Clear a Speed Rush level.',
  ),
  AchievementDefinition(
    id: AchievementId.dailyClear,
    title: 'Daily Clear',
    description: 'Complete a Daily Challenge.',
  ),
  AchievementDefinition(
    id: AchievementId.dailyStreak3,
    title: 'Daily Streak 3',
    description: 'Complete Daily Challenge 3 days in a row.',
  ),
  AchievementDefinition(
    id: AchievementId.perfectLevel,
    title: 'Perfect Level',
    description: 'Clear a level without losing a life.',
  ),
];
