import 'package:postgres/postgres.dart';

import '../database/postgres/postgres_database.dart';
import '../models/genero.dart';

class GenerosRepository {
  final PostgresDatabase _database;

  GenerosRepository(this._database);

  // Obtener todos los generos
  Future<List<Genero>> findAll() async {
    final result = await _database.pool.execute('''
                                                SELECT id, name, description, created_at
                                                FROM public.generos
                                                ORDER BY id
                                                ''');

    return [for (final row in result) Genero.fromMap(row.toColumnMap())];
  }

  // Buscar un genero por identificador.
  Future<Genero?> findById(int id) async {
    final result = await _database.pool.execute(
      Sql.named('''
        SELECT id, name, description, created_at
        FROM public.generos
        WHERE id = @id
        '''),
      parameters: {'id': id},
    );

    if (result.isEmpty) {
      return null;
    }

    return Genero.fromMap(result.first.toColumnMap());
  }

  // Crear un genero.
  Future<Genero> create({required String name,required String? description,}) async {
    final result = await _database.pool.execute(
      Sql.named('''
        INSERT INTO public.generos (name, description)
        VALUES (@name, @description)
        RETURNING id, name, description, created_at
        '''),
      parameters: {'name': name, 'description': description},
    );

    return Genero.fromMap(result.first.toColumnMap());
  }

  // Actualizar un genero.
  Future<Genero?> update({
  required int id,
  required String name,
  required String? description,
}) async {
    final result = await _database.pool.execute(
      Sql.named('''
        UPDATE public.generos
        SET name = @name,
            description = @description
        WHERE id = @id
        RETURNING id, name, description, created_at
        '''),
      parameters: {'id': id, 'name': name, 'description': description},
    );

    if (result.isEmpty) {
      return null;
    }

    return Genero.fromMap(result.first.toColumnMap());
  }
}
