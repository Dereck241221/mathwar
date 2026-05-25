// ============================================================
// obj_menu — Step
// ============================================================

// --- Input de nombre ---
if (inputActivo) {
    var ch = keyboard_lastchar;
    if (ch != "") {
        keyboard_lastchar = "";
        var permitidos = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_";
        if (string_pos(ch, permitidos) > 0 && string_length(nombreJugador) < maxNombre)
            nombreJugador += ch;
    }
    if (keyboard_check_pressed(vk_backspace) && string_length(nombreJugador) > 0)
        nombreJugador = string_copy(nombreJugador, 1, string_length(nombreJugador) - 1);
}

// --- Clicks en botones de dificultad ---
if (mouse_check_button_pressed(mb_left)) {
    var mx = mouse_x;
    var my = mouse_y;

    // Botón Fácil
    if (mx > btn0X && mx < btn0X + btnW && my > btnY && my < btnY + btnH)
        dificultad = 0;
    // Botón Normal
    if (mx > btn1X && mx < btn1X + btnW && my > btnY && my < btnY + btnH)
        dificultad = 1;
    // Botón Difícil
    if (mx > btn2X && mx < btn2X + btnW && my > btnY && my < btnY + btnH)
        dificultad = 2;

    // Botón Jugar
    if (mx > btnJugarX && mx < btnJugarX + btnJugarW && my > btnJugarY && my < btnJugarY + btnJugarH) {
        global.dificultad    = dificultad;
        global.nombreJugador = (nombreJugador == "") ? "Jugador" : nombreJugador;
        room_goto_next();
    }
}
