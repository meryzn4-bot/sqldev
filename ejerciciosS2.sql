    /*S2.1. [F] Coches que nunca han sido alquilados por nadie. (matricula, marca, modelo).*/

SELECT matricula, marca, modelo
FROM coche 
WHERE matricula NOT IN (SELECT coche 
                        FROM detalle_alquiler
                        );
                        
/*S2.6. [F/M] Garajes cuyos coches nunca han sido alquilados. (codigo, nombre).*/

SELECT codigo, nombre
FROM garaje 
WHERE codigo NOT IN (SELECT garaje 
                      FROM coche 
                      );
                      
/*7. [F/M] Coches que han sido alquilados por un viajero que nunca ha solicitado alquileres mediante
la agencia ‘A3’. (matricula, marca, modelo).*/     


SELECT  DISTINCT c.matricula, c.marca , c.modelo 
FROM coche c 
           JOIN  detalle_alquiler d ON d.coche = c.matricula 
           JOIN alquiler a ON a.alquiler_id = d.alquiler
           
WHERE a.viajero NOT IN (SELECT viajero
                         FROM alquiler 
                         WHERE agencia = 'A3');
                         
                         --- hadi dyal lhaj 
                         
SELECT DISTINCT c.matricula, c.marca, c.modelo
FROM coche c
JOIN detalle_alquiler d ON c.matricula = d.coche
JOIN alquiler a ON d.alquiler = a.alquiler_id
WHERE a.viajero NOT IN (
    -- Lista de viajeros "prohibidos" (los que sí usaron A3)
    SELECT viajero 
    FROM alquiler 
    WHERE agencia = 'A3' 
    AND viajero IS NOT NULL
);                         
                         

/*8. [F/M] Coches alquilados por algún viajero registrado hace menos de 9 meses y que nunca han sido
alquilados a través de la agencia ‘A2’. (matricula, precio_alquiler).
*/

select DISTINCT matricula, precio_alquiler
FROM detalle_alquiler D JOIN alquiler A ON D.alquiler = A.alquiler_id
JOIN coche C ON C.matricula = D.coche
JOIN viajero V ON V.codigo = A.viajero 

WHERE (MONTHS_BETWEEN(SYSDATE , fecha_registro) < 10) AND
        C.matricula NOT IN ( SELECT D2.coche
                            FROM detalle_alquiler D2 
                            JOIN alquiler A2 ON D2.alquiler = A2.alquiler_id
                            WHERE A2.agencia = 'A2')
 ;
  


  
  /* 9[F/M] Viajeros que nunca han alquilado coches cuyo precio de alquiler es mayor que 65 euros (no
se refiere al coste de alquiler, sino al precio por día de alquiler de cada coche), mostrando su fecha
de registro con el mes en letras minúsculas y el año con cuatro dígitos. Ordenado por nombre del
viajero. (dni, nombre, fecha_registro). */

SELECT DISTINCT  V.dni,
       V.nombre,
       LOWER(TO_CHAR(V.fecha_registro, 'DD/Month/YYYY')) AS fecha_registro
FROM detalle_alquiler D JOIN alquiler A ON D.alquiler = A.alquiler_id
                        JOIN viajero V ON V.codigo = A.viajero
                        JOIN detalle_alquiler D2 ON D2.alquiler = A.alquiler_id
                        JOIN coche C ON C.matricula = D2.coche
WHERE  NOT Exists (SELECT *
                        FROM alquiler A2
                        JOIN detalle_alquiler D2 ON D2.alquiler = A2.alquiler_id
                        JOIN coche C ON C.matricula = D2.coche
                        WHERE V.codigo = A2.viajero AND precio_alquiler > 65)
ORDER BY nombre                    ;


  
/*S2.11. [F/M] Nombre de los viajeros que han solicitado el alquiler de algún coche de la marca 'SEAT'
por un periodo1 superior a 3 días. Hay que considerar los alquileres independientemente de si
están abiertos o cerrados. (nombre) */

