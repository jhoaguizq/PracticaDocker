import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'routes/health_routes.dart';
import 'routes/generos_routes.dart';
import 'routes/user_routes.dart';
import 'routes/videojuegos_routes.dart';

import 'services/generos_service.dart';
import 'services/users_service.dart';
import 'services/videojuegos_service.dart';

Handler createHandler({
  required GenerosService generosService,
  required UsersService usersService,
  required VideojuegosService videojuegosService,
}) {
  // Crear el router.
  final router = Router(
    notFoundHandler: (Request request) {
      return Response(
        404,
        body: 'Ruta no encontrada: /${request.url.path}',
      );
    },
  );

  // Registrar las rutas.
  registerHealthRoutes(router);

  registerGenerosRoutes(
    router,
    generosService,
  );

  registerUserRoutes(
    router,
    usersService,
  );

  registerVideojuegosRoutes(
    router,
    videojuegosService,
  );

  // Construir la aplicación Shelf.
  return const Pipeline()
      .addMiddleware(logRequests())
      .addHandler(router.call);
}