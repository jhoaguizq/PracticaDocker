-- =====================================================
-- INSERTAR GENEROS
-- =====================================================

INSERT INTO public.generos (
    nombre,
    descripcion
)
VALUES
    ('Accion', 'Videojuegos de accion'),
    ('Aventura', 'Videojuegos de aventura'),
    ('RPG', 'Videojuegos de rol'),
    ('Deportes', 'Videojuegos deportivos'),
    ('Estrategia', 'Videojuegos de estrategia')

ON CONFLICT (nombre) DO NOTHING;


-- =====================================================
-- INSERTAR VIDEOJUEGOS
-- =====================================================

INSERT INTO public.videojuegos (
    nombre,
    descripcion,
    fecha_lanzamiento,
    precio,
    id_genero
)

SELECT
    datos.nombre,
    datos.descripcion,
    datos.fecha_lanzamiento,
    datos.precio,
    generos.id_genero

FROM (
    VALUES
        (
            'God of War',
            'Aventura de accion',
            DATE '2018-04-20',
            39.99::NUMERIC(10, 2),
            'Accion'
        ),
        (
            'The Witcher 3',
            'RPG de mundo abierto',
            DATE '2015-05-19',
            29.99::NUMERIC(10, 2),
            'RPG'
        ),
        (
            'FIFA 25',
            'Simulador de futbol',
            DATE '2024-09-27',
            69.99::NUMERIC(10, 2),
            'Deportes'
        ),
        (
            'Uncharted 4',
            'Aventura de exploracion',
            DATE '2016-05-10',
            19.99::NUMERIC(10, 2),
            'Aventura'
        )

) AS datos (
    nombre,
    descripcion,
    fecha_lanzamiento,
    precio,
    nombre_genero
)

INNER JOIN public.generos AS generos
    ON generos.nombre = datos.nombre_genero

WHERE NOT EXISTS (
    SELECT 1
    FROM public.videojuegos AS existentes
    WHERE existentes.nombre = datos.nombre
);