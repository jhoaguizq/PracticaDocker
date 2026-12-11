import 'package:postgres/postgres.dart';

import '../database/postgres/postgres_database.dart';
import '../models/videojuego.dart';

class VideojuegosRepository {
  final PostgresDatabase _database;

  VideojuegosRepository(this._database);

  // Consulta base para recuperar videojuegos junto a sus generos.
  static const String _selectVideojuegos = '''
    SELECT
        v.id,
        v.name,
        v.description,
        v.launch_date,
        v.price,
        v.created_at,

        g.id AS genre_id,
        g.name AS genre_name,
        g.description AS genre_description,
        g.created_at AS genre_created_at

    FROM public.videojuegos v

    INNER JOIN public.generos g
        ON v.genre_id = g.id
  ''';


  // Obtener todos los videojuegos.
  Future<List<Videojuego>> findAll() async {
    final result = await _database.pool.execute('''
      $_selectVideojuegos
      ORDER BY v.id
    ''');

    return [
      for (final row in result)
        Videojuego.fromMap(row.toColumnMap())
    ];
  }

  // Buscar un videojuego por identificador.
  Future<Videojuego?> findById(int id) async {
    final result = await _database.pool.execute(
      Sql.named('''
        $_selectVideojuegos
        WHERE v.id = @id
      '''),
      parameters: {'id': id},
    );

    if (result.isEmpty) {
      return null;
    }

    return Videojuego.fromMap(
      result.first.toColumnMap(),
    );
  }


  // Crear un videojuego.
  Future<Videojuego> create({
  required String name,
  required String? description,
  required DateTime? launchDate,
  required double? price,
  required int genreId,
}) async {
  final result = await _database.pool.execute(
    Sql.named('''
      INSERT INTO public.videojuegos (
        name,
        description,
        launch_date,
        price,
        genre_id
      )
      VALUES (
        @name,
        @description,
        CAST(@launchDate AS DATE),
        @price,
        @genreId
      )
      RETURNING id
    '''),
    parameters: {
      'name': name,
      'description': description,
      'launchDate': launchDate?.toIso8601String().split('T').first,
      'price': price,
      'genreId': genreId,
    },
  );

  final id = (result.first.toColumnMap()['id'] as num).toInt();

  final videojuego = await findById(id);

  if (videojuego == null) {
    throw StateError('No se pudo recuperar el videojuego creado.');
  }

  return videojuego;
}

  // Actualizar un videojuego.
  Future<Videojuego?> update({
  required int id,
  required String name,
  required String? description,
  required DateTime? launchDate,
  required double? price,
  required int genreId,
}) async {
  final result = await _database.pool.execute(
    Sql.named('''
      UPDATE public.videojuegos
      SET
        name = @name,
        description = @description,
        launch_date = CAST(@launchDate AS DATE),
        price = @price,
        genre_id = @genreId
      WHERE id = @id
      RETURNING id
    '''),
    parameters: {
      'id': id,
      'name': name,
      'description': description,
      'launchDate': launchDate?.toIso8601String().split('T').first,
      'price': price,
      'genreId': genreId,
    },
  );

  if (result.isEmpty) {
    return null;
  }

  return findById(id);
}

  // Eliminar un videojuego.
  Future<bool> delete(int id) async {
    final result = await _database.pool.execute(
      Sql.named('''
        DELETE FROM public.videojuegos
        WHERE id = @id
        RETURNING id
      '''),
      parameters: {'id': id},
    );

    return result.isNotEmpty;
  }
  
  // Obtener videojuegos por precio exacto.
Future<List<Videojuego>> findByPrice(double price) async {
  final result = await _database.pool.execute(
    Sql.named('''
      $_selectVideojuegos
      WHERE v.price = CAST(@price AS NUMERIC(10, 2))
      ORDER BY v.id
    '''),
    parameters: {
      'price': price,
    },
  );

  return [
    for (final row in result)
      Videojuego.fromMap(row.toColumnMap())
  ];
}
}