use SpotifySimulator;

select * from Canciones;
select * from Artistas;
select * from Generos;

--------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------

-- inner join
select *
from Canciones c
inner join Artistas a on c.artista_id = a.artista_id;

-- left join: todas las canciones incluso sin artista
select c.titulo, a.nombre
from Canciones c
left join Artistas a on c.artista_id = a.artista_id;

-- right join: todos los artistas incluso sin canciones
select c.titulo, a.nombre
from Canciones c
right join Artistas a on c.artista_id = a.artista_id;

-- actualizar cancion sin artista
UPDATE Canciones
SET artista_id = NULL
WHERE cancion_id = 40;

--------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------

-- full join (union left join + right join)
select c.titulo as 'Cancion', 
		a.nombre as 'Artista'
from Canciones c
left join Artistas a on c.artista_id = a.artista_id
union
select c.titulo, 
	a.nombre
from Canciones c
right join Artistas a on c.artista_id = a.artista_id;

-- cross join
select c.titulo as 'Cancion', 
		a.nombre as 'Artista'
from Canciones c
cross join Artistas a; -- limitamos porque puede ser muy grande

-- TODO: porque no se presenta la columna para la cancion Bellacoso que no tiene artista relacionado

-- SELF JOIN
-- Selecciona y formatea la jerarquía de géneros usando CASE
SELECT 
   CASE
       WHEN g1.nivel = 1 THEN CONCAT('📁 ', g1.nombre) -- Nivel 1: Género raíz (Música), se muestra con un emoji de carpeta
       WHEN g1.nivel = 2 THEN CONCAT('    ├── 📂 ', g1.nombre) -- Nivel 2: Géneros principales, se muestran con indentación y emoji de carpeta
       ELSE CONCAT('            ├── 🎵 ', g1.nombre)         -- Nivel 3: Subgéneros, se muestran con mayor indentación y emoji de nota musical
   END AS 'Jerarquía de Género',
   g1.nivel as 'Nivel'    -- Muestra el nivel numérico de cada género
-- Tabla principal de géneros
FROM Generos g1 -- Join con la misma tabla para establecer relaciones padre-hijo
LEFT JOIN Generos g2 ON g1.genero_padre_id = g2.genero_id -- Filtros para mostrar solo:
WHERE g1.nombre = 'Electrónica Latina'   -- El género específico que queremos ver
  OR g1.genero_padre_id IN (SELECT genero_id FROM Generos WHERE nombre = 'Electrónica Latina')  -- Sus subgéneros
  OR g1.nombre = 'Música'     -- El género raíz
ORDER BY g1.nivel, g1.nombre; -- Ordenamiento por nivel y nombre para mantener la jerarquía

-- TODO: como obtener toda la jerarquia de generos

--------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------

-- Une automáticamente las tablas por columnas del mismo nombre
SELECT *
FROM Canciones c
NATURAL JOIN Artistas a;

-- Especifica explícitamente la columna común
SELECT *
FROM Canciones c
JOIN Artistas a USING (artista_id);

-- Muestra canciones con popularidad superior a 93 (hits/éxitos)
-- Utiliza INNER JOIN para asegurar que solo se muestren canciones que tienen tanto artista como género asignado
SELECT  
    c.titulo AS cancion,          
    a.nombre AS artista,          
    g.nombre AS genero,           
    c.popularidad                
FROM Canciones c 
INNER JOIN Artistas a ON c.artista_id = a.artista_id        
INNER JOIN Generos g ON a.genero_id = g.genero_id           
WHERE c.popularidad > 93                                   
ORDER BY c.popularidad ASC;     

-- LEFT JOIN cascada
SELECT  
    u.nombre AS usuario,          
    u.pais AS pais_usuario,          
    c.titulo AS cancion,           
    a.nombre AS artista,
    g.nombre AS genero
FROM Usuarios u 
LEFT JOIN Reproducciones r ON u.usuario_id = r.usuario_id
LEFT JOIN Canciones c ON r.cancion_id = c.cancion_id
LEFT JOIN Artistas a ON c.artista_id = a.artista_id
LEFT JOIN Generos g ON a.genero_id = g.genero_id
ORDER BY u.nombre ASC;

-- RIGHT JOIN cascada cuenta cuantos oyentes unicos han escuchado cada cancion
-- mantiene TODOS los generos y artistas incluso si no tienen oyentes
SELECT  
    g.nombre AS genero,          
    a.nombre AS artista,          
    a.pais AS pais_artista,           
    c.titulo AS cancion,
    COUNT(DISTINCT u.usuario_id) as total_oyentes
FROM Usuarios u 
RIGHT JOIN Reproducciones r ON u.usuario_id = r.usuario_id
RIGHT JOIN Canciones c ON r.cancion_id = c.cancion_id
RIGHT JOIN Artistas a ON c.artista_id = a.artista_id
RIGHT JOIN Generos g ON a.genero_id = g.genero_id
GROUP BY g.nombre, a.nombre, a.pais, c.titulo
ORDER BY total_oyentes DESC;

-- TODO: explicar porque el distinct

--------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------

-- Muestra la popularidad de cada canción comparada con la máxima
SELECT 
    titulo,                               
    popularidad,                          
    ( SELECT MAX(popularidad) FROM Canciones    -- PRIMERO: Subconsulta que encuentra la máxima popularidad             
    ) as maxima_popularidad             
FROM Canciones;

-- Muestra cada canción y la compara con la duración promedio de todas las canciones
SELECT 
    titulo,
    duracion,
    (SELECT AVG(duracion) FROM Canciones   -- PRIMERO: Subconsulta que muestra duración promedio de todas las canciones
    ) as duracion_promedio 
FROM Canciones;

-- Obtener canciones que duran más que el promedio de duración
SELECT titulo, duracion
FROM Canciones 
WHERE duracion > ( 
			-- Primero obtener promedio de duracion -----
				SELECT AVG(duracion)
				FROM Canciones
			-- ------------------------------------------
); -- ---------------------------------------------------

-- Mostrar el top 3 de artistas con más canciones
SELECT artista, total_canciones
	FROM (
				-- Primero contamos las canciones por artista-------------
					SELECT a.nombre as artista, COUNT(*) as total_canciones
					FROM Artistas a
					JOIN Canciones c ON a.artista_id = c.artista_id
					GROUP BY a.nombre
				-- -------------------------------------------------------
	) AS conteo
