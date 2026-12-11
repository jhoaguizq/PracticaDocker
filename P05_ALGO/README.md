
# Por si primero quieres detener todos los servicios y borrarlo todo
docker compose -f compose.dev.yml down -v --rmi all --remove-orphans


# Ejecutar el entorno de desarrollo con el usuario local y en modo dettached
LOCAL_UID="$(id -u)" \
LOCAL_GID="$(id -g)" \
docker compose -f compose.dev.yml up -d


# Para mostrar por pantalla los logs del contenedor de la api
docker compose -f compose.dev.yml logs -f api

# Curls para pruebas

## Salud

```bash
# GET: comprobar el estado de la API
curl -i http://localhost:8080/api/health
# GET: obtener el mensaje de bienvenida
curl -i http://localhost:8080/api/hello
# GET: obtener el mensaje de despedida
curl -i http://localhost:8080/api/bye
```

## Usuarios

```bash
# GET: listar todos los usuarios
curl -i http://localhost:8080/api/users

# GET: consultar un usuario por ID 
curl -i 'http://localhost:8080/api/users/<USER_ID>'
# Ejemplo con USER_ID=1
curl -i http://localhost:8080/api/users/1

# POST: insertar un usuario
curl -i -X POST http://localhost:8080/api/users \
  -H 'Content-Type: application/json' \
  -d '{"name":"Ada Lovelace","email":"ada@example.com"}'

# PUT: actualizar un usuario
curl -i -X PUT 'http://localhost:8080/api/users/<USER_ID>' \
  -H 'Content-Type: application/json' \
  -d '{"name":"Ada Lovelace","email":"ada.updated@example.com"}'
# Ejemplo con USER_ID=1 
curl -i -X PUT http://localhost:8080/api/users/1 \
  -H 'Content-Type: application/json' \
  -d '{"name":"Ada Lovelace","email":"ada.updated@example.com"}'
```

## Generos

```bash
# GET: listar todos los generos
curl -i http://localhost:8080/api/generos

# GET: consultar un genero por ID
curl -i 'http://localhost:8080/api/generos/<GENERO_ID>'
# Ejemplo con GENERO_ID=1
curl -i http://localhost:8080/api/generos/1

# POST: insertar un genero
curl -i -X POST http://localhost:8080/api/generos \
  -H 'Content-Type: application/json' \
  -d '{"name":"Plataformas","description":"Juegos de plataformas"}'

# PUT: actualizar un genero
curl -i -X PUT 'http://localhost:8080/api/generos/<GENERO_ID>' \
  -H 'Content-Type: application/json' \
  -d '{"name":"Plataformas 2D","description":"Juegos de plataformas"}'
# Ejemplo con GENERO_ID=1
curl -i -X PUT http://localhost:8080/api/generos/1 \
  -H 'Content-Type: application/json' \
  -d '{"name":"Plataformas 2D","description":"Juegos de plataformas"}'
```

## Videojuegos

```bash
# GET: listar todos los videojuegos
curl -i http://localhost:8080/api/videojuegos

# GET: filtrar videojuegos por precio exacto
curl -i 'http://localhost:8080/api/videojuegos?<PRICE>'
# Ejemplo con PRICE=39.99
curl -i 'http://localhost:8080/api/videojuegos?price=39.99'


# GET: consultar un videojuego por ID
curl -i 'http://localhost:8080/api/videojuegos/<VIDEOJUEGO_ID>'
# Ejemplo con VIDEOJUEGO_ID=1
curl -i http://localhost:8080/api/videojuegos/1

# POST: insertar un videojuego
curl -i -X POST http://localhost:8080/api/videojuegos \
  -H 'Content-Type: application/json' \
  -d '{"name":"Juego de prueba","description":"Ejemplo","launch_date":"2026-01-01","price":1.23,"genre_id":<GENERO_ID>}'
# Ejemplo con GENERO_ID=1
curl -i -X POST http://localhost:8080/api/videojuegos \
  -H 'Content-Type: application/json' \
  -d '{"name":"Juego de prueba","description":"Ejemplo","launch_date":"2026-01-01","price":1.23,"genre_id":1}'

# PUT: actualizar un videojuego
curl -i -X PUT 'http://localhost:8080/api/videojuegos/<VIDEOJUEGO_ID>' \
  -H 'Content-Type: application/json' \
  -d '{"name":"Juego actualizado","description":"Ejemplo actualizado","launch_date":"2026-01-02","price":2.34,"genre_id":<GENERO_ID>}'
# Ejemplo con VIDEOJUEGO_ID=1 y GENERO_ID=1
curl -i -X PUT http://localhost:8080/api/videojuegos/1 \
  -H 'Content-Type: application/json' \
  -d '{"name":"Juego actualizado","description":"Ejemplo actualizado","launch_date":"2026-01-02","price":2.34,"genre_id":1}'

# DELETE: eliminar un videojuego
curl -i -X DELETE 'http://localhost:8080/api/videojuegos/<VIDEOJUEGO_ID>'
# Ejemplo con VIDEOJUEGO_ID=1
curl -i -X DELETE http://localhost:8080/api/videojuegos/1
```