SELECT nombre
FROM viajero
WHERE codigo IN (
    -- Subconsulta: Filtramos los DNIs que cumplen los requisitos
    SELECT a.viajero
    FROM alquiler a
    JOIN detalle_alquiler d ON a.alquiler_id = d.alquiler
    JOIN coche c ON d.coche = c.matricula
    WHERE c.marca = 'SEAT'
      AND (a.fecha_fin - a.fecha_inicio) > 3
      AND a.viajero IS NOT NULL
);



/*13. [F] Coches asignados al garaje ‘G4’ que no han sido alquilados nunca. Resolver con anidamiento,
sin utilizar JOIN (matricula).
*/

SELECT matricula 
FROM coche 
WHERE garaje= 'G4' AND matricula NOT  IN (SELECT coche 
                           FROM detalle_alquiler
                         );
                         
 /*14. [M] Agencias tales que o bien participan en alquileres con un coste superior a 1200€ o bien
participan en alquileres solicitados por viajeros cuya fecha de registro es de agosto de 2025.
Resolver con anidamiento, sin utilizar JOIN. (agencia).*/                        
                         

SELECT agencia 
FROM alquiler 
WHERE coste_total > 1200 

UNION 

SELECT agencia 
FROM alquiler 
WHERE viajero IN (SELECT codigo 
                   FROM viajero 
                   WHERE EXTRACT(MONTH FROM fecha_registro) = 8 
                   AND EXTRACT(YEAR FROM fecha_registro) = 2025
);

/*15. [M] Matrículas de los coches que han sido alquilados por algún viajero de ‘MURCIA’ y nunca han
sido alquilados por viajeros de ‘SANTOMERA’. Ordenado por coche. Resolver con anidamiento, sin
utilizar JOIN. (coche).
*/

SELECT DISTINCT coche 
FROM detalle_alquiler 
WHERE alquiler IN (SELECT alquiler_id 
                    FROM alquiler 
                    WHERE viajero IN (SELECT codigo 
                                       FROM viajero 
                                       WHERE ciudad LIKE '%MURCIA%'
                                          ))
AND coche NOT IN (SELECT coche 
            FROM detalle_alquiler 
            WHERE alquiler IN (SELECT alquiler_id 
                    FROM alquiler 
                    WHERE viajero IN (SELECT codigo 
                                       FROM viajero 
                                       WHERE ciudad LIKE '%SANTOMERA%'
                                          )));



/*17. [M] Coches asignados al garaje ‘G1’ o al ‘G3’ y que siempre han sido alquilados por un período
inferior a 3 días. Resolver con anidamiento, sin utilizar JOIN. (matricula).
*/

SELECT matricula 
FROM coche 
WHERE garaje IN ('G1','G3') AND matricula NOT IN (SELECT coche 
                                              FROM detalle_alquiler
                                              WHERE alquiler IN (SELECT alquiler_id 
                                                                  FROM alquiler
                                                                  WHERE  (NVL(fecha_fin, SYSDATE) - fecha_inicio) >= 3));


/*21. [M/D] Para cada coche con marca ‘FORD’ que ha sido alquilado alguna vez a través de la agencia
‘A2’ por un viajero registrado antes de 2025, mostrar su matrícula y el nombre del garaje que tiene
asignado. (matricula, nombre_garaje).*/

SELECT c.matricula, g.nombre
FROM coche c, garaje g  -- Listamos las dos tablas separadas por coma
WHERE c.garaje = g.codigo   -- Hacemos la unión manual aquí
  AND c.marca = 'FORD'
  AND c.matricula IN (
                      SELECT d.coche
                      FROM detalle_alquiler d
                      WHERE d.alquiler IN (
                                              SELECT a.alquiler_id
                                              FROM alquiler a
                                              WHERE a.agencia = 'A2'
                                              AND a.viajero IN (
                                                                SELECT v.codigo
                                                                FROM viajero v
                                                                 WHERE v.fecha_registro < TO_DATE('01/01/2025', 'DD/MM/YYYY')
                                                                        )
                                                                  )
                                                              );
   /*22. [M/D] Agencia(s) tal(es) que participa(n) en el alquiler (o alquileres) de mayor coste total. Hay que
resolverlo sin utilizar funciones de agregados. (codigo, zona, coste_total).
*/  

