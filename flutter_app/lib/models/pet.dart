class Pet {
  const Pet({
    required this.id,
    required this.subject,
    required this.species,
    required this.name,
    this.level = 0,
    this.experience = 0,
    this.stage = 'egg',
    this.happiness = 50,
  });

  final String id;
  final String subject;
  final String species;
  final String name;
  final int level;
  final int experience;
  final String stage;
  final int happiness;

  factory Pet.fromJson(Map<String, dynamic> json) {
    return Pet(
      id: json['id'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      species: json['species'] as String? ?? '',
      name: json['name'] as String? ?? '',
      level: (json['level'] as num?)?.toInt() ?? 0,
      experience: (json['experience'] as num?)?.toInt() ?? 0,
      stage: json['stage'] as String? ?? 'egg',
      happiness: (json['happiness'] as num?)?.toInt() ?? 50,
    );
  }
}

class PetCollection {
  const PetCollection({
    required this.studentId,
    this.petFood = 0,
    this.pets = const {},
  });

  final String studentId;
  final int petFood;
  final Map<String, Pet> pets;

  factory PetCollection.fromJson(Map<String, dynamic> json) {
    final rawPets = json['pets'] as Map? ?? const {};
    return PetCollection(
      studentId: json['student_id'] as String? ?? '',
      petFood: (json['pet_food'] as num?)?.toInt() ?? 0,
      pets: rawPets.map(
        (key, value) => MapEntry(
          '$key',
          Pet.fromJson(Map<String, dynamic>.from(value as Map)),
        ),
      ),
    );
  }
}
