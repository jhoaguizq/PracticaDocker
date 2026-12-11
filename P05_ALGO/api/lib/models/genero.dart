class Genero {
  final int id;
  final String name;
  final String? description;
  final DateTime createdAt;

  const Genero({
    required this.id,
    required this.name,
    required this.description,
    required this.createdAt,
  });

  // Construir un genero a partir de un registro de PostgreSQL.
  factory Genero.fromMap(Map<String, dynamic> map) {
    return Genero(
      id: (map['id'] as num).toInt(),
      name: map['name'] as String,
      description: map['description'] as String,
      createdAt: _parseDateTime(map['created_at']),
    );
  }

  // Convertir el genero en un objeto JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'createdAt': createdAt.toUtc().toIso8601String(),
    };
  }
}

// Convertir el valor recibido de la base de datos en DateTime.
DateTime _parseDateTime(Object? value) {
  if (value is DateTime) {
    return value.toUtc();
  }

  if (value is String) {
    return DateTime.parse(value).toUtc();
  }

  throw FormatException('Fecha de creación no válida: $value');
}
