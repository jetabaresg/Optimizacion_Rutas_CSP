include "alldifferent.mzn";

int: n_clientes = 8;
int: n_camiones = 5;

set of int: NODOS = 1..n_clientes+1; % 1 = Depósito
set of int: CLIENTES = 2..n_clientes+1;
set of int: CAMIONES = 1..n_camiones;

%CLIENTES: 

array[NODOS] of int: demanda = [0,100,200,300,250,500,100,150,100]; % Peso demanda de cada cliente kg
array[NODOS] of int: tiempo_servicio = [0,30,120,120,150,90,90,50,60]; % Tiempo de descarga en cada cliente (en minutos)

% Hora de inicio y fin permitida (minutos ,debe ser desde las 7 hasta las 15 horas de o a 480)
int: min_inicio=0;
int: min_fin=480;

array[NODOS] of int: ventana_inicio = [min_inicio,60,0,120,150,150,120,180,90];
array[NODOS] of int: ventana_fin = [min_fin,360,420,480,480,480,420,360,330];

%CAMIONES:

array[CAMIONES] of int: capacidad =[500,800,200,300,200] ;
%debe ser desde las 7 hasta las 15 horas
array[CAMIONES] of int: hora_salida = [60,0,120,0,50];
array[CAMIONES] of int: hora_llegada =[360,480,450,420,480];

%Variables de decision:

array[CLIENTES] of var CAMIONES: camion_cliente;         % Qué camión atiende a cada cliente , camion_cliente[3] = 2  El Cliente 3 visitado por  Camion 2
array[CLIENTES] of var 1..n_clientes: orden_cliente;     % Orden de parada en la ruta del camión ,orden_cliente[3] = 1 y orden_cliente[5] = 2 Camión va primero al Cliente 3
array[CLIENTES] of var 0..1000: tiempo_llegada;          % Minuto de llegada al cliente ,tiempo_llegada[3] = 75 Camión 3 llega en el minuto 75
array[CAMIONES] of var 0..10000: distancia_camion;       % Recorrido total por camión
var 0..50000: distancia_total;                          % Recorrido total de la flota

%Matriz Distancias 

array[NODOS, NODOS] of int: distancia = [|
% Dep  C1   C2   C3   C4   C5   C6   C7   C8
   0,  20,  40,  30,  50,  60,  20,  40,  30 | % Depósito (0)
  30,   0,  20,  10,  40,  50,  30,  20,  40 | % C1
  50,  30,   0,  20,  30,  40,  50,  60,  20 | % C2
  40,  20,  30,   0,  20,  30,  40,  50,  30 | % C3
  60,  40,  20,  30,   0,  20,  30,  40,  50 | % C4
  70,  50,  40,  20,  30,   0,  20,  30,  40 | % C5
  30,  40,  60,  50,  40,  30,   0,  20,  30 | % C6
  50,  30,  50,  60,  30,  20,  30,   0,  20 | % C7
  40,  50,  30,  40,  60,  50,  20,  30,   0 % C8
  |];

%RESTRICCIONES:

% 1. Capacidad máxima de carga por camión
constraint forall(k in CAMIONES)(
    sum(c in CLIENTES where camion_cliente[c] == k)(demanda[c]) <= capacidad[k]
);

% 2. Cumplimiento de Ventanas Horarias del cliente
constraint forall(c in CLIENTES)(
    tiempo_llegada[c] >= ventana_inicio[c] 
    /\ 
    tiempo_llegada[c] + tiempo_servicio[c] <= ventana_fin[c]
);

% 3. Unicidad de turnos/orden para clientes en el mismo camión
constraint forall(c1, c2 in CLIENTES where c1 < c2 /\ camion_cliente[c1] == camion_cliente[c2])(
    orden_cliente[c1] != orden_cliente[c2]
);

% 4. Hora de salida del Depósito para el primer cliente de la ruta (orden_cliente = 1)
constraint forall(c in CLIENTES)(
    if orden_cliente[c] == 1 then
        tiempo_llegada[c] >= hora_salida[camion_cliente[c]] + distancia[1, c]
    endif
);

