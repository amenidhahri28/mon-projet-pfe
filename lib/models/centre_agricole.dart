class CentreAgricole {
  final int? id;
  final String name;
  final String type;
  final double latitude;
  final double longitude;
  final String? address;
  final String? phone;
  final String? email;
  final String? description;
  final int visitCount;
  final int interactionCount;
  final DateTime createdAt;
  final DateTime? updatedAt;

  CentreAgricole({
    this.id,
    required this.name,
    required this.type,
    required this.latitude,
    required this.longitude,
    this.address,
    this.phone,
    this.email,
    this.description,
    this.visitCount = 0,
    this.interactionCount = 0,
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'phone': phone,
      'email': email,
      'description': description,
      'visitCount': visitCount,
      'interactionCount': interactionCount,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory CentreAgricole.fromMap(Map<String, dynamic> map) {
    return CentreAgricole(
      id: map['id'] as int?,
      name: map['name'] as String,
      type: map['type'] as String,
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      address: map['address'] as String?,
      phone: map['phone'] as String?,
      email: map['email'] as String?,
      description: map['description'] as String?,
      visitCount: map['visitCount'] as int? ?? 0,
      interactionCount: map['interactionCount'] as int? ?? 0,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: map['updatedAt'] != null 
          ? DateTime.parse(map['updatedAt'] as String) 
          : null,
    );
  }
}