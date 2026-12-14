class User {
  final int id;
  final String name;
  final String email;
  final String? avatarPath; 
  final String? bio; 

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.avatarPath,
    this.bio,
  });

  
  factory User.fromRow(Map<String, Object?> row) {
    return User(
      id: row['id'] as int,
      name: row['name'] as String,
      email: row['email'] as String,
      avatarPath: row['avatar_path'] as String?,
      bio: row['bio'] as String?,
    );
  }
}