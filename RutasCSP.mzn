int: n_clientes = 8;
int: n_camiones = 5;
int: n_nodos = n_clientes + 1;

set of int CLIENTES = 1..n_clientes;
set of int CAMIONES = 1..n_camiones;
set of int NODOS = 1..n_nodos;

%CLIENTES: 

% Peso demanda de cada cliente kg
array[CLIENTES] of int: demanda = ;

% Tiempo de descarga en cada cliente (en minutos)
array[CLIENTES] of int: tiempo_servicio = [4, 5];

% Ventana horaria de inicio permitida (minutos desde las 7:00h)
array[CLIENTES] of int: ventana_inicio = ;

% Ventana horaria de fin límite (minutos desde las 7:00h)
array[CLIENTES] of int: ventana_fin = ;























% Asignación de vehículos a clientes
% camion_cliente[3] = 2  El Cliente 3 visitado por  Camion 2
array[CLIENTES] of var CAMIONES: camion_cliente;

% Secuencia u orden de parada dentro de la ruta del camión
% orden_cliente[3] = 1 y orden_cliente[5] = 2 Camión va primero al Cliente 3 y segundo al Cliente 5
array[CLIENTES] of var 1..num_clientes: orden_cliente;

% llegada del camión a la puerta del cliente
% tiempo_llegada[3] = 75 Camión aparca en el Cliente 3 en el minuto 75 de la jornada
array[CLIENTES] of var 0..1000: tiempo_llegada;

% Distancia o tiempo acumulado recorrido por cada camión individual
% distancia_camion[2] = 140 -> El Camión 2 recorre un total de 140 km/minutos en su ruta
array[CAMIONES] of var 0..10000: distancia_camion;

% Suma global del recorrido de toda la flota de camiones (Variable a minimizar)
% distancia_total = 520 -> La suma de lo que recorren los 5 camiones da 520
var 0..50000: distancia_total;