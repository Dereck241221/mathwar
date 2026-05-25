// ============================================================
// obj_fin — Draw
// ============================================================

// ----------------------------------------------------------
// FONDO DE PANTALLA DE FIN
// Cuando tengas el sprite descomenta:
// draw_sprite_stretched(spr_fondo_fin, 0, 0, 0, room_width, room_height);
//
// PLACEHOLDER:
var colorFondo = (global.resultadoJuego == "victoria")
    ? make_color_rgb(10, 30, 10)
    : make_color_rgb(30, 10, 10);
draw_set_color(colorFondo);
draw_rectangle(0, 0, room_width, room_height, false);
// ----------------------------------------------------------

draw_set_halign(fa_center);
draw_set_valign(fa_top);
draw_set_font(-1);

if (global.resultadoJuego == "victoria") {
    // --- VICTORIA ---
    draw_set_color(c_yellow);
    draw_text_transformed(room_width/2, room_height/2 - 120, "¡VICTORIA!", 3.5, 3.5, 0);
    draw_set_color(c_lime);
    draw_text_transformed(room_width/2, room_height/2 - 50, "Eliminaste a todos los enemigos", 1.3, 1.3, 0);
} else {
    // --- DERROTA ---
    draw_set_color(c_red);
    draw_text_transformed(room_width/2, room_height/2 - 120, "DERROTA", 3.5, 3.5, 0);
    draw_set_color(c_ltgray);
    draw_text_transformed(room_width/2, room_height/2 - 50, "Fuiste eliminado...", 1.3, 1.3, 0);
}

// Nombre del jugador
draw_set_color(c_white);
draw_text_transformed(room_width/2, room_height/2 - 10, global.nombreJugador, 1.5, 1.5, 0);

// --- Botón Jugar de nuevo ---
var sobreJugar = (mouse_x > btnJugarDeNuevoX && mouse_x < btnJugarDeNuevoX + btnW
               && mouse_y > btnBotonesY       && mouse_y < btnBotonesY + btnH);
draw_set_color(sobreJugar ? c_yellow : make_color_rgb(180, 140, 0));
draw_rectangle(btnJugarDeNuevoX, btnBotonesY, btnJugarDeNuevoX + btnW, btnBotonesY + btnH, false);
draw_set_color(make_color_rgb(10,10,10));
draw_text_transformed(btnJugarDeNuevoX + btnW/2, btnBotonesY + 10, "Jugar de nuevo", 1.2, 1.2, 0);

// --- Botón Menú principal ---
var sobreMenu = (mouse_x > btnMenuX && mouse_x < btnMenuX + btnW
              && mouse_y > btnBotonesY && mouse_y < btnBotonesY + btnH);
draw_set_color(sobreMenu ? c_ltgray : make_color_rgb(80, 80, 100));
draw_rectangle(btnMenuX, btnBotonesY, btnMenuX + btnW, btnBotonesY + btnH, false);
draw_set_color(c_white);
draw_text_transformed(btnMenuX + btnW/2, btnBotonesY + 10, "Menú principal", 1.2, 1.2, 0);

draw_set_halign(fa_left);
draw_set_valign(fa_top);
