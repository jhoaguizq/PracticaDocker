import '../models/genero.dart';
import '../repositories/generos_repository.dart';

class GenerosService {
  final GenerosRepository _repository;

  GenerosService(this._repository);

  // Obtener todos los generos.
  Future<List<Genero>> getAllGeneros() {
    return _repository.findAll();
  }

  // Obtener un genero por identificador.
  Future<Genero?> getGeneroById(int id) {
    _validateId(id);
    return _repository.findById(id);
  }

  // Crear un genero.
  Future<Genero> createGenero({
    required String name,
    String? description,
  }) async {
    final cleanName = _validateName(name);
    final cleanDescription = _validateDescription(description);

    return _repository.create(
      name: cleanName,
      description: cleanDescription,
    );
  }

  // Actualizar un genero.
  Future<Genero?> updateGenero({
    required int id,
    required String name,
    String? description,
  }) async {
    _validateId(id);

    final cleanName = _validateName(name);
    final cleanDescription = _validateDescription(description);

    return _repository.update(
      id: id,
      name: cleanName,
      description: cleanDescription,
    );
  }

  // Validar identificador.
  void _validateId(int id) {
    if (id <= 0) {
      throw ArgumentError(
        'El identificador debe ser un número positivo.',
      );
    }
  }

  // Validar y normalizar nombre.
  String _validateName(String name) {
    final cleanName = name.trim();

    if (cleanName.isEmpty) {
      throw ArgumentError('El nombre es obligatorio.');
    }

    if (cleanName.length > 100) {
      throw ArgumentError(
        'El nombre no puede superar los 100 caracteres.',
      );
    }

    return cleanName;
  }

  // Validar y normalizar descripcion.
  String? _validateDescription(String? description) {
    final cleanDescription = description?.trim();

    if (cleanDescription == null || cleanDescription.isEmpty) {
      return null;
    }

    return cleanDescription;
  }
}