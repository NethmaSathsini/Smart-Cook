class RecipeInstructionInput {
  final int id;
  final String instruction;

  const RecipeInstructionInput({required this.id, this.instruction = ''});

  RecipeInstructionInput copyWith({String? instruction}) {
    return RecipeInstructionInput(
      id: id,
      instruction: instruction ?? this.instruction,
    );
  }
}
