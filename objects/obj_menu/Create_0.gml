// ============================================================
// obj_menu — Create
// ============================================================

// Nombre del jugador
nombreJugador    = "";
inputActivo      = true;
maxNombre        = 12;

// Dificultad seleccionada: 0=Fácil, 1=Normal, 2=Difícil
dificultad       = 1;

// Botones de dificultad (se calculan en Draw)
btnW  = 120;
btnH  = 36;
btnY  = room_height / 2 + 40;

btn0X = room_width / 2 - 190;  // Fácil
btn1X = room_width / 2 - 60;   // Normal
btn2X = room_width / 2 + 70;   // Difícil

// Botón jugar
btnJugarX = room_width  / 2 - 80;
btnJugarY = room_height / 2 + 110;
btnJugarW = 160;
btnJugarH = 44;

// Guardar dificultad globalmente para usarla en el juego
global.dificultad    = 1;
global.nombreJugador = "Jugador";
