// ============================================================
// obj_menu — Draw
// ============================================================

// ----------------------------------------------------------
// FONDO DEL MENÚ
// Cuando tengas el sprite de fondo descomenta esta línea:
// draw_sprite_stretched(spr_fondo_menu, 0, 0, 0, room_width, room_height);
//
// PLACEHOLDER — fondo negro con degradado simulado:
draw_set_color(make_color_rgb(10, 10, 25));
draw_rectangle(0, 0, room_width, room_height, false);
draw_set_color(make_color_rgb(20, 20, 50));
draw_rectangle(0, room_height/2, room_width, room_height, false);
// ----------------------------------------------------------

// --- Título ---
draw_set_color(c_yellow);
draw_set_font(-1);
draw_set_halign(fa_center);
draw_set_valign(fa_top);
draw_text_transformed(room_width/2, room_height/2-140, "GRAPHWAR", 3, 3, 0);

// Subtítulo
draw_set_color(c_white);
draw_text_transformed(room_width/2, room_height/2 - 90, "Metal Slug Edition", 1.4, 1.4, 0);

// --- Campo de nombre ---
draw_set_color(c_ltgray);
draw_text_transformed(room_width/2, room_height/2 - 40, "Nombre del jugador:", 1.1, 1.1, 0);

var cajaNombreX = room_width/2 - 120;
var cajaNombreY = room_height/2 - 15;
var cajaNombreW = 240;
var cajaNombreH = 32;

draw_set_color(make_color_rgb(40, 40, 70));
draw_rectangle(cajaNombreX, cajaNombreY, cajaNombreX + cajaNombreW, cajaNombreY + cajaNombreH, false);
draw_set_color(c_aqua);
draw_rectangle(cajaNombreX, cajaNombreY, cajaNombreX + cajaNombreW, cajaNombreY + cajaNombreH, true);

var cursor = (((current_time div 500) mod 2) == 0) ? "|" : "";
draw_set_color(c_white);
draw_text(cajaNombreX + 10, cajaNombreY + 7, nombreJugador + cursor);

// --- Etiqueta dificultad ---
draw_set_color(c_ltgray);
draw_text_transformed(room_width/2, btnY - 28, "Dificultad:", 1.1, 1.1, 0);

// --- Botones de dificultad ---
var labels = ["Fácil", "Normal", "Difícil"];
var bxArr  = [btn0X, btn1X, btn2X];
var colores = [c_lime, c_yellow, c_red];

for (var bi = 0; bi < 3; bi++) {
    var seleccionado = (dificultad == bi);
    draw_set_color(seleccionado ? colores[bi] : make_color_rgb(50, 50, 80));
    draw_rectangle(bxArr[bi], btnY, bxArr[bi] + btnW, btnY + btnH, false);
    draw_set_color(seleccionado ? make_color_rgb(10,10,10) : c_white);
    draw_text_transformed(bxArr[bi] + btnW/2, btnY + 8, labels[bi], 1.1, 1.1, 0);
}

// --- Botón Jugar ---
var sobreJugar = (mouse_x > btnJugarX && mouse_x < btnJugarX + btnJugarW
               && mouse_y > btnJugarY && mouse_y < btnJugarY + btnJugarH);
draw_set_color(sobreJugar ? c_yellow : make_color_rgb(200, 160, 0));
draw_rectangle(btnJugarX, btnJugarY, btnJugarX + btnJugarW, btnJugarY + btnJugarH, false);
draw_set_color(make_color_rgb(10, 10, 10));
draw_text_transformed(btnJugarX + btnJugarW/2, btnJugarY + 10, "¡JUGAR!", 1.4, 1.4, 0);

draw_set_halign(fa_left);
draw_set_valign(fa_top);
