/// @function LeerEcuacion(expresion, xVal)
/// @description Evalúa y=f(x) para un valor de x dado.
/// Funciones soportadas: +, -, *, /, ^, sqrt(), abs(), cbrt()
/// Constantes: pi
/// @returns {real} valor de Y, o 0 si hay error

function LeerEcuacion(expresion, xVal) {
    var eq = string_lower(string_replace_all(expresion, " ", ""));

    // Separar por "="
    var eqPos = string_pos("=", eq);
    if (eqPos == 0) return 0;
    var expr = string_copy(eq, eqPos + 1, string_length(eq) - eqPos);

    // Sustituir constantes y variable
    expr = string_replace_all(expr, "pi", "3.14159265");
    expr = string_replace_all(expr, "x",  "(" + string(xVal) + ")");

    return _Eval(expr);
}

function _Eval(e) {
    e = string_replace_all(e, " ", "");
    if (string_length(e) == 0) return 0;
    return _ParseAS(e);
}

// Suma y resta (menor precedencia) — busca de derecha a izquierda
function _ParseAS(e) {
    var len = string_length(e);
    var as_d = 0;
    for (var i = len; i >= 1; i--) {
        var c = string_char_at(e, i);
        if (c == ")") as_d++;
        else if (c == "(") as_d--;
        else if (as_d == 0 && (c == "+" || c == "-") && i > 1) {
            var prev = string_char_at(e, i - 1);
            if (prev != "+" && prev != "-" && prev != "*" && prev != "/" && prev != "^" && prev != "(") {
                var L = string_copy(e, 1, i - 1);
                var R = string_copy(e, i + 1, len - i);
                if (c == "+") return _ParseAS(L) + _ParseMD(R);
                else          return _ParseAS(L) - _ParseMD(R);
            }
        }
    }
    return _ParseMD(e);
}

// Multiplicación y división
function _ParseMD(e) {
    var len = string_length(e);
    var md_d = 0;
    for (var i = len; i >= 1; i--) {
        var c = string_char_at(e, i);
        if (c == ")") md_d++;
        else if (c == "(") md_d--;
        else if (md_d == 0 && (c == "*" || c == "/")) {
            var L = string_copy(e, 1, i - 1);
            var R = string_copy(e, i + 1, len - i);
            if (c == "*") return _ParseMD(L) * _ParsePow(R);
            else {
                var d = _ParsePow(R);
                return (d != 0) ? _ParseMD(L) / d : 0;
            }
        }
    }
    return _ParsePow(e);
}

// Potencia (asociativa derecha)
function _ParsePow(e) {
    var len = string_length(e);
    var pw_d = 0;
    for (var i = 1; i <= len; i++) {
        var c = string_char_at(e, i);
        if (c == "(") pw_d++;
        else if (c == ")") pw_d--;
        else if (pw_d == 0 && c == "^") {
            var L = string_copy(e, 1, i - 1);
            var R = string_copy(e, i + 1, len - i);
            // Si L empieza con "-" sacar el signo afuera para que
            // -x^2 se evalúe como -(x^2) y no como (-x)^2
            if (string_char_at(L, 1) == "-") {
                var Linner = string_copy(L, 2, string_length(L) - 1);
                return -power(_ParseUnary(Linner), _ParsePow(R));
            }
            return power(_ParseUnary(L), _ParsePow(R));
        }
    }
    return _ParseUnary(e);
}

// Unario: negativos y funciones
function _ParseUnary(e) {
    var len = string_length(e);
    if (len == 0) return 0;
    var first = string_char_at(e, 1);

    if (first == "-") return -_ParseUnary(string_copy(e, 2, len - 1));
    if (first == "+" && len > 1) return _ParseUnary(string_copy(e, 2, len - 1));

    // sqrt()
    if (string_pos("sqrt(", e) == 1) {
        var inner = string_copy(e, 6, len - 6);
        var v = _Eval(inner);
        return (v >= 0) ? sqrt(v) : 0;
    }
    // abs()
    if (string_pos("abs(", e) == 1) {
        var inner = string_copy(e, 5, len - 5);
        return abs(_Eval(inner));
    }
    // cbrt() — raíz cúbica
    if (string_pos("cbrt(", e) == 1) {
        var inner = string_copy(e, 6, len - 6);
        var v = _Eval(inner);
        return (v >= 0) ? power(v, 1/3) : -power(-v, 1/3);
    }
    // paréntesis
    if (first == "(" && string_char_at(e, len) == ")") {
        return _Eval(string_copy(e, 2, len - 2));
    }

    return real(e);
}
