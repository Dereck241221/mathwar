// ============================================================
// obj_control — Create
// ============================================================

randomize();
repeat (irandom(20)) { }

// Defaults por si se entra directo sin pasar por el menú
if (!variable_global_exists("nombreJugador"))  global.nombreJugador  = "Jugador";
if (!variable_global_exists("dificultad"))     global.dificultad     = 1;
if (!variable_global_exists("resultadoJuego")) global.resultadoJuego = "";

// Plano cartesiano
mitadHorizontal = room_width  / 2;
mitadVertical   = room_height / 2;

InicializarJugadores();

// Aplicar dificultad a precisión de bots
var multDif = 1.0;
if (global.dificultad == 0) multDif = 0.55;
if (global.dificultad == 2) multDif = 1.45;
for (var di = 1; di < 5; di++) {
    var p = global.jugadores[di].precision * multDif;
    global.jugadores[di].precision = clamp(p, 0.1, 0.92);
}

// Proyectil — avanza 1px en X por frame, igual que Graphwar
velocidadX = 1;
contadorX  = 0;
contadorY  = 0;

// Traza: array de puntos {x, y} para dibujar línea continua
trazaPuntos = [];

// Input
inputEcuacion = "";
inputActivo   = false;
mensajeUI     = global.nombreJugador + " — escribe tu ecuación y presiona Enter";
timerMensaje  = 0;
timerBot      = 0;

// Inicializar origen desde el jugador actual
puntoOrigenX = global.jugadores[0].posX;
puntoOrigenY = global.jugadores[0].posY;
