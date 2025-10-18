class User {
  final int? id;
  final String fullName; // Nouveau champ
  final String username;
  final String password;
  final String email;
  final String? dateNaissance;

  User({
    this.id,
    required this.fullName,
    required this.username,
    required this.password,
    required this.email,
    this.dateNaissance,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'fullName': fullName,
    'username': username,
    'password': password,
    'email': email,
    'dateNaissance': dateNaissance,
  };

  factory User.fromMap(Map<String, dynamic> map) => User(
    id: map['id'] as int?,
    fullName: map['fullName'] as String,
    username: map['username'] as String,
    password: map['password'] as String,
    email: map['email'] as String,
    dateNaissance: map['dateNaissance'] as String?,
  );
}