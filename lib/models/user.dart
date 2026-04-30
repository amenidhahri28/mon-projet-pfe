class User {
  final String name;
  final String region;
  final String cropType;
  final String language;
  final bool isDarkMode;

  User({
    required this.name,
    required this.region,
    required this.cropType,
    this.language = 'fr',
    this.isDarkMode = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'region': region,
      'cropType': cropType,
      'language': language,
      'isDarkMode': isDarkMode,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      name: map['name'] as String,
      region: map['region'] as String,
      cropType: map['cropType'] as String,
      language: map['language'] as String? ?? 'fr',
      isDarkMode: map['isDarkMode'] as bool? ?? false,
    );
  }

  User copyWith({
    String? name,
    String? region,
    String? cropType,
    String? language,
    bool? isDarkMode,
  }) {
    return User(
      name: name ?? this.name,
      region: region ?? this.region,
      cropType: cropType ?? this.cropType,
      language: language ?? this.language,
      isDarkMode: isDarkMode ?? this.isDarkMode,
    );
  }
}