ORDER BY total_canciones DESC
LIMIT 3;

-- FINAL: Encontrar el usuario más antiguo de Colombia que escucha canciones populares
SELECT u.nombre as 'Usuario Premiado', u.email as 'Contacto', u.pais as 'País', u.fecha_registro as 'Miembro desde', 'Usuario Premium Vitalicio' as 'Premio Otorgado'
FROM Usuarios u
WHERE u.nombre IN (
			-- CUARTO: Filtrar usuarios de Colombia ----------------------------------------------------------------
			SELECT u2.nombre
			FROM Usuarios u2
			WHERE u2.pais = 'Colombia' 
			AND u2.nombre IN (
						-- TERCERO: Obtener los usuarios que escuchan las canciones más reproducidas ---------------
						SELECT DISTINCT u3.nombre
						FROM Usuarios u3
						JOIN Reproducciones r ON u3.usuario_id = r.usuario_id
						JOIN Canciones c ON r.cancion_id = c.cancion_id
						WHERE c.titulo IN (
									-- SEGUNDO: Obtener títulos de canciones más escuchadas que el promedio --------
									SELECT c2.titulo
									FROM Canciones c2
									JOIN Reproducciones r2 ON c2.cancion_id = r2.cancion_id
									GROUP BY c2.titulo
									HAVING COUNT(r2.reproduccion_id) > (
												-- PRIMERO: Calcular el promedio de reproducciones por canción ------
												SELECT AVG(veces_reproducida)
												FROM (
													SELECT COUNT(reproduccion_id) as veces_reproducida
													FROM Reproducciones
													GROUP BY cancion_id
												) AS estadisticas_reproduccion -- -----------------------------------
									) -- ----------------------------------------------------------------------------
						) -- ----------------------------------------------------------------------------------------
			) -- ----------------------------------------------------------------------------------------------------
) 
ORDER BY u.fecha_registro ASC
LIMIT 1;

-- TODO: explicar como funcion HAVING

--------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------

-- SIN CTE (manera tradicional con subconsultas repetidas) ---------------------------------------------
-- 1. Ver cuántos usuarios escuchan canciones populares
SELECT COUNT(DISTINCT u.usuario_id) as total_usuarios
FROM Usuarios u
JOIN Reproducciones r ON u.usuario_id = r.usuario_id
WHERE r.cancion_id IN (
    SELECT cancion_id 
    FROM Canciones 
    WHERE popularidad > 90
);

-- Ver cuántas reproducciones tienen canciones populares
SELECT COUNT(*) as total_reproducciones
FROM Reproducciones r
WHERE r.cancion_id IN (
    SELECT cancion_id 
    FROM Canciones 
    WHERE popularidad > 90
);


-- CON CTE (reutilizando la consulta de canciones populares) -----------------
-- CTEs
WITH canciones_populares AS (
    SELECT cancion_id, titulo 
    FROM Canciones 
    WHERE popularidad > 90
)

-- 1. Ver cuántos usuarios las escuchan canciones populares
SELECT COUNT(DISTINCT u.usuario_id) as total_usuarios
FROM canciones_populares cp
JOIN Reproducciones r ON cp.cancion_id = r.cancion_id
JOIN Usuarios u ON r.usuario_id = u.usuario_id;

-- 2. Ver cuántas reproducciones tienen canciones populares
SELECT COUNT(*) as total_reproducciones
FROM canciones_populares cp
JOIN Reproducciones r ON cp.cancion_id = r.cancion_id;

-- Tercer Ejmeplo
WITH 
-- Definimos canciones populares una vez
canciones_populares AS (
    SELECT cancion_id, titulo 
    FROM Canciones 
    WHERE popularidad > 80
),
-- Definimos usuarios activos una vez
usuarios_activos AS (
    SELECT usuario_id, nombre
    FROM Usuarios
    WHERE ultima_conexion >= DATE_SUB(NOW(), INTERVAL 20 MONTH)
)

-- Podemos usar ambas CTEs:
-- Conteo de reproducciones de canciones populares por usuarios activos
SELECT cp.titulo, COUNT(*) as reproducciones
FROM canciones_populares cp
JOIN Reproducciones r ON cp.cancion_id = r.cancion_id
JOIN usuarios_activos ua ON r.usuario_id = ua.usuario_id
GROUP BY cp.titulo;

--------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------

-- EJEMPLO1: CTE Recursivo para ver la jerarquía de géneros musicales
WITH RECURSIVE generos_jerarquia AS (
   -- PARTE INICIAL: Solo el género raíz principal (nivel 1, ejemplo: "Música")
   SELECT 
       genero_id,          -- ID del género
       nombre,             -- Nombre del género
       genero_padre_id,    -- ID del género padre (NULL para el nivel 1)
       nivel,              -- Nivel en la jerarquía (1 para el género raíz)
       CAST(nombre AS CHAR(1000)) AS ruta  -- Iniciamos la ruta solo con el nombre del género raíz
   FROM Generos
   WHERE nivel = 1  -- Comenzamos con el género de nivel 1 (género raíz)

   UNION ALL

   -- PARTE RECURSIVA: Encontrar todos los subgéneros
   SELECT 
       g.genero_id,           -- ID del subgénero
       g.nombre,              -- Nombre del subgénero
       g.genero_padre_id,     -- ID del género padre
       g.nivel,               -- Nivel en la jerarquía
       CONCAT(gj.ruta, ' > ', g.nombre) AS ruta  -- Agregamos el nuevo subgénero a la ruta
   FROM Generos g
   JOIN generos_jerarquia gj ON g.genero_padre_id = gj.genero_id  -- Unimos con los géneros ya encontrados
)

-- Mostramos los resultados
SELECT 
   -- Agregamos espacios según el nivel para visualizar la jerarquía
   CONCAT(REPEAT('        ', nivel - 1), nombre) as jerarquia,
   ruta as ruta_completa,  -- Mostramos la ruta completa desde la raíz
   nivel                   -- Mostramos el nivel jerárquico
FROM generos_jerarquia
ORDER BY ruta;  -- Ordenamos por la ruta para mantener la estructura jerárquica

