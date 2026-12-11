"""Lo que se sabe de la RAM y la VRAM de Magical Kid Wiz, para tools/anota.py.

Solo datos: la maquinaria esta en anota.py. Cada nombre sale de leer el codigo que la usa
(las rutinas de src/mano/); lo dudoso dice el mecanismo, no un nombre inventado.
"""

NOMBRE = "wiz"

VARIABLES = {
    # --- partida ---
    0xC000: "la demostracion en curso",
    0xC001: "la cuenta del titulo hasta la demostracion",
    0xC002: "bit 0: la partida sigue (quedan vidas)",
    0xC003: "la ronda (0-2)",
    0xC004: "Wiz: el estado (bit 0 el sentido; 2 de pie, 4 salto, 6 caida, 8 muerte)",
    0xC005: "Wiz: la Y", 0xC006: "Wiz: la X", 0xC007: "Wiz: andando",
    0xC009: "Wiz: la cuenta del paso", 0xC00C: "las vidas", 0xC00D: "la cuenta de la escena",
    0xC010: "la interrupcion mueve el juego (0 en el arranque y la pausa)",
    0xC011: "la semilla del aleatorio",
    0xC013: "los 4 enemigos (16 bytes cada uno)", 0xC014: "enemigo 1: la Y",
    0xC053: "la copia del registro 7 del PSG (el mezclador)",
    0xC055: "el record (6 cifras)", 0xC05A: "el record (la cifra alta)",
    0xC05B: "el truco de invencible (la M del titulo)",
    0xC05C: "volver a empezar la ronda", 0xC05D: "1: repetir la misma ronda (RETURN TO EARTH)",
    0xC05E: "la linea de los creditos", 0xC05F: "el boton 2 ya pulsado",
    0xC060: "la fila del dibujo del final", 0xC061: "alterna en cada final; con 1, sin enemigos",
    0xC062: "la puerta pisada (que hace)",
    0xC063: "los puntos (6 cifras, la baja primero)", 0xC068: "los puntos (la cifra alta)",
    0xC069: "la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)",
    0xC06A: "la sala", 0xC06C: "la puerta por la que se llega",
    0xC06D: "la plataforma de la sala (5 bytes)",
    0xC072: "el puntero de la zona 3", 0xC074: "la fila de 8 de la zona 3",
    0xC075: "el paso del truco de la palanca", 0xC076: "la palanca 1 ya leida",
    0xC077: "el jefe de la zona 1 vencido", 0xC078: "el jefe de la zona 2 vencido", 0xC079: "el jefe de la zona 4 vencido",
    0xC07A: "las llaves de la zona 1", 0xC07B: "las llaves de la zona 2", 0xC07C: "las llaves de la zona 4",
    0xC07D: "el interruptor de arriba de la zona 3", 0xC07E: "el interruptor de abajo de la zona 3",
    0xC07F: "la escena parada (no se mueve nada)", 0xC080: "el mensaje del final",
    0xC081: "la fila del mensaje del final", 0xC082: "la partida acabada",
    0xC083: "el paso de Wiz (0xFF cada cuadro; 1 uno si y otro no)",
    0xC084: "la cifra de la proxima vida", 0xC086: "la proxima vida (cifra alta)",
    0xC087: "la espera del jefe", 0xC088: "los golpes al enemigo grande",
    0xC089: "el color del titulo", 0xC08A: "el byte de la columna con el objeto",
    0xC08C: "repetir la entrada", 0xC08D: "Wiz sobre una puerta",
    0xC08F: "los 10 objetos (cuantos de cada)", 0xC097: "el objeto 8: las llaves (3 para el puente de la salida)", 0xC098: "el objeto 9",
    0xC099: "la cuenta de vueltas del bucle",
    0xC09A: "el sonido encendido", 0xC09B: "el canal A del sonido (16 bytes)",
    0xC0AB: "el canal B del sonido", 0xC0BB: "el canal C del sonido",
    0xC0CB: "la musica de la zona", 0xC0CC: "la interrupcion sin juego",
    0xC0CD: "la espera tras morir", 0xC0CE: "los disparos hechos",
    0xC0CF: "el objeto 8 en marcha", 0xC0D0: "el tramo del objeto 8", 0xC0D1: "el objeto 8 pedido",
    0xC0D2: "la cuenta de la salida", 0xC0D3: "el puntero de la salida",
    0xC0D5: "el truco 1-5-0", 0xC0D6: "el bloque de la columna en marcha",
    0xC0D7: "el bloque cae hacia arriba", 0xC0D8: "el cofre en pantalla",
    0xC0DB: "no pintar el mapa", 0xC0DC: "los puntos cambiados",
    0xC0DD: "la cuenta de las casillas 0xBF al azar", 0xC0DE: "la cuenta de cuadros (16 bits)",
    0xC0E0: "el parpadeo del 1UP", 0xC0E1: "el mapa cambiado (hay que pintarlo)",
    0xC0E2: "los enemigos por la izquierda", 0xC0E3: "los enemigos por la derecha",
    0xC0E5: "el premio en pantalla", 0xC0E6: "el premio: la Y", 0xC0E7: "el premio: la X",
    0xC0E8: "el premio: el color", 0xC0E9: "el premio: cual (0-7)",
    0xC0EF: "un enemigo atrapado va con Wiz", 0xC0F0: "el jefe o el enemigo grande en marcha (no nacen enemigos y los que hay van mas rapidos)",
    0xC0F1: "el jefe en marcha", 0xC0F2: "el jefe pedido",
    0xC0F3: "el jefe: el estado", 0xC0F4: "el jefe: la Y", 0xC0F5: "el jefe: la X",
    0xC0F8: "el jefe: los golpes",
    0xC0F9: "el enemigo grande pedido", 0xC0FA: "el enemigo grande en marcha", 0xC0FB: "el enemigo grande: el estado",
    0xC0FF: "el objeto que cruza en marcha", 0xC100: "el objeto que cruza pedido", 0xC101: "el objeto que cruza: el estado",
    0xC104: "el objeto elegido",
    0xC105: "el objeto 5: el estado", 0xC10A: "la parada (todo quieto)", 0xC10B: "la cuenta de la parada",
    0xC10D: "el objeto 3 en marcha", 0xC10E: "la cuenta del objeto 3",
    0xC110: "Wiz sin moverse (golpe)", 0xC111: "la cuenta del golpe",
    0xC113: "el objeto 5 en marcha (invencible)", 0xC114: "la cuenta del objeto 5",
    0xC116: "la cuenta del objeto 5",
    0xC118: "el objeto usado", 0xC119: "la espera del objeto usado",
    0xC11D: "la bola del jefe", 0xC124: "la zona 3 acabada", 0xC125: "la altura en la zona 3",
    0xC126: "Wiz quieto en la zona 3", 0xC127: "las 4 plataformas de la zona 3 (6 bytes)",
    0xC145: "el boton ya pulsado (salto)", 0xC146: "el color de la cara del jefe",
    0xC147: "cargar los sprites 10-12 (0x9140)", 0xC148: "cargar los sprites 10-12 (0xB862)",
    0xC149: "el reloj parado", 0xC14A: "los bloques rotos en la sala",
    0xC14B: "los enemigos muertos (de 8 en 8 sale la vida)", 0xC14C: "la vida extra que cae",
    0xC14F: "sin salto (bala de tipo 2 o premio 7)", 0xC150: "el TIME a 4 veces (premio 6)", 0xC151: "sin objetos salvo el 7 y el 8 (bala de tipo 1)",
    0xC152: "el color del cuerpo de Wiz", 0xC153: "se pone a 1 al entrar (nadie lo lee)",
    0xC154: "la casilla de entrada (fila, columna)",
    0xC156: "volver a la entrada", 0xC157: "la espera de la caida",
    0xC158: "el boton ya pulsado (disparo)", 0xC159: "pintar las vidas",
    0xC15E: "la espera del READY", 0xC160: "cargar los sprites 18-21 (0x9240)",
    0xC161: "cargar los sprites 0-7 (0x9000)", 0xC162: "el desplazamiento pedido (+1 o -1)",
    0xC163: "los pixeles del paso de desplazamiento", 0xC164: "la tecla de objeto ya pulsada",
    0xC165: "el disparo: el estado", 0xC166: "el disparo: la Y", 0xC167: "el disparo: la X",
    0xC16A: "el disparo: el tipo",
    0xC16B: "la bala enemiga: el estado", 0xC16C: "la bala enemiga: la Y",
    0xC16D: "la bala enemiga: la X", 0xC16E: "la bala enemiga: el paso", 0xC16F: "la bala enemiga: la caida",
    0xC170: "el boton de salto sigue", 0xC171: "el impulso del salto",
    0xC179: "el mapa de la pantalla en RAM (32 x 19)", 0xC17A: "el mapa de la pantalla, +1",
    0xC17B: "el mapa de la pantalla, columna 2", 0xC196: "el mapa, columna 29",
    0xC198: "el mapa, columna 31", 0xC199: "el mapa, fila 1",
    0xC277: "el mapa, fila 7 columna 30", 0xC299: "el mapa, fila 8 columna 0",
    0xC34F: "el mapa, fila 14 columna 22", 0xC397: "el mapa, fila 16 columna 30",
    0xC3B8: "el mapa, fila 17 columna 31", 0xC3B9: "el mapa, fila 18",
    0xC3BD: "el mapa, fila 18 columna 4", 0xC3D7: "el final del mapa -1", 0xC3D8: "el final del mapa",
    0xC3D9: "el puntero de la lista de tramos", 0xC3DB: "la columna dentro del tramo (0-7)",
    0xC3DC: "el tramo (desde el principio)", 0xC3DE: "la copia de la posicion (5 bytes)",
    0xC3E3: "el puntero de la columna que entra", 0xC3E5: "el tramo que entra",
    0xC3E6: "el TIME (5 cifras)", 0xC3E7: "el TIME, la segunda cifra", 0xC3EC: "el TIME (puntero de pintar)",
    0xC3ED: "la lista de tramos del exterior", 0xC3F5: "la lista de tramos, el primero",
    0xC4AE: "los cofres de las salas (3 bytes por sala)", 0xC4CC: "las puertas de la ronda",
    0xC5C7: "el bloque: la fila", 0xC5C8: "el bloque: la columna", 0xC5C9: "los dibujos de los bloques",
    0xC5F1: "los golpes de cada bloque",
    0xC619: "el cofre: la casilla", 0xC61A: "el cofre: la columna",
    0xC61B: "lo que habia debajo del cofre (4 casillas)",
    0xC61F: "el cofre que se abre (8 bytes)",
    # --- variables del sistema ---
    0xFD9F: "H.TIMI", 0xFDA0: "H.TIMI + 1 (la direccion)",
}

PARAMETROS = {
}


def vram(a):
    """SCREEN 2: patrones 0x0000, nombres 0x1800, atributos 0x1B00, colores 0x2000, sprites 0x3800."""
    if a < 0x1800:
        return "patrones, tercio %d caracter 0x%02X" % (a // 0x800 + 1, (a % 0x800) // 8)
    if a < 0x1B00:
        return "pantalla, fila %d columna %d" % ((a - 0x1800) // 32, (a - 0x1800) % 32)
    if a < 0x1B80:
        return "atributos de sprites, el %d" % ((a - 0x1B00) // 4)
    if 0x2000 <= a < 0x3800:
        return "colores, tercio %d caracter 0x%02X" % ((a - 0x2000) // 0x800 + 1, ((a - 0x2000) % 0x800) // 8)
    if 0x3800 <= a < 0x4000:
        return "dibujos de sprites, el %d" % ((a - 0x3800) // 32)
    return "VRAM 0x%04X" % a
