import 'genero.dart';

class Videojuego {
  final int id;
  final String name;
  final String? description;
  final DateTime? launch_date;
  final double? price;
  final Genero genero;
  final DateTime created_at;

  const Videojuego({
    required this.id,
    required this.name,
    required this.description,
    required this.launch_date,
    required this.price,
    required this.genero,
    required this.created_at,
  });

  // Construir un videojuego a partir de un registro de PostgreSQL.
  factory Videojuego.fromMap(Map<String, dynamic> map) {
    return Videojuego(
      id: (map['id'] as num).toInt(),
      name: map['name'] as String,
      description: map['description'] as String?,
      launch_date: _parseNullableDate(map['launch_date']),
      price: _parseNullableDouble(map['price']),

      genero: Genero.fromMap({
        'id': map['genre_id'],
        'name': map['genre_name'],
        'description': map['genre_description'],
        'created_at': map['genre_created_at'],
      }),

      created_at: _parseDateTime(map['created_at']),
    );
  }

  // Convertir el videojuego en un objeto JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'launch_date': launch_date?.toIso8601String().split('T').first,
      'price': price,
      'genero': genero.toJson(),
      'created_at': created_at.toUtc().toIso8601String(),
    };
  }
}


// Convertir el valor recibido de PostgreSQL en DateTime.
DateTime _parseDateTime(Object? value) {
  if (value is DateTime) {
    return value.toUtc();
  }

  if (value is String) {
    return DateTime.parse(value).toUtc();
  }

  throw FormatException('Fecha de creación no válida: $value');
}


// Convertir una fecha DATE de PostgreSQL.
DateTime? _parseNullableDate(Object? value) {
  if (value == null) {
    return null;
  }

  if (value is DateTime) {
    return DateTime(value.year, value.month, value.day);
  }

  if (value is String) {
    final date = DateTime.parse(value);
    return DateTime(date.year, date.month, date.day);
  }

  throw FormatException('Fecha de lanzamiento no válida: $value');
}

double? _parseNullableDouble(Object? value) {
  if (value == null) {
    return null;
  }

  if (value is num) {
    return value.toDouble();
  }

  if (value is String) {
    return double.parse(value);
  }

  throw FormatException('Precio no válido: $value');
}