-- EJEMPLO 2: CTE Recursivo para ver amigos de amigos
WITH RECURSIVE red_amigos AS (
    -- PARTE INICIAL: Solo los amigos directos (nivel 1)
    SELECT 
        usuario_id,           -- Usuario inicial
        amigo_id,            -- Amigo directo
        1 as nivel_amistad,  -- Nivel 1 de amistad (amigos directos)
        CAST(CONCAT(
            (SELECT nombre FROM Usuarios WHERE usuario_id = a.usuario_id),
            ' > ',
            (SELECT nombre FROM Usuarios WHERE usuario_id = a.amigo_id)
        ) AS CHAR(1000)) as cadena_amigos
    FROM Amigos a
    WHERE usuario_id = 1  -- Empezamos con usuario ID 1

    UNION ALL

    -- PARTE RECURSIVA: Encontrar amigos de los amigos
    SELECT 
        ra.usuario_id,          -- Mantenemos el usuario inicial
        a.amigo_id,            -- Nuevo amigo encontrado
        ra.nivel_amistad + 1,  -- Aumentamos el nivel
        CONCAT(ra.cadena_amigos, ' > ', 
            (SELECT nombre FROM Usuarios WHERE usuario_id = a.amigo_id)
        ) -- Agregamos el nuevo amigo a la cadena
    FROM Amigos a
    JOIN red_amigos ra ON a.usuario_id = ra.amigo_id
)

-- Mostramos los resultados
SELECT 
    nivel_amistad as 'Nivel de Amistad',
    cadena_amigos as 'Cadena de Conexiones'
FROM red_amigos
ORDER BY nivel_amistad;