SELECT DISTINCT ag.codigo, ag.zona, al.coste_total
FROM agencia ag, alquiler al
WHERE ag.codigo = al.agencia
  AND al.coste_total >= ALL (
      SELECT coste_total 
      FROM alquiler 
      WHERE coste_total IS NOT NULL
  );     
  
  
/*24. [F] Datos de los coches que tienen el precio de alquiler más bajo (matricula, marca, modelo,
precio_alquiler).
*/  
SELECT matricula, marca, modelo, precio_alquiler
FROM coche
WHERE precio_alquiler = (
    SELECT MIN(precio_alquiler) 
    FROM coche
);


/*3. [F] Media del coste total de los alquileres solicitados, redondeado a dos decimales
(coste_medio_alquileres). */
SELECT ROUND(AVG(coste_total), 2) AS coste_medio_alquileres
FROM alquiler; 

/*25. [F] Para cada garaje, indicar cuántos coches tiene asignados. Ordenado por garaje. (garaje,
cuantos_coches).*/

SELECT garaje, COUNT(*) AS cuantos_coches
FROM coche
GROUP BY garaje
ORDER BY garaje;

/*S2.26. [F] Para cada alquiler, calcular cuántos coches incluye su detalle y el coste medio de los coches que
incluye, redondeado a 2 decimales. Ordenado por el recuento de coches (de más a menos) y por
identificador de alquiler. (alquiler, cuantos_coches, media_coste_coches).*/

SELECT alquiler ,COUNT(coche) AS cuantos_coches, ROUND(AVG(coste_coche),2)
FROM detalle_alquiler 
GROUP BY alquiler
                
ORDER BY  cuantos_coches DESC, 
alquiler ASC;               





/*27. [F] Cuántos alquileres se ha solicitado en cada año y mes. Considerar la fecha de inicio de los
alquileres. Ordenado por año y mes. (anyo, mes, cuantos_alquileres).*/

SELECT 
    EXTRACT(YEAR FROM fecha_inicio) AS anyo, 
    EXTRACT(MONTH FROM fecha_inicio) AS mes, 
    COUNT(*) AS cuantos_alquileres
FROM 
    alquiler
GROUP BY 
    EXTRACT(YEAR FROM fecha_inicio), 
    EXTRACT(MONTH FROM fecha_inicio)
ORDER BY 
    anyo ASC, 
    mes ASC;
    
    
/*28. [F] Obtener cuántos alquileres se ha solicitado cada año a través de cada agencia. Considerar la
fecha de inicio de los alquileres. Ordenado por código de agencia. (agencia, anyo,
cuantos_alquileres).*/

SELECT COUNT(*) AS cuantos_alquileres,
agencia, 
EXTRACT(YEAR FROM fecha_inicio) AS anyo

FROM alquiler 

GROUP BY agencia,
EXTRACT(YEAR FROM fecha_inicio)

ORDER BY agencia ASC ;



/*29. [F/M] Para cada coche cuyo precio de alquiler esté entre 65 y 80 euros, mostrar cuántas veces ha
sido alquilado. No tener en cuenta los coches nunca alquilados. (coche, cuantos_alquileres).*/


SELECT 
    c.matricula,
    COUNT(*) AS cuantos_alquileres
FROM coche c
INNER JOIN detalle_alquiler a
    ON c.matricula = a.coche
WHERE c.precio_alquiler BETWEEN 65 AND 80
GROUP BY c.matricula;

/*30. [F/M] DNI y nombre de cada viajero y cuántos alquileres con coste total inferior a 300 euros ha
solicitado con cada agencia. Ordenado por nombre de viajero y código de agencia. No tener en
cuenta los viajeros sin alquileres. (dni, nombre, agencia, cuantos_alquileres).
*/

SELECT 
    v.dni, 
    v.nombre, 
    a.agencia, 
    COUNT(*) AS cuantos_alquileres
FROM 
    viajero v, 
    alquiler a
WHERE 
    v.codigo = a.viajero      -- Relación entre tablas
    AND a.coste_total < 300   -- Filtro de coste
GROUP BY 
    v.dni, 
    v.nombre, 
    a.agencia
ORDER BY 
    v.nombre ASC, 
    a.agencia ASC;


/*33. [M] Para cada coche, mostrar su matrícula y cuántos viajeros diferentes lo han alquilado. No tener
en cuenta los no alquilados nunca. Ordenado por coche. (coche, viajeros_distintos).
*/

SELECT 
    d.coche, 
    COUNT(DISTINCT a.viajero) AS viajeros_distintos
FROM 
    detalle_alquiler d
JOIN 
    alquiler a ON d.alquiler = a.alquiler_id
GROUP BY 
    d.coche
ORDER BY 
    d.coche ASC;



/*34. [F/M] Mostrar los identificadores de los alquileres que sólo incluyen un coche (alquiler). */

SELECT alquiler
FROM detalle_alquiler
GROUP BY alquiler
HAVING COUNT(coche) = 1;


/*S2.38. [M] Alquileres cuyo viajero se llama 'ABUNDIO' (recuerda que la columna “nombre” contiene también
el apellido) y que incluyen 2 o más coches, ordenado por fecha de inicio. (alquiler_id,
fecha_inicio, coste_total)*/

SELECT a.alquiler_id , a.fecha_inicio, a.coste_total
FROM alquiler a 
            JOIN detalle_alquiler d ON a.alquiler_id= d.alquiler
WHERE viajero IN (SELECT codigo 
                  FROM viajero 
                  WHERE nombre LIKE '%ABUNDIO%')
GROUP BY a.alquiler_id, a.fecha_inicio, a.coste_total
HAVING COUNT(d.coche) >= 2
ORDER BY a.alquiler_id ASC;

/*S2.40. [M] Viajeros que han solicitado el alquiler de algún coche de la marca 'VOLKSWAGEN' más de 2
veces. (codigo, dni, nombre).*/

SELECT v.codigo, v.dni, v.nombre 
FROM viajero v 
              JOIN alquiler a ON v.codigo = a.viajero 
              JOIN detalle_alquiler d ON d.alquiler= a.alquiler_id 
              JOIN coche c ON c.matricula = d.coche 
WHERE c.marca LIKE '%VOLKSWAGEN%'    
GROUP BY v.codigo, v.dni, v.nombre 
HAVING COUNT(d.coche) > 2
ORDER BY v.codigo;



/*S2.42. [M] Viajeros que sólo han solicitado alquileres a través de una única agencia, es decir, que todos
sus alquileres corresponden a la misma agencia. Ordenado por código de viajero. (codigo,
nombre, telefono).
*/


SELECT v.codigo, v.nombre, v.telefono 
FROM viajero v 
             JOIN alquiler a ON a.viajero = v.codigo 
GROUP BY  v.codigo, v.nombre, v.telefono
HAVING COUNT (DISTINCT a.agencia )= 1
ORDER BY v.codigo;



/*S2.44. [M] Obtener la matrícula de cada coche alquilado 3 o más veces mediante la misma agencia,
incluyendo el código de tal agencia y la cuenta de los alquileres. (coche, agencia,
cuantos_alquileres). */

SELECT d.coche, a.agencia , COUNT(*) AS cuantos_alquileres 
FROM  detalle_alquiler d 
                      JOIN alquiler a ON d.alquiler = a.alquiler_id 
                      
GROUP BY d.coche, a.agencia 

HAVING COUNT (*)>= 3 
ORDER BY a.agencia, d.coche ASC;



/*S2.45. [M/D] Para cada alquiler realizado a través de la agencia de la zona 'LA FLOTA', que ha sido
solicitado por un viajero que participa en más de 3 alquileres, y que incluya más de 1 coche,
comprobar que el coste total está bien calculado. (alquiler_id, coste_total,
calculo_coste_total).
*/


SELECT a.alquiler_id, a.coste_total, COUNT(coste_total) AS calculo_coste_total
FROM alquiler a 
               JOIN detalle_alquiler d ON d.alquiler = a.alquiler_id
               JOIN agencia g ON a.agencia = g.codigo 
WHERE g.zona =  'LA FLOTA'              
GROUP BY a.alquiler_id, a.coste_total
HAVING COUNT(a.viajero) >= 3 
ORDER BY a.alquiler_id;



/*46. [M] Mostrar cuántos alquileres ha solicitado cada viajero. Deben aparecer todos los viajeros, de
forma que para aquél que no ha alquilado nada se muestre un 0. Recuerda que COUNT(*) nunca
devuelve NULL. Ordenado por dni del viajero. (dni, codigo, nombre, cuantos_alquileres)*/


SELECT 
    v.dni, 
    v.codigo, 
    v.nombre, 
    COUNT(a.alquiler_id) AS cuantos_alquileres
FROM 
    viajero v
LEFT JOIN 
    alquiler a ON v.codigo = a.viajero
GROUP BY 
    v.dni, 
    v.codigo, 
    v.nombre
ORDER BY 
    v.dni;


/*S2.47. [M] Para cada coche, indicar cuántas veces ha sido alquilado, mostrando un 0 para aquellos coches
que nunca lo han sido. Recuerda que COUNT(*) nunca devuelve un NULL. Ordenado por la columna
calculada (matricula, marca, modelo, cuantos_alquileres). */

SELECT 
    c.matricula, 
    c.marca, 
    NVL(resumen.total, 0) AS cuantos_alquileres
FROM 
    coches c
LEFT JOIN (
    SELECT coche, COUNT(*) AS total 
    FROM detalle_alquiler 
    GROUP BY coche
) resumen ON c.matricula = resumen.coche;
 
 /*S2.48. [M] Mostrar cuántos alquileres se han realizado de los coches de cada garaje. En el resultado deben
aparecer todos los garajes, mostrando un 0 para aquellos garajes sin coches asignados o cuyos
coches no han sido alquilados. Recuerda que COUNT(*) nunca devuelve un NULL. (codigo_garaje,
cuantos_alquileres).*/

SELECT g.codigo, COUNT(d.alquiler) AS cuantos_alquileres  
FROM garaje g 
          LEFT JOIN coche c  ON g.codigo = c.garaje 
          LEFT JOIN detalle_alquiler d ON d.coche = c.matricula 
GROUP BY g.codigo 
ORDER BY g.codigo;


/*S2.49. [M] Obtener cuántos alquileres ha realizado cada viajero a través de cada agencia. Deben aparecer
todos los viajeros y todas las agencias. Si un viajero no ha solicitado alquileres mediante cierta
agencia, se debe mostrar el texto 'NINGUNA' en la columna correspondiente a la agencia y un 0 en
la correspondiente a la cuenta de alquileres. Recuerda que COUNT(*) nunca devuelve NULL. Ordenado
por viajero y agencia. (codigo_viajero, codigo_agencia, cuantos_alquileres).*/



SELECT   v.codigo  , COALESCE (a.codigo,'NINGUNA' ), COUNT(q.viajero) AS cuantos_alquileres 
FROM viajero v 
               LEFT JOIN alquiler q ON q.viajero = v.codigo 
                FULL JOIN agencia a ON a.codigo   = q.agencia 
               
GROUP BY v.codigo , a.codigo 
ORDER BY v.codigo , a.codigo ;



/*50. [M/D] [Ampliación de la S2.31] Para cada coche, mostrar cuántas veces ha sido alquilado por el
mismo viajero, mostrando el código y nombre del viajero. En el resultado deben aparecer todos los
coches. Para aquellos coches sin alquileres se debe mostrar el texto '---' en el código del viajero, el
texto '***' en la del nombre y un cero en la cuenta de alquileres. Recuerda que COUNT(*) nunca
devuelve NULL. Ordenado por matricula. (matricula, codigo_viajero, nombre_viajero,
cuantos_alquileres).*/


SELECT C.matricula,COALESCE ( V.codigo,'---' ) , COALESCE (V.nombre, '***'  ), COUNT(A.viajero) AS cuantos_alquileres 
FROM coche  C
              LEFT JOIN detalle_alquiler D ON D.coche = C.matricula 
              LEFT JOIN alquiler A ON A.alquiler_id = D.alquiler 
              LEFT JOIN viajero V ON A.viajero = V.codigo 
GROUP BY C.matricula , V.codigo, V.nombre 
ORDER BY C.matricula ;











    