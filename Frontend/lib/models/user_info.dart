class UserInfo {
  final String id;
  final String userId;
  final String name;
  final Map<String, List<String>> subjects;

  UserInfo({
    required this.id,
    required this.userId,
    required this.name,
    required this.subjects,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    final rawSubjects = json['subjects'] as Map<String, dynamic>? ?? {};
    final subjects = rawSubjects.map(
      (key, value) => MapEntry(
        key,
        (value as List<dynamic>).map((e) => e.toString()).toList(),
      ),
    );

    return UserInfo(
      id: json['_id']?.toString() ?? '',
      userId: json['user_id'] ?? '',
      name: json['name'] ?? '',
      subjects: subjects,
    );
  }
}