-- TODO: explicar CAST(CONCAT

--------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------

-- CASE SIMPLE
-- "Clasifica las calificaciones de las canciones y muestra un emoji correspondiente

SELECT 
    c.titulo,
    CASE r.calificacion
        WHEN 5 THEN '⭐⭐⭐⭐⭐'
        WHEN 4 THEN '⭐⭐⭐⭐'
        WHEN 3 THEN '⭐⭐⭐'
        WHEN 2 THEN '⭐⭐'
        WHEN 1 THEN '⭐'
        ELSE 'Sin calificación'
    END as estrellas
FROM Canciones c
LEFT JOIN Reproducciones r ON c.cancion_id = r.cancion_id
GROUP BY c.titulo, estrellas;

-- CASE Buscado (searched CASE):
-- "Clasifica las canciones por su duración en categorías: 'Corta', 'Media', 'Larga'"
SELECT 
    titulo,
    duracion,
    CASE 
        WHEN duracion < 180 THEN 'Corta'
        WHEN duracion < 300 THEN 'Media'
        ELSE 'Larga'
    END as duracion_categoria
FROM Canciones;

-- CASE Buscado (searched CASE):
-- "Evalúa el nivel de actividad de los usuarios basado en varios factores"
SELECT 
    u.nombre,
    COUNT(r.reproduccion_id) as total_reproducciones,
    AVG(r.tiempo_escuchado) as promedio_tiempo,
    AVG(r.calificacion) as promedio_calificacion,
    CASE 
        WHEN COUNT(r.reproduccion_id) > 100 
            AND AVG(r.tiempo_escuchado) > 200 
            AND AVG(r.calificacion) >= 4 THEN 'Usuario Premium Activo'
        
        WHEN COUNT(r.reproduccion_id) > 50 
            AND AVG(r.tiempo_escuchado) > 150 
            AND AVG(r.calificacion) >= 3 THEN 'Usuario Regular Activo'
        
        WHEN COUNT(r.reproduccion_id) > 0 
            AND AVG(r.tiempo_escuchado) < 60 THEN 'Usuario de Previews'
        
        WHEN COUNT(r.reproduccion_id) > 0 
            AND AVG(r.calificacion) < 2 THEN 'Usuario Insatisfecho'
        
        WHEN COUNT(r.reproduccion_id) = 0 THEN 'Usuario Inactivo'
        
        ELSE 'Usuario Casual'
    END as perfil_usuario
FROM Usuarios u
LEFT JOIN Reproducciones r ON u.usuario_id = r.usuario_id
GROUP BY u.nombre;

--------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------

-- Si la canción no tiene calificación, muestra 'Sin clasificacion'
SELECT 
    c.titulo as cancion,
    COALESCE(r.calificacion, 'clasificacion nula') as calificacion
FROM Reproducciones r
LEFT JOIN Canciones c ON r.cancion_id = c.cancion_id;

-- Muestra el nombre del artista (pero Bad Bunny aparece como NULL)
SELECT 
    NULLIF(a.nombre, 'Prince Royce') as artista_filtrado,
    c.titulo as cancion
FROM Artistas a
LEFT JOIN Canciones c ON a.artista_id = c.artista_id;

-- Muestra todas las canciones EXCEPTO las de Bad Bunny, con su información.
SELECT 
    c.titulo as cancion,
    -- Manejo del artista
    COALESCE(NULLIF(a.nombre, 'Bad Bunny'), 'Artista Vetado') as artista,
    -- Manejo de calificación
    COALESCE(r.calificacion, 'Sin calificación') as calificacion,
    -- Manejo de popularidad
    CASE 
        WHEN c.popularidad > 80 THEN 'Alta'
        WHEN c.popularidad > 50 THEN 'Media'
        ELSE 'Baja'
    END as popularidad,
    -- Conteo de reproducciones
    COUNT(r.reproduccion_id) as total_reproducciones,
    -- Promedio de tiempo escuchado
    COALESCE(AVG(r.tiempo_escuchado), 0) as promedio_tiempo_escuchado
FROM Canciones c
LEFT JOIN Artistas a ON c.artista_id = a.artista_id
LEFT JOIN Reproducciones r ON c.cancion_id = r.cancion_id
GROUP BY 
    c.titulo,
    a.nombre,
    c.popularidad,
    r.calificacion;

--------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------
    
-- Convierte nombres de canciones a mayúsculas
SELECT 
    titulo,
    UPPER(titulo) as titulo_mayusculas
FROM Canciones;

-- Convierte nombres de artistas a minúsculas
SELECT 
    nombre,
    LOWER(nombre) as nombre_minusculas
FROM Artistas;


-- Reemplaza espacios por guiones en títulos
SELECT 
    titulo,
    REPLACE(titulo, ' ', '-') as titulo_con_guiones
FROM Canciones;


-- Limpia datos para mejor uso
SELECT 
    titulo as titulo_original,
    -- Versión en mayúsculas del título limpio
    UPPER(  -- Pone en mayuscua todo
				REPLACE(
							REPLACE(
										REPLACE(
											titulo,
											'Anio', 'Año'   -- Quita guiones
										),
								'.', ''  -- Quita puntos
							),
					'/', ' ' -- Reemplaza / por espacio
				)
    ) as titulo_mayusculas
FROM Canciones;
-- "Atrévete-te-te"  → "ATREVETE TE TE"
-- "2/Catorce"  → "2 CATORCE"
-- "El Mambo No. 5" → "EL MAMBO NO 5" 

--------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------

-- Diferencia absoluta de popularidad entre canciones  
-- DA = |Popularidad - 80|
SELECT 
    titulo,
    popularidad,
    ABS(popularidad - 80) as distancia_del_objetivo
FROM Canciones;

-- Identificar usuarios con ID par/impar
-- Residuo de Usuario/2
SELECT 
    nombre,
    usuario_id,
    CASE 
        WHEN MOD(usuario_id, 2) = 0 THEN 'Par'
        ELSE 'Impar'
    END as tipo_id
FROM Usuarios;

-- Calcular factor de impacto (popularidad al cuadrado)
-- FI = Popularidad ^ 2
SELECT 
    titulo,
    popularidad,
    POWER(popularidad, 2) as impacto
FROM Canciones;

-- Calcular score complejo de canciones
-- Score=〖(|Popularidad-50 |)〗^2 + Residuo(Duracion/60)
SELECT 
    titulo,
    popularidad,
    POWER(ABS(popularidad - 50), 2) + MOD(duracion, 60) as score_complejo
FROM Canciones;

--------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------

-- Esta consulta enumera todas las canciones ordenadas por popularidad de mayor a menor
SELECT 
   ROW_NUMBER() OVER (ORDER BY popularidad DESC) as numero,  -- Asigna números consecutivos empezando en 1
   titulo,                                                   
   popularidad                                            
FROM Canciones;     

-- Numerar canciones por artista (reinicia numeración):
-- Esta consulta enumera las canciones por artista según su fecha de lanzamiento
SELECT 
   artista_id,                                                                             
   ROW_NUMBER() OVER (PARTITION BY artista_id ORDER BY fecha_lanzamiento) as numero_cancion,-- Enumera canciones por artista
   titulo,                                                                                 
   fecha_lanzamiento                                                                       
FROM Canciones; 

/* 
Esta consulta utiliza un CTE (Common Table Expression) para encontrar las 3 canciones más reproducidas 
de cada artista, siguiendo estos pasos:
*/

WITH RankedSongs AS (
   SELECT 
       a.nombre as artista,                    
       c.titulo,                               
       COUNT(*) as reproducciones,             -- Cuenta total de reproducciones
       ROW_NUMBER() OVER (                     -- Asigna ranking dentro del grupo de cada artista
           PARTITION BY a.artista_id           -- Agrupa por artista
           ORDER BY COUNT(*) DESC              -- Ordena por número de reproducciones descendente
       ) as ranking
   FROM Reproducciones r
   JOIN Canciones c ON r.cancion_id = c.cancion_id           
   JOIN Artistas a ON c.artista_id = a.artista_id           
   GROUP BY a.artista_id, a.nombre, c.titulo                -- Agrupa para contar reproducciones
)

SELECT * FROM RankedSongs WHERE ranking <= 3;   -- Filtra solo las 3 canciones más populares

--------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------

-- Ranking de artistas por número de canciones:
SELECT 
    a.nombre,
    COUNT(*) as total_canciones,
    RANK() OVER (ORDER BY COUNT(*) DESC) as ranking_con_saltos
FROM Artistas a
JOIN Canciones c ON a.artista_id = c.artista_id
GROUP BY a.nombre;

-- Ranking de canciones por popularidad:
SELECT 
    titulo,
    popularidad,
    RANK() OVER (ORDER BY popularidad DESC) as ranking_con_saltos,
    DENSE_RANK() OVER (ORDER BY popularidad DESC) as ranking_sin_saltos
FROM Canciones;

--------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------

-- Comparar popularidad con siguiente y anterior a nivel global:
SELECT 
    c.titulo,
    c.popularidad as popularidad_Cancion_actual,
    -- Anterior en toda la tabla
    LAG(c.popularidad) OVER (
        ORDER BY c.popularidad DESC
    ) as popularidad_Cancion_anterior,
    -- Siguiente en toda la tabla
    LEAD(c.popularidad) OVER (
        ORDER BY c.popularidad DESC
    ) as popularidad_Cancion_siguiente
FROM Canciones c;

-- Ver historial de reproducciones por usuario:
SELECT 
    u.nombre,
    r.fecha_reproduccion,
    c.titulo,
    -- Anterior del mismo usuario
    LAG(c.titulo) OVER (
        PARTITION BY u.usuario_id
        ORDER BY r.fecha_reproduccion
    ) as anterior_del_usuario,
    -- Siguiente del mismo usuario
    LEAD(c.titulo) OVER (
        PARTITION BY u.usuario_id
        ORDER BY r.fecha_reproduccion
    ) as siguiente_del_usuario
FROM Usuarios u
JOIN Reproducciones r ON u.usuario_id = r.usuario_id
JOIN Canciones c ON r.cancion_id = c.cancion_id;

-- Ver si la popularidad sube o baja (Tendencias (subida/bajada))
SELECT 
    c.titulo,
    c.fecha_lanzamiento as fecha_actual,
    c.popularidad as popularidad_actual,
    -- Diferencia con canción anterior
    c.popularidad - LAG(c.popularidad) OVER (
        ORDER BY fecha_lanzamiento
    ) as tendencia_popularidad,
    -- Interpretación
    CASE 
        WHEN c.popularidad - LAG(c.popularidad) OVER (ORDER BY fecha_lanzamiento) > 0 THEN 'SUBIÓ'
        WHEN c.popularidad - LAG(c.popularidad) OVER (ORDER BY fecha_lanzamiento) < 0 THEN 'BAJÓ'
        ELSE 'IGUAL'
    END as tendencia
FROM Canciones c;

--------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------

-- Muestra la canción más popular de toda la base de datos
SELECT DISTINCT 
    -- ORDER BY popularidad DESC: La más popular primero
    FIRST_VALUE(CONCAT(c.titulo, ' - popularidad: ', c.popularidad)) OVER (
        ORDER BY c.popularidad DESC
    ) as cancion_mas_popular_global
FROM Canciones c;

-- Esta consulta muestra la canción más popular de cada artista
SELECT DISTINCT 
    a.nombre as artista,
    -- PARTITION BY a.artista_id: Agrupa por artista
    FIRST_VALUE(CONCAT(c.titulo, ' - popularidad: ', c.popularidad)) OVER (
        PARTITION BY a.artista_id 
        ORDER BY c.popularidad DESC
    ) as cancion_mas_popular
FROM Artistas a
JOIN Canciones c ON a.artista_id = c.artista_id;

-- Muestra la canción menos popular de toda la base de datos
SELECT DISTINCT 
    -- ROWS BETWEEN...: Necesario para que LAST_VALUE vea todas las filas
    LAST_VALUE(CONCAT(c.titulo, ' - popularidad: ', c.popularidad)) OVER (
        ORDER BY c.popularidad DESC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) as cancion_menos_popular_global
FROM Canciones c;

-- Esta consulta muestra la canción menos escuchada de cada género musical
SELECT DISTINCT 
    g.nombre as genero,
    -- ROWS BETWEEN...: Necesario para que LAST_VALUE vea todas las filas del grupo
    LAST_VALUE(CONCAT(c.titulo, ' - reproducciones: ', COUNT(*))) OVER (
        PARTITION BY g.genero_id 
        ORDER BY COUNT(*) DESC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) as cancion_menos_escuchada
FROM Generos g
JOIN Artistas a ON g.genero_id = a.genero_id
JOIN Canciones c ON a.artista_id = c.artista_id
JOIN Reproducciones r ON c.cancion_id = r.cancion_id
-- Agrupamos para poder contar reproducciones
GROUP BY g.genero_id, g.nombre, c.titulo;

-- Muestra la primera y última canción de cada artista con sus fechas
SELECT DISTINCT 
    -- Seleccionamos el nombre del artista
    a.nombre as artista,
    -- PARTITION BY a.artista_id: Agrupa los resultados por artista
    FIRST_VALUE(CONCAT(c.titulo, ' (', c.fecha_lanzamiento, ')')) OVER (
        PARTITION BY a.artista_id 
        ORDER BY c.fecha_lanzamiento
    ) as primera_cancion_y_fecha,
    -- ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING:
    -- Esto es necesario para LAST_VALUE y significa:
    -- - UNBOUNDED PRECEDING: Considera desde la primera fila del grupo
    -- - UNBOUNDED FOLLOWING: Hasta la última fila del grupo
    LAST_VALUE(CONCAT(c.titulo, ' (', c.fecha_lanzamiento, ')')) OVER (
        PARTITION BY a.artista_id 
        ORDER BY c.fecha_lanzamiento 
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) as ultima_cancion_y_fecha
FROM Artistas a
JOIN Canciones c ON a.artista_id = c.artista_id;

--------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------

-- Antigüedad de canciones:
SELECT 
    titulo,
    fecha_lanzamiento,
    DATEDIFF(CURRENT_DATE, fecha_lanzamiento) as dias_desde_lanzamiento
FROM Canciones
ORDER BY dias_desde_lanzamiento DESC;

-- Aniversario primer año, mes y semana
SELECT 
    nombre,
    fecha_registro,
    DATE_ADD(fecha_registro, INTERVAL 1 YEAR) as fecha_primer_aniversario,
    DATE_ADD(fecha_registro, INTERVAL 30 DAY) as fecha_primer_mes,
    DATE_ADD(fecha_registro, INTERVAL 7 DAY) as fecha_primera_semana
FROM Usuarios;

-- Antigüedad de usuarios:
SELECT 
    nombre,
    fecha_registro,
    -- Calcula días desde el registro
    DATEDIFF(CURRENT_DATE, fecha_registro) as dias_registrado,
    -- Calcula meses desde el registro
    DATEDIFF(CURRENT_DATE, fecha_registro)/30 as meses_registrado,
    -- Calcula años desde el registro
    DATEDIFF(CURRENT_DATE, fecha_registro)/365 as años_registrado
FROM Usuarios;

-- Análisis de retención de usuarios combinando DATE_ADD y DATEDIFF
SELECT 
    u.nombre,
    -- Info básica
    u.fecha_registro,
    
    -- Usando DATE_ADD para fechas importantes
    DATE_ADD(u.fecha_registro, INTERVAL 100 DAY) as fecha_fin_periodo_nuevo,
    DATE_ADD(u.fecha_registro, INTERVAL 1 YEAR) as fecha_aniversario,
    
    -- Calculamos antigüedad con DATEDIFF
    DATEDIFF(CURRENT_DATE, u.fecha_registro) as dias_como_usuario,
    
    -- Días restantes hasta fechas importantes usando DATEDIFF con DATE_ADD
    DATEDIFF(
        DATE_ADD(u.fecha_registro, INTERVAL 1 YEAR),
        CURRENT_DATE
    ) as dias_hasta_aniversario,
    
    -- Categorización usando DATEDIFF
    CASE 
        WHEN DATEDIFF(CURRENT_DATE, u.fecha_registro) < 100 THEN 'Nuevo Usuario'
        WHEN DATEDIFF(CURRENT_DATE, u.fecha_registro) < 900 THEN 'Usuario Regular'
        WHEN DATEDIFF(CURRENT_DATE, u.fecha_registro) < 1600 THEN 'Usuario Establecido'
        ELSE 'Usuario Veterano'
    END as categoria_usuario,
    
    -- Próximas fechas importantes usando DATE_ADD
    DATE_ADD(CURRENT_DATE, INTERVAL 30 DAY) as fecha_proxima_revision,
    
    -- Actividad reciente usando DATEDIFF
    DATEDIFF(
        CURRENT_DATE, 
        MAX(r.fecha_reproduccion)
    ) as dias_desde_ultima_reproduccion,
    
    -- Próxima fecha objetivo usando DATE_ADD basado en última actividad
    DATE_ADD(MAX(r.fecha_reproduccion), INTERVAL 70 DAY) as fecha_limite_actividad,
    
    -- Estado de actividad usando DATEDIFF
    CASE 
        WHEN DATEDIFF(CURRENT_DATE, MAX(r.fecha_reproduccion)) <= 70 THEN 'Usuario Activo'
        WHEN DATEDIFF(CURRENT_DATE, MAX(r.fecha_reproduccion)) <= 400 THEN 'Usuario Semi-Activo'
        ELSE 'Usuario Inactivo'
    END as estado_actividad
FROM Usuarios u
LEFT JOIN Reproducciones r ON u.usuario_id = r.usuario_id
GROUP BY u.usuario_id, u.nombre, u.fecha_registro;

--------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------

-- Formatear fechas de diferentes maneras:
SELECT 
    fecha_lanzamiento,
    -- Formato común español
    DATE_FORMAT(fecha_lanzamiento, '%d/%m/%Y') as fecha_española,
    -- Formato común inglés
    DATE_FORMAT(fecha_lanzamiento, '%Y-%m-%d') as fecha_inglesa,
    -- Formato con mes en texto
    DATE_FORMAT(fecha_lanzamiento, '%d de %M de %Y') as fecha_larga,
    -- Formato corto
    DATE_FORMAT(fecha_lanzamiento, '%d-%b-%y') as fecha_corta
FROM Canciones;

-- Mostrar fechas y horas completas:
SELECT 
    fecha_reproduccion,
    -- Fecha y hora completa
    DATE_FORMAT(fecha_reproduccion, '%d/%m/%Y %H:%i:%s') as fecha_hora_completa,
    -- Solo hora
    DATE_FORMAT(fecha_reproduccion, '%H:%i') as solo_hora,
    -- Fecha con día de semana
    DATE_FORMAT(fecha_reproduccion, '%W, %d %M %Y') as fecha_con_dia
FROM Reproducciones;

-- Extraer partes de una fecha:
SELECT 
    fecha_registro,
    -- Extraer año
    EXTRACT(YEAR FROM fecha_registro) as año,
    -- Extraer mes
    EXTRACT(MONTH FROM fecha_registro) as mes,
    -- Extraer día
    EXTRACT(DAY FROM fecha_registro) as dia
FROM Usuarios;
	
--------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------
    
-- Unir primero las tablas más pequeñas 
-- Mostrar los géneros musicales, artistas y títulos de las canciones que se han reproducido desde 2024 ---------------------------
SELECT COUNT(*) from Generos; -- 20
SELECT COUNT(*) from Artistas; -- 30
SELECT COUNT(*) from Canciones; -- 45
SELECT COUNT(*) from Reproducciones; -- 70

SELECT COUNT(*)
FROM Generos g -- 20 
JOIN Artistas a ON g.genero_id = a.genero_id; -- 30 = 50

-- ❌ NO OPTIMIZADO (empieza con tabla grande):
SELECT g.nombre as genero, a.nombre as artista, c.titulo
FROM Reproducciones r -- 70
JOIN Canciones c ON r.cancion_id = c.cancion_id -- 70
JOIN Artistas a ON c.artista_id = a.artista_id -- 70
JOIN Generos g ON a.genero_id = g.genero_id -- 70
WHERE r.fecha_reproduccion >= '2024-01-01'; -- 280


-- ✅ OPTIMIZADO (empieza con tablas pequeñas):
SELECT *
FROM Generos g -- 20
JOIN Artistas a ON g.genero_id = a.genero_id  -- 30
JOIN Canciones c ON a.artista_id = c.artista_id -- 45
JOIN Reproducciones r ON c.cancion_id = r.cancion_id -- 70
WHERE r.fecha_reproduccion >= '2024-01-01'; -- 165 --

-- --------------------------------------------------
-- Seleccionar solo las columnas necesarias, evitar SELECT *  
-- Mostrar qué usuarios han escuchado qué canciones y cuándo
----------------------------


-- ❌ NO OPTIMIZADO (SELECT *):
SELECT *
FROM Usuarios u
JOIN Reproducciones r ON u.usuario_id = r.usuario_id
JOIN Canciones c ON r.cancion_id = c.cancion_id;


-- ✅ OPTIMIZADO (solo columnas necesarias):
SELECT 
    u.nombre as usuario,
    c.titulo as cancion,
    r.fecha_reproduccion
FROM Usuarios u
JOIN Reproducciones r ON u.usuario_id = r.usuario_id
JOIN Canciones c ON r.cancion_id = c.cancion_id;

-- -------------------------------------------------
-- Filtrar datos lo antes posible, WHERE antes de JOIN 
-- Mostrar las canciones de artistas colombianos que se han reproducido desde 2018-------------

SELECT COUNT(*) from Artistas; -- 30
SELECT COUNT(*) from Canciones; -- 45
SELECT COUNT(*) from Reproducciones; -- 70

-- ❌ NO OPTIMIZADO (filtro después de JOINs):
SELECT DISTINCT 
    a.nombre, 
    c.titulo, 
    r.fecha_reproduccion
FROM Artistas a -- 30
JOIN Canciones c ON a.artista_id = c.artista_id  -- 45
JOIN Reproducciones r ON c.cancion_id = r.cancion_id -- 70
WHERE a.pais = 'Colombia' -- 145
AND r.fecha_reproduccion >= '2018-01-01'
GROUP BY a.nombre, c.titulo, r.fecha_reproduccion;


-- ✅ OPTIMIZADO (filtro antes de JOINs usando CTE):
WITH ArtistasColombiano AS (
    SELECT artista_id, nombre
    FROM Artistas
    WHERE pais = 'Colombia'
),
PrimeraReproduccion AS (
    SELECT DISTINCT 
        cancion_id, 
        MIN(fecha_reproduccion) as fecha_reproduccion
    FROM Reproducciones
    WHERE fecha_reproduccion >= '2018-01-01'
    GROUP BY cancion_id
)
SELECT 
    a.nombre,
    c.titulo,
    r.fecha_reproduccion
FROM ArtistasColombiano a
JOIN Canciones c ON a.artista_id = c.artista_id
JOIN PrimeraReproduccion r ON c.cancion_id = r.cancion_id;

--------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------

-- Desactivar y volver a activar (limpia los perfiles)
SET profiling = 0;
SET profiling = 1;
SHOW PROFILES;

-- 1. ÍNDICES SIMPLES: -------------------------------------------------------------------------
-- Son como el índice de un libro, pero para una sola columna
-- Útiles para búsquedas frecuentes en una columna específica

-- Ejemplo 1: Índice para búsqueda de canciones por título
-- SIN INDICE
SELECT * FROM Canciones WHERE titulo = 'Despacito';
SHOW PROFILES;

-- CON INDICE
CREATE INDEX idx_canciones_titulo ON Canciones(titulo);
SELECT * FROM Canciones WHERE titulo = 'Despacito';
SHOW PROFILES;

-- 2. ÍNDICES COMPUESTOS: ----------------------------------------------------------------------
-- Son como índices que combinan múltiples columnas
-- Útiles cuando frecuentemente buscamos usando varias columnas juntas

-- Ejemplo 1: Índice para búsqueda de reproducciones por usuario y fecha
-- SIN INDICE
SELECT * FROM Reproducciones WHERE usuario_id = 1 AND fecha_reproduccion > '2019-01-01';
 SHOW PROFILES;
 
-- CON INDICE
CREATE INDEX idx_repro_usuario_fecha ON Reproducciones(usuario_id, fecha_reproduccion);
SELECT * FROM Reproducciones WHERE usuario_id = 1 AND fecha_reproduccion > '2019-01-01';
SHOW PROFILES;

-- Ejemplo 2: Índice para búsqueda de usuarios por país y fecha registro
-- SIN INDICE
SELECT * FROM Usuarios WHERE pais = 'México' AND fecha_registro >= '2018-01-01';
 SHOW PROFILES;
 
-- CON INDICE
CREATE INDEX idx_usuarios_pais_fecha ON Usuarios(pais, fecha_registro);
SELECT * FROM Usuarios WHERE pais = 'México' AND fecha_registro >= '2018-01-01';
SHOW PROFILES;

-- 3. ÍNDICES ÚNICOS:-----------------------------------------------------------------------------
-- Garantizan que no haya valores duplicados en las columnas
-- Perfectos para datos que deben ser únicos como emails o códigos

		-- Ejemplo 1: Índice único para emails de usuarios
        -- SIN INDICE
        SELECT * FROM Usuarios WHERE email = 'pedro.martinez@email.com';
         SHOW PROFILES;
         
        -- CON INDICE
		CREATE UNIQUE INDEX idx_usuarios_email ON Usuarios(email);
		SELECT * FROM Usuarios WHERE email = 'pedro.martinez@email.com';
		 SHOW PROFILES;

		-- Ejemplo 2: Índice único compuesto para nombre y artista de canción
        -- SIN INDICE
        SELECT * FROM Canciones WHERE titulo = 'Despacito' AND artista_id = 3;
         SHOW PROFILES;
         
        -- CON INDICE
		CREATE UNIQUE INDEX idx_cancion_nombre_artista ON Canciones(titulo, artista_id);
		SELECT * FROM Canciones WHERE titulo = 'Despacito' AND artista_id = 3;
         SHOW PROFILES;
         
-- COMO BORRAR UN INDICE
DROP INDEX idx_cancion_nombre_artista ON Canciones;

--------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------

-- Primero eliminamos índices existentes
DROP INDEX idx_canciones_titulo ON Canciones;
DROP INDEX idx_repro_usuario_fecha ON Reproducciones;
DROP INDEX idx_usuarios_pais_fecha ON Usuarios;
DROP INDEX idx_usuarios_email ON Usuarios;
DROP INDEX idx_cancion_nombre_artista ON Canciones;

-- 1. EXPLAIN Y ANALYZE BÁSICO: -------------------------------------------------------------------------
-- Análisis simple de una consulta
	-- Sin índice
	EXPLAIN SELECT * FROM Canciones WHERE titulo = 'Despacito';
    -- ANALISIS ------------------
-- (id = 1: )✅ CORRECTO: Indica una consulta simple sin subconsultas
-- (select_type = SIMPLE:) ✅ CORRECTO: Es una consulta directa sin uniones complejas
-- (table = Canciones:)✅ CORRECTO: Indica la tabla que se está consultando
-- (partitions = NULL:)✅ CORRECTO: Indica que la tabla no está particionada


-- (type = ALL:)❌ PROBLEMA: Está haciendo un escaneo completo de la tabla
				-- SOLUCIÓN: Crear índices en las columnas del WHERE
				-- ESPERADO: Debería ser 'ref' o 'range' usando índices


-- (possible_keys = NULL:) ❌ PROBLEMA: No hay índices disponibles para usar
						-- SOLUCIÓN: Crear índices en las columnas de búsqueda
						-- ESPERADO: Debería mostrar al menos un índice disponible


-- (key = NULL:) ❌ PROBLEMA: No se está usando ningún índice
				-- SOLUCIÓN: Asegurar que existan índices y la consulta los use
				-- ESPERADO: Debería mostrar el nombre del índice usado

-- (key_len = NULL:)❌ PROBLEMA: Indica que no se está usando ningún índice
					-- RAZÓN: Al no usar índice, no hay longitud de clave que mostrar
					-- ESPERADO: Debería mostrar un número que indica el tamaño en bytes del índice usado


-- (ref = NULL:)❌ PROBLEMA: Indica que no hay referencias a columnas o constantes para búsqueda
				-- RAZÓN: No se está usando ningún índice para comparaciones
				-- ESPERADO: Debería mostrar 'const' o el nombre de la columna usada para join

-- (rows = 40:)❌ PROBLEMA: Debe examinar todas las filas (40)
				-- SOLUCIÓN: Con índices, debería examinar menos filas
				-- ESPERADO: Con un buen índice, debería ser cercano al número real de resultados


-- (filtered = 10.00:) ❌ PROBLEMA: Solo 10% de filas son relevantes
						-- SOLUCIÓN: Usar índices para filtrar antes de leer los datos
						-- ESPERADO: Un porcentaje más alto indica mejor filtrado


-- (Extra = Using where:) ⚠️ ADVERTENCIA: Aplica filtro después de leer los datos
							-- SOLUCIÓN: Usar índices para filtrar durante la lectura
							-- ESPERADO: Debería mostrar "Using index" si usa índices correctamente
                            
	-- Crear índice y analizar diferencia
	CREATE INDEX idx_canciones_titulo ON Canciones(titulo);
	EXPLAIN SELECT * FROM Canciones WHERE titulo = 'Despacito';
-- ANÁLISIS ------------------

-- (id = 1:) ✅ CORRECTO: Indica una consulta simple sin subconsultas

-- (select_type = SIMPLE:) ✅ CORRECTO: Es una consulta directa sin uniones complejas

-- (table = Canciones:) ✅ CORRECTO: Indica la tabla que se está consultando

-- (partitions = NULL:) ✅ CORRECTO: Indica que la tabla no está particionada

-- (type = ref:) ✅ CORRECTO: Está usando un índice para búsqueda por referencia
                -- INFO: 'ref' es eficiente para búsquedas por igualdad
                -- NOTA: Es uno de los mejores tipos de acceso

-- (possible_keys = idx_canciones_titulo:) ✅ CORRECTO: Muestra el índice disponible
                                        -- INFO: El optimizador puede usar este índice
                                        -- NOTA: Es bueno tener índices disponibles

-- (key = idx_canciones_titulo:) ✅ CORRECTO: Está usando el índice adecuado
                                -- INFO: El optimizador eligió usar este índice
                                -- NOTA: Coincide con possible_keys, lo cual es óptimo

-- (key_len = 1022:) ✅ CORRECTO: Muestra la longitud del índice usado
                    -- INFO: Indica que se está usando el índice completo
                    -- NOTA: Un valor numérico aquí confirma uso de índice

-- (ref = const:) ✅ CORRECTO: Usa una constante para la búsqueda
                -- INFO: Ideal para búsquedas por igualdad
                -- NOTA: 'const' indica comparación con valor constante

-- (rows = 1:) ✅ CORRECTO: Solo necesita examinar 1 fila
            -- INFO: Número óptimo para búsqueda por índice único
            -- NOTA: Indica que el índice es muy eficiente

-- (filtered = 100.00:) ✅ CORRECTO: Todas las filas examinadas son relevantes
                    -- INFO: 100% indica filtrado perfecto
                    -- NOTA: El mejor porcentaje posible

-- (Extra = NULL:) ✅ CORRECTO: No necesita procesamiento adicional
                -- INFO: Sin operaciones extra necesarias
                -- NOTA: Indica que la consulta es eficiente

-- ------------------------------------------------------------------
-- 2. EXPLAIN Y ANALYZE CON JOINS: --------------------------------------------------------------------
-- Análisis de consultas con uniones de tablas
EXPLAIN ANALYZE 
SELECT u.nombre, c.titulo, r.fecha_reproduccion
FROM Usuarios u
JOIN Reproducciones r ON u.usuario_id = r.usuario_id
JOIN Canciones c ON r.cancion_id = c.cancion_id
WHERE r.fecha_reproduccion >= '2024-01-01';

-- ANÁLISIS ------------------
-- Primer nivel de JOIN:
-- -> Nested loop inner join  (cost=23.58 rows=23) (actual time=0.122..0.819 rows=70 loops=1)
		-- ❌ PROBLEMA: 
			-- Costo estimado: 23.58
			-- Filas estimadas: 23
			-- Filas reales: 70
			-- Tiempo: 0.122 a 0.819 ms
		-- ANÁLISIS:
			-- La estimación de filas está muy por debajo de la realidad (23 vs 70)
			-- Indica que las estadísticas de la tabla podrían estar desactualizadas
		-- SOLUCIÓN:
			-- Actualizar estadísticas: ANALYZE TABLE
			-- Crear índices compuestos

-- Segundo nivel de JOIN:
-- -> Nested loop inner join  (cost=15.42 rows=23) (actual time=0.109..0.535 rows=70 loops=1)
		-- ❌ PROBLEMA:
			-- Similar discrepancia en la estimación
			-- El costo es menor pero sigue siendo alto
		-- ANÁLISIS:
			-- Mejor tiempo de ejecución que el primer JOIN
			-- Pero misma discrepancia en filas
		-- SOLUCIÓN:
			-- Crear índice compuesto en (usuario_id, fecha_reproduccion)

-- Filtro de fecha:
-- -> Filter: ((r.fecha_reproduccion >= TIMESTAMP'2024-01-01 00...)
		-- ⚠️ ADVERTENCIA:
			-- El filtro se aplica después de los JOINs
		-- SOLUCIÓN:
			-- Crear índice en fecha_reproduccion
			-- Mover el filtro antes de los JOINs usando CTE


-- OPTIMIZACIÓN RECOMENDADA:
-- 1. Actualizar estadísticas
ANALYZE TABLE Reproducciones, Usuarios, Canciones;

-- 2. Crear índices necesarios
CREATE INDEX idx_repro_fecha_usuario ON Reproducciones(fecha_reproduccion, usuario_id);
CREATE INDEX idx_repro_cancion ON Reproducciones(cancion_id);

-- 3. Reescribir la consulta usando CTE
EXPLAIN ANALYZE
WITH ReproduccionesRecientes AS (
    SELECT * FROM Reproducciones 
    WHERE fecha_reproduccion >= '2024-01-01'
)
SELECT u.nombre, c.titulo, r.fecha_reproduccion
FROM ReproduccionesRecientes r
JOIN Usuarios u ON r.usuario_id = u.usuario_id
JOIN Canciones c ON r.cancion_id = c.cancion_id;


-- -> Nested loop inner join (cost=56.25 rows=70) (actual time=0.066..0.556 rows=70 loops=1)
   -- ✅ CORRECTO:
       -- La estimación de filas coincide exactamente con la realidad (70 vs 70)
       -- Indica que las estadísticas están actualizadas gracias al ANALYZE TABLE
       -- Tiempo de ejecución reducido en un 32%


-- -> Nested loop inner join (cost=31.75 rows=70) (actual time=0.059..0.358 rows=70 loops=1)
   -- ✅ CORRECTO:
       -- El JOIN anidado es eficiente
       -- La estimación coincide con la realidad
       -- Mejor rendimiento gracias a los índices

-- -> Filter: (reproducciones.fecha_reproduccion >= TIMESTAMP'...)
   -- ✅ CORRECTO:
       -- Filtrado eficiente gracias al índice
       -- Se reduce el conjunto de datos antes de los JOINs


