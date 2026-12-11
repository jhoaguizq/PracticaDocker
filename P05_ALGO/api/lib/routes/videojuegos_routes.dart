import 'dart:convert';
import 'dart:io';

import 'package:postgres/postgres.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../models/videojuego.dart';
import '../services/videojuegos_service.dart';
import '../utils/json_response.dart';

void registerVideojuegosRoutes(
  Router router,
  VideojuegosService service,
) {

  // ---------------------------------
  // GET /api/videojuegos
  // Obtener todos o filtrar por precio.
  // ---------------------------------

  router.get('/api/videojuegos', (Request request) async {
    final priceParam = request.url.queryParameters['price'];

    try {
      final List<Videojuego> videojuegos;

      if (priceParam != null) {
        final price = double.tryParse(priceParam);

        if (price == null || !price.isFinite) {
          return jsonResponse(
            {'error': 'El precio indicado no es válido.'},
            statusCode: 400,
          );
        }

        videojuegos = await service.getVideojuegosByPrice(price);
      } else {
        videojuegos = await service.getAllVideojuegos();
      }

      return jsonResponse({
        'total': videojuegos.length,
        'data': videojuegos.map((v) => v.toJson()).toList(),
      });

    } on ArgumentError catch (error) {
      return jsonResponse(
        {'error': error.message.toString()},
        statusCode: 400,
      );

    } catch (error) {
      return _handleError(error);
    }
  });


  // ---------------------------------
  // GET /api/videojuegos/:id
  // Obtener por identificador.
  // ---------------------------------

  router.get('/api/videojuegos/<id>', (
    Request request,
    String id,
  ) async {
    final videojuegoId = int.tryParse(id);

    if (videojuegoId == null) {
      return jsonResponse(
        {'error': 'El identificador no es válido.'},
        statusCode: 400,
      );
    }

    try {
      final videojuego =
          await service.getVideojuegoById(videojuegoId);

      if (videojuego == null) {
        return jsonResponse(
          {'error': 'Videojuego no encontrado.'},
          statusCode: 404,
        );
      }

      return jsonResponse({
        'data': videojuego.toJson(),
      });

    } on ArgumentError catch (error) {
      return jsonResponse(
        {'error': error.message.toString()},
        statusCode: 400,
      );

    } catch (error) {
      return _handleError(error);
    }
  });


  // ---------------------------------
  // POST /api/videojuegos
  // Crear videojuego.
  // ---------------------------------

  router.post('/api/videojuegos', (Request request) async {
    final parsed = await _readJsonBody(request);

    if (parsed.errorResponse != null) {
      return parsed.errorResponse!;
    }

    final body = parsed.data!;

    final name = body['name'];
    final description = body['description'];
    final launchDateValue = body['launch_date'];
    final priceValue = body['price'];
    final genreIdValue = body['genre_id'];

    if (name is! String) {
      return jsonResponse(
        {'error': 'El campo name es obligatorio.'},
        statusCode: 400,
      );
    }

    if (description != null && description is! String) {
      return jsonResponse(
        {'error': 'El campo description debe ser un texto.'},
        statusCode: 400,
      );
    }

    DateTime? launchDate;

    if (launchDateValue != null) {
      if (launchDateValue is! String) {
        return jsonResponse(
          {'error': 'launch_date debe ser una fecha válida.'},
          statusCode: 400,
        );
      }

      launchDate = DateTime.tryParse(launchDateValue);

      if (launchDate == null) {
        return jsonResponse(
          {'error': 'launch_date no contiene una fecha válida.'},
          statusCode: 400,
        );
      }
    }

    if (priceValue != null && priceValue is! num) {
      return jsonResponse(
        {'error': 'El campo price debe ser numérico.'},
        statusCode: 400,
      );
    }

    if (genreIdValue is! int) {
      return jsonResponse(
        {'error': 'El campo genre_id debe ser un identificador válido.'},
        statusCode: 400,
      );
    }

    try {
      final videojuego = await service.createVideojuego(
        name: name,
        description: description as String?,
        launchDate: launchDate,
        price: (priceValue as num?)?.toDouble(),
        genreId: genreIdValue,
      );

      return jsonResponse(
        {'data': videojuego.toJson()},
        statusCode: 201,
        headers: {
          'location': '/api/videojuegos/${videojuego.id}',
        },
      );

    } on ArgumentError catch (error) {
      return jsonResponse(
        {'error': error.message.toString()},
        statusCode: 400,
      );

    } catch (error) {
      return _handleError(error);
    }
  });


  // ---------------------------------
  // PUT /api/videojuegos/:id
  // Actualizar videojuego.
  // ---------------------------------

  router.put('/api/videojuegos/<id>', (
    Request request,
    String id,
  ) async {
    final videojuegoId = int.tryParse(id);

    if (videojuegoId == null) {
      return jsonResponse(
        {'error': 'El identificador no es válido.'},
        statusCode: 400,
      );
    }

    final parsed = await _readJsonBody(request);

    if (parsed.errorResponse != null) {
      return parsed.errorResponse!;
    }

    final body = parsed.data!;

    final name = body['name'];
    final description = body['description'];
    final launchDateValue = body['launch_date'];
    final priceValue = body['price'];
    final genreIdValue = body['genre_id'];

    if (name is! String) {
      return jsonResponse(
        {'error': 'El campo name es obligatorio.'},
        statusCode: 400,
      );
    }

    if (description != null && description is! String) {
      return jsonResponse(
        {'error': 'El campo description debe ser un texto.'},
        statusCode: 400,
      );
    }

    DateTime? launchDate;

    if (launchDateValue != null) {
      if (launchDateValue is! String) {
        return jsonResponse(
          {'error': 'launch_date debe ser una fecha válida.'},
          statusCode: 400,
        );
      }

      launchDate = DateTime.tryParse(launchDateValue);

      if (launchDate == null) {
        return jsonResponse(
          {'error': 'launch_date no contiene una fecha válida.'},
          statusCode: 400,
        );
      }
    }

    if (priceValue != null && priceValue is! num) {
      return jsonResponse(
        {'error': 'El campo price debe ser numérico.'},
        statusCode: 400,
      );
    }

    if (genreIdValue is! int) {
      return jsonResponse(
        {'error': 'El campo genre_id debe ser un identificador válido.'},
        statusCode: 400,
      );
    }

    try {
      final videojuego = await service.updateVideojuego(
        id: videojuegoId,
        name: name,
        description: description as String?,
        launchDate: launchDate,
        price: (priceValue as num?)?.toDouble(),
        genreId: genreIdValue,
      );

      if (videojuego == null) {
        return jsonResponse(
          {'error': 'Videojuego no encontrado.'},
          statusCode: 404,
        );
      }

      return jsonResponse({
        'data': videojuego.toJson(),
      });

    } on ArgumentError catch (error) {
      return jsonResponse(
        {'error': error.message.toString()},
        statusCode: 400,
      );

    } catch (error) {
      return _handleError(error);
    }
  });


  // ---------------------------------
  // DELETE /api/videojuegos/:id
  // Eliminar videojuego.
  // ---------------------------------

  router.delete('/api/videojuegos/<id>', (
    Request request,
    String id,
  ) async {
    final videojuegoId = int.tryParse(id);

    if (videojuegoId == null) {
      return jsonResponse(
        {'error': 'El identificador no es válido.'},
        statusCode: 400,
      );
    }

    try {
      final deleted =
          await service.deleteVideojuego(videojuegoId);

      if (!deleted) {
        return jsonResponse(
          {'error': 'Videojuego no encontrado.'},
          statusCode: 404,
        );
      }

      return jsonResponse({
        'message': 'Videojuego eliminado correctamente.',
      });

    } on ArgumentError catch (error) {
      return jsonResponse(
        {'error': error.message.toString()},
        statusCode: 400,
      );

    } catch (error) {
      return _handleError(error);
    }
  });
}


