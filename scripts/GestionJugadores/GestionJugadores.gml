/// =============================================================
/// GESTIÓN DE JUGADORES, TURNOS Y BOTS
/// =============================================================

function InicializarJugadores() {
    global.turnoActual      = 0;
    global.faseJuego        = "input";
    global.hayImpacto       = false;
    global.jugadorImpactado = -1;

    var colores = [c_aqua, c_red, c_yellow, c_orange, c_fuchsia];
    var nombres = [global.nombreJugador, "Bot-Alpha", "Bot-Beta", "Bot-Gamma", "Bot-Delta"];

    var margen = 60;
    var celdaW = (room_width  - margen * 2) / 3;
    var celdaH = (room_height - margen * 2) / 3;

    var celdas = [0,1,2,3,4,5,6,7,8];
    for (var si = 8; si > 0; si--) {
        var sj   = irandom(si);
        var stmp = celdas[si]; celdas[si] = celdas[sj]; celdas[sj] = stmp;
    }

    var posX = array_create(5);
    var posY = array_create(5);

    posX[0] = margen + random_range(0, room_width - margen * 2);
    posY[0] = room_height - 70 - margen;

    var idxBot = 0;
    for (var idx = 0; idx < 9 && idxBot < 4; idx++) {
        var col = celdas[idx] mod 3;
        var fil = celdas[idx] div 3;
        if (fil >= 2) continue;
        var bx = margen + col * celdaW + random_range(10, celdaW - 10);
        var by = margen + fil * celdaH + random_range(10, celdaH - 10);
        if (point_distance(bx, by, posX[0], posY[0]) < 150)
            by = margen + random_range(10, celdaH - 10);
        posX[idxBot + 1] = bx;
        posY[idxBot + 1] = by;
        idxBot++;
    }

    global.jugadores = [];
    for (var i = 0; i < 5; i++) {
        var jug = {
            nombre      : nombres[i],
            esBot       : (i != 0),
            // precision: probabilidad de que el bot apunte bien (0.0-1.0)
            precision   : 0,
            // tipoFuncion: 0=lineal, 1=cuadrática, 2=cúbica, 3=sqrt/abs, 4=mixta
            tipoFuncion : 0,
            vida        : 100,
            posX        : posX[i],
            posY        : posY[i],
            ecuacion    : "y=0",
            color       : colores[i],
            vivo        : true,
            spriteDir   : "derecha",
            spriteFrame : 0,
            minSpriteFrame: 0,
            maxSpriteFrame: 0,
            spriteIndex: spr_enemigo,
            spriteSpeed: 0.25
        };

        if (jug.esBot) {
            switch (i) {
                case 1: jug.precision = 0.50; jug.tipoFuncion = 0; break; // lineal
                case 2: jug.precision = 0.40; jug.tipoFuncion = 1; break; // cuadrática
                case 3: jug.precision = 0.60; jug.tipoFuncion = 2; break; // cúbica
                case 4: jug.precision = 0.35; jug.tipoFuncion = 3; break; // sqrt/abs
            }
            jug.maxSpriteFrame = 39;
        } else {
            jug.spriteIndex = spr_jugador;
            jug.maxSpriteFrame = 3;
            jug.spriteSpeed = 0.15;
        }

        global.jugadores[i] = jug;
    }
}

function JugadorActual() {
    return global.jugadores[global.turnoActual];
}

function AvanzarTurno() {
    var intentos = 0;
    do {
        global.turnoActual = (global.turnoActual + 1) mod 5;
        intentos++;
    } until (global.jugadores[global.turnoActual].vivo || intentos >= 5);
    global.faseJuego  = "input";
    global.hayImpacto = false;
}

function ContarVivos() {
    var v = 0;
    for (var i = 0; i < 5; i++)
        if (global.jugadores[i].vivo) v++;
    return v;
}

// =============================================================
// BOTS — toda la matemática en coordenadas cartesianas
// donde (0,0) es el centro del room
// =============================================================

function _CX(px) { return px - room_width  / 2; }
function _CY(py) { return -(py - room_height / 2); }
function _Rd(v, d) { return round(v * power(10, d)) / power(10, d); }

function GenerarEcuacionBot(idxBot) {
    var bot  = global.jugadores[idxBot];
    var prec = bot.precision;
    var tipo = bot.tipoFuncion;

    // Siempre apuntar al jugador humano
    var idxObj = 0;
    if (!global.jugadores[0].vivo) {
        for (var ei = 1; ei < 5; ei++) {
            if (ei != idxBot && global.jugadores[ei].vivo) { idxObj = ei; break; }
        }
    }

    var obj = global.jugadores[idxObj];

    // Posiciones en cartesianas
    var ox = _CX(bot.posX);
    var oy = _CY(bot.posY);
    var tx = _CX(obj.posX);
    var ty = _CY(obj.posY);

    if (random(1) < prec) {
        return _EcuacionApuntada(tipo, ox, oy, tx, ty, 1 - prec);
    } else {
        return _EcuacionAleatoria(tipo);
    }
}

