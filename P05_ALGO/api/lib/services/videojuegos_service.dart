import '../models/videojuego.dart';
import '../repositories/videojuegos_repository.dart';
import '../repositories/generos_repository.dart';

class VideojuegosService {
  final VideojuegosRepository _repository;
  final GenerosRepository _generoRepository;

  VideojuegosService(
    this._repository,
    this._generoRepository,
  );

  // Obtener todos los videojuegos.
  Future<List<Videojuego>> getAllVideojuegos() {
    return _repository.findAll();
  }

  // Obtener un videojuego por identificador.
  Future<Videojuego?> getVideojuegoById(int id) {
    _validateId(id);
    return _repository.findById(id);
  }

  // Obtener videojuegos por precio.
  Future<List<Videojuego>> getVideojuegosByPrice(double price) {
    _validatePrice(price);
    return _repository.findByPrice(price);
  }

  // Crear un videojuego.
  Future<Videojuego> createVideojuego({
    required String name,
    String? description,
    DateTime? launchDate,
    double? price,
    required int genreId,
  }) async {
    final cleanName = _validateName(name);
    final cleanDescription = _validateDescription(description);

    _validatePrice(price);
    _validateId(genreId);

    await _validateGenreExists(genreId);

    return _repository.create(
      name: cleanName,
      description: cleanDescription,
      launchDate: launchDate,
      price: price,
      genreId: genreId,
    );
  }

  // Actualizar un videojuego.
  Future<Videojuego?> updateVideojuego({
    required int id,
    required String name,
    String? description,
    DateTime? launchDate,
    double? price,
    required int genreId,
  }) async {
    _validateId(id);

    final cleanName = _validateName(name);
    final cleanDescription = _validateDescription(description);

    _validatePrice(price);
    _validateId(genreId);

    await _validateGenreExists(genreId);

    return _repository.update(
      id: id,
      name: cleanName,
      description: cleanDescription,
      launchDate: launchDate,
      price: price,
      genreId: genreId,
    );
  }

  // Eliminar un videojuego.
  Future<bool> deleteVideojuego(int id) {
    _validateId(id);
    return _repository.delete(id);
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

    if (cleanName.length > 150) {
      throw ArgumentError(
        'El nombre no puede superar los 150 caracteres.',
      );
    }

    return cleanName;
  }

  // Validar descripción.
  String? _validateDescription(String? description) {
    final cleanDescription = description?.trim();

    if (cleanDescription == null || cleanDescription.isEmpty) {
      return null;
    }

    return cleanDescription;
  }

  // Validar precio.
  void _validatePrice(double? price) {
    if (price != null && (!price.isFinite || price < 0)) {
      throw ArgumentError(
        'El precio debe ser un número válido y no negativo.',
      );
    }
  }

  // Comprobar que el género existe.
  Future<void> _validateGenreExists(int genreId) async {
    final genero = await _generoRepository.findById(genreId);

    if (genero == null) {
      throw ArgumentError(
        'No existe un género con identificador $genreId.',
      );
    }
  }
}