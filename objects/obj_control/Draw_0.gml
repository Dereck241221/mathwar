// ============================================================
// obj_control — Draw
// ============================================================

// ----------------------------------------------------------
// FONDO DEL JUEGO
// Reemplaza el draw_rectangle por esto cuando el sprite esté listo:
// draw_sprite_stretched(background, 0, 0, 0, room_width, room_height);
draw_set_color(make_color_rgb(15, 15, 30));
draw_rectangle(0, 0, room_width, room_height, false);
// ----------------------------------------------------------

// Plano cartesiano
draw_set_color(make_color_rgb(50, 50, 70));
draw_line(0, mitadVertical, room_width, mitadVertical);
draw_line(mitadHorizontal, 0, mitadHorizontal, room_height);

// ============================================================
// TRAZA CONTINUA — dibuja la línea del disparo en curso
// ============================================================
if (array_length(trazaPuntos) >= 2) {
    var jugActual = JugadorActual();
    draw_set_color(jugActual.color);
    for (var tp = 1; tp < array_length(trazaPuntos); tp++) {
        var p0 = trazaPuntos[tp - 1];
        var p1 = trazaPuntos[tp];
        draw_line(p0.x, p0.y, p1.x, p1.y);
    }
}
// En fase resultado también se mantiene visible la traza hasta que cambia el turno

// ============================================================
// JUGADORES
// ============================================================
for (var i = 0; i < 5; i++) {
    var jug = global.jugadores[i];

    if (!jug.vivo) {
        // Jugador eliminado: cruz
        draw_set_color(c_gray);
        draw_line(jug.posX-10, jug.posY-10, jug.posX+10, jug.posY+10);
        draw_line(jug.posX+10, jug.posY-10, jug.posX-10, jug.posY+10);
        draw_set_color(c_dkgray);
        draw_set_halign(fa_center);
        draw_text(jug.posX, jug.posY + 14, jug.nombre);
        draw_set_halign(fa_left);
        continue;
    }

    if (i == 0) {
        // ----------------------------------------------------------
        // SPRITE DEL JUGADOR HUMANO (spr_player)
        //
        // spr_player debe tener los frames organizados así
        // (edita los números de frame según tu sprite):
        //
        //   var frm = 0; // frame por defecto (quieto mirando derecha)
        //   if (jug.spriteDir == "izquierda")  frm = 1;
        //   if (jug.spriteDir == "arriba_der") frm = 2;
        //   if (jug.spriteDir == "abajo_der")  frm = 3;
        //   if (jug.spriteDir == "arriba_izq") frm = 4;
        //   if (jug.spriteDir == "abajo_izq")  frm = 5;
        //   draw_sprite(spr_player, frm, jug.posX, jug.posY);
        //
        // PLACEHOLDER:
        //draw_set_color(jug.color);
        //draw_circle(jug.posX, jug.posY, 12, false);
        // ----------------------------------------------------------
    } else {
        // ----------------------------------------------------------
        // SPRITE DE LOS BOTS (spr_enemy — 40 frames de animación)
        //
        // Para animar continuamente usa image_index del objeto,
        // pero como todo se dibuja desde obj_control usamos
        // el campo spriteFrame del struct y lo incrementamos:
        //
        //   jug.spriteFrame = (jug.spriteFrame + 0.3) mod 40;
        //   global.jugadores[i] = jug;
        //
        //   // Flip horizontal según dirección
        //   var escalaX = 1;
        //   if (jug.spriteDir == "izquierda" || jug.spriteDir == "arriba_izq"
        //       || jug.spriteDir == "abajo_izq") escalaX = -1;
        //   draw_sprite_ext(spr_enemy, floor(jug.spriteFrame),
        //       jug.posX, jug.posY, escalaX, 1, 0, c_white, 1);
        //
        // PLACEHOLDER:
        draw_set_color(jug.color);
        draw_circle(jug.posX, jug.posY, 12, false);
        // ----------------------------------------------------------
    }
    jug.spriteFrame += jug.spriteSpeed;
    if (jug.spriteFrame > jug.maxSpriteFrame)
        jug.spriteFrame = jug.minSpriteFrame;
    var escalaX = 1;
    if (jug.spriteDir == "izquierda" || jug.spriteDir == "arriba_izq" || jug.spriteDir == "abajo_izq")
        escalaX = -1;
    draw_sprite_ext(jug.spriteIndex, floor(jug.spriteFrame), jug.posX, jug.posY, escalaX, 1, 0, c_white, 1);

    // Indicador de turno activo
    if (i == global.turnoActual && ((current_time div 250) mod 2) == 0) {
        draw_set_color(c_white);
        draw_circle(jug.posX, jug.posY, 17, true);
    }

    // Nombre
    draw_set_color(c_white);
    draw_set_halign(fa_center);
    draw_text(jug.posX, jug.posY - 28, jug.nombre);
    draw_set_halign(fa_left);

    // Barra de vida
    var bw = 44;
    draw_set_color(make_color_rgb(80,0,0));
    draw_rectangle(jug.posX - bw/2, jug.posY+15, jug.posX + bw/2, jug.posY+20, false);
    draw_set_color(c_lime);
    draw_rectangle(jug.posX - bw/2, jug.posY+15,
        jug.posX - bw/2 + bw*(jug.vida/100), jug.posY+20, false);
}

// ============================================================
// HUD INFERIOR
// ============================================================
draw_set_color(make_color_rgb(15, 15, 25));
draw_rectangle(0, room_height-70, room_width, room_height, false);
draw_set_color(make_color_rgb(60, 60, 90));
draw_line(0, room_height-70, room_width, room_height-70);

// Mensaje de estado
draw_set_color(c_white);
draw_set_font(-1);
draw_text(10, room_height - 65, mensajeUI);

// Caja de input (solo en turno del jugador humano)
if (global.faseJuego == "input" && !JugadorActual().esBot) {
    draw_set_color(make_color_rgb(40, 40, 65));
    draw_rectangle(8, room_height-42, room_width-8, room_height-8, false);
    draw_set_color(make_color_rgb(100, 100, 160));
    draw_rectangle(8, room_height-42, room_width-8, room_height-8, true);
    draw_set_color(c_white);
    var cursor = (((current_time div 500) mod 2) == 0) ? "_" : "";
    draw_text(14, room_height - 36, inputEcuacion + cursor);
}

// Ecuación disparando
if (global.faseJuego == "disparando") {
    var ja = JugadorActual();
    draw_set_color(make_color_rgb(40, 40, 65));
    draw_rectangle(8, room_height-42, room_width-8, room_height-8, false);
    draw_set_color(ja.color);
    draw_text(14, room_height - 36, ja.ecuacion);
}

// Turno actual (arriba izquierda)
draw_set_color(c_white);
draw_text(10, 10, "Turno: " + JugadorActual().nombre);
