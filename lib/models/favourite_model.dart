class FavouriteModel {
  final String recipeId;
  final String recipeSource;
  final DateTime? createdAt;

  FavouriteModel({
    required this.recipeId,
    required this.recipeSource,
    this.createdAt,
  }) {
    if (recipeId.trim().isEmpty) {
      throw ArgumentError('Recipe ID cannot be empty.');
    }

    if (recipeSource != 'default' && recipeSource != 'personal') {
      throw ArgumentError('Invalid recipe source.');
    }
  }

  String get id => generateId(recipeId: recipeId, recipeSource: recipeSource);

  bool get isDefault => recipeSource == 'default';

  bool get isPersonal => recipeSource == 'personal';

  static String generateId({
    required String recipeId,
    required String recipeSource,
  }) {
    return '${recipeSource}_$recipeId';
  }

  factory FavouriteModel.fromMap(Map<String, dynamic> map) {
    return FavouriteModel(
      recipeId: map['recipeId'] as String,
      recipeSource: map['recipeSource'] as String,
      createdAt: map['createdAt'] as DateTime?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'recipeId': recipeId,
      'recipeSource': recipeSource,
      'createdAt': createdAt,
    };
  }
}
