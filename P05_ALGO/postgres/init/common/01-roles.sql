-- =====================================================
-- OBTENER CREDENCIALES DE LAS VARIABLES DE ENTORNO
-- =====================================================

\getenv app_user POSTGRES_APP_USER
\getenv app_password POSTGRES_APP_PASSWORD


-- =====================================================
-- CREAR USUARIO DE LA APLICACION
-- =====================================================

SELECT format(
    'CREATE ROLE %I WITH LOGIN PASSWORD %L',
    :'app_user',
    :'app_password'
)
\gexec