% 5. Tiempos de viaje entre clientes consecutivos del mismo camión
constraint forall(c1, c2 in CLIENTES where c1 != c2 /\ camion_cliente[c1] == camion_cliente[c2])(
    if orden_cliente[c2] == orden_cliente[c1] + 1 then
        tiempo_llegada[c2] >= tiempo_llegada[c1] + tiempo_servicio[c1] + distancia[c1, c2]
    endif
);

% 6. Hora máxima de regreso obligatoria al Depósito
constraint forall(c in CLIENTES)(
    tiempo_llegada[c] + tiempo_servicio[c] + distancia[c, 1] <= hora_llegada[camion_cliente[c]]
);

% 7. Evita huecos en el orden (Garantiza que toda ruta empiece en 1)
constraint forall(c in CLIENTES)(
    orden_cliente[c] == 1 
    \/ 
    exists(prev in CLIENTES)(camion_cliente[prev] == camion_cliente[c] /\ orden_cliente[prev] == orden_cliente[c] - 1)
);

% 8. Cálculo del recorrido acumulado por camión y distancia global
constraint forall(k in CAMIONES)(
    distancia_camion[k] = 
        sum(c in CLIENTES where camion_cliente[c] == k /\ orden_cliente[c] == 1)(distancia[1, c])
        +
        sum(c1, c2 in CLIENTES where camion_cliente[c1] == k /\ camion_cliente[c2] == k /\ orden_cliente[c2] == orden_cliente[c1] + 1)(distancia[c1, c2])
        +
        sum(c in CLIENTES where camion_cliente[c] == k /\ 
            forall(other in CLIENTES where camion_cliente[other] == k)(orden_cliente[c] >= orden_cliente[other]))(distancia[c, 1])
);

% b: Pedidos refrigerados (Clientes 1, 2 y 3 en Camiones 3, 4 o 5) indice +1 por la bodega
constraint forall(c in {2, 3, 4})(camion_cliente[c] in {3, 4, 5});

%c: Restricciones de acceso y tamaño
constraint camion_cliente[2] != 5;       % Cliente1 no en Camión5
constraint camion_cliente[3] != 3;       % Cliente2 no en Camión3
constraint camion_cliente[7] in {1, 2};  % Cliente6 obligatoriamente en Camión1 o Camión2

%d:camion1 y 2 antiguos , minimizar distancia : 
var int: dist_camiones_antiguos = distancia_camion[1] + distancia_camion[2];

constraint distancia_total = sum(k in CAMIONES)(distancia_camion[k]);



% SOLUCION:

%solve minimize distancia_total;
solve minimize dist_camiones_antiguos;

output [
  "Distancia recorrida por camiones Camión1 + Camión2: ", show(dist_camiones_antiguos), "\n",
  "Distancia total recorrida: ", show(distancia_total), "\n",
  "Rutas (Cliente0 es el depósito):\n"
] ++ [
  "Camión" ++ show(k) ++ " [capacidad=" ++ show(capacidad[k]) ++ 
  ", ventana de jornada=[" ++ show(hora_salida[k]) ++ ", " ++ show(hora_llegada[k]) ++ 
  "], distancia recorrida=" ++ show(distancia_camion[k]) ++ "]:\n" ++
  concat([
    " Cliente" ++ show(c - 1) ++ " [peso=" ++ show(demanda[c]) ++ "] a las " ++ show(tiempo_llegada[c]) ++ "\n"
    | o in 1..n_clientes, c in CLIENTES 
    where fix(camion_cliente[c]) == k /\ fix(orden_cliente[c]) == o
  ]) ++
  concat([
    " Cliente0 [peso=0] a las " ++ show(tiempo_llegada[c] + tiempo_servicio[c] + distancia[c, 1]) ++ "\n"
    | c in CLIENTES 
    where fix(camion_cliente[c]) == k /\ 
          forall(other in CLIENTES where fix(camion_cliente[other]) == k)(fix(orden_cliente[c]) >= fix(orden_cliente[other]))
  ])
  | k in CAMIONES
];