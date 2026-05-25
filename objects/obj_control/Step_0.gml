// ============================================================
// obj_control — Step
// ============================================================

var jugActual = JugadorActual();

// ---------- FASE: INPUT ----------
if (global.faseJuego == "input") {

    if (!jugActual.esBot) {
        inputActivo = true;

        // Backspace
        if (keyboard_check_pressed(vk_backspace)) {
            if (string_length(inputEcuacion) > 0)
                inputEcuacion = string_copy(inputEcuacion, 1, string_length(inputEcuacion) - 1);
        }
        // Enter confirma
        if (keyboard_check_pressed(vk_enter)) {
            if (string_pos("=", inputEcuacion) > 0) {
                jugActual.ecuacion = inputEcuacion;
                global.jugadores[global.turnoActual] = jugActual;
                _IniciarDisparo();
            } else {
                mensajeUI = "La ecuación debe tener el formato  y=...";
            }
        }
        // Cualquier carácter imprimible — teclado completo sin filtro
        var ch = keyboard_lastchar;
        if (ch != "" && ch != chr(13) && ch != chr(8)) {
            keyboard_lastchar = "";
            inputEcuacion += ch;
        }

    } else {
        // BOT
        inputActivo = false;
        timerBot++;
        if (timerBot >= 80) {
            timerBot = 0;
            var ec = GenerarEcuacionBot(global.turnoActual);
            jugActual.ecuacion = ec;
            global.jugadores[global.turnoActual] = jugActual;
            mensajeUI    = jugActual.nombre + " dispara: " + ec;
            timerMensaje = 100;
            _IniciarDisparo();
        }
    }

// ---------- FASE: DISPARANDO ----------
} else if (global.faseJuego == "disparando") {

    // Avanzar 1 unidad en X por frame — velocidad constante
    contadorX += velocidadX;
    contadorY  = LeerEcuacion(jugActual.ecuacion, contadorX);

    // Posición en pantalla: origen = posición del jugador que disparó
    var origenX = global.jugadores[global.turnoActual].posX;
    var origenY = global.jugadores[global.turnoActual].posY;
    var px = origenX + contadorX;
    var py = origenY - contadorY;

    // Guardar punto en el array de traza para línea continua
    array_push(trazaPuntos, { x: px, y: py });

    // Dirección del sprite
    var dy_delta = contadorY - LeerEcuacion(jugActual.ecuacion, contadorX - velocidadX);
    if (velocidadX > 0) {
        if (dy_delta >  1) jugActual.spriteDir = "arriba_der";
        else if (dy_delta < -1) jugActual.spriteDir = "abajo_der";
        else jugActual.spriteDir = "derecha";
    } else {
        if (dy_delta >  1) jugActual.spriteDir = "arriba_izq";
        else if (dy_delta < -1) jugActual.spriteDir = "abajo_izq";
        else jugActual.spriteDir = "izquierda";
    }
    global.jugadores[global.turnoActual] = jugActual;

    // Impacto con algún jugador
    var impactado = VerificarImpacto(px, py, global.turnoActual);
    if (impactado >= 0) {
        global.jugadores[impactado].vida -= 34;
        if (global.jugadores[impactado].vida <= 0) {
            global.jugadores[impactado].vida = 0;
            global.jugadores[impactado].vivo = false;
        }
        mensajeUI    = jugActual.nombre + " golpeó a " + global.jugadores[impactado].nombre + "!";
        timerMensaje = 140;
        global.faseJuego = "resultado";
        _VerificarFinPartida();
    }

    // Salir de pantalla
    if (px < -20 || px > room_width + 20 || py < -20 || py > room_height + 20) {
        mensajeUI    = jugActual.nombre + " falló el tiro";
        timerMensaje = 90;
        global.faseJuego = "resultado";
    }

// ---------- FASE: RESULTADO ----------
} else if (global.faseJuego == "resultado") {

    timerMensaje--;
    if (timerMensaje <= 0) {
        // Limpiar traza del turno anterior
        trazaPuntos = [];
        AvanzarTurno();
        jugActual    = JugadorActual();
        puntoOrigenX = jugActual.posX;
        puntoOrigenY = jugActual.posY;
        inputEcuacion = "";
        timerBot      = 0;
        mensajeUI = (!jugActual.esBot)
            ? global.nombreJugador + " — escribe tu ecuación y presiona Enter"
            : jugActual.nombre + " está calculando...";
    }
}

if (global.faseJuego != "resultado" && timerMensaje > 0)
    timerMensaje--;

// ============================================================
// FUNCIONES AUXILIARES
// ============================================================

function _IniciarDisparo() {
    var jug = global.jugadores[global.turnoActual];

    // Dirección: hacia donde esté el objetivo
    var targetX = global.jugadores[0].posX;
    if (global.turnoActual == 0) {
        var sx = 0; var cnt = 0;
        for (var di = 1; di < 5; di++) {
            if (global.jugadores[di].vivo) { sx += global.jugadores[di].posX; cnt++; }
        }
        targetX = (cnt > 0) ? sx / cnt : room_width / 2;
    }
    velocidadX = (targetX > jug.posX) ? 1 : -1;

    // contadorX empieza en 0 — el proyectil sale exactamente del jugador
    contadorX = 0;
    contadorY = 0;

    trazaPuntos = [];
    // Primer punto = posición del jugador
    array_push(trazaPuntos, { x: jug.posX, y: jug.posY });

    global.faseJuego = "disparando";
    inputEcuacion    = "";
    inputActivo      = false;
}

function _VerificarFinPartida() {
    if (!global.jugadores[0].vivo) {
        global.resultadoJuego = "derrota";
        alarm[0] = 150;
        return;
    }
    var bv = 0;
    for (var vi = 1; vi < 5; vi++)
        if (global.jugadores[vi].vivo) bv++;
    if (bv == 0) {
        global.resultadoJuego = "victoria";
        alarm[0] = 150;
    }
}
