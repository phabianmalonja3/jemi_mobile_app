class UserModel {
  final String id;
  final String email;
  final String name;        // Backend inatoa 'name' si firstName/lastName
  final String role;        // Role imekuwa added (PHOTOGRAPHER)
  final String? token;
  
  const UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.token,
  });
  
  // Computed properties for backward compatibility
  String get firstName => name.split(' ')[0];  // Kama unahitaji first name
  String get lastName => name.split(' ').length > 1 ? name.split(' ').last : '';
  String get fullName => name;
  String get initials {
    final parts = name.split(' ');
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
  
  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Handle possible nested structure
    final userData = json['user'] != null ? json['user'] as Map<String, dynamic> : json;
    
    return UserModel(
      id: userData['id'] as String,
      email: userData['email'] as String,
      name: userData['name'] as String,
      role: userData['role'] as String,
      token: json['token'] as String?,  // Token iko kwenye root level
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'user': {
        'id': id,
        'email': email,
        'name': name,
        'role': role,
      },
      'token': token,
    };
  }
  
  // For testing
  static UserModel getSampleUser() {
    return UserModel(
      id: '0ddd4e9d-100f-4139-b80f-15cf03dd9560',
      email: 'photographer4@app.com',
      name: 'Et corporis quod eiu',
      role: 'PHOTOGRAPHER',
      token: 'eyJhbGciOiJIUzUxMiJ9...',
    );
  }
}