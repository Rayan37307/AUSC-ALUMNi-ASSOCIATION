/// Alumni model representing an alumni member
class Alumni {
  final String id;
  final String name;
  final String phone;
  final String currentAddress;
  final String permanentAddress;

  /// Structured parts of the permanent address (Bangladesh format).
  final String permVillage;
  final String permUnion;
  final String permUpazila;
  final String permDistrict;

  final String currentlyDoing;
  final String batchYear;
  /// Highest exam passed: 'SSC' or 'HSC'. Empty for older records.
  final String examLevel;
  /// Exam group: 'Science', 'Business Studies' or 'Humanities'.
  final String group;
  final String position;
  final String? bloodGroup;
  /// Public URL of the profile photo in the `avatars` storage bucket.
  final String? photoUrl;
  /// Auth user id of the member who added this entry. RLS policies allow a
  /// member to edit or delete only rows they own, so the app uses this to
  /// decide whether to show edit and delete controls.
  final String? ownerId;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Alumni({
    required this.id,
    required this.name,
    required this.phone,
    this.currentAddress = '',
    this.permanentAddress = '',
    this.permVillage = '',
    this.permUnion = '',
    this.permUpazila = '',
    this.permDistrict = '',
    this.currentlyDoing = '',
    this.examLevel = '',
    this.group = '',
    required this.batchYear,
    this.position = '',
    this.bloodGroup,
    this.photoUrl,
    this.ownerId,
    required this.createdAt,
    required this.updatedAt,
  });

  static String? _nonEmpty(dynamic value) {
    if (value is! String) return null;
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  static String _text(dynamic value) => value is String ? value : '';

  /// Create an Alumni from Supabase database row
  factory Alumni.fromSupabase(Map<String, dynamic> data) {
    return Alumni(
      id: data['id'] ?? '',
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      currentAddress: data['current_address'] ?? '',
      permanentAddress: data['permanent_address'] ?? '',
      permVillage: _text(data['perm_village']),
      permUnion: _text(data['perm_union']),
      permUpazila: _text(data['perm_upazila']),
      permDistrict: _text(data['perm_district']),
      currentlyDoing: data['currently_doing'] ?? '',
      examLevel: _text(data['exam_level']),
      group: _text(data['group']),
      batchYear: data['batch_year'] ?? '',
      position: data['position'] ?? '',
      bloodGroup: _nonEmpty(data['blood_group']),
      photoUrl: _nonEmpty(data['photo_url']),
      ownerId: data['owner_id'] as String?,
      createdAt: data['created_at'] != null
          ? DateTime.parse(data['created_at'])
          : DateTime.now(),
      updatedAt: data['updated_at'] != null
          ? DateTime.parse(data['updated_at'])
          : DateTime.now(),
    );
  }

  /// Convert Alumni to Supabase database row (for insert)
  Map<String, dynamic> toSupabaseInsert() {
    // owner_id is deliberately omitted: the column defaults to auth.uid(), so
    // the database stamps the signed-in member and a client cannot forge it.
    return {
      'name': name,
      'phone': phone,
      'current_address': currentAddress,
      'permanent_address': permanentAddress,
      'perm_village': permVillage,
      'perm_union': permUnion,
      'perm_upazila': permUpazila,
      'perm_district': permDistrict,
      'currently_doing': currentlyDoing,
      'exam_level': examLevel,
      'group': group,
      'batch_year': batchYear,
      'position': position,
      'blood_group': bloodGroup,
      'photo_url': photoUrl,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Convert Alumni to Supabase database row (for update)
  Map<String, dynamic> toSupabaseUpdate() {
    // owner_id is omitted here too, so an update can never hand an entry to a
    // different member.
    return {
      'name': name,
      'phone': phone,
      'current_address': currentAddress,
      'permanent_address': permanentAddress,
      'perm_village': permVillage,
      'perm_union': permUnion,
      'perm_upazila': permUpazila,
      'perm_district': permDistrict,
      'currently_doing': currentlyDoing,
      'exam_level': examLevel,
      'group': group,
      'batch_year': batchYear,
      'position': position,
      'blood_group': bloodGroup,
      'photo_url': photoUrl,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  /// Create a copy of Alumni with updated fields
  Alumni copyWith({
    String? id,
    String? name,
    String? phone,
    String? currentAddress,
    String? permanentAddress,
    String? permVillage,
    String? permUnion,
    String? permUpazila,
    String? permDistrict,
    String? currentlyDoing,
    String? examLevel,
    String? group,
    String? batchYear,
    String? position,
    String? bloodGroup,
    String? photoUrl,
    String? ownerId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Alumni(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      currentAddress: currentAddress ?? this.currentAddress,
      permanentAddress: permanentAddress ?? this.permanentAddress,
      permVillage: permVillage ?? this.permVillage,
      permUnion: permUnion ?? this.permUnion,
      permUpazila: permUpazila ?? this.permUpazila,
      permDistrict: permDistrict ?? this.permDistrict,
      currentlyDoing: currentlyDoing ?? this.currentlyDoing,
      examLevel: examLevel ?? this.examLevel,
      group: group ?? this.group,
      batchYear: batchYear ?? this.batchYear,
      position: position ?? this.position,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      photoUrl: photoUrl ?? this.photoUrl,
      ownerId: ownerId ?? this.ownerId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'currentAddress': currentAddress,
      'permanentAddress': permanentAddress,
      'permVillage': permVillage,
      'permUnion': permUnion,
      'permUpazila': permUpazila,
      'permDistrict': permDistrict,
      'currentlyDoing': currentlyDoing,
      'examLevel': examLevel,
      'group': group,
      'batchYear': batchYear,
      'position': position,
      'bloodGroup': bloodGroup,
      'photoUrl': photoUrl,
      'ownerId': ownerId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Create from JSON
  factory Alumni.fromJson(Map<String, dynamic> json) {
    return Alumni(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      currentAddress: json['currentAddress'] ?? '',
      permanentAddress: json['permanentAddress'] ?? '',
      permVillage: _text(json['permVillage']),
      permUnion: _text(json['permUnion']),
      permUpazila: _text(json['permUpazila']),
      permDistrict: _text(json['permDistrict']),
      currentlyDoing: json['currentlyDoing'] ?? '',
      examLevel: _text(json['examLevel']),
      group: _text(json['group']),
      batchYear: json['batchYear'] ?? '',
      position: json['position'] ?? '',
      bloodGroup: _nonEmpty(json['bloodGroup']),
      photoUrl: _nonEmpty(json['photoUrl']),
      ownerId: json['ownerId'] as String?,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}