function _EcuacionApuntada(tipo, ox, oy, tx, ty, ruido) {
    var dx = tx - ox;
    var dy = ty - oy;

    // tipo mixto: elegir uno al azar
    if (tipo == 4) tipo = irandom(3);

    switch (tipo) {

        case 0: { // LINEAL: y = m*x + b
            var m = (dx != 0) ? dy / dx : (dy > 0 ? 99 : -99);
            m += random_range(-ruido * 2, ruido * 2);
            m = _Rd(m, 2);
            var b = oy - m * ox;
            b += random_range(-ruido * 20, ruido * 20);
            b = _Rd(b, 1);
            if (b == 0) return "y=" + string(m) + "*x";
            return "y=" + string(m) + "*x" + (b > 0 ? "+" : "") + string(b);
        }

        case 1: { // CUADRÁTICA: y = a*x^2 + b*x + c
            // Calcular 'a' para que la parábola pase por (ox,oy) y (tx,ty)
            var denom = tx * tx - ox * ox;
            var a = 0;
            if (abs(denom) > 0.001)
                a = (ty - oy - ((ox != tx) ? (dy/dx)*(tx-ox) : 0)) / denom;
            if (a == 0) a = 0.005;
            a += random_range(-ruido * abs(a) * 3, ruido * abs(a) * 3);
            a = _Rd(a, 4);
            var blin = (dx != 0) ? (dy - a*(tx*tx - ox*ox)) / dx : 0;
            blin = _Rd(blin, 3);
            var c = _Rd(oy - a*ox*ox - blin*ox, 1);
            var s = "y=" + string(a) + "*x^2";
            if (blin != 0) s += (blin > 0 ? "+" : "") + string(blin) + "*x";
            if (c != 0)    s += (c > 0 ? "+" : "") + string(c);
            return s;
        }

        case 2: { // CÚBICA: y = a*x^3 + c
            var a = 0;
            if (tx != 0) a = (ty - oy) / (tx*tx*tx - ox*ox*ox + 0.001);
            if (a == 0) a = 0.0001;
            a += random_range(-ruido * abs(a) * 3, ruido * abs(a) * 3);
            a = _Rd(a, 6);
            var c = _Rd(oy - a*ox*ox*ox, 1);
            var s = "y=" + string(a) + "*x^3";
            if (c != 0) s += (c > 0 ? "+" : "") + string(c);
            return s;
        }

        case 3: { // SQRT / ABS alternando
            if (irandom(1) == 0) {
                // y = a*sqrt(|x|) + c  — siempre definida
                var a = (dx != 0) ? dy / sqrt(abs(tx) + 0.001) : 1;
                a += random_range(-ruido * abs(a), ruido * abs(a));
                a = _Rd(a, 2);
                var c = _Rd(oy - a * sqrt(abs(ox) + 0.001), 1);
                var s = "y=" + string(a) + "*sqrt(abs(x))";
                if (c != 0) s += (c > 0 ? "+" : "") + string(c);
                return s;
            } else {
                // y = a*abs(x) + b
                var a = (dx != 0) ? dy / abs(tx - ox) : 1;
                a += random_range(-ruido * abs(a), ruido * abs(a));
                a = _Rd(a, 2);
                var b = _Rd(oy - a * abs(ox), 1);
                var s = "y=" + string(a) + "*abs(x)";
                if (b != 0) s += (b > 0 ? "+" : "") + string(b);
                return s;
            }
        }
    }

    return "y=0";
}

function _EcuacionAleatoria(tipo) {
    if (tipo == 4) tipo = irandom(3);
    switch (tipo) {
        case 0: {
            var m = _Rd(random_range(-4, 4), 2);
            var b = _Rd(random_range(-80, 80), 1);
            if (b == 0) return "y=" + string(m) + "*x";
            return "y=" + string(m) + "*x" + (b > 0 ? "+" : "") + string(b);
        }
        case 1: {
            var a = _Rd(choose(1,-1) * random_range(0.005, 0.05), 4);
            var b = _Rd(random_range(-2, 2), 2);
            var c = _Rd(random_range(-60, 60), 1);
            var s = "y=" + string(a) + "*x^2";
            if (b != 0) s += (b > 0 ? "+" : "") + string(b) + "*x";
            if (c != 0) s += (c > 0 ? "+" : "") + string(c);
            return s;
        }
        case 2: {
            var a = _Rd(choose(1,-1) * random_range(0.00005, 0.001), 6);
            var c = _Rd(random_range(-60, 60), 1);
            var s = "y=" + string(a) + "*x^3";
            if (c != 0) s += (c > 0 ? "+" : "") + string(c);
            return s;
        }
        case 3: {
            var a = _Rd(choose(1,-1) * random_range(0.5, 4), 2);
            var b = _Rd(random_range(-60, 60), 1);
            if (irandom(1) == 0) {
                var s = "y=" + string(a) + "*sqrt(abs(x))";
                if (b != 0) s += (b > 0 ? "+" : "") + string(b);
                return s;
            } else {
                var s = "y=" + string(a) + "*abs(x)";
                if (b != 0) s += (b > 0 ? "+" : "") + string(b);
                return s;
            }
        }
    }
    return "y=0";
}

// =============================================================
// IMPACTO
// =============================================================

function VerificarImpacto(proyectilX, proyectilY, idxDisparador) {
    var radio = 20;
    for (var i = 0; i < 5; i++) {
        if (i == idxDisparador) continue;
        if (!global.jugadores[i].vivo) continue;
        if (point_distance(proyectilX, proyectilY, global.jugadores[i].posX, global.jugadores[i].posY) <= radio)
            return i;
    }
    return -1;
}
