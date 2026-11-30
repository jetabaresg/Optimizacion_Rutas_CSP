int: n_clientes = 8;
int: n_camiones = 5;

set of int: CLIENTES = 1..n_clientes+1;
set of int: CAMIONES = 1..n_camiones;

%CLIENTES: 
% Peso demanda de cada cliente kg
array[CLIENTES] of int: demanda = [0,100,200,300,250,500,100,150,100];
% Tiempo de descarga en cada cliente (en minutos)
array[CLIENTES] of int: tiempo_servicio = [0,30,120,120,150,90,90,50,60];
% Hora de inicio y fin permitida (minutos ,debe ser desde las 7 hasta las 15 horas de o a 480)
int: min_inicio=0;
int: min_fin=480;
array[CLIENTES] of int: ventana_inicio = [min_inicio,60,0,120,150,150,120,180,90];
array[CLIENTES] of int: ventana_fin = [min_fin,360,420,480,480,480,420,360,330];
%la ventana_fin debe ser restada por el tiempo del servicio
constraint forall(i in CLIENTES)(
    ventana_fin[i] = ventana_fin[i] - tiempo_servicio[i]
);

%CAMiONES:
array[CAMIONES] of int: capacidad =[500,800,200,300,200] ;
%debe ser desde las 7 hasta las 15 horas
array[CAMIONES] of int: hora_salida = [60,0,120,0,50];
array[CAMIONES] of int: hora_llegada =[360,480,450,420,480];

% Asignación de vehículos a clientes
% camion_cliente[3] = 2  El Cliente 3 visitado por  Camion 2
array[CLIENTES] of var CAMIONES: camion_cliente;

% Secuencia u orden de parada dentro de la ruta del camión
% orden_cliente[3] = 1 y orden_cliente[5] = 2 Camión va primero al Cliente 3 y segundo al Cliente 5
array[CLIENTES] of var 1..n_clientes: orden_cliente;

% llegada del camión a la puerta del cliente
% tiempo_llegada[3] = 75 Camión 3 llega en el minuto 75
array[CAMIONES] of var 0..1000: tiempo_llegada;

% Distancia o tiempo acumulado recorrido por cada camión individual
% distancia_camion[2] = 140 El Camión 2 recorre un total de 140 km/minutos 
array[CAMIONES] of var 0..10000: distancia_camion;

% Suma global del recorrido de toda la flota de camiones (Variable a minimizar)
% distancia_total = 520 -> La suma de lo que recorren los 5 camiones da 520
var 0..50000: distancia_total;

% Matriz 9x9 de distancias. El primer elemento representa al depósito. Luego vienen los 8 clientes
% La matriz no es simética
% Las filas representan el origen: Depósito, Cliente1, Cliente2, Cliente3...
% Las columnas representan el destino: Depósito, Cliente1, Cliente2, Cliente3...
array[CLIENTES,CLIENTES] of int: distancia =
[|    0, 20, 40, 30, 50, 60, 20, 40, 30
   | 30,  0, 20, 10, 40, 50, 30, 20, 40
   | 50, 30,  0, 20, 30, 40, 50, 60, 20
   | 40, 20, 30,  0, 20, 30, 40, 50, 30
   | 60, 40, 20, 30,  0, 20, 30, 40, 50
   | 70, 50, 40, 20, 30,  0, 20, 30, 40
   | 30, 40, 60, 50, 40, 30,  0, 20, 30
   | 50, 30, 50, 60, 30, 20, 30,  0, 20
   | 40, 50, 30, 40, 60, 50, 20, 30,  0 |];

%RESTRICCIONES:





