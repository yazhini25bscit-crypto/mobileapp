/// Authenticated or guest citizen profile stored in Savevia's database.
class UserAccount {
  const UserAccount({
    required this.id,
    required this.fullName,
    required this.email,
    required this.passwordHash,
    this.state = 'Tamil Nadu',
    this.occupation = 'Student / Youth',
    this.age = 24,
    this.isGuest = false,
    required this.createdAt,
  });

  final String id;
  final String fullName;
  final String email;
  final String passwordHash;
  final String state;
  final String occupation;
  final int age;
  final bool isGuest;
  final DateTime createdAt;

  UserAccount copyWith({
    String? fullName,
    String? email,
    String? passwordHash,
    String? state,
    String? occupation,
    int? age,
    bool? isGuest,
  }) {
    return UserAccount(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      state: state ?? this.state,
      occupation: occupation ?? this.occupation,
      age: age ?? this.age,
      isGuest: isGuest ?? this.isGuest,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'full_name': fullName,
        'email': email,
        'password_hash': passwordHash,
        'state': state,
        'occupation': occupation,
        'age': age,
        'is_guest': isGuest ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
      };

  factory UserAccount.fromMap(Map<String, dynamic> map) => UserAccount(
        id: map['id'] as String,
        fullName: map['full_name'] as String,
        email: map['email'] as String,
        passwordHash: (map['password_hash'] as String?) ?? '',
        state: (map['state'] as String?) ?? 'Tamil Nadu',
        occupation: (map['occupation'] as String?) ?? 'Student / Youth',
        age: (map['age'] as int?) ?? 24,
        isGuest: (map['is_guest'] as int? ?? 0) == 1,
        createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ??
            DateTime(2026, 1, 1),
      );
}
