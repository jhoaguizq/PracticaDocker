-- =====================================================
-- INSERT GENEROS
-- =====================================================

INSERT INTO public.generos (
    name,
    description
)
VALUES
    ('Accion', 'Videojuegos de accion'),
    ('Aventura', 'Videojuegos de aventura'),
    ('RPG', 'Videojuegos de rol'),
    ('Deportes', 'Videojuegos deportivos'),
    ('Estrategia', 'Videojuegos de estrategia')

ON CONFLICT (name) DO NOTHING;


-- =====================================================
-- INSERT VIDEOJUEGOS
-- =====================================================

INSERT INTO public.videojuegos (
    name,
    description,
    launch_date,
    price,
    genre_id
)

SELECT
    data.name,
    data.description,
    data.launch_date,
    data.price,
    generos.id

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

) AS data (
    name,
    description,
    launch_date,
    price,
    genre_name
)

INNER JOIN public.generos AS generos
    ON generos.name = data.genre_name

WHERE NOT EXISTS (
    SELECT 1
    FROM public.videojuegos AS existing
    WHERE existing.name = data.name
);