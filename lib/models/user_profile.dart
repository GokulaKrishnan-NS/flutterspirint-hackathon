class UserProfile {
  String stream;
  String careerGoal;
  int streak;
  int points;
  String lastActivityDate;
  bool onboarded;

  UserProfile({
    required this.stream,
    required this.careerGoal,
    this.streak = 0,
    this.points = 0,
    required this.lastActivityDate,
    this.onboarded = false,
  });

  Map<String, dynamic> toJson() => {
        'stream': stream,
        'careerGoal': careerGoal,
        'streak': streak,
        'points': points,
        'lastActivityDate': lastActivityDate,
        'onboarded': onboarded,
      };

  static UserProfile fromJson(Map<String, dynamic> m) => UserProfile(
        stream: m['stream'] as String,
        careerGoal: m['careerGoal'] as String,
        streak: m['streak'] as int? ?? 0,
        points: m['points'] as int? ?? 0,
        lastActivityDate: m['lastActivityDate'] as String,
        onboarded: m['onboarded'] as bool? ?? false,
      );
}