// ===================================
// VALIDACIÓN DEL CUERPO JSON
// ===================================

class _JsonBodyResult {
  final Map<String, dynamic>? data;
  final Response? errorResponse;

  const _JsonBodyResult.success(this.data)
      : errorResponse = null;

  const _JsonBodyResult.failure(this.errorResponse)
      : data = null;
}

Future<_JsonBodyResult> _readJsonBody(
  Request request,
) async {
  final contentType = request.headers['content-type'] ?? '';

  if (!contentType.toLowerCase().contains('application/json')) {
    return _JsonBodyResult.failure(
      jsonResponse(
        {'error': 'Se requiere Content-Type application/json.'},
        statusCode: 415,
      ),
    );
  }

  dynamic decoded;

  try {
    decoded = jsonDecode(await request.readAsString());
  } on FormatException {
    return _JsonBodyResult.failure(
      jsonResponse(
        {'error': 'El cuerpo no contiene JSON válido.'},
        statusCode: 400,
      ),
    );
  }

  if (decoded is! Map<String, dynamic>) {
    return _JsonBodyResult.failure(
      jsonResponse(
        {'error': 'Se esperaba un objeto JSON.'},
        statusCode: 400,
      ),
    );
  }

  return _JsonBodyResult.success(decoded);
}


// ===================================
// GESTIÓN DE ERRORES
// ===================================

Response _handleError(Object error) {
  stderr.writeln('Error en VideojuegosService/Repository: $error');

  if (error is ServerException && error.code == '23503') {
    return jsonResponse(
      {'error': 'El género indicado no existe o no puede modificarse.'},
      statusCode: 400,
    );
  }

  if (error is ServerException && error.code == '23514') {
    return jsonResponse(
      {'error': 'El precio no puede ser negativo.'},
      statusCode: 400,
    );
  }

  return jsonResponse(
    {'error': 'Error interno del servidor.'},
    statusCode: 500,
  );
}