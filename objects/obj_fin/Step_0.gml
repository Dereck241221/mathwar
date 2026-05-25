// ============================================================
// obj_fin — Step
// ============================================================

if (mouse_check_button_pressed(mb_left)) {
    var mx = mouse_x;
    var my = mouse_y;

    // Botón Jugar de nuevo → va directo al juego
    if (mx > btnJugarDeNuevoX && mx < btnJugarDeNuevoX + btnW
    &&  my > btnBotonesY      && my < btnBotonesY + btnH) {
        room_goto(Room1);
    }

    // Botón Menú principal
    if (mx > btnMenuX && mx < btnMenuX + btnW
    &&  my > btnBotonesY && my < btnBotonesY + btnH) {
        room_goto(RoomMenu);
    }
}
