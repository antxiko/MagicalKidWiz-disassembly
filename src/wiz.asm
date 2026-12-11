; ==========================================================================
; Magical Kid Wiz - Sony (1986) - MSX - ROM de 32 KB en 0x4000
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; Direcciones que solo aparecen como VALOR -en un `ld`, no en
; un salto-: son punteros que el codigo se pasa o numeros que
; casualmente coinciden con una direccion. No hay nada que
; trazar en ellas; el equ existe para que el listado ensamble.
; ----------------------------------------------------------------------
l4870h:	equ 0x04870

; ----------------------------------------------------------------------
; DATOS cabecera: Cabecera del cartucho: AB e INIT 0x4010
;   0x4000..0x4010  (16 bytes)
DATA_cabecera:
	defb 041h,042h,010h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4000  AB.@............

; ======================================================================
; CODIGO 0x4010..0x4ba4  (2964 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== ARRANQUE Y BUCLE PRINCIPAL =====
; ----------------------------------------------------------------------
init:		; INIT de la cabecera, que no vuelve: pila propia, la pagina 2 con la ranura del cartucho, sonido, pantalla y H.TIMI; luego el titulo y el juego
	di			;4010
	ld sp,0f300h		;4011   ; la pila propia, por debajo de las variables del sistema
	ld (0401ch),a		;4014   ; escribe en la ROM: no hace nada (como 0x6F51 y 0x7046; restos de una version que corria en RAM)
	xor a			;4017
	ld (0c010h),a		;4018   ; 0xC010: la interrupcion mueve el juego (0 en el arranque y la pausa)
	call pagina2_cartucho		;401b   ; la pagina 2 tambien con el cartucho
	ld hl,0c055h		;401e   ; 0xC055-0xC05A, el record, a cero
	ld b,006h		;4021
	call a_cero		;4023   ; B bytes a cero desde HL
	call 0003bh		;4026   ; BIOS INITIO - Initialises the device | INITIO: la impresora y el casete
	di			;4029
	call prepara_sonido		;402a   ; los registros del PSG y los canales
	call prepara_pantalla		;402d   ; SCREEN 2 y los graficos
	im 1		;4030
	ld a,0c3h		;4032   ; 0xC3 = jp: H.TIMI salta directo a 0x4A9A (la pagina 1 es la del cartucho durante la interrupcion)
	ld hl,interrupcion		;4034
	ld (0fda0h),hl		;4037   ; 0xFDA0: H.TIMI + 1 (la direccion)
	ld (0fd9fh),a		;403a   ; 0xFD9F: H.TIMI
	ld a,0ffh		;403d   ; la interrupcion puede empezar ya
	ld (0c010h),a		;403f   ; 0xC010: la interrupcion mueve el juego (0 en el arranque y la pausa)
	xor a			;4042
	ld (0c05bh),a		;4043   ; 0xC05B: el truco de invencible (la M del titulo)
	ld (0c003h),a		;4046   ; 0xC003: la ronda (0-2)
	ld (0c061h),a		;4049   ; 0xC061: alterna en cada final; con 1, sin enemigos
	ei			;404c
titulo_y_partida:		; El titulo (0x6F63); al volver, la partida (o la demostracion) desde la primera entrada
	call titulo		;404d   ; El titulo: colores que cambian, los trucos y el boton; sin el, la demostracion
	ld a,(0c000h)		;4050   ; en la demostracion la musica va callada (0xC09A = 0)
	and a			;4053
	ld a,000h		;4054
	jr nz,L_4059		;4056
	dec a			;4058
L_4059:
	ld (0c09ah),a		;4059   ; 0xC09A: el sonido encendido
	call borra_pantalla		;405c   ; La pantalla de nombres a 0x40 (en blanco)
	call carga_graficos		;405f   ; Los patrones y colores de los tres tercios
	call nueva_partida		;4062   ; Puntos a cero, 3 vidas (15 con el truco 1-5-0), los objetos de salida
empieza_vida:		; Pantalla, vidas y entrada a la zona en que estaba Wiz
	call prepara_partida		;4065   ; La pantalla de la partida: marcador, puntos, vidas
	xor a			;4068
	ld (0c0cch),a		;4069   ; 0xC0CC: la interrupcion sin juego
	ld a,(0c069h)		;406c   ; la zona en que estaba Wiz: 0 la de desplazamiento
	or a			;406f
	jp nz,L_4078		;4070
	call entra_zona0		;4073   ; La zona 0: el mapa de la posicion guardada, columna a columna
	jr entra_en_escena		;4076   ; -> La musica de la zona y la espera del READY (0x2B0 cuadros)
L_4078:
	dec a			;4078   ; 1: la zona 1
	jr nz,L_4080		;4079
	call entra_zona1		;407b   ; Entra en la zona 1 (dibujo 0xB9CC)
	jr entra_en_escena		;407e   ; -> La musica de la zona y la espera del READY (0x2B0 cuadros)
L_4080:
	dec a			;4080   ; 2: las salas
	jr nz,L_4088		;4081
	call entra_zona2		;4083   ; Entra en las salas (zona 2)
	jr entra_en_escena		;4086   ; -> La musica de la zona y la espera del READY (0x2B0 cuadros)
L_4088:
	dec a			;4088   ; 3: la zona 3
	jr nz,L_4090		;4089
	call entra_zona3		;408b   ; La zona 3: sube con la pantalla (0x7C89)
	jr entra_en_escena		;408e   ; -> La musica de la zona y la espera del READY (0x2B0 cuadros)
L_4090:
	call entra_zona4		;4090   ; 4 o mas: la zona del jefe
entra_en_escena:		; La musica de la zona y la espera del READY (0x2B0 cuadros)
	call pon_musica_zona		;4093   ; La musica de la zona (0xC0CB, tabla 0x873D)
	ld hl,002b0h		;4096   ; 0x2B0 cuadros de espera antes de jugar (READY)
	ld (0c15eh),hl		;4099   ; 0xC15E: la espera del READY
	ld hl,08b4dh		;409c   ; la musica del READY
	call suena		;409f   ; Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
bucle_del_juego:		; Un cuadro de juego: espera la interrupcion y mueve, comprueba y pinta todo
	ld a,(0c000h)		;40a2   ; en la demostracion, un boton la corta y vuelve al titulo
	and a			;40a5
	jr z,L_40B4		;40a6
	call algun_boton		;40a8   ; NZ con un boton (espacio o boton 1)
	jr z,L_40B4		;40ab
	xor a			;40ad
	ld (0c000h),a		;40ae   ; 0xC000: la demostracion en curso
	jp L_41CE		;40b1
L_40B4:
	call pinta_m		;40b4   ; el cuadro: lo que se mueve fuera de la interrupcion
	call cuenta_efectos		;40b7   ; Las cuentas de la parada, el golpe y la invencibilidad
	call pinta_puntos		;40ba   ; Los puntos (y el record si los pasan)
	call pausa		;40bd   ; Con la tecla de pausa (fila 7 bit 4) calla el sonido y espera a que se pulse otra vez
	ld a,(0c156h)		;40c0   ; volver a la puerta de entrada (sin uso medido en la demostracion)
	and a			;40c3
	call nz,wiz_entra		;40c4   ; La entrada de Wiz por la puerta (animacion)
	call pinta_wiz		;40c7   ; Los sprites de Wiz (sombrero y cuerpo) en 0x1B20
	call pinta_objetos		;40ca   ; Los 10 objetos del marcador, del 0 al 9 (el dibujo lleno o vacio), y la cuenta del objeto...
	call pinta_1up		;40cd   ; El 1UP del marcador, que parpadea
	call pinta_cursor_objeto		;40d0   ; El cursor sobre el objeto elegido: un sprite en 0x1B7C, Y 0xA8, X 0x40 + 0x10 por objeto
	ld a,(0c0e1h)		;40d3   ; 0xC0E1: el mapa cambiado (hay que pintarlo)
	and a			;40d6
	call nz,pinta_mapa		;40d7   ; Copia el mapa de RAM (19 filas x 28 columnas desde 0xC17B) a la pantalla 0x1842
	ld a,(0c08ch)		;40da   ; 0xC08C: repetir la entrada
	and a			;40dd
	call nz,entra_en_ronda		;40de   ; Vuelve a la zona 0 donde se guardo
	ld hl,(0c15eh)		;40e1   ; durante la espera del READY solo cuenta y pinta el texto
	ld a,h			;40e4
	or l			;40e5
	jr z,L_40ED		;40e6
	call espera_ready		;40e8   ; La cuenta del READY: el texto y la ronda
	jr L_416C		;40eb
L_40ED:
	call choques_de_sprites		;40ed   ; Si el VDP marca choque de sprites: Wiz con enemigos, balas, jefe, premios
	call mando_2_de_prueba		;40f0   ; Con un boton pulsado, el boton A de la palanca 2 y una direccion: arriba el TIME de...
	call mueve_zona3		;40f3   ; La zona 3 sube o baja con Wiz
	call mueve_plataformas		;40f6   ; Las 4 plataformas de la zona 3
	call mueve_plataforma		;40f9   ; La plataforma de la sala va y viene (0xC06D) y lleva a Wiz
	call mueve_salida		;40fc   ; La zona 5: la pantalla corre sola y Wiz con ella; al final, el mensaje
	call pon_puente		;40ff   ; El objeto 8: pone las casillas del puente una a una (0x8112)
	call mueve_zona8		;4102   ; La zona 8: Wiz baja; tras RETURN TO EARTH la misma ronda otra vez, si no la siguiente con...
	call cambia_de_objeto		;4105   ; Con la tecla de cambiar, el siguiente objeto que haya (0xC104)
	call arranca_el_jefe		;4108   ; Si se pidio, pone al jefe en marcha: su cara en la pantalla, su estado y su musica
	call vida_extra_baja		;410b   ; La vida extra que cae: la quita al llegar arriba
	call pinta_vida_extra		;410e   ; El sprite de la vida extra que cae (dibujo 0x64, color 0x0B) en 0x1B78
	call cuenta_el_tiempo		;4111   ; Resta una unidad al TIME; a cero, la muerte por tiempo
	call pinta_premio		;4114   ; El premio (0xC0E5): su dibujo en la casilla 58 (0x3F40) y su sprite en 0x1B60, color...
	call pinta_objeto5		;4117   ; El sprite del objeto 5 (0xC105) segun su estado
	call pinta_disparo		;411a   ; El sprite del disparo (0xC165) en 0x1B00 segun su tipo
	call pinta_bala_enemiga		;411d   ; El sprite de la bala enemiga (0xC16B) en 0x1B04
	call botones		;4120   ; El boton de salto y el de disparo
	call wiz_sin_suelo		;4123   ; Wiz de pie sin suelo debajo: pasa a caer
	call pinta_bola_jefe		;4126   ; El sprite de la bola del jefe
	call choques_de_sprites		;4129   ; Si el VDP marca choque de sprites: Wiz con enemigos, balas, jefe, premios
	call coge_cofre		;412c   ; Wiz toca el cofre abierto: el objeto que tenga
	call mensaje_final		;412f   ; El texto del final (0x841B) letra a letra
	call parpadea_mensaje		;4132   ; En la zona 5 parpadea el mensaje 0x8305
	call final_de_ronda		;4135   ; La zona 6: siguiente ronda o, tras la tercera, los puntos de las vidas y los creditos
	call desplaza_mapa		;4138   ; El desplazamiento de una columna (0xC162): mueve el mapa en RAM y mete la columna nueva
	di			;413b   ; sin interrupciones mientras se escriben los sprites y los graficos
	call carga_sprites_pedidos		;413c   ; Copia a la VRAM los sprites que se pidieron en este cuadro (0xC160, 0xC161, 0xC147...
	call pinta_objeto_que_cruza		;413f   ; Sus dos sprites en 0x1B10
	call pinta_enemigos		;4142   ; El enemigo grande y uno de los 4 enemigos (por turno)
	call mueve_jefe		;4145   ; El jefe: anda, salta, lanza bolas o muere a trozos
	call pinta_jefe		;4148   ; El jefe en el mapa segun su estado (0x8337, 0x26 bytes cada dibujo)
	call coge_cofre		;414b   ; Wiz toca el cofre abierto: el objeto que tenga
	ei			;414e
	call pide_enemigo_grande		;414f   ; Con el bit 4 del tramo, el enemigo grande; espera a que no haya enemigos cerca y lo pone
	call pide_objeto_que_cruza		;4152   ; En la zona 0, sin jefe ni enemigo grande, Wiz andando y las decenas del TIME a 0: el...
	ld a,(0c159h)		;4155   ; 0xC159: 1 pintar las vidas; 0xFF tras morir, la espera
	and a			;4158
	jr z,L_416C		;4159
	dec a			;415b
	jr z,L_4165		;415c
	ld a,001h		;415e
	ld (0c0cdh),a		;4160   ; 0xC0CD: la espera tras morir
	jr L_4168		;4163
L_4165:
	call pinta_vidas		;4165   ; Las vidas: hasta 3 sombreros (sprites en 0x1B50)
L_4168:
	xor a			;4168
	ld (0c159h),a		;4169   ; 0xC159: pintar las vidas
L_416C:
	ei			;416c
	ld a,(0c082h)		;416d   ; la partida acabada: al titulo
	and a			;4170
	jp nz,L_41D6		;4171
	ld a,(0c05ch)		;4174   ; la ronda vuelve a empezar desde la entrada
	and a			;4177
	jr z,L_4181		;4178
	xor a			;417a
	ld (0c05ch),a		;417b   ; 0xC05C: volver a empezar la ronda
	jp entra_en_escena		;417e   ; -> La musica de la zona y la espera del READY (0x2B0 cuadros)
L_4181:
	call aleatorio		;4181   ; un numero al azar en cada vuelta (mezcla el registro R)
	ld hl,0c099h		;4184   ; cada 256 vueltas mira la espera tras morir
	inc (hl)			;4187
	jp nz,bucle_del_juego		;4188   ; -> Un cuadro de juego: espera la interrupcion y mueve, comprueba y pinta todo
	ld hl,0c0cdh		;418b   ; 0xC0CD: la espera tras morir
	ld a,(hl)			;418e
	and a			;418f
	jp z,bucle_del_juego		;4190   ; -> Un cuadro de juego: espera la interrupcion y mueve, comprueba y pinta todo
	dec (hl)			;4193
	jp nz,bucle_del_juego		;4194   ; -> Un cuadro de juego: espera la interrupcion y mueve, comprueba y pinta todo
	ld a,0ffh		;4197   ; la espera acabada: la interrupcion deja de mover
	ld (0c0cch),a		;4199   ; 0xC0CC: la interrupcion sin juego
	call quita_sprites		;419c   ; Los 32 sprites fuera
	ld a,(0c000h)		;419f   ; en la demostracion, al titulo
	and a			;41a2
	jp nz,titulo_y_partida		;41a3   ; -> El titulo (0x6F63); al volver, la partida (o la demostracion) desde la primera entrada
	ld a,(0c002h)		;41a6   ; sin vidas (bit 0 de 0xC002), GAME OVER
	rrca			;41a9
	ld de,00100h		;41aa
	jr c,L_41BA		;41ad
	call pinta_game_over		;41af   ; GAME OVER en la fila 0x0C columna 0x0C (texto 0x84C4)
	ld hl,08e59h		;41b2   ; la musica del GAME OVER
	call suena		;41b5   ; Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
	ld d,010h		;41b8
L_41BA:
	call espera_larga		;41ba   ; Espera D x 256 vueltas de E
	ld a,(0c002h)		;41bd   ; con vidas, la siguiente
	rrca			;41c0
	jp c,empieza_vida		;41c1   ; -> Pantalla, vidas y entrada a la zona en que estaba Wiz
	ld de,01000h		;41c4   ; GAME OVER: 0x1000 vueltas esperando un boton
L_41C7:
	push de			;41c7
	call algun_boton		;41c8   ; NZ con un boton (espacio o boton 1)
	jr z,L_41D0		;41cb   ; sin boton, sigue esperando
	pop de			;41cd
L_41CE:
	jr L_41D6		;41ce
L_41D0:
	pop de			;41d0
	dec de			;41d1   ; una vuelta menos de espera
	ld a,d			;41d2
	or e			;41d3
	jr nz,L_41C7		;41d4   ; hasta 0x1000
L_41D6:
	call borra_pantalla		;41d6   ; La pantalla de nombres a 0x40 (en blanco)
	call quita_sprites		;41d9   ; Los 32 sprites fuera
	ld hl,0864dh		;41dc   ; la musica del titulo
	call suena		;41df   ; Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
	jp titulo_y_partida		;41e2   ; -> El titulo (0x6F63); al volver, la partida (o la demostracion) desde la primera entrada
pinta_game_over:		; GAME OVER en la fila 0x0C columna 0x0C (texto 0x84C4)
	push bc			;41e5
	push hl			;41e6
	ld de,00c0ch		;41e7
	ld hl,084c4h		;41ea
	call pinta_texto		;41ed   ; Texto de HL (longitud y bytes) en la pantalla (fila E, columna D)
	pop hl			;41f0
	pop bc			;41f1
	ret			;41f2
pagina2_cartucho:		; Copia la ranura de la pagina 1 (la del cartucho) a la pagina 2: los 32 KB a la vista
	call 00138h		;41f3   ; BIOS RSLREG - Reads the primary slot register
	and 0cfh		;41f6   ; se queda con las ranuras de las paginas 0, 1 y 3
	ld c,a			;41f8
	add a,a			;41f9   ; la de la pagina 1 (bits 2-3) dos bits mas arriba: la pagina 2 (bits 4-5)
	add a,a			;41fa
	and 030h		;41fb
	or c			;41fd
	call 0013bh		;41fe   ; BIOS WSLREG - Writes value to the primary slot register
	ei			;4201
	ret			;4202
mando_2_de_prueba:		; Con un boton pulsado, el boton A de la palanca 2 y una direccion: arriba el TIME de nuevo, derecha un objeto de cada, abajo la vida extra, izquierda la muerte
	call algun_boton		;4203   ; solo con un boton pulsado
	ret z			;4206
	ld a,002h		;4207
	call 000d8h		;4209   ; BIOS GTTRIG - Returns current trigger status | GTTRIG 2: el boton A de la palanca 2
	cp 0ffh		;420c
	jr z,L_4215		;420e
	xor a			;4210
	ld (0c05fh),a		;4211   ; 0xC05F: el boton 2 ya pulsado
	ret			;4214
L_4215:
	ld a,(0c05fh)		;4215   ; una vez por pulsacion
	and a			;4218
	ret nz			;4219
	inc a			;421a
	ld (0c05fh),a		;421b   ; 0xC05F: el boton 2 ya pulsado
	ld hl,08d05h		;421e
	call suena		;4221   ; Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
	ld a,002h		;4224   ; GTSTCK 2: la palanca 2
	call 000d5h		;4226   ; BIOS GTSTCK - Returns the joystick status
	or a			;4229
	ret z			;422a
	cp 001h		;422b   ; arriba: el TIME de salida otra vez
	jp z,pon_tiempo		;422d   ; -> El TIME de salida (0x8646)
	cp 003h		;4230   ; derecha: un objeto mas de cada
	jp z,todos_los_objetos		;4232   ; -> Un objeto mas de cada uno de los 8 primeros
	cp 005h		;4235   ; abajo: la vida extra cae
	jp z,pide_vida_extra		;4237   ; -> En la zona 0, la vida extra empieza a caer
	cp 007h		;423a   ; izquierda: Wiz muere
	ret nz			;423c
	ld ix,0c004h		;423d   ; 0xC004: Wiz: el estado (bit 0 el sentido; 2 de pie, 4 salto, 6 caida, 8 muerte)
	jp mata_wiz		;4241   ; -> Wiz muere: estado 8 y el sonido que baja (0x8E1F)
mapa_cambiado:		; Pide repintar el mapa de la pantalla (0xC0E1 = 1)
	ld a,001h		;4244
	ld (0c0e1h),a		;4246   ; 0xC0E1: el mapa cambiado (hay que pintarlo)
	ret			;4249
byte_del_tramo:		; A = el byte de atributos del tramo que esta entrando (el siguiente al de 0xC3D9)
	ld hl,(0c3d9h)		;424a   ; el byte que sigue al numero de tramo: los bits del tramo (4 enemigo grande, 6 bloque, 7 cofre)
	inc hl			;424d   ; el byte de los bits del tramo
	ld a,(hl)			;424e
	ret			;424f
cuenta_el_tiempo:		; Resta una unidad al TIME; a cero, la muerte por tiempo
	ld a,(0c149h)		;4250   ; con el reloj parado (objeto 2) no cuenta
	and a			;4253
	ret nz			;4254
	ld a,(0c004h)		;4255   ; sin partida no cuenta
	and a			;4258
	ret z			;4259
	ld a,(0c150h)		;425a   ; con el premio 6 cuenta cada cuadro; si no, uno de cada 4
	and a			;425d
	jr nz,L_4266		;425e
	ld a,(0c0deh)		;4260   ; 0xC0DE: la cuenta de cuadros (16 bits)
	and 003h		;4263
	ret nz			;4265
L_4266:
	ld a,(0c0cfh)		;4266   ; con el objeto 8 en marcha no cuenta
	and a			;4269
	ret nz			;426a
	ld b,005h		;426b   ; las 5 cifras del TIME a cero
	ld hl,0c3e6h		;426d   ; 0xC3E6: el TIME (5 cifras)
	ld a,(hl)			;4270
L_4271:
	or (hl)			;4271
	jr nz,L_428E		;4272
	inc hl			;4274
	djnz L_4271		;4275
	ld hl,084f5h		;4277   ; TIME OVER (texto 0x84F5)
	call pinta_textos		;427a   ; Textos (columna, fila, texto) hasta 0xFF
	ld e,020h		;427d   ; la pausa antes de morir
	call espera		;427f   ; Espera E x 256 vueltas
	ld a,001h		;4282
	ld (0c149h),a		;4284   ; 0xC149: el reloj parado
	ld ix,0c004h		;4287   ; 0xC004: Wiz: el estado (bit 0 el sentido; 2 de pie, 4 salto, 6 caida, 8 muerte)
	jp pierde_vida		;428b   ; -> Una vida menos; sin vidas, la partida acaba (bit 0 de 0xC002)
L_428E:
	ld b,005h		;428e   ; resta 1 con el acarreo hacia la izquierda: cada cifra que pasa de 0 a 0xFF vuelve a 9
	ld hl,0c3e6h		;4290   ; 0xC3E6: el TIME (5 cifras)
L_4293:
	dec (hl)			;4293   ; la cifra baja uno
	ld a,(hl)			;4294
	cp 009h		;4295   ; sin pasar de 0 a 0xFF, acabado
	jr c,L_429F		;4297
	ld a,009h		;4299   ; de 0 a 9 y la siguiente cifra
	ld (hl),a			;429b
	inc hl			;429c   ; la cifra de la izquierda
	djnz L_4293		;429d
L_429F:
	ld de,01601h		;429f   ; el TIME en la fila 1, columna 0x16
	ld hl,0c3ech		;42a2   ; 0xC3EC: el TIME (puntero de pintar)
	jp pinta_cifras		;42a5   ; -> 6 cifras desde HL hacia atras en la pantalla DE (sin ceros a la izquierda)
vida_extra_baja:		; La vida extra que cae: la quita al llegar arriba
	ld ix,0c14ch		;42a8   ; 0xC14C: la vida extra que cae
	ld a,(ix+000h)		;42ac   ; la vida extra cae hasta la Y 0x10 (sube por la pantalla: la Y baja)
	or a			;42af   ; sin vida extra, nada
	ret z			;42b0
	ld a,(ix+002h)		;42b1
	cp 010h		;42b4   ; arriba del todo (X < 0x10): se quita
	jr nc,L_42BD		;42b6
	ld (ix+000h),000h		;42b8
	ret			;42bc
L_42BD:
	dec (ix+002h)		;42bd
	ret			;42c0
pinta_vida_extra:		; El sprite de la vida extra que cae (dibujo 0x64, color 0x0B) en 0x1B78
	ld hl,01b78h		;42c1   ; el sprite 30
	ld ix,0c14ch		;42c4   ; 0xC14C: la vida extra que cae
	ld a,(ix+000h)		;42c8
	or a			;42cb
	jp z,sprite_fuera		;42cc   ; -> Sprite fuera (Y = 0xD1) y HL al siguiente
	ld a,064h		;42cf   ; el dibujo 0x64, el color 0x0B
	ld c,00bh		;42d1
	jp pon_sprite		;42d3   ; -> Escribe un sprite en HL: Y (ix+1), X (ix+2), dibujo B, color C
color_del_jefe:		; A = el color de la cara del jefe de la zona (tabla 0x8266)
	ld hl,08266h		;42d6   ; 0x8266: el color de la cara de cada zona
	ld a,(0c069h)		;42d9   ; 0xC069: la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)
	ld c,a			;42dc   ; indice: la zona
	ld b,000h		;42dd
	add hl,bc			;42df
	ld a,(hl)			;42e0   ; el color
	ret			;42e1
arranca_el_jefe:		; Si se pidio, pone al jefe en marcha: su cara en la pantalla, su estado y su musica
	ld a,(0c0f1h)		;42e2   ; ya esta en marcha
	and a			;42e5
	ret nz			;42e6
	ld a,(0c0f2h)		;42e7   ; o no se pidio
	and a			;42ea
	ret z			;42eb
	xor a			;42ec
	ld (0c0f2h),a		;42ed   ; 0xC0F2: el jefe pedido
	inc a			;42f0
	ld (0c0f1h),a		;42f1   ; 0xC0F1: el jefe en marcha
	ld (0c0f0h),a		;42f4   ; 0xC0F0: el jefe o el enemigo grande en marcha (no nacen enemigos y los que hay van mas rapidos)
	ld a,(0c069h)		;42f7   ; la cara lleva color en la zona 1; en la 2 solo con el jefe 1 vencido; en la 4 con los dos
	cp 001h		;42fa
	jr z,L_4318		;42fc
	cp 002h		;42fe
	jr nz,L_430B		;4300
	ld a,(0c077h)		;4302   ; 0xC077: el jefe de la zona 1 vencido
	and a			;4305
	jr nz,L_4318		;4306
	xor a			;4308
	jr L_431B		;4309
L_430B:
	ld a,(0c077h)		;430b   ; 0xC077: el jefe de la zona 1 vencido
	ld c,a			;430e   ; jefe 1 y jefe 2 vencidos?
	ld a,(0c078h)		;430f   ; 0xC078: el jefe de la zona 2 vencido
	and c			;4312
	jr nz,L_4318		;4313
	xor a			;4315   ; si no, sin color
	jr L_431B		;4316
L_4318:
	call color_del_jefe		;4318   ; A = el color de la cara del jefe de la zona (tabla 0x8266)
L_431B:
	ld (0c146h),a		;431b   ; el color de la cara (0: transparente)
	call pinta_cara_jefe		;431e   ; la cara en los patrones y sus colores
	call colorea_cara_jefe		;4321   ; Los colores de la cara del jefe en los tercios 2 y 3 (0xC146)
	ld iy,0c0f3h		;4324   ; el jefe: estado 2, en la casilla (0x0E, 0x13)
	ld (iy+000h),002h		;4328
	ld (iy+001h),00eh		;432c
	ld (iy+002h),013h		;4330
	ld (iy+004h),000h		;4334
	ld (iy+005h),000h		;4338
	ld a,005h		;433c   ; la musica del jefe
	ld (0c0cbh),a		;433e   ; 0xC0CB: la musica de la zona
	ld hl,08673h		;4341
	jp suena		;4344   ; -> Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
carga_sprites_pedidos:		; Copia a la VRAM los sprites que se pidieron en este cuadro (0xC160, 0xC161, 0xC147, 0xC148)
	ld a,(0c160h)		;4347   ; 0xC160: los sprites 18-21 desde 0x9240 y 0x9400 (enemigo grande)
	and a			;434a
	jr z,L_436F		;434b
	ld a,(0c0fbh)		;434d   ; con el enemigo grande en marcha no se tocan
	and a			;4350
	ret nz			;4351
	ld hl,09240h		;4352   ; 0x9240: 4 sprites
	ld de,03a40h		;4355   ; al sprite 18 (0x3A40)
	ld bc,00080h		;4358
	call 0005ch		;435b   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM: 128 bytes de 0x9240 a 0x3A40 (dibujos de sprites, el 18)
	ld hl,09400h		;435e   ; 0x9400
	ld de,03e40h		;4361   ; al sprite 50 (0x3E40)
	ld bc,00080h		;4364
	call 0005ch		;4367   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM: 128 bytes de 0x9400 a 0x3E40 (dibujos de sprites, el 50)
	xor a			;436a   ; pedido hecho
	ld (0c160h),a		;436b   ; 0xC160: cargar los sprites 18-21 (0x9240)
	ret			;436e
L_436F:
	ld a,(0c161h)		;436f   ; 0xC161: los 8 primeros (Wiz) de 0x9000 y sus espejos
	and a			;4372
	jr z,L_4390		;4373
	ld hl,09000h		;4375   ; 0x9000: los 8 sprites de Wiz
	ld de,03800h		;4378
	ld bc,00100h		;437b
	push hl			;437e
	call 0005ch		;437f   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM: 256 bytes de 0x9000 a 0x3800 (dibujos de sprites, el 0)
	pop hl			;4382
	ld de,03c00h		;4383   ; y sus espejos en el 32 (0x3C00)
	ld b,008h		;4386
	call sprites_espejo		;4388   ; B dibujos de 32 bytes copiados al reves (mirando al otro lado)
	xor a			;438b   ; pedido hecho
	ld (0c161h),a		;438c   ; 0xC161: cargar los sprites 0-7 (0x9000)
	ret			;438f
L_4390:
	ld a,(0c147h)		;4390   ; 0xC147: los sprites 10-12 de 0x9140 y 0x91A0
	and a			;4393
	jr z,L_43C6		;4394
	xor a			;4396
	ld (0c147h),a		;4397   ; 0xC147: cargar los sprites 10-12 (0x9140)
	ld hl,09140h		;439a   ; 0x9140: los sprites 10 y 11
	ld de,03940h		;439d
	ld bc,00040h		;43a0
	push hl			;43a3
	call 0005ch		;43a4   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM: 64 bytes de 0x9140 a 0x3940 (dibujos de sprites, el 10)
	pop hl			;43a7
	ld de,03d40h		;43a8   ; sus espejos
	ld b,002h		;43ab
	call sprites_espejo		;43ad   ; B dibujos de 32 bytes copiados al reves (mirando al otro lado)
	ld hl,091a0h		;43b0   ; 0x91A0: el sprite 13
	ld de,039a0h		;43b3
	ld bc,00020h		;43b6
	push hl			;43b9
	call 0005ch		;43ba   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM: 32 bytes de 0x91A0 a 0x39A0 (dibujos de sprites, el 13)
	pop hl			;43bd
	ld b,001h		;43be
	ld de,03da0h		;43c0   ; su espejo
	jp sprites_espejo		;43c3   ; -> B dibujos de 32 bytes copiados al reves (mirando al otro lado)
L_43C6:
	ld a,(0c148h)		;43c6   ; 0xC148: los sprites 10-12 de 0xB862 y 0xB9AC (zona 3)
	and a			;43c9
	ret z			;43ca
	xor a			;43cb
	ld (0c148h),a		;43cc   ; 0xC148: cargar los sprites 10-12 (0xB862)
	ld hl,0b862h		;43cf   ; 0xB862: los sprites 10 y 11 de la zona 3
	ld de,03940h		;43d2
	ld bc,00040h		;43d5
	push hl			;43d8
	call 0005ch		;43d9   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM: 64 bytes de 0xB862 a 0x3940 (dibujos de sprites, el 10)
	pop hl			;43dc
	ld b,002h		;43dd
	ld de,03d40h		;43df
	call sprites_espejo		;43e2   ; B dibujos de 32 bytes copiados al reves (mirando al otro lado)
	ld hl,0b9ach		;43e5   ; 0xB9AC: el 13
	ld de,039a0h		;43e8
	ld bc,00020h		;43eb
	push hl			;43ee
	call 0005ch		;43ef   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM: 32 bytes de 0xB9AC a 0x39A0 (dibujos de sprites, el 13)
	pop hl			;43f2
	ld b,001h		;43f3
	ld de,03da0h		;43f5
	jp sprites_espejo		;43f8   ; -> B dibujos de 32 bytes copiados al reves (mirando al otro lado)
pinta_cara_jefe:		; La cara del jefe en los tercios 2 y 3 de los patrones (0x9946, 0x1E0 bytes)
	ld de,00b00h		;43fb   ; el tercio 2 de los patrones (0x0B00)
	call copia_cara_jefe		;43fe   ; LDIRVM de los 0x1E0 bytes de la cara del jefe (0x9946) a DE
	ld de,01300h		;4401   ; el tercio 3 (0x1300)
	jp copia_cara_jefe		;4404   ; -> LDIRVM de los 0x1E0 bytes de la cara del jefe (0x9946) a DE
copia_cara_jefe:		; LDIRVM de los 0x1E0 bytes de la cara del jefe (0x9946) a DE
	ld hl,09946h		;4407
	ld bc,001e0h		;440a
	jp 0005ch		;440d   ; BIOS LDIRVM - Block transfers to VRAM from memory
colorea_cara_jefe:		; Los colores de la cara del jefe en los tercios 2 y 3 (0xC146)
	ld hl,02b00h		;4410   ; el color de los tercios 2 y 3
	call rellena_color_cara		;4413   ; Rellena 0x1E0 bytes de la VRAM con el color de 0xC146
	ld hl,03300h		;4416
	jp rellena_color_cara		;4419   ; -> Rellena 0x1E0 bytes de la VRAM con el color de 0xC146
rellena_color_cara:		; Rellena 0x1E0 bytes de la VRAM con el color de 0xC146
	ld bc,001e0h		;441c
L_441F:
	ld a,(0c146h)		;441f   ; 0xC146: el color de la cara del jefe
	call escribe_vram		;4422   ; WRTVRM de A en HL y HL + 1
	dec bc			;4425   ; los 0x1E0 bytes
	ld a,b			;4426
	or c			;4427
	jr nz,L_441F		;4428
	ret			;442a
pinta_objeto5:		; El sprite del objeto 5 (0xC105) segun su estado
	ld ix,0c105h		;442b   ; 0xC105: el objeto 5: el estado
	ld hl,01b08h		;442f   ; el sprite 2
	ld a,(ix+000h)		;4432
	or a			;4435
	jp z,sprite_fuera		;4436   ; -> Sprite fuera (Y = 0xD1) y HL al siguiente
	dec a			;4439   ; estados 1, 2-3 y 4
	jr z,L_445B		;443a
	cp 003h		;443c
	jr c,L_4448		;443e
	jr z,L_4471		;4440
	cp 004h		;4442
	jp z,L_447F		;4444
	ret			;4447
L_4448:
	ld c,007h		;4448   ; estados 2 y 3: el dibujo 0x3C mirando segun el bit 0
	ld a,03ch		;444a
	bit 0,(ix+000h)		;444c
	jp z,pon_sprite		;4450   ; -> Escribe un sprite en HL: Y (ix+1), X (ix+2), dibujo B, color C
	or 080h		;4453
	call pon_sprite		;4455   ; Escribe un sprite en HL: Y (ix+1), X (ix+2), dibujo B, color C
	jp sprite_fuera		;4458   ; -> Sprite fuera (Y = 0xD1) y HL al siguiente
L_445B:
	ld iy,0c004h		;445b   ; estado 1: pegado a Wiz, el dibujo 0xE0 o 0xE4 segun su sentido
	bit 0,(iy+000h)		;445f   ; el sentido de Wiz
	ld a,0e0h		;4463
	jr z,L_4469		;4465
	add a,004h		;4467   ; mirando al otro lado: 0xE4
L_4469:
	ld c,007h		;4469
	call pon_sprite		;446b   ; Escribe un sprite en HL: Y (ix+1), X (ix+2), dibujo B, color C
	jp sprite_fuera		;446e   ; -> Sprite fuera (Y = 0xD1) y HL al siguiente
L_4471:
	ld a,0d8h		;4471   ; estado 3: dos sprites (0xD8 y 0xDC)
	ld c,00ah		;4473
	call pon_sprite		;4475   ; Escribe un sprite en HL: Y (ix+1), X (ix+2), dibujo B, color C
	ld a,0dch		;4478
	ld c,006h		;447a
	jp pon_sprite		;447c   ; -> Escribe un sprite en HL: Y (ix+1), X (ix+2), dibujo B, color C
L_447F:
	ld a,0bch		;447f   ; estado 4: el dibujo 0xBC
	ld c,007h		;4481
	jp pon_sprite		;4483   ; -> Escribe un sprite en HL: Y (ix+1), X (ix+2), dibujo B, color C
pinta_objetos:		; Los 10 objetos del marcador, del 0 al 9 (el dibujo lleno o vacio), y la cuenta del objeto 9
	ld ix,0c08fh		;4486   ; 0xC08F: cuantos hay de cada objeto
	ld de,00815h		;448a   ; en la fila 0x15, desde la columna 8, de 2 en 2
	ld hl,082afh		;448d   ; 0x82AF: el dibujo de cada objeto (6 bytes)
	ld b,00ah		;4490
L_4492:
	ld a,(ix+000h)		;4492   ; hay alguno?
	or a			;4495
	push hl			;4496
	jr nz,L_449C		;4497
	ld hl,082f1h		;4499   ; sin ninguno, el dibujo vacio (0x82F1)
L_449C:
	call pinta_bloque		;449c   ; el dibujo en su sitio del marcador
	pop hl			;449f
	inc hl			;44a0   ; 6 bytes por dibujo
	inc hl			;44a1
	inc hl			;44a2
	inc hl			;44a3
	inc hl			;44a4
	inc hl			;44a5
	inc d			;44a6   ; dos columnas mas alla
	inc d			;44a7
	inc ix		;44a8   ; el objeto siguiente
	djnz L_4492		;44aa
	ld a,(0c098h)		;44ac   ; el objeto 9 lleva la cuenta: 0 es un espacio
	or a			;44af
	jr nz,L_44B6		;44b0
	ld a,040h		;44b2   ; sin ninguno, un espacio
	jr L_44BC		;44b4
L_44B6:
	cp 00ah		;44b6   ; de 10 en adelante se resta 10 (una cifra)
	jr c,L_44BC		;44b8
	sub 00ah		;44ba
L_44BC:
	ld de,01c16h		;44bc   ; la cifra en (0x1C, 0x16)
	jp pinta_caracter		;44bf   ; -> A en la pantalla (fila E, columna D); D + 1
cambia_de_objeto:		; Con la tecla de cambiar, el siguiente objeto que haya (0xC104)
	ld a,(0c07fh)		;44c2   ; en una escena parada no se cambia
	and a			;44c5
	ret nz			;44c6
	call tecla_de_objeto		;44c7   ; abajo
	jr nz,L_44D1		;44ca
	xor a			;44cc
	ld (0c164h),a		;44cd   ; 0xC164: la tecla de objeto ya pulsada
	ret			;44d0
L_44D1:
	ld a,(0c164h)		;44d1   ; una vez por pulsacion
	and a			;44d4
	ret nz			;44d5
	ld a,001h		;44d6
	ld (0c164h),a		;44d8   ; 0xC164: la tecla de objeto ya pulsada
	ld a,(0c104h)		;44db   ; el siguiente objeto del que haya alguno (0 = ninguno)
	ld b,000h		;44de
L_44E0:
	inc a			;44e0   ; el siguiente objeto
	cp 00ah		;44e1   ; pasado el 10, ninguno (0)
	jr c,L_44E8		;44e3
	xor a			;44e5
	jr L_44F2		;44e6
L_44E8:
	ld hl,0c08fh		;44e8   ; cuantos hay de ese
	ld c,a			;44eb
	add hl,bc			;44ec
	ld a,(hl)			;44ed   ; cuantos de ese
	or a			;44ee
	ld a,c			;44ef
	jr z,L_44E0		;44f0
L_44F2:
	cp 008h		;44f2   ; el objeto 8 (las llaves) solo se elige en la zona 5 y con 3 o mas
	jr nz,L_4506		;44f4
	ld a,(0c069h)		;44f6   ; 0xC069: la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)
	cp 005h		;44f9
	ld a,c			;44fb
	jr nz,L_44E0		;44fc
	ld a,(0c097h)		;44fe   ; 0xC097: el objeto 8: las llaves (3 para el puente de la salida)
	cp 003h		;4501
	ld a,c			;4503
	jr c,L_44E0		;4504
L_4506:
	ld (0c104h),a		;4506   ; 0xC104: el objeto elegido
	ret			;4509
pinta_cursor_objeto:		; El cursor sobre el objeto elegido: un sprite en 0x1B7C, Y 0xA8, X 0x40 + 0x10 por objeto
	ld hl,01b7ch		;450a   ; el sprite 31: el cursor sobre el objeto elegido
	ld a,(0c104h)		;450d   ; 0xC104: el objeto elegido
	ld d,a			;4510
	or a			;4511
	ld a,0a8h		;4512   ; la Y 0xA8: la fila del marcador
	call escribe_vram		;4514   ; WRTVRM de A en HL y HL + 1
	ld b,d			;4517
	ld a,040h		;4518   ; la X: 0x40 + objeto x 16
	inc b			;451a
L_451B:
	dec b			;451b   ; 16 pixeles por objeto
	jr z,L_4522		;451c
	add a,010h		;451e
	jr L_451B		;4520
L_4522:
	call escribe_vram		;4522   ; WRTVRM de A en HL y HL + 1
	ld a,060h		;4525
	call escribe_vram		;4527   ; WRTVRM de A en HL y HL + 1
	ld a,008h		;452a
	jp escribe_vram		;452c   ; -> WRTVRM de A en HL y HL + 1
pide_enemigo_grande:		; Con el bit 4 del tramo, el enemigo grande; espera a que no haya enemigos cerca y lo pone
	ld a,(0c0fah)		;452f   ; el enemigo grande ya esta
	and a			;4532
	ret nz			;4533
	ld a,(0c0f9h)		;4534   ; 0xC0F9: el enemigo grande pedido
	and a			;4537
	jr nz,L_4564		;4538
	ld a,(0c069h)		;453a   ; solo en la zona 0
	and a			;453d
	ret nz			;453e
	call byte_del_tramo		;453f   ; el bit 4 del tramo: aqui sale el enemigo grande (y se borra para que no vuelva)
	and 010h		;4542
	ret z			;4544
	xor 010h		;4545
	ld (hl),a			;4547
	ld a,001h		;4548
	ld (0c0f0h),a		;454a   ; 0xC0F0: el jefe o el enemigo grande en marcha (no nacen enemigos y los que hay van mas rapidos)
pide_enemigo_grande_ya:		; Pide el enemigo grande con la musica 4
	ld a,004h		;454d   ; la musica del enemigo grande
	ld (0c0cbh),a		;454f   ; 0xC0CB: la musica de la zona
	ld hl,(0c15eh)		;4552   ; 0xC15E: la espera del READY
	ld a,h			;4555
	or l			;4556
	jr nz,L_455F		;4557
	ld hl,08f8dh		;4559
	call suena		;455c   ; Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
L_455F:
	ld a,001h		;455f
	ld (0c0f9h),a		;4561   ; 0xC0F9: el enemigo grande pedido
L_4564:
	ld b,004h		;4564   ; espera a que los 4 enemigos esten quietos o fuera (estado 1 o mas de 9)
	ld ix,0c013h		;4566   ; 0xC013: los 4 enemigos (16 bytes cada uno)
	ld de,00010h		;456a
L_456D:
	ld a,(ix+000h)		;456d   ; estados 1-9: en marcha
	dec a			;4570
	cp 009h		;4571
	ret c			;4573
	add ix,de		;4574   ; 16 bytes por enemigo
	djnz L_456D		;4576
	ld a,(0c0ffh)		;4578   ; con el objeto que cruza en pantalla tampoco
	and a			;457b
	ret nz			;457c
	di			;457d   ; sin interrupciones mientras se cargan los sprites
	ld a,001h		;457e
	ld (0c0fah),a		;4580   ; 0xC0FA: el enemigo grande en marcha
	xor a			;4583
	ld (0c088h),a		;4584   ; 0xC088: los golpes al enemigo grande
	ld ix,0c0fbh		;4587   ; sale por un lado al azar, a una Y al azar (0x1E-0x3D), en la X 0xE0
	call aleatorio		;458b   ; A = un numero al azar (el registro R mezclado con 0xC011)
	and 001h		;458e   ; el estado 1 o 2: el lado
	inc a			;4590
	ld (ix+000h),a		;4591
	call aleatorio		;4594   ; A = un numero al azar (el registro R mezclado con 0xC011)
	and 01fh		;4597   ; la Y al azar
	add a,01eh		;4599
	ld (ix+001h),a		;459b
	ld (ix+002h),0e0h		;459e   ; la X: el borde derecho
	ld hl,0a94eh		;45a2   ; sus dibujos (0xA94E) en los sprites 18-21 y sus espejos
	ld de,03a40h		;45a5
	ld bc,00080h		;45a8
	push hl			;45ab
	call 0005ch		;45ac   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM: 128 bytes de 0xA94E a 0x3A40 (dibujos de sprites, el 18)
	pop hl			;45af
	ld de,03e40h		;45b0
	ld b,004h		;45b3
	call sprites_espejo		;45b5   ; B dibujos de 32 bytes copiados al reves (mirando al otro lado)
	ei			;45b8   ; las interrupciones
	xor a			;45b9
	ld (0c0f9h),a		;45ba   ; 0xC0F9: el enemigo grande pedido
	ret			;45bd
pide_objeto_que_cruza:		; En la zona 0, sin jefe ni enemigo grande, Wiz andando y las decenas del TIME a 0: el objeto que cruza
	ld a,(0c069h)		;45be   ; solo en la zona 0, sin nada mas en pantalla
	and a			;45c1
	ret nz			;45c2
	ld a,(0c0ffh)		;45c3   ; 0xC0FF: el objeto que cruza en marcha
	and a			;45c6
	ret nz			;45c7
	ld a,(0c0f1h)		;45c8   ; 0xC0F1: el jefe en marcha
	and a			;45cb
	ret nz			;45cc
	ld a,(0c0fbh)		;45cd   ; 0xC0FB: el enemigo grande: el estado
	and a			;45d0
	ret nz			;45d1
	ld a,(0c100h)		;45d2   ; la primera vez: Wiz andando (estado 2) cuando las decenas del TIME estan a 0
	and a			;45d5
	jr nz,L_45EE		;45d6
	ld a,(0c004h)		;45d8   ; 0xC004: Wiz: el estado (bit 0 el sentido; 2 de pie, 4 salto, 6 caida, 8 muerte)
	cp 002h		;45db
	ret nz			;45dd
	ld a,(0c007h)		;45de   ; 0xC007: Wiz: andando
	or a			;45e1
	ret z			;45e2
	ld a,(0c3e7h)		;45e3   ; 0xC3E7: el TIME, la segunda cifra
	or a			;45e6
	ret nz			;45e7
	ld a,001h		;45e8
	ld (0c100h),a		;45ea   ; 0xC100: el objeto que cruza pedido
	ret			;45ed
L_45EE:
	ld hl,0c0e2h		;45ee   ; sale por arriba o por abajo segun donde este Wiz, si no hay enemigos por ese lado
	ld a,(0c005h)		;45f1   ; 0xC005: Wiz: la Y
	cp 067h		;45f4   ; Wiz por debajo de 0x67: sale por abajo (0x8F)
	ld d,047h		;45f6
	jr c,L_45FD		;45f8
	ld d,08fh		;45fa
	inc hl			;45fc   ; el contador del otro lado
L_45FD:
	ld a,(hl)			;45fd   ; hay enemigos por ese lado: no sale
	and a			;45fe
	ret nz			;45ff
	ld ix,0c101h		;4600   ; 0xC101: estado 1, la Y y la X 0x10
	ld (ix+000h),001h		;4604
	ld (ix+001h),d		;4608
	ld (ix+002h),010h		;460b
	ld a,001h		;460f
	ld (0c0ffh),a		;4611   ; 0xC0FF: el objeto que cruza en marcha
	ret			;4614
pinta_disparo:		; El sprite del disparo (0xC165) en 0x1B00 segun su tipo
	ld ix,0c165h		;4615   ; 0xC165: el disparo: el estado
	ld hl,01b00h		;4619   ; el sprite 0
	ld a,(ix+000h)		;461c
	or a			;461f
	jp z,sprite_fuera		;4620   ; -> Sprite fuera (Y = 0xD1) y HL al siguiente
	dec a			;4623   ; tipo 1: el disparo normal
	jr z,L_463B		;4624
	ld a,(ix+003h)		;4626   ; la explosion del disparo: dibujo 0xFC, color 0x0B, unos cuadros
	or a			;4629
	jr nz,L_4631		;462a
	ld (ix+000h),000h		;462c
	ret			;4630
L_4631:
	ld a,0fch		;4631   ; la explosion
	ld c,00bh		;4633
	dec (ix+003h)		;4635   ; su cuenta
	jp pon_sprite		;4638   ; -> Escribe un sprite en HL: Y (ix+1), X (ix+2), dibujo B, color C
L_463B:
	ld a,(ix+005h)		;463b   ; el tipo (ix+5): 0 dibujo 0xF4, 1 dibujo 0xEC color 7, otros el 0x30
	or a			;463e
	jr nz,L_4645		;463f
	ld a,0f4h		;4641   ; el tipo 0: 0xF4
	jr L_4659		;4643
L_4645:
	dec a			;4645
	jr z,L_464F		;4646
	ld a,0ech		;4648   ; el tipo 1: 0xEC
	ld c,007h		;464a
	jp pon_sprite		;464c   ; -> Escribe un sprite en HL: Y (ix+1), X (ix+2), dibujo B, color C
L_464F:
	ld a,030h		;464f   ; el dibujo 0x30, al reves con el bit 7 del paso
	bit 7,(ix+003h)		;4651
	jr z,L_4659		;4655
	or 080h		;4657
L_4659:
	ld c,004h		;4659
	jp pon_sprite		;465b   ; -> Escribe un sprite en HL: Y (ix+1), X (ix+2), dibujo B, color C
pinta_bala_enemiga:		; El sprite de la bala enemiga (0xC16B) en 0x1B04
	ld ix,0c16bh		;465e   ; 0xC16B: la bala enemiga: el estado
	ld hl,01b04h		;4662   ; el sprite 1
	ld a,(ix+000h)		;4665
	or a			;4668
	jp z,sprite_fuera		;4669   ; -> Sprite fuera (Y = 0xD1) y HL al siguiente
	ld a,(ix+004h)		;466c   ; la bala gorda (ix+4 <> 0) o la normal
	or a			;466f
	jr z,L_4676		;4670
	ld a,0f8h		;4672
	jr L_4678		;4674
L_4676:
	ld a,0f4h		;4676
L_4678:
	ld d,a			;4678   ; D = el dibujo
	ld c,(ix+004h)		;4679
	ld b,000h		;467c
	push hl			;467e
	ld hl,0829ah		;467f   ; el color de 0x829A segun el tipo
	add hl,bc			;4682
	ld a,(hl)			;4683   ; el color de la bala
	ld c,a			;4684
	ld a,d			;4685
	pop hl			;4686
	jp pon_sprite		;4687   ; -> Escribe un sprite en HL: Y (ix+1), X (ix+2), dibujo B, color C
pon_sprite:		; Escribe un sprite en HL: Y (ix+1), X (ix+2), dibujo B, color C
	ld b,a			;468a   ; B = el dibujo
	ld a,(ix+001h)		;468b
	call escribe_vram		;468e   ; WRTVRM de A en HL y HL + 1
	ld a,(ix+002h)		;4691
	call escribe_vram		;4694   ; WRTVRM de A en HL y HL + 1
	ld a,b			;4697
	call escribe_vram		;4698   ; WRTVRM de A en HL y HL + 1
	ld a,c			;469b   ; C = el color
	jp escribe_vram		;469c   ; -> WRTVRM de A en HL y HL + 1
casillas_bf:		; Al azar, la casilla 0xBF en dos casillas de la fila 9 del borde por el que entra la columna
	ld hl,0c299h		;469f   ; 0xC299: la fila 9, columna 0 (hacia la derecha)
	jp m,L_46A9		;46a2   ; hacia la izquierda, + 0x1E: la columna 30
	ld de,0001eh		;46a5
	add hl,de			;46a8
L_46A9:
	ld a,(0c0ddh)		;46a9   ; parpadea unos cuadros
	and a			;46ac
	jr z,L_46BB		;46ad
	dec a			;46af   ; la cuenta del parpadeo
	ld (0c0ddh),a		;46b0   ; 0xC0DD: la cuenta de las casillas 0xBF al azar
	rrca			;46b3   ; una columna si y otra no
	ret c			;46b4
	ld a,0bfh		;46b5   ; 0xBF en las dos casillas (en el borde: el desplazamiento la mete en pantalla)
	ld (hl),a			;46b7   ; las dos casillas
	inc hl			;46b8
	ld (hl),a			;46b9
	ret			;46ba
L_46BB:
	call aleatorio		;46bb   ; al azar, una de cada 32 columnas
	cp 008h		;46be   ; 8 de 256: empieza
	ret nc			;46c0
	and 002h		;46c1   ; 6 u 8 cuadros
	add a,006h		;46c3
	ld (0c0ddh),a		;46c5   ; 0xC0DD: la cuenta de las casillas 0xBF al azar
	ret			;46c8
mueve_premio:		; El premio en pantalla se mueve con el desplazamiento; fuera, se quita
	sla a		;46c9   ; A x 8 pixeles de desplazamiento
	sla a		;46cb
	sla a		;46cd
	ld d,a			;46cf
	ld a,(0c0e7h)		;46d0   ; 0xC0E7: el premio: la X
	sub d			;46d3
	cp 010h		;46d4   ; fuera de la pantalla se quita
	jr c,L_46E0		;46d6
	cp 0e1h		;46d8
	jr nc,L_46E0		;46da
	ld (0c0e7h),a		;46dc   ; 0xC0E7: el premio: la X
	ret			;46df
L_46E0:
	xor a			;46e0
	ld (0c0e5h),a		;46e1   ; 0xC0E5: el premio en pantalla
	ret			;46e4
desplaza_mapa:		; El desplazamiento de una columna (0xC162): mueve el mapa en RAM y mete la columna nueva
	call mueve_cofre		;46e5   ; el cofre se mueve con el mapa
	ld a,(0c162h)		;46e8   ; 0xC162: +1 izquierda, -1 derecha (con signo)
	and a			;46eb
	ret z			;46ec
	push af			;46ed
	call mueve_premio		;46ee   ; El premio en pantalla se mueve con el desplazamiento; fuera, se quita
	pop af			;46f1
	push af			;46f2
	call casillas_bf		;46f3   ; Al azar, la casilla 0xBF en dos casillas de la fila 9 del borde por el que entra la...
	pop af			;46f6
	jp m,desplaza_derecha		;46f7   ; -> Una columna hacia la derecha: corre el mapa y mete la columna de la izquierda
desplaza_izquierda:		; Una columna hacia la izquierda: corre el mapa y mete la columna de la derecha
	call cofre_izquierda		;46fa   ; el cofre que sale por la izquierda
	dec a			;46fd
	ld (0c162h),a		;46fe   ; 0xC162: el desplazamiento pedido (+1 o -1)
	call prepara_bloque		;4701   ; el bloque de la columna
	di			;4704
	ld bc,0025fh		;4705   ; el mapa entero un byte a la izquierda
	ld de,0c179h		;4708   ; 0xC179: el mapa de la pantalla en RAM (32 x 19)
	ld hl,0c17ah		;470b   ; 0xC17A: el mapa de la pantalla, +1
	ldir		;470e
	ld de,(0c3e3h)		;4710   ; la columna que entra, en la columna 31
	ld hl,0c198h		;4714   ; 0xC198: el mapa, columna 31
	call mete_columna		;4717   ; Copia una columna de 19 casillas de DE al mapa en HL (el 0 no se copia)
	ld (0c3e3h),de		;471a   ; 0xC3E3: el puntero de la columna que entra
	ld a,(0c0d6h)		;471e   ; el bloque entra con la columna
	and a			;4721
	jr z,L_473A		;4722
	ld hl,0c5c8h		;4724   ; 0xC5C8: el bloque: la columna
	dec (hl)			;4727
	ld a,(hl)			;4728
	cp 020h		;4729
	jr nc,L_473A		;472b
	cp 018h		;472d
	jr c,L_473A		;472f
	cpl			;4731
	add a,020h		;4732
	ld de,0c198h		;4734   ; 0xC198: el mapa, columna 31
	call bloque_en_columna		;4737   ; Mete el bloque de la columna (5x5 de 0x7D59) en la columna que entra
L_473A:
	call pon_cofre		;473a   ; el cofre de este tramo
	ld hl,0c3dbh		;473d   ; 8 columnas por tramo
	inc (hl)			;4740
	ld a,(hl)			;4741
	cp 008h		;4742
	jp c,pinta_mapa		;4744   ; -> Copia el mapa de RAM (19 filas x 28 columnas desde 0xC17B) a la pantalla 0x1842
	ld (hl),000h		;4747
	ld hl,(0c3dch)		;4749   ; el tramo siguiente
	inc hl			;474c
	ld (0c3dch),hl		;474d   ; 0xC3DC: el tramo (desde el principio)
	ld hl,(0c3d9h)		;4750   ; 0xC3D9: el puntero de la lista de tramos
	inc hl			;4753
	inc hl			;4754
	ld a,(hl)			;4755
	cp 0ffh		;4756   ; 0xFF: el final de la lista, vuelve al tramo 4 y la ronda sigue (los tramos se repiten)
	jr nz,L_4767		;4758
	ld hl,00004h		;475a
	ld (0c3dch),hl		;475d   ; 0xC3DC: el tramo (desde el principio)
	call copia_tramos		;4760   ; La lista de tramos de la ronda (0x7A46 + ronda x 0xC1) a 0xC3ED
	ld hl,0c3f5h		;4763   ; 0xC3F5: la lista de tramos, el primero
	ld a,(hl)			;4766
L_4767:
	ld (0c3d9h),hl		;4767   ; 0xC3D9: el puntero de la lista de tramos
	ld (0c3e5h),a		;476a   ; el tramo que entra y su primera columna
	push hl			;476d
	call columna_del_tramo		;476e   ; HL = la primera columna del tramo A (0xA2F6 + A x 0x98: 8 columnas de 19)
	ld (0c3e3h),hl		;4771   ; 0xC3E3: el puntero de la columna que entra
	pop hl			;4774
	inc hl			;4775
	ld a,(hl)			;4776
	jp pinta_mapa		;4777   ; -> Copia el mapa de RAM (19 filas x 28 columnas desde 0xC17B) a la pantalla 0x1842
desplaza_derecha:		; Una columna hacia la derecha: corre el mapa y mete la columna de la izquierda
	call cofre_derecha		;477a   ; el mismo camino hacia el otro lado
	inc a			;477d
	ld (0c162h),a		;477e   ; 0xC162: el desplazamiento pedido (+1 o -1)
	di			;4781
	ld bc,0025fh		;4782   ; el mapa un byte a la derecha
	ld de,0c3d8h		;4785   ; 0xC3D8: el final del mapa
	ld hl,0c3d7h		;4788   ; 0xC3D7: el final del mapa -1
	lddr		;478b
	ld a,(0c3dbh)		;478d   ; 0xC3DB: la columna dentro del tramo (0-7)
	ld hl,(0c3d9h)		;4790   ; 0xC3D9: el puntero de la lista de tramos
	dec a			;4793
	cp 0ffh		;4794
	jr nz,L_47B6		;4796   ; la columna 7 del tramo anterior
	ld a,007h		;4798
	dec hl			;479a
	dec hl			;479b
	ld de,0c3f5h		;479c   ; 0xC3F5: la lista de tramos, el primero
	and a			;479f
	push hl			;47a0
	sbc hl,de		;47a1
	ld hl,(0c3dch)		;47a3   ; en el principio de la lista no sigue
	dec hl			;47a6
	ld (0c3dch),hl		;47a7   ; 0xC3DC: el tramo (desde el principio)
	pop hl			;47aa
	jr nc,L_47B6		;47ab
	ld hl,00003h		;47ad
	ld (0c3dch),hl		;47b0   ; 0xC3DC: el tramo (desde el principio)
	ld hl,0c3f5h		;47b3   ; 0xC3F5: la lista de tramos, el primero
L_47B6:
	ld (0c3dbh),a		;47b6   ; 0xC3DB: la columna dentro del tramo (0-7)
	ld (0c3d9h),hl		;47b9   ; 0xC3D9: el puntero de la lista de tramos
	ld b,a			;47bc
	ld a,(hl)			;47bd
	ld (0c3e5h),a		;47be   ; 0xC3E5: el tramo que entra
	push hl			;47c1
	call columna_n_del_tramo		;47c2   ; HL = la columna B del tramo A
	ld (0c3e3h),hl		;47c5   ; 0xC3E3: el puntero de la columna que entra
	pop hl			;47c8
	dec hl			;47c9   ; 8 tramos atras: la columna que entra por la izquierda
	dec hl			;47ca
	dec hl			;47cb
	dec hl			;47cc
	dec hl			;47cd
	dec hl			;47ce
	dec hl			;47cf
	dec hl			;47d0
	ld de,0c3edh		;47d1   ; 0xC3ED: la lista de tramos del exterior
	and a			;47d4
	push hl			;47d5
	sbc hl,de		;47d6
	jr nc,L_47E0		;47d8
	pop de			;47da
	ld de,0c3f5h		;47db   ; 0xC3F5: la lista de tramos, el primero
	add hl,de			;47de
	push hl			;47df
L_47E0:
	pop hl			;47e0
	ld a,(hl)			;47e1
	call columna_n_del_tramo		;47e2   ; HL = la columna B del tramo A
	ex de,hl			;47e5
	ld hl,0c179h		;47e6   ; en la columna 0
	call mete_columna		;47e9   ; Copia una columna de 19 casillas de DE al mapa en HL (el 0 no se copia)
	ld a,(0c0d6h)		;47ec   ; 0xC0D6: el bloque de la columna en marcha
	and a			;47ef
	jr z,L_4806		;47f0
	ld hl,0c5c8h		;47f2   ; 0xC5C8: el bloque: la columna
	inc (hl)			;47f5
	ld a,(hl)			;47f6
	add a,007h		;47f7
	cp 008h		;47f9
	jr nc,L_4806		;47fb
	cpl			;47fd
	add a,008h		;47fe
	ld de,0c179h		;4800   ; 0xC179: el mapa de la pantalla en RAM (32 x 19)
	call bloque_en_columna		;4803   ; Mete el bloque de la columna (5x5 de 0x7D59) en la columna que entra
L_4806:
	ld hl,0c0dah		;4806   ; el premio se mueve con el mapa
	dec (hl)			;4809   ; la cuenta del premio
	ld a,(hl)			;480a
	cp 01fh		;480b   ; pasado de largo: se quita
	jr c,pinta_mapa		;480d   ; -> Copia el mapa de RAM (19 filas x 28 columnas desde 0xC17B) a la pantalla 0x1842
	xor a			;480f
	ld (0c0d9h),a		;4810
pinta_mapa:		; Copia el mapa de RAM (19 filas x 28 columnas desde 0xC17B) a la pantalla 0x1842
	xor a			;4813   ; sin desplazamiento pendiente
	ld (0c162h),a		;4814   ; 0xC162: el desplazamiento pedido (+1 o -1)
	ld (0c0e1h),a		;4817   ; 0xC0E1: el mapa cambiado (hay que pintarlo)
	ld a,(0c0dbh)		;481a   ; 0xC0DB: mientras se monta el mapa no se pinta
	and a			;481d
	ei			;481e
	ret nz			;481f
	di			;4820
	ld hl,0c17bh		;4821   ; desde la columna 2: 28 columnas de las 32
	ld de,01842h		;4824   ; la fila 2, columna 2 de la pantalla
	ld b,013h		;4827   ; 19 filas
L_4829:
	push bc			;4829   ; una fila
	push de			;482a
	push hl			;482b
	ld bc,0001ch		;482c   ; 28 casillas
	call 0005ch		;482f   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop hl			;4832
	ld bc,00020h		;4833   ; la fila siguiente del mapa (32 bytes)
	add hl,bc			;4836
	ex (sp),hl			;4837   ; HL a la pila; la direccion en la pantalla
	ld c,020h		;4838   ; la fila siguiente de la pantalla (32 bytes)
	add hl,bc			;483a
	ex de,hl			;483b   ; DE = la pantalla; HL = el mapa
	pop hl			;483c
	pop bc			;483d
	djnz L_4829		;483e   ; las 19 filas
	ei			;4840   ; las interrupciones otra vez
	ret			;4841
guarda_posicion:		; Guarda el puntero de tramos y la columna (0xC3D9, 5 bytes) en 0xC3DE
	ld de,0c3deh		;4842   ; 0xC3DE: la copia de la posicion (5 bytes)
	ld hl,0c3d9h		;4845   ; HL = 0xC3D9, DE = 0xC3DE
	jr L_4850		;4848
vuelve_posicion:		; Recupera el puntero de tramos y la columna guardados (0xC3DE)
	ld hl,0c3deh		;484a   ; 0xC3DE: la copia de la posicion (5 bytes)
	ld de,0c3d9h		;484d   ; 0xC3D9: el puntero de la lista de tramos
L_4850:
	ld bc,00005h		;4850   ; 5 bytes: puntero, columna, tramo
	ldir		;4853
	ret			;4855
columna_del_tramo:		; HL = la primera columna del tramo A (0xA2F6 + A x 0x98: 8 columnas de 19)
	push de			;4856   ; 0x98 = 8 x 19: un tramo
	ld l,a			;4857   ; HL = A
	ld h,000h		;4858
	add hl,hl			;485a   ; x 8
	add hl,hl			;485b
	add hl,hl			;485c
	ld e,l			;485d   ; DE = A x 8
	ld d,h			;485e
	add hl,hl			;485f   ; x 16
	ex de,hl			;4860
	add hl,de			;4861   ; DE = A x 24
	ex de,hl			;4862
	add hl,hl			;4863   ; x 128
	add hl,hl			;4864
	add hl,hl			;4865
	add hl,de			;4866   ; A x 152 = A x 0x98
	ld de,0a2f6h		;4867   ; 0xA2F6: las columnas de todos los tramos
	add hl,de			;486a
	pop de			;486b
	ret			;486c
bloque_en_columna:		; Mete el bloque de la columna (5x5 de 0x7D59) en la columna que entra
	ld hl,(0c5c7h)		;486d   ; 0xC5C7: el bloque: la fila
L_4870:
	ld h,000h		;4870   ; la fila del bloque x 32 + la columna
	add hl,hl			;4872   ; la fila x 32
	add hl,hl			;4873
	add hl,hl			;4874
	add hl,hl			;4875
	add hl,hl			;4876
	add hl,de			;4877   ; + la columna
	ex de,hl			;4878
	ld hl,07d59h		;4879   ; 0x7D59: los bloques de 5 casillas
	and a			;487c
	jr z,L_4886		;487d   ; el bloque 0: sin sumar
	ld bc,00005h		;487f
L_4882:
	add hl,bc			;4882   ; 5 bytes por bloque
	dec a			;4883
	jr nz,L_4882		;4884
L_4886:
	push bc			;4886
	ld bc,l4870h		;4887   ; 0x4870 = 0xC5C9 - 0x7D59: la copia en RAM del bloque (no es una direccion de codigo)
	push de			;488a
	push hl			;488b
	add hl,bc			;488c   ; la copia en RAM
	ex de,hl			;488d
	ld b,005h		;488e   ; 5 filas
L_4890:
	ld a,(hl)			;4890   ; guarda la casilla del mapa
	ld (de),a			;4891
	ld a,b			;4892   ; B se guarda en A mientras BC hace de 32
	ld bc,00020h		;4893
	add hl,bc			;4896   ; la fila siguiente del mapa
	inc de			;4897
	ld b,a			;4898
	djnz L_4890		;4899   ; las 5 filas
	pop de			;489b
	pop hl			;489c
	ld b,005h		;489d   ; y pone el bloque: 5 filas desde 0x7D59
	jr L_48B3		;489f
columna_n_del_tramo:		; HL = la columna B del tramo A
	call columna_del_tramo		;48a1   ; HL = la primera columna del tramo A (0xA2F6 + A x 0x98: 8 columnas de 19)
	ld a,b			;48a4
	and a			;48a5
	ret z			;48a6
	push bc			;48a7
	ld de,00013h		;48a8   ; 0x13 bytes por columna
L_48AB:
	add hl,de			;48ab   ; 19 bytes por columna
	djnz L_48AB		;48ac
	pop bc			;48ae
	ret			;48af
mete_columna:		; Copia una columna de 19 casillas de DE al mapa en HL (el 0 no se copia)
	push bc			;48b0
	ld b,013h		;48b1   ; 19 casillas
L_48B3:
	ld c,020h		;48b3   ; 32 bytes entre fila y fila del mapa
L_48B5:
	ld a,(de)			;48b5   ; la casilla de la columna
	inc de			;48b6
	and a			;48b7   ; el 0 es transparente: deja lo que habia
	jr z,L_48BB		;48b8
	ld (hl),a			;48ba   ; solo si no es 0
L_48BB:
	push bc			;48bb   ; HL + 32: la fila siguiente
	ld b,000h		;48bc   ; BC = 32
	add hl,bc			;48be
	pop bc			;48bf
	djnz L_48B5		;48c0   ; las filas
	pop bc			;48c2
	ret			;48c3
prepara_bloque:		; Con el bit 6 del tramo, prepara el bloque de la columna y el premio
	ld a,(0c0d6h)		;48c4   ; un bloque en marcha
	and a			;48c7   ; un bloque a medias
	jr z,L_48D2		;48c8
	ld a,(0c5c8h)		;48ca   ; 0xC5C8: el bloque: la columna
	add a,007h		;48cd   ; aun en pantalla: no pone otro
	cp 027h		;48cf
	ret c			;48d1
L_48D2:
	xor a			;48d2
	ld (0c0d6h),a		;48d3   ; 0xC0D6: el bloque de la columna en marcha
	call byte_del_tramo		;48d6   ; el bit 6 del tramo: hay bloque
	and 040h		;48d9
	ret z			;48db
	bit 5,(hl)		;48dc   ; el bit 5: cae hacia arriba
	ld a,000h		;48de
	jr z,L_48E3		;48e0
	dec a			;48e2
L_48E3:
	ld (0c0d7h),a		;48e3   ; 0xC0D7: el bloque cae hacia arriba
	ld (0c08ah),hl		;48e6   ; 0xC08A: el byte de la columna con el objeto
	ld hl,0c5f1h		;48e9   ; los golpes de cada casilla del bloque a cero
	ld b,028h		;48ec
L_48EE:
	ld (hl),000h		;48ee   ; los golpes a cero
	inc hl			;48f0
	djnz L_48EE		;48f1
	call aleatorio		;48f3   ; en una de dos filas al azar (4 o 0x0D)
	rrca			;48f6   ; la fila al azar
	ld a,004h		;48f7
	jr nc,L_48FD		;48f9
	ld a,00dh		;48fb
L_48FD:
	ld (0c5c7h),a		;48fd   ; 0xC5C7: el bloque: la fila
	ld a,020h		;4900
	ld (0c5c8h),a		;4902   ; 0xC5C8: el bloque: la columna
	ld a,(0c0ceh)		;4905   ; el premio: uno de 8 segun los disparos hechos
	and 007h		;4908
	ld (0c0e9h),a		;490a   ; 0xC0E9: el premio: cual (0-7)
	ld e,a			;490d
	ld d,000h		;490e
	ld hl,07d41h		;4910   ; su color (0x7D41)
	add hl,de			;4913
	ld a,(hl)			;4914
	ld (0c0e8h),a		;4915   ; 0xC0E8: el premio: el color
	ld a,0ffh		;4918
	ld (0c0d6h),a		;491a   ; 0xC0D6: el bloque de la columna en marcha
	ret			;491d
mueve_cofre:		; El cofre que se abre se mueve con el desplazamiento
	ld iy,0c61fh		;491e   ; el cofre abierto
	ld a,(iy+000h)		;4922   ; el cofre abierto
	or a			;4925
	ret z			;4926
	ld a,(0c162h)		;4927   ; 0xC162: el desplazamiento pedido (+1 o -1)
	and a			;492a
	ret z			;492b
	inc a			;492c   ; con el desplazamiento hacia la izquierda
	jr z,L_493A		;492d
	ld a,(iy+002h)		;492f   ; mientras quede de el en pantalla
	or a			;4932
	jp z,cierra_cofre		;4933   ; -> Quita el cofre y devuelve lo que habia debajo
	dec (iy+002h)		;4936   ; una columna a la izquierda
	ret			;4939
L_493A:
	ld a,(iy+002h)		;493a
	cp 01eh		;493d   ; en la columna 30, se va
	jp z,cierra_cofre		;493f   ; -> Quita el cofre y devuelve lo que habia debajo
	inc (iy+002h)		;4942   ; una columna a la derecha
	ret			;4945
cofre_izquierda:		; El cofre de la columna sale por la izquierda
	ld a,(0c0d8h)		;4946   ; 0xC0D8: el cofre en pantalla
	and a			;4949
	ret z			;494a
	ld hl,0c61ah		;494b   ; el cofre se va por la izquierda
	ld a,(hl)			;494e
	dec (hl)			;494f
	or a			;4950
	jr z,quita_cofre		;4951   ; -> Devuelve las 4 casillas de debajo del cofre
	ret			;4953
cofre_derecha:		; El cofre de la columna sale por la derecha
	ld a,(0c0d8h)		;4954   ; 0xC0D8: el cofre en pantalla
	and a			;4957
	ret z			;4958
	ld hl,0c61ah		;4959   ; 0xC61A: el cofre: la columna
	ld a,(hl)			;495c
	inc (hl)			;495d   ; la columna 30: sale
	cp 01eh		;495e
	ret nz			;4960
quita_cofre:		; Devuelve las 4 casillas de debajo del cofre
	ld de,(0c619h)		;4961   ; devuelve las 4 casillas guardadas
	ld d,a			;4965   ; D = la columna, E = la fila
	call direccion_mapa		;4966   ; DE = 0xC179 + E x 32 + D (el mapa en RAM)
	push de			;4969
	pop ix		;496a
	ld hl,0c61bh		;496c   ; 0xC61B: lo que habia debajo del cofre (4 casillas)
	ld a,(hl)			;496f   ; las 4 casillas guardadas
	inc hl			;4970
	ld (ix+000h),a		;4971
	ld a,(hl)			;4974
	inc hl			;4975
	ld (ix+001h),a		;4976
	ld a,(hl)			;4979
	inc hl			;497a
	ld (ix+020h),a		;497b
	ld a,(hl)			;497e
	ld (ix+021h),a		;497f
	xor a			;4982   ; sin cofre
	ld (0c0d8h),a		;4983   ; 0xC0D8: el cofre en pantalla
	ret			;4986
pon_cofre:		; Con el bit 7 del tramo, el cofre en una de dos casillas al azar
	ld a,(0c0d8h)		;4987   ; el bit 7 del tramo: aqui hay cofre (y se borra)
	and a			;498a
	ret nz			;498b
	call byte_del_tramo		;498c   ; A = el byte de atributos del tramo que esta entrando (el siguiente al de 0xC3D9)
	and 080h		;498f
	ret z			;4991
	xor 080h		;4992
	ld (hl),a			;4994
	call aleatorio		;4995   ; en la fila 16 columna 30 o en la fila 7
	ld ix,0c397h		;4998   ; 0xC397: el mapa, fila 16 columna 30
	rrca			;499c
	ld a,010h		;499d
	jr nc,L_49A7		;499f
	ld ix,0c277h		;49a1   ; 0xC277: el mapa, fila 7 columna 30
	ld a,007h		;49a5
L_49A7:
	ld (0c619h),a		;49a7   ; 0xC619: el cofre: la casilla
	ld a,01eh		;49aa   ; en la columna 30
	ld (0c61ah),a		;49ac   ; 0xC61A: el cofre: la columna
	ld a,0ffh		;49af   ; el cofre en pantalla
	ld (0c0d8h),a		;49b1   ; 0xC0D8: el cofre en pantalla
	ld hl,0c61bh		;49b4   ; guarda las 4 casillas de debajo
	ld a,(ix+000h)		;49b7   ; guarda la de arriba a la izquierda
	ld (hl),a			;49ba
	inc hl			;49bb
	ld a,(ix+001h)		;49bc   ; la de arriba a la derecha
	ld (hl),a			;49bf
	inc hl			;49c0
	ld a,(ix+020h)		;49c1   ; la de abajo a la izquierda
	ld (hl),a			;49c4
	inc hl			;49c5
	ld a,(ix+021h)		;49c6   ; la de abajo a la derecha
	ld (hl),a			;49c9
	ld (ix+000h),0e0h		;49ca   ; las casillas 0xE0-0xE3: el cofre de 2x2
	ld (ix+001h),0e1h		;49ce   ; las 4 del cofre
	ld (ix+020h),0e2h		;49d2
	ld (ix+021h),0e3h		;49d6
	ret			;49da
pixel_a_casilla:		; H = Y, L = X en pixeles -> fila y columna del mapa
	inc h			;49db   ; L / 8 = columna; H / 8 - 1 = fila
	srl l		;49dc   ; L / 8
	srl l		;49de
	srl l		;49e0
	srl h		;49e2   ; H / 8
	srl h		;49e4
	srl h		;49e6
	dec h			;49e8   ; - 2: la fila del mapa (empieza en la fila 2 de la pantalla)
	dec h			;49e9
	ret			;49ea
choques_arriba:		; Los choques de un objeto 16 pixeles mas arriba
	ld a,h			;49eb   ; H = Y - 16
	sub 010h		;49ec
	ld h,a			;49ee
choques:		; B = los choques de un objeto en (H = Y, L = X): bits 0-1 suelo, 2-3 techo, 4-5 lados, 7 especial
	di			;49ef   ; los choques de los dos lados y del suelo
	ld b,000h		;49f0
	push hl			;49f2
	call choque_izquierda		;49f3   ; El lado izquierdo del objeto
	pop hl			;49f6
	ld a,00fh		;49f7   ; el lado derecho, 15 pixeles mas alla
	add a,l			;49f9
	ld l,a			;49fa
	call choque_derecha		;49fb   ; El lado derecho del objeto
	ld a,b			;49fe
	ei			;49ff
	ret			;4a00
choque_izquierda:		; El lado izquierdo del objeto
	call pixel_a_casilla		;4a01   ; H = Y, L = X en pixeles -> fila y columna del mapa
	inc h			;4a04   ; 4 filas mas abajo: los pies
	inc h			;4a05
	inc h			;4a06
	inc h			;4a07
	ld c,002h		;4a08
	call choque_suelo		;4a0a   ; El suelo bajo el objeto (C = el bit a poner)
	dec l			;4a0d
	call casilla		;4a0e   ; la casilla de la izquierda
	cp 0c5h		;4a11   ; 0xC5: la pared
	jr z,L_4A22		;4a13
	ld d,a			;4a15   ; 0xBF-0xC5 o 0xA0-0xA6: las casillas duras
	sub 0bfh		;4a16
	cp 007h		;4a18
	jr c,L_4A22		;4a1a
	ld a,d			;4a1c
	sub 0a0h		;4a1d
	cp 007h		;4a1f
	ret nc			;4a21
L_4A22:
	set 5,b		;4a22
	ret			;4a24
choque_derecha:		; El lado derecho del objeto
	call pixel_a_casilla		;4a25   ; H = Y, L = X en pixeles -> fila y columna del mapa
	inc h			;4a28   ; 4 filas mas abajo
	inc h			;4a29
	inc h			;4a2a
	inc h			;4a2b
	ld c,001h		;4a2c   ; el bit 0 (suelo a la derecha)
	call choque_suelo		;4a2e   ; El suelo bajo el objeto (C = el bit a poner)
	inc l			;4a31   ; la casilla de la derecha
	call casilla		;4a32   ; A = la casilla del mapa en (L fila, H columna)
	cp 0c6h		;4a35   ; 0xC6: pared
	jr z,L_4A46		;4a37
	ld d,a			;4a39
	sub 0bfh		;4a3a   ; 0xBF-0xC4 o 0xA0-0xA6: duras
	cp 006h		;4a3c
	jr c,L_4A46		;4a3e
	ld a,d			;4a40
	sub 0a0h		;4a41
	cp 007h		;4a43
	ret nc			;4a45
L_4A46:
	set 4,b		;4a46
	ret			;4a48
choque_suelo:		; El suelo bajo el objeto (C = el bit a poner)
	call casilla		;4a49   ; 0xC7: no es suelo
	ld d,a			;4a4c
	cp 0c7h		;4a4d   ; 0xC7 no es suelo
	ret z			;4a4f
	sub 0bfh		;4a50   ; 0xBF-0xCE
	cp 010h		;4a52
	jr nc,L_4A5A		;4a54
	cp 003h		;4a56   ; 0xBF-0xCE salvo la 0xC2: suelo
	jr nz,L_4A65		;4a58
L_4A5A:
	ld a,d			;4a5a   ; A = la casilla
	call casilla_especial		;4a5b   ; la 0xC2 y la 0xA1 son especiales
	ld a,d			;4a5e
	sub 0a0h		;4a5f   ; 0xA0-0xA6 tambien son suelo
	cp 007h		;4a61
	jr nc,L_4A68		;4a63
L_4A65:
	ld a,b			;4a65   ; pone el bit de suelo C
	or c			;4a66
	ld b,a			;4a67
L_4A68:
	dec h			;4a68   ; la fila de arriba: el techo
	call casilla		;4a69   ; A = la casilla del mapa en (L fila, H columna)
	ld d,a			;4a6c
	sub 0bfh		;4a6d   ; 0xBF-0xC4 salvo la 0xC2: techo
	cp 006h		;4a6f
	jr nc,L_4A77		;4a71
	cp 003h		;4a73
	jr nz,L_4A7D		;4a75
L_4A77:
	ld a,d			;4a77   ; las casillas 0xA0-0xA6
	sub 0a0h		;4a78
	cp 007h		;4a7a
	ret nc			;4a7c
L_4A7D:
	ld a,00ch		;4a7d   ; bits 2 y 3: techo
	or b			;4a7f   ; bits 2 y 3
	ld b,a			;4a80
	ret			;4a81
casilla_especial:		; Bit 7 si la casilla es 0xC2 o 0xA1 (las que mueven a Wiz)
	cp 0c2h		;4a82   ; 0xC2: la plataforma
	jr z,L_4A89		;4a84
	cp 0a1h		;4a86   ; 0xA1: la plataforma de la zona 3
	ret nz			;4a88
L_4A89:
	set 7,b		;4a89
	ret			;4a8b
casilla:		; A = la casilla del mapa en (L fila, H columna)
	push hl			;4a8c   ; sin tocar los registros
	push de			;4a8d
	push bc			;4a8e
	ld d,l			;4a8f   ; D = la columna, E = la fila
	ld e,h			;4a90   ; E = la fila
	call direccion_mapa		;4a91   ; DE = 0xC179 + E x 32 + D (el mapa en RAM)
	ex de,hl			;4a94
	ld a,(hl)			;4a95   ; la casilla
	pop bc			;4a96
	pop de			;4a97
	pop hl			;4a98
	ret			;4a99

; ----------------------------------------------------------------------
; ===== LA INTERRUPCION =====
; ----------------------------------------------------------------------
interrupcion:		; H.TIMI: la cuenta de cuadros y, si toca, los movimientos de cada cuadro; el sonido siempre
	di			;4a9a
	ld hl,0c010h		;4a9b   ; 0xC010: 0xFF de ordinario; 0 en el arranque y en la pausa (0x4AEF)
	xor a			;4a9e
	ld (0c162h),a		;4a9f   ; 0xC162: el desplazamiento pedido (+1 o -1)
	cp (hl)			;4aa2   ; a 0: ni movimientos ni sonido
	ld (hl),a			;4aa3
	jr z,L_4AE4		;4aa4
	call cuenta_cuadro		;4aa6   ; Suma 1 a la cuenta de cuadros de 16 bits (0xC0DE)
	ld a,(0c0cch)		;4aa9   ; 0xC0CC: solo el sonido (titulo, puertas, GAME OVER)
	and a			;4aac
	jr nz,L_4ADC		;4aad
	ld a,(0c0deh)		;4aaf   ; el 1UP parpadea cada 16 cuadros
	and 010h		;4ab2
	ld (0c0e0h),a		;4ab4   ; 0xC0E0: el parpadeo del 1UP
	ld hl,(0c15eh)		;4ab7   ; durante el READY no se mueve nada
	ld a,h			;4aba
	or l			;4abb
	jr nz,L_4ADC		;4abc
	call mueve_objeto5		;4abe   ; el objeto 5 va al doble de paso
	call mueve_objeto5		;4ac1   ; El objeto 5 persigue al enemigo mas cercano o a Wiz
	call mueve_objeto_que_cruza		;4ac4   ; El objeto que cruza avanza 2 pixeles hasta salir
	call mueve_wiz		;4ac7   ; Wiz en cada cuadro (uno si y otro no con 0xC083 = 1): cae, salta, anda o muere
	call cuenta_objeto3		;4aca   ; Resta la cuenta del objeto 3 (0xC10E); a cero, se acaba
	call mueve_disparo		;4acd   ; El disparo (0xC165): avanza, sube o baja segun el tipo, y se va fuera de la pantalla
	call mueve_bala_enemiga		;4ad0   ; La bala enemiga (0xC16B): avanza y se va fuera
	call mueve_bola_jefe		;4ad3   ; La bola del jefe
	call mueve_enemigos		;4ad6   ; Uno de los 4 enemigos en cada cuadro (0xC0DE): nace, anda, salta, cae o muere
	call movimientos_cuadro		;4ad9   ; Los choques del disparo con el mapa, el cofre y los enemigos
L_4ADC:
	call toca_sonido		;4adc   ; el sonido en todos los cuadros
	ld a,0ffh		;4adf   ; a 0xFF otra vez para el cuadro siguiente
	ld (0c010h),a		;4ae1   ; 0xC010: la interrupcion mueve el juego (0 en el arranque y la pausa)
L_4AE4:
	xor a			;4ae4   ; A = 0 a la vuelta (la BIOS no lo mira)
	ret			;4ae5
pausa:		; Con la tecla de pausa (fila 7 bit 4) calla el sonido y espera a que se pulse otra vez
	call lee_pausa		;4ae6   ; Z si la tecla de la fila 7 bit 4 (STOP) esta pulsada
	ret nz			;4ae9
	ld hl,0c010h		;4aea   ; la interrupcion no mueve nada mientras
	ld a,(hl)			;4aed
	push af			;4aee
	ld (hl),000h		;4aef
	ld e,000h		;4af1   ; volumen 0 en los tres canales
	call calla		;4af3   ; Volumen 0 en los tres canales
L_4AF6:
	call lee_pausa		;4af6   ; espera a soltar, a pulsar y a soltar otra vez
	jr z,L_4AF6		;4af9
L_4AFB:
	call lee_pausa		;4afb   ; Z si la tecla de la fila 7 bit 4 (STOP) esta pulsada
	jr nz,L_4AFB		;4afe
L_4B00:
	call lee_pausa		;4b00   ; Z si la tecla de la fila 7 bit 4 (STOP) esta pulsada
	jr z,L_4B00		;4b03
	ld e,00fh		;4b05   ; volumen 0x0F
	call calla		;4b07   ; Volumen 0 en los tres canales
	pop af			;4b0a
	ld (hl),a			;4b0b
	ret			;4b0c
lee_pausa:		; Z si la tecla de la fila 7 bit 4 (STOP) esta pulsada
	ld a,007h		;4b0d   ; la fila 7 de la matriz: el bit 4 es STOP
	call 00141h		;4b0f   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT: la fila 7 del teclado
	bit 4,a		;4b12
	ret			;4b14
cuenta_objeto3:		; Resta la cuenta del objeto 3 (0xC10E); a cero, se acaba
	ld a,(0c10dh)		;4b15   ; 0xC10D: el objeto 3 en marcha
	and a			;4b18
	ret z			;4b19
	ld hl,(0c10eh)		;4b1a   ; 16 bits de cuenta
	dec hl			;4b1d
	ld a,h			;4b1e
	or l			;4b1f
	ld (0c10eh),hl		;4b20   ; 0xC10E: la cuenta del objeto 3
	jp nz,mueve_wiz		;4b23   ; mientras dure, Wiz se mueve otra vez en el mismo cuadro: va al doble de paso
	xor a			;4b26
	ld (0c10dh),a		;4b27   ; 0xC10D: el objeto 3 en marcha
	ret			;4b2a
mueve_disparo:		; El disparo (0xC165): avanza, sube o baja segun el tipo, y se va fuera de la pantalla
	ld ix,0c165h		;4b2b   ; 0xC165: el disparo: el estado
	ld a,(ix+000h)		;4b2f   ; solo el tipo 1, el disparo que vuela
	and a			;4b32   ; en marcha
	ret z			;4b33
	dec a			;4b34   ; solo el estado 1
	ret nz			;4b35
	ld a,(ix+002h)		;4b36   ; fuera por los lados (X fuera de 0x10-0xDF)
	sub 010h		;4b39   ; la X dentro de 0x10-0xDF
	cp 0d0h		;4b3b
	jr nc,L_4B7A		;4b3d
	ld a,(ix+005h)		;4b3f   ; el tipo 0 baja; el 5 va en curva (tabla 0x8195)
	and a			;4b42   ; el tipo
	jr z,L_4B67		;4b43
	cp 005h		;4b45
	jr nz,L_4B6D		;4b47
	ld a,(ix+001h)		;4b49   ; fuera por arriba o por abajo
	sub 00ah		;4b4c   ; la Y dentro de 0x0A-0x8F
	cp 086h		;4b4e
	jr nc,L_4B7A		;4b50
	ld hl,08195h		;4b52
	ld b,000h		;4b55
	ld c,(ix+004h)		;4b57   ; el paso de la curva
	add hl,bc			;4b5a
	ld a,(hl)			;4b5b
	add a,(ix+001h)		;4b5c   ; la Y con la curva
	ld (ix+001h),a		;4b5f
	inc (ix+004h)		;4b62   ; el paso siguiente
	jr L_4B70		;4b65
L_4B67:
	ld a,(ix+004h)		;4b67   ; el tipo 0: la cuenta de vuelo
	or a			;4b6a
	jr z,L_4B7A		;4b6b
L_4B6D:
	dec (ix+004h)		;4b6d
L_4B70:
	ld a,(ix+002h)		;4b70   ; la X avanza su paso
	add a,(ix+003h)		;4b73
	ld (ix+002h),a		;4b76   ; la X nueva
	ret			;4b79
L_4B7A:
	ld (ix+000h),000h		;4b7a
	ret			;4b7e
mueve_bala_enemiga:		; La bala enemiga (0xC16B): avanza y se va fuera
	ld ix,0c16bh		;4b7f   ; 0xC16B: la bala enemiga: el estado
	ld a,(ix+000h)		;4b83   ; en marcha
	or a			;4b86
	ret z			;4b87
	ld a,(ix+003h)		;4b88   ; la bala avanza el doble de su paso
	add a,a			;4b8b   ; el paso x 2
	add a,(ix+002h)		;4b8c
	ld (ix+002h),a		;4b8f   ; la X nueva
	sub 010h		;4b92   ; fuera de la pantalla, se quita
	cp 0d0h		;4b94
	ret c			;4b96
	ld (ix+000h),000h		;4b97   ; quitada
	ret			;4b9b
cuenta_cuadro:		; Suma 1 a la cuenta de cuadros de 16 bits (0xC0DE)
	ld hl,(0c0deh)		;4b9c   ; 0xC0DE: la cuenta de cuadros (16 bits)
	inc hl			;4b9f
	ld (0c0deh),hl		;4ba0   ; 0xC0DE: la cuenta de cuadros (16 bits)
	ret			;4ba3

; ----------------------------------------------------------------------
; DATOS sin_llamar_4ba4: 11 bytes de codigo que no llama nadie (ninguna
;   direccion 0x4BA4 en la ROM): ld a,(ix+0) / cp 8 / ld a,(ix+8) / ret nz /
;   dec a / ret
;   0x4ba4..0x4baf  (11 bytes)

; ----------------------------------------------------------------------
; ===== CODIGO QUE NADIE LLAMA =====
; ----------------------------------------------------------------------
DATA_sin_llamar_4ba4:
	defb 0ddh,07eh,000h,0feh,008h,0ddh,07eh,008h,0c0h,03dh,0c9h	; 4ba4  .~....~..=.

; ======================================================================
; CODIGO 0x4baf..0x6ba8  (8185 bytes)
; ======================================================================


escribe_vram:		; WRTVRM de A en HL y HL + 1
	call 0004dh		;4baf   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM
	inc hl			;4bb2
	ret			;4bb3
sprite_fuera:		; Sprite fuera (Y = 0xD1) y HL al siguiente
	ld a,0d1h		;4bb4   ; la Y 0xD1 deja el sprite fuera
	call escribe_vram		;4bb6   ; WRTVRM de A en HL y HL + 1
	inc hl			;4bb9
	inc hl			;4bba
	inc hl			;4bbb
	ret			;4bbc
pinta_premio:		; El premio (0xC0E5): su dibujo en la casilla 58 (0x3F40) y su sprite en 0x1B60, color 0xC0E8
	ld a,(0c0e9h)		;4bbd   ; el dibujo del premio: 32 bytes de 0xA9CE por cada premio
	ld l,a			;4bc0
	ld h,000h		;4bc1
	add hl,hl			;4bc3
	add hl,hl			;4bc4
	add hl,hl			;4bc5
	add hl,hl			;4bc6
	add hl,hl			;4bc7
	ld de,0a9ceh		;4bc8
	add hl,de			;4bcb
	ld de,03f40h		;4bcc   ; en el sprite 0x3F40 (el dibujo 26)
	ld bc,00020h		;4bcf
	call 0005ch		;4bd2   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM: 32 bytes de HL a 0x3F40 (dibujos de sprites, el 58)
	ld de,(0c0e6h)		;4bd5   ; 0xC0E6: el premio: la Y
	ld hl,01b60h		;4bd9   ; el sprite 24
	ld a,(0c0e5h)		;4bdc   ; 0xC0E5: el premio en pantalla
	and a			;4bdf
	jp z,sprite_fuera		;4be0   ; -> Sprite fuera (Y = 0xD1) y HL al siguiente
	ld a,e			;4be3
	call escribe_vram		;4be4   ; WRTVRM de A en HL y HL + 1
	ld a,d			;4be7
	call escribe_vram		;4be8   ; WRTVRM de A en HL y HL + 1
	ld a,0e8h		;4beb   ; el dibujo 0xE8
	call escribe_vram		;4bed   ; WRTVRM de A en HL y HL + 1
	ld a,(0c0e8h)		;4bf0   ; 0xC0E8: el premio: el color
	jp escribe_vram		;4bf3   ; -> WRTVRM de A en HL y HL + 1

; ----------------------------------------------------------------------
; ===== WIZ =====
; ----------------------------------------------------------------------
mueve_wiz:		; Wiz en cada cuadro (uno si y otro no con 0xC083 = 1): cae, salta, anda o muere
	ld a,(0c0f3h)		;4bf6   ; con el jefe en estado 1 (muriendo) nada se mueve
	dec a			;4bf9
	ret z			;4bfa
	ld a,(0c07fh)		;4bfb   ; en una escena parada, tampoco
	and a			;4bfe
	ret nz			;4bff
	ld a,(0c083h)		;4c00   ; 0xC083 alterna: con 1 se mueve un cuadro si y otro no; con 0xFF siempre
	xor 001h		;4c03
	ld (0c083h),a		;4c05   ; 0xC083: el paso de Wiz (0xFF cada cuadro; 1 uno si y otro no)
	ret z			;4c08
	ld ix,0c004h		;4c09   ; 0xC004: Wiz: el estado (bit 0 el sentido; 2 de pie, 4 salto, 6 caida, 8 muerte)
	ld a,(0c004h)		;4c0d   ; 0xC004: Wiz: el estado (bit 0 el sentido; 2 de pie, 4 salto, 6 caida, 8 muerte)
	and a			;4c10
	ret z			;4c11
	cp 008h		;4c12   ; estado 8: muerto
	jp z,wiz_muere		;4c14   ; -> La muerte: el salto de la tabla 0x816C y la caida hasta abajo
	ld a,(0c110h)		;4c17   ; sin moverse tras un golpe
	and a			;4c1a
	ret nz			;4c1b
	ld a,(ix+000h)		;4c1c   ; estado 6-7: cae
	and 00eh		;4c1f
	cp 006h		;4c21
	jp nz,wiz_salta		;4c23   ; -> El salto: el impulso mientras se mantiene el boton (0xC171) y la curva de 0x8172
	ld a,(0c157h)		;4c26   ; la espera tras tocar techo
	or a			;4c29
	jr z,L_4C32		;4c2a
	dec a			;4c2c
	ld (0c157h),a		;4c2d   ; 0xC157: la espera de la caida
	jr L_4C4C		;4c30
L_4C32:
	ld a,(ix+001h)		;4c32   ; baja 2 pixeles hasta la Y 0x8F
	inc a			;4c35
	cp 08fh		;4c36
	jr nc,wiz_cae_abajo		;4c38   ; -> Wiz cae por debajo de la pantalla: en la zona 3 sale, en la 5 acaba, si no muere
	cp 087h		;4c3a   ; en las ultimas filas no hay suelo que mirar
	jr nc,L_4C4C		;4c3c
	ld h,(ix+001h)		;4c3e   ; el suelo: deja de caer
	ld l,(ix+002h)		;4c41
	call choques		;4c44   ; B = los choques de un objeto en (H = Y, L = X): bits 0-1 suelo, 2-3 techo, 4-5 lados, 7...
	and 083h		;4c47
	jp nz,wiz_aterriza		;4c49   ; -> Wiz toca el suelo: lo encaja en la fila y pasa a estar de pie
L_4C4C:
	ld a,(0c126h)		;4c4c   ; en la zona 3 quieto, no cae
	and a			;4c4f
	ret nz			;4c50
	inc (ix+001h)		;4c51   ; 2 pixeles mas abajo
	inc (ix+001h)		;4c54
	ret			;4c57
wiz_cae_abajo:		; Wiz cae por debajo de la pantalla: en la zona 3 sale, en la 5 acaba, si no muere
	ld a,(0c069h)		;4c58   ; cae por debajo de la pantalla
	cp 003h		;4c5b
	jr nz,L_4C65		;4c5d
	ld a,001h		;4c5f   ; en la zona 3: vuelve a entrar en la zona 0
	ld (0c08ch),a		;4c61   ; 0xC08C: repetir la entrada
	ret			;4c64
L_4C65:
	cp 005h		;4c65   ; en la 5 se acaba la partida; en el resto, muerte
	jp nz,mata_wiz		;4c67   ; -> Wiz muere: estado 8 y el sonido que baja (0x8E1F)
	xor a			;4c6a
	ld (0c002h),a		;4c6b   ; 0xC002: bit 0: la partida sigue (quedan vidas)
pinta_vidas_pedido:		; Pide repintar las vidas (0xC159 = 0xFF)
	ld a,0ffh		;4c6e
	ld (0c159h),a		;4c70   ; 0xC159: pintar las vidas
	ret			;4c73
wiz_muere:		; La muerte: el salto de la tabla 0x816C y la caida hasta abajo
	ld a,(ix+005h)		;4c74   ; la espera de 0x18 cuadros antes de saltar
	or a			;4c77
	jr z,L_4C7E		;4c78
	dec (ix+005h)		;4c7a   ; la espera
	ret			;4c7d
L_4C7E:
	ld bc,0816ch		;4c7e   ; el salto de la muerte: 0x816C, de 2 en 2, hasta un 0x80
	ld a,(ix+003h)		;4c81   ; el paso (ix+3)
	ld h,000h		;4c84
	ld l,a			;4c86
	inc a			;4c87   ; 0xFF: la curva acabo, cae
	jr z,L_4C9F		;4c88
	add hl,hl			;4c8a   ; dos bytes por paso: lee uno de cada dos
	add hl,bc			;4c8b
	ld (ix+003h),a		;4c8c
	ld a,(hl)			;4c8f
	cp 080h		;4c90   ; 0x80: el final
	jr z,L_4C9B		;4c92
	add a,(ix+001h)		;4c94   ; la Y con el paso
	ld (ix+001h),a		;4c97
	ret			;4c9a
L_4C9B:
	ld (ix+003h),0ffh		;4c9b
L_4C9F:
	ld a,(ix+001h)		;4c9f   ; luego cae 5 pixeles por cuadro hasta salir
	add a,005h		;4ca2
	ld (ix+001h),a		;4ca4   ; 5 pixeles
	cp 0a7h		;4ca7   ; hasta la Y 0xA7: fuera
	ret c			;4ca9
pierde_vida:		; Una vida menos; sin vidas, la partida acaba (bit 0 de 0xC002)
	call pon_tiempo		;4caa   ; el TIME de salida otra vez
	call pinta_vidas_pedido		;4cad   ; Pide repintar las vidas (0xC159 = 0xFF)
	xor a			;4cb0
	dec (ix+008h)		;4cb1   ; una vida menos (ix+8 = 0xC00C)
	jr nz,L_4CDB		;4cb4
	ld a,(0c002h)		;4cb6   ; sin vidas, la partida se acaba
	and 0feh		;4cb9
	ld (0c002h),a		;4cbb   ; 0xC002: bit 0: la partida sigue (quedan vidas)
	xor a			;4cbe
	jr L_4CDB		;4cbf
wiz_de_pie:		; Wiz quieto en la Y 0x0F, X 0x58, estado 3
	ld ix,0c004h		;4cc1   ; Wiz de pie en la Y 0x0F, X 0x58
	ld (ix+005h),000h		;4cc5   ; las cuentas a cero
	ld (ix+006h),000h		;4cc9
	ld (ix+007h),000h		;4ccd
	ld (ix+001h),00fh		;4cd1   ; la Y
	ld (ix+002h),058h		;4cd5   ; la X
	ld a,003h		;4cd9   ; estado 3: de pie mirando a la derecha
L_4CDB:
	ld (ix+000h),a		;4cdb
	call prepara_enemigos		;4cde   ; quita los enemigos
	ret			;4ce1
wiz_salta:		; El salto: el impulso mientras se mantiene el boton (0xC171) y la curva de 0x8172
	cp 004h		;4ce2   ; estado 4-5: salta
	jr z,L_4CEC		;4ce4
	inc (ix+005h)		;4ce6   ; estado 2-3: anda
	jp wiz_anda		;4ce9   ; -> Lee el mando y anda: choca, desplaza la pantalla o cambia de escena en los bordes
L_4CEC:
	ld a,(0c170h)		;4cec   ; el boton sigue pulsado: el impulso sube 5 pixeles
	and a			;4cef
	jr z,L_4D2C		;4cf0
	call boton_de_salto		;4cf2   ; NZ con el boton de salto (en la demostracion, al azar)
	jr z,L_4D2C		;4cf5
	ld a,(0c171h)		;4cf7   ; 0xC171: el impulso del salto
	and a			;4cfa
	jr z,L_4D2C		;4cfb
	dec a			;4cfd
	ld (0c171h),a		;4cfe   ; 0xC171: el impulso del salto
	ld a,(ix+001h)		;4d01
	sub 005h		;4d04
	ld (ix+001h),a		;4d06
	ld h,(ix+001h)		;4d09
	ld l,(ix+002h)		;4d0c
	call choques		;4d0f   ; choca con el techo: cae
	and 088h		;4d12
	jp nz,wiz_choca_techo		;4d14   ; -> Wiz da con la cabeza: pasa a caer
	ld a,(0c069h)		;4d17   ; en la zona 2 no sube de la Y 0x0E
	cp 002h		;4d1a
	jr nz,L_4D26		;4d1c
	ld a,(ix+001h)		;4d1e
	cp 00eh		;4d21
	jp c,wiz_choca_techo		;4d23   ; -> Wiz da con la cabeza: pasa a caer
L_4D26:
	ld a,(ix+00ah)		;4d26
	jp L_4D7F		;4d29
L_4D2C:
	xor a			;4d2c   ; la curva del salto: un paso por cuadro de 0x8172 hasta 0x80
	ld (0c170h),a		;4d2d   ; 0xC170: el boton de salto sigue
	ld c,(ix+005h)		;4d30   ; el paso de la curva
	ld b,000h		;4d33
	ld hl,08172h		;4d35
	add hl,bc			;4d38
	ld a,(hl)			;4d39   ; el paso
	ld d,a			;4d3a
	cp 080h		;4d3b
	jp z,L_4D97		;4d3d
	cp 0f0h		;4d40   ; de 0xF0 en adelante, sube: mira el techo
	ld h,(ix+001h)		;4d42   ; la posicion de Wiz
	ld l,(ix+002h)		;4d45
	jr c,L_4D65		;4d48
	ld a,(0c069h)		;4d4a   ; 0xC069: la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)
	cp 002h		;4d4d
	jr nz,L_4D59		;4d4f
	ld a,(ix+001h)		;4d51
	cp 00eh		;4d54
	jp c,wiz_choca_techo		;4d56   ; -> Wiz da con la cabeza: pasa a caer
L_4D59:
	push de			;4d59
	call choques		;4d5a   ; B = los choques de un objeto en (H = Y, L = X): bits 0-1 suelo, 2-3 techo, 4-5 lados, 7...
	pop de			;4d5d
	and 088h		;4d5e
	jp nz,wiz_choca_techo		;4d60   ; -> Wiz da con la cabeza: pasa a caer
	jr L_4D75		;4d63
L_4D65:
	ld a,(ix+001h)		;4d65   ; baja: mira el suelo
	cp 098h		;4d68
	jr nc,L_4D75		;4d6a
	push de			;4d6c
	call choques		;4d6d   ; B = los choques de un objeto en (H = Y, L = X): bits 0-1 suelo, 2-3 techo, 4-5 lados, 7...
	pop de			;4d70
	and 083h		;4d71
	jr nz,wiz_aterriza		;4d73   ; -> Wiz toca el suelo: lo encaja en la fila y pasa a estar de pie
L_4D75:
	ld a,d			;4d75   ; el paso de la curva
	add a,(ix+001h)		;4d76
	ld (ix+001h),a		;4d79   ; la Y nueva
	inc (ix+005h)		;4d7c   ; el paso siguiente
L_4D7F:
	ld a,(ix+00ah)		;4d7f   ; en el aire tambien se mueve a los lados
	ld d,a			;4d82
	ld a,(0c069h)		;4d83   ; 0xC069: la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)
	and a			;4d86
	jr nz,L_4D8E		;4d87
	ld a,d			;4d89
	call borde_del_nivel		;4d8a   ; Z si el nivel ya no puede desplazarse hacia ese lado
	ret z			;4d8d
L_4D8E:
	ld (ix+003h),000h		;4d8e   ; y pide desplazar
	call direccion		;4d92   ; A = el sentido del mando: 1 derecha, 0xFF izquierda, 0 nada
	jr L_4DDE		;4d95
L_4D97:
	ld h,(ix+001h)		;4d97   ; al final de la curva, si no hay suelo, cae
	ld l,(ix+002h)		;4d9a
	call choques		;4d9d   ; B = los choques de un objeto en (H = Y, L = X): bits 0-1 suelo, 2-3 techo, 4-5 lados, 7...
	and 083h		;4da0
	jp z,wiz_choca_techo		;4da2   ; -> Wiz da con la cabeza: pasa a caer
wiz_aterriza:		; Wiz toca el suelo: lo encaja en la fila y pasa a estar de pie
	xor a			;4da5   ; suelo: encaja la Y en la fila y queda de pie
	ld (0c126h),a		;4da6   ; 0xC126: Wiz quieto en la zona 3
	ld a,(ix+001h)		;4da9
	call encaja_en_fila		;4dac   ; A = la Y encajada en la fila de 16 pixeles
	ld (ix+001h),a		;4daf
	jp wiz_de_pie_ya		;4db2   ; -> Wiz pasa a estar de pie con su sentido
encaja_en_fila:		; A = la Y encajada en la fila de 16 pixeles
	ld d,a			;4db5   ; A + 1 con los 4 bits bajos por debajo de 8: baja a la fila; si no, sube
	inc a			;4db6   ; la fila: los 4 bits bajos de Y + 1
	and 00fh		;4db7
	cp 008h		;4db9
	jr c,L_4DC3		;4dbb
	ld a,0f0h		;4dbd   ; la de arriba: Y | 7
	and d			;4dbf
	or 007h		;4dc0
	ret			;4dc2
L_4DC3:
	inc d			;4dc3   ; la fila de abajo: Y | 0x0F - 0x10
	ld a,00fh		;4dc4
	or d			;4dc6
	sub 010h		;4dc7
	ret			;4dc9
wiz_choca_techo:		; Wiz da con la cabeza: pasa a caer
	inc (ix+000h)		;4dca   ; de estado 4-5 a 6-7: cae
	inc (ix+000h)		;4dcd
	ld a,004h		;4dd0
	ld (0c157h),a		;4dd2   ; 0xC157: la espera de la caida
	ret			;4dd5
wiz_anda:		; Lee el mando y anda: choca, desplaza la pantalla o cambia de escena en los bordes
	ld (ix+003h),000h		;4dd6   ; sin moverse
	call direccion		;4dda   ; A = el sentido del mando: 1 derecha, 0xFF izquierda, 0 nada
	ret z			;4ddd
L_4DDE:
	ld d,a			;4dde   ; la pared: no anda
	call choca_al_andar		;4ddf   ; A <> 0 si Wiz choca con una pared al andar hacia D
	jr nz,L_4DFD		;4de2
	ld a,(0c069h)		;4de4   ; en las zonas de dentro, anda sin desplazar
	and a			;4de7
	jr z,L_4DF2		;4de8
	call wiz_anda_dentro		;4dea   ; Anda dentro (zonas 1-5): mueve la X y mira los bordes
	call wiz_cruza_zona3		;4ded   ; En la zona 3, los bordes llevan al otro lado y cambian los interruptores
	jr L_4DFD		;4df0
L_4DF2:
	ld a,d			;4df2   ; en la zona 0, desplaza la pantalla
	call borde_del_nivel		;4df3   ; Z si el nivel ya no puede desplazarse hacia ese lado
	ret z			;4df6
	call mueve_con_scroll		;4df7   ; Los enemigos y la bala se mueven con el desplazamiento de la pantalla
	call pide_desplazar		;4dfa   ; Suma el paso de Wiz y, cada 8 pixeles, pide desplazar una columna
L_4DFD:
	ld (ix+003h),0ffh		;4dfd   ; andando (0xC007 = 0xFF) y mirando a ese lado
	bit 2,(ix+000h)		;4e01   ; en el aire no cambia el estado
	ret nz			;4e05
	ld (ix+000h),002h		;4e06   ; estado 2: mirando a la izquierda
	inc d			;4e0a   ; con D = 1 (derecha), el estado 3
	ret z			;4e0b
	inc (ix+000h)		;4e0c
	ret			;4e0f
wiz_anda_dentro:		; Anda dentro (zonas 1-5): mueve la X y mira los bordes
	ld a,d			;4e10   ; D: 1 derecha (la X sube), 0xFF izquierda (baja)
	or a			;4e11
	ret z			;4e12
	dec a			;4e13
	ld a,(ix+002h)		;4e14
	jr nz,L_4E27		;4e17
	ld d,a			;4e19
	cp 0b0h		;4e1a   ; la X 0xB0 en la zona 5: la salida
	jr z,wiz_sale_zona5		;4e1c   ; -> En la zona 5, al llegar al borde se acaba la ronda (zona 6)
L_4E1E:
	ld a,d			;4e1e   ; hasta el borde 0xE0
	cp 0e0h		;4e1f
	jr nc,wiz_sale_zona4		;4e21   ; -> En la zona 4, con el jefe vencido, pasa a la salida (zona 5)
	inc (ix+002h)		;4e23
	ret			;4e26
L_4E27:
	cp 010h		;4e27   ; hasta el borde 0x10
	ret c			;4e29
	dec (ix+002h)		;4e2a   ; un pixel a la izquierda
	ret			;4e2d
wiz_sale_zona5:		; En la zona 5, al llegar al borde se acaba la ronda (zona 6)
	ld a,(0c069h)		;4e2e   ; 0xC069: la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)
	cp 005h		;4e31
	jr nz,L_4E1E		;4e33
	ld a,(0c004h)		;4e35   ; estado 3 (de pie a la izquierda): la zona 6
	cp 003h		;4e38
	jr z,L_4E42		;4e3a
	ld a,007h		;4e3c   ; si no, el estado 7: cae
	ld (0c004h),a		;4e3e   ; 0xC004: Wiz: el estado (bit 0 el sentido; 2 de pie, 4 salto, 6 caida, 8 muerte)
	ret			;4e41
L_4E42:
	ld a,001h		;4e42   ; la ronda acabada: musica y escena parada
	ld (0c07fh),a		;4e44   ; 0xC07F: la escena parada (no se mueve nada)
	ld (0c080h),a		;4e47   ; 0xC080: el mensaje del final
	ld a,006h		;4e4a
	ld (0c069h),a		;4e4c   ; 0xC069: la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)
	ld hl,0864dh		;4e4f
	call suena		;4e52   ; Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
	ld hl,086bdh		;4e55
	call suena		;4e58   ; Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
	ret			;4e5b
wiz_sale_zona4:		; En la zona 4, con el jefe vencido, pasa a la salida (zona 5)
	ld a,(0c069h)		;4e5c   ; en el borde de la zona 4, con el jefe vencido, a la salida
	cp 004h		;4e5f
	ret nz			;4e61
	ld a,(0c079h)		;4e62   ; 0xC079: el jefe de la zona 4 vencido
	and a			;4e65
	ret z			;4e66
	ld a,018h		;4e67   ; 0x18 columnas de la salida desde 0xBB36
	ld (0c0d2h),a		;4e69   ; 0xC0D2: la cuenta de la salida
	ld hl,0bb36h		;4e6c
	ld (0c0d3h),hl		;4e6f   ; 0xC0D3: el puntero de la salida
	ld a,005h		;4e72
	ld (0c069h),a		;4e74   ; 0xC069: la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)
	ld a,001h		;4e77
	ld (0c07fh),a		;4e79   ; 0xC07F: la escena parada (no se mueve nada)
	ld (0c161h),a		;4e7c   ; 0xC161: cargar los sprites 0-7 (0x9000)
	xor a			;4e7f
	ld (0c113h),a		;4e80   ; 0xC113: el objeto 5 en marcha (invencible)
	ld (0c105h),a		;4e83   ; 0xC105: el objeto 5: el estado
	ret			;4e86
wiz_cruza_zona3:		; En la zona 3, los bordes llevan al otro lado y cambian los interruptores
	ld a,(0c069h)		;4e87   ; los bordes de la zona 3
	cp 003h		;4e8a
	ret nz			;4e8c
	ld a,(0c006h)		;4e8d   ; la X de Wiz
	cp 00fh		;4e90   ; el borde izquierdo
	jr z,L_4EC3		;4e92
	cp 0e0h		;4e94   ; el borde derecho
	ret nz			;4e96
	ld a,(0c125h)		;4e97   ; abajo del todo (0xC125 < 0x18) rebota
	cp 018h		;4e9a
	jr nc,L_4EA4		;4e9c
L_4E9E:
	ld a,010h		;4e9e
	ld (0c006h),a		;4ea0   ; 0xC006: Wiz: la X
	ret			;4ea3
L_4EA4:
	sub 084h		;4ea4   ; en las alturas 0x84-0x8D cambia el interruptor
	cp 00ah		;4ea6
	ret nc			;4ea8
	ld a,(0c07eh)		;4ea9   ; 0xC07E: el interruptor de abajo de la zona 3
	xor 001h		;4eac
	ld (0c07eh),a		;4eae   ; 0xC07E: el interruptor de abajo de la zona 3
	or a			;4eb1
	jr z,L_4E9E		;4eb2
	ld a,(0c003h)		;4eb4   ; en la ronda 3 suena
	cp 002h		;4eb7
	jr nz,L_4E9E		;4eb9
	ld hl,08ecdh		;4ebb
	call suena		;4ebe   ; Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
	jr L_4E9E		;4ec1
L_4EC3:
	ld a,(0c125h)		;4ec3   ; 0xC125: la altura en la zona 3
	cp 018h		;4ec6
	jr nc,L_4ED0		;4ec8
L_4ECA:
	ld a,0dfh		;4eca
	ld (0c006h),a		;4ecc   ; 0xC006: Wiz: la X
	ret			;4ecf
L_4ED0:
	sub 084h		;4ed0
	cp 00ah		;4ed2
	ret nc			;4ed4
	ld a,(0c07dh)		;4ed5   ; el interruptor cambia
	xor 001h		;4ed8
	ld (0c07dh),a		;4eda   ; 0xC07D: el interruptor de arriba de la zona 3
	or a			;4edd
	jr z,L_4ECA		;4ede
	ld a,(0c003h)		;4ee0   ; 0xC003: la ronda (0-2)
	cp 002h		;4ee3
	jr nz,L_4ECA		;4ee5
	ld hl,08ecdh		;4ee7   ; en la ronda 3 suena
	call suena		;4eea   ; Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
	jr L_4ECA		;4eed
mueve_con_scroll:		; Los enemigos y la bala se mueven con el desplazamiento de la pantalla
	ld a,(0c10ah)		;4eef   ; el enemigo grande se mueve con el mapa
	and a			;4ef2
	jr z,L_4F12		;4ef3
	ld iy,0c0fbh		;4ef5   ; 0xC0FB: el enemigo grande: el estado
	ld a,(iy+000h)		;4ef9   ; vivo (estados 1-4)
	dec a			;4efc
	cp 004h		;4efd
	jr nc,L_4F12		;4eff
	ld a,d			;4f01   ; la X al reves que el mapa
	neg		;4f02
	add a,(iy+002h)		;4f04
	ld (iy+002h),a		;4f07
	sub 010h		;4f0a
	cp 0d0h		;4f0c   ; fuera de la pantalla, se quita
	jp nc,quita_enemigo_grande		;4f0e   ; -> Quita el enemigo grande y vuelve la musica
	ret			;4f11
L_4F12:
	ld iy,0c013h		;4f12   ; los 4 enemigos con el mapa
	ld b,004h		;4f16
L_4F18:
	ld a,(iy+000h)		;4f18   ; los vivos (estado 2 o mas)
	cp 002h		;4f1b
	jr c,L_4F28		;4f1d
	ld a,d			;4f1f   ; la X al reves que el mapa
	neg		;4f20
	add a,(iy+002h)		;4f22
	ld (iy+002h),a		;4f25
L_4F28:
	push de			;4f28
	ld de,00010h		;4f29
	add iy,de		;4f2c
	pop de			;4f2e
	djnz L_4F18		;4f2f
	ld a,(0c16bh)		;4f31   ; y la bala
	and a			;4f34
	ret z			;4f35
	ld a,d			;4f36
	neg		;4f37   ; la bala tambien
	ld hl,0c16dh		;4f39   ; 0xC16D: la bala enemiga: la X
	add a,(hl)			;4f3c   ; su X
	ld (hl),a			;4f3d
	ret			;4f3e
borde_del_nivel:		; Z si el nivel ya no puede desplazarse hacia ese lado
	dec a			;4f3f   ; A = 1: hacia la derecha; mira el final de la lista
	ld a,(0c3dbh)		;4f40   ; 0xC3DB: la columna dentro del tramo (0-7)
	ld hl,(0c3d9h)		;4f43   ; 0xC3D9: el puntero de la lista de tramos
	jr z,L_4F52		;4f46
	and a			;4f48   ; hacia la izquierda: el principio de la lista
	ret nz			;4f49
	push de			;4f4a
	ld de,0c3f5h		;4f4b   ; 0xC3F5: la lista de tramos, el primero
	sbc hl,de		;4f4e
	pop de			;4f50
	ret			;4f51
L_4F52:
	cp 007h		;4f52   ; la columna 7 y un 0xFF despues: el final
	ret nz			;4f54
	ld a,(hl)			;4f55   ; el byte siguiente, 0xFF
	inc a			;4f56
	ret nz			;4f57
	ret			;4f58
L_4F59:
	xor a			;4f59
	ret			;4f5a
choca_al_andar:		; A <> 0 si Wiz choca con una pared al andar hacia D
	ld a,(ix+002h)		;4f5b   ; solo en X multiplo de 8
	and 007h		;4f5e   ; entre dos columnas no choca
	jr nz,L_4F59		;4f60
	ld a,d			;4f62
	or a			;4f63
	ret z			;4f64
	ld h,(ix+001h)		;4f65   ; la posicion de Wiz
	ld l,(ix+002h)		;4f68
	ld b,010h		;4f6b   ; el bit 4 (derecha) o el 5 (izquierda)
	dec a			;4f6d
	jr z,L_4F72		;4f6e
	sla b		;4f70   ; a la izquierda, el bit 5
L_4F72:
	push de			;4f72
	push bc			;4f73
	call choques		;4f74   ; B = los choques de un objeto en (H = Y, L = X): bits 0-1 suelo, 2-3 techo, 4-5 lados, 7...
	pop bc			;4f77
	pop de			;4f78
	and b			;4f79   ; el bit del lado
	ret			;4f7a
pide_desplazar:		; Suma el paso de Wiz y, cada 8 pixeles, pide desplazar una columna
	ld a,(0c069h)		;4f7b   ; solo en la zona 0 y sin jefe
	and a			;4f7e
	ret nz			;4f7f
	ld a,(0c0f1h)		;4f80   ; 0xC0F1: el jefe en marcha
	and a			;4f83
	ret nz			;4f84
	ld hl,0c163h		;4f85   ; los pixeles del paso; cada 8, una columna
	ld a,d			;4f88
	add a,(hl)			;4f89
	ld (hl),a			;4f8a
	jp m,L_4F97		;4f8b
	sub 008h		;4f8e
	ret c			;4f90
	ld (hl),a			;4f91
	ld hl,0c162h		;4f92   ; 0xC162: el desplazamiento pedido (+1 o -1)
	inc (hl)			;4f95
	ret			;4f96
L_4F97:
	add a,007h		;4f97
	ret c			;4f99
	inc a			;4f9a
	ld (hl),a			;4f9b
	ld hl,0c162h		;4f9c   ; 0xC162: el desplazamiento pedido (+1 o -1)
	dec (hl)			;4f9f
	ret			;4fa0
wiz_de_pie_ya:		; Wiz pasa a estar de pie con su sentido
	ld a,(ix+000h)		;4fa1   ; estado 2 con el sentido que tenia
	and 001h		;4fa4
	or 002h		;4fa6
	ld (ix+000h),a		;4fa8
	xor a			;4fab
	ret			;4fac
botones:		; El boton de salto y el de disparo
	call boton_salto		;4fad   ; El boton de salto: empieza el salto si Wiz esta de pie y no pisa una puerta
	jp boton_disparo		;4fb0   ; -> El boton de disparo: el disparo o el objeto elegido
boton_salto:		; El boton de salto: empieza el salto si Wiz esta de pie y no pisa una puerta
	ld ix,0c004h		;4fb3   ; 0xC004: Wiz: el estado (bit 0 el sentido; 2 de pie, 4 salto, 6 caida, 8 muerte)
	call boton_de_salto		;4fb7   ; boton de salto (en la demostracion, al azar)
	jr nz,L_4FC1		;4fba
	xor a			;4fbc
	ld (0c145h),a		;4fbd   ; 0xC145: el boton ya pulsado (salto)
	ret			;4fc0
L_4FC1:
	ld a,(0c145h)		;4fc1   ; una vez por pulsacion
	and a			;4fc4
	ret nz			;4fc5
	ld a,001h		;4fc6
	ld (0c145h),a		;4fc8   ; 0xC145: el boton ya pulsado (salto)
	ld a,(ix+000h)		;4fcb   ; solo de pie (estado 2-3)
	and 006h		;4fce
	cp 002h		;4fd0
	ret nz			;4fd2
	xor a			;4fd3
	ld (0c08dh),a		;4fd4   ; 0xC08D: Wiz sobre una puerta
	push ix		;4fd7
	call mira_puerta		;4fd9   ; antes, mira si hay una puerta debajo
	pop ix		;4fdc
	ld a,(0c08dh)		;4fde   ; 0xC08D: Wiz sobre una puerta
	and a			;4fe1
	ret nz			;4fe2
	ld h,(ix+001h)		;4fe3   ; sin suelo no salta
	ld l,(ix+002h)		;4fe6
	call choques		;4fe9   ; B = los choques de un objeto en (H = Y, L = X): bits 0-1 suelo, 2-3 techo, 4-5 lados, 7...
	and 083h		;4fec
	ret z			;4fee
	ld a,(ix+000h)		;4fef   ; estado 4-5: salta
	and 001h		;4ff2
	or 004h		;4ff4
	di			;4ff6
	ld (ix+000h),a		;4ff7
	add a,a			;4ffa   ; el paso a los lados: 0xFF o 1 segun el sentido
	sub 009h		;4ffb
	ld b,(ix+003h)		;4ffd   ; quieto, salta recto
	inc b			;5000
	dec b			;5001
	jr nz,L_5005		;5002
	xor a			;5004
L_5005:
	ld (ix+00ah),a		;5005   ; el paso del salto a los lados
	ld (ix+005h),000h		;5008   ; la curva desde el principio
	ld a,001h		;500c
	ld (0c170h),a		;500e   ; 0xC170: el boton de salto sigue
	ld a,(0c0efh)		;5011   ; el impulso: 5 cuadros; con el enemigo atrapado o sin salto (0xC14F), ninguno
	or a			;5014   ; con el enemigo atrapado, sin impulso
	jr z,L_501A		;5015
	xor a			;5017
	jr L_5025		;5018
L_501A:
	ld a,(0c14fh)		;501a   ; 0xC14F: sin salto (bala de tipo 2 o premio 7)
	and a			;501d   ; sin salto (0xC14F): sin impulso
	jr z,L_5023		;501e
	xor a			;5020
	jr L_5025		;5021
L_5023:
	ld a,005h		;5023
L_5025:
	ld (0c171h),a		;5025   ; 0xC171: el impulso del salto
	ld hl,08d05h		;5028   ; el sonido del salto
	call suena		;502b   ; Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
	ei			;502e
	ret			;502f
boton_disparo:		; El boton de disparo: el disparo o el objeto elegido
	ld a,(0c069h)		;5030   ; en la zona 6 no se dispara
	cp 006h		;5033
	ret z			;5035
	ld a,(0c119h)		;5036   ; la espera del objeto usado
	and a			;5039
	jr z,L_5044		;503a
	dec a			;503c
	ld (0c119h),a		;503d   ; 0xC119: la espera del objeto usado
	jp z,usa_objeto		;5040   ; -> El objeto elegido hace lo suyo (0xC118: 1-9)
	ret			;5043
L_5044:
	ld a,(0c000h)		;5044   ; en la demostracion, al azar
	and a			;5047
	jr z,L_5052		;5048
	call aleatorio		;504a   ; A = un numero al azar (el registro R mezclado con 0xC011)
	and 01fh		;504d
	ret nz			;504f
	jr L_506A		;5050
L_5052:
	ld ix,0c004h		;5052   ; 0xC004: Wiz: el estado (bit 0 el sentido; 2 de pie, 4 salto, 6 caida, 8 muerte)
	call algun_boton		;5056   ; boton de disparo
	jr nz,L_5060		;5059
	xor a			;505b
	ld (0c158h),a		;505c   ; 0xC158: el boton ya pulsado (disparo)
	ret			;505f
L_5060:
	ld a,(0c158h)		;5060   ; 0xC158: el boton ya pulsado (disparo)
	and a			;5063
	ret nz			;5064
	ld a,001h		;5065
	ld (0c158h),a		;5067   ; 0xC158: el boton ya pulsado (disparo)
L_506A:
	ld a,(0c104h)		;506a   ; con objeto elegido, se usa
	and a			;506d
	jp nz,L_50BE		;506e
	ld a,(0c165h)		;5071   ; un solo disparo a la vez
	and a			;5074
	ret nz			;5075
	ld a,(ix+000h)		;5076   ; solo de pie o saltando
	sub 002h		;5079
	cp 006h		;507b
	ret nc			;507d
	ld hl,08eafh		;507e   ; el sonido del disparo
	call suena		;5081   ; Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
	ld hl,0c0ceh		;5084   ; cuenta los disparos (elige el premio de los bloques)
	inc (hl)			;5087
	ld iy,0c165h		;5088   ; 0xC165: el disparo: el estado
	ld (iy+000h),001h		;508c   ; el disparo: estado 1, 16 pixeles mas abajo que Wiz
	ld a,(ix+001h)		;5090
	add a,010h		;5093
	ld (iy+001h),a		;5095
	ld a,004h		;5098   ; el paso: 4 pixeles al lado que mira
	bit 0,(ix+000h)		;509a
	jr nz,L_50A2		;509e
	neg		;50a0
L_50A2:
	ld (iy+003h),a		;50a2
	ld b,(ix+002h)		;50a5   ; la X de Wiz + el paso
	add a,b			;50a8
	ld (iy+002h),a		;50a9
	ld a,(0c08fh)		;50ac   ; el alcance: 9 pasos de 4 pixeles con un solo objeto 0 (0xC08F), 0x12 con mas
	dec a			;50af   ; con un solo objeto 0, 9 pasos
	ld a,009h		;50b0
	jr z,L_50B6		;50b2
	ld a,012h		;50b4
L_50B6:
	ld (iy+004h),a		;50b6   ; el alcance (mueve_disparo lo descuenta en 0x4B6D)
	ld (iy+005h),000h		;50b9   ; el tipo 0
	ret			;50bd
L_50BE:
	ld a,(0c104h)		;50be   ; los objetos 7 y 8 siempre; los demas no con la maldicion 0xC151 ni en la zona 5
	cp 007h		;50c1
	jr z,L_50D4		;50c3
	cp 008h		;50c5
	jr z,L_50D4		;50c7
	ld a,(0c151h)		;50c9   ; 0xC151: sin objetos salvo el 7 y el 8 (bala de tipo 1)
	and a			;50cc
	ret nz			;50cd
	ld a,(0c069h)		;50ce   ; 0xC069: la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)
	cp 005h		;50d1
	ret z			;50d3
L_50D4:
	ld a,(0c104h)		;50d4   ; 0xC104: el objeto elegido
	ld (0c118h),a		;50d7   ; 0xC118: el objeto usado
	call gasta_objeto		;50da   ; uno menos
	ld a,030h		;50dd   ; 0x30 cuadros de espera
	ld (0c119h),a		;50df   ; 0xC119: la espera del objeto usado
	ld hl,08ecdh		;50e2   ; el sonido del objeto
	call suena		;50e5   ; Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
	ret			;50e8
usa_objeto:		; El objeto elegido hace lo suyo (0xC118: 1-9)
	xor a			;50e9
	ld (0c119h),a		;50ea   ; 0xC119: la espera del objeto usado
	ld a,(0c118h)		;50ed   ; el objeto usado, de 1 a 9
	dec a			;50f0
	jr z,usa_objeto1		;50f1   ; -> Objeto 1: el disparo de tipo 1 (y suelta al enemigo atrapado)
	dec a			;50f3
	jp z,usa_objeto2		;50f4   ; -> Objeto 2: la parada (todo quieto 0x300 cuadros)
	dec a			;50f7
	jp z,usa_objeto3		;50f8   ; -> Objeto 3: 0x200 cuadros (0xC10D)
	dec a			;50fb
	jp z,usa_objeto4		;50fc   ; -> Objeto 4: mata a todos los enemigos de la pantalla
	dec a			;50ff
	jp z,usa_objeto5		;5100   ; -> Objeto 5: invencible 0x300 cuadros, con los sprites 0xA84E
	dec a			;5103
	jp z,usa_objeto6		;5104   ; -> Objeto 6: el objeto 5 (0xC105) durante 0x500 cuadros
	dec a			;5107
	jp z,usa_objeto7		;5108   ; -> Objeto 7: quita los efectos de los premios (0xC14F-0xC151) y el paso lento
	dec a			;510b
	jp z,usa_objeto8		;510c   ; -> Objeto 8, las llaves: el puente de 0x8112
	dec a			;510f
	jp z,usa_objeto9		;5110   ; -> Objeto 9: el disparo de tipo 5
	ret			;5113
usa_objeto8:		; Objeto 8, las llaves: el puente de 0x8112
	ld a,001h		;5114   ; objeto 8 en marcha desde el tramo 0
	ld (0c0d1h),a		;5116   ; 0xC0D1: el objeto 8 pedido
	ld (0c0cfh),a		;5119   ; 0xC0CF: el objeto 8 en marcha
	xor a			;511c
	ld (0c0d0h),a		;511d   ; 0xC0D0: el tramo del objeto 8
	ld hl,0864dh		;5120   ; su musica
	jp suena		;5123   ; -> Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
usa_objeto9:		; Objeto 9: el disparo de tipo 5
	ld iy,0c165h		;5126   ; el disparo de tipo 5: baja en curva, 2 pixeles por cuadro
	ld (iy+000h),001h		;512a   ; el disparo en marcha
	ld a,(ix+001h)		;512e   ; 16 pixeles mas abajo que Wiz
	add a,010h		;5131
	ld (iy+001h),a		;5133
	ld a,002h		;5136   ; 2 pixeles por cuadro
	bit 0,(ix+000h)		;5138
	jr nz,L_5140		;513c
	neg		;513e
L_5140:
	ld (iy+003h),a		;5140   ; el paso
	ld a,(ix+002h)		;5143   ; la X de Wiz
	ld (iy+002h),a		;5146
	ld (iy+004h),000h		;5149
	ld (iy+005h),005h		;514d   ; el tipo 5
	ld a,(0c069h)		;5151   ; en la zona 1, con Wiz en la Y 0xFF y el jefe vivo, cae la vida extra (0x5B86)
	dec a			;5154   ; en la zona 1
	ret nz			;5155
	ld a,(ix+001h)		;5156   ; solo si la Y de Wiz es 0xFF
	inc a			;5159
	ret nz			;515a
	ld a,(0c0f3h)		;515b   ; 0xC0F3: el jefe: el estado
	cp 002h		;515e   ; con el jefe vivo
	ret c			;5160
	jp L_5B86		;5161
usa_objeto1:		; Objeto 1: el disparo de tipo 1 (y suelta al enemigo atrapado)
	ld iy,0c165h		;5164   ; el disparo de tipo 1: 3 pixeles por cuadro
	ld (iy+000h),001h		;5168   ; el disparo en marcha
	ld a,(ix+001h)		;516c   ; 16 pixeles mas abajo
	add a,010h		;516f
	ld (iy+001h),a		;5171
	ld a,003h		;5174   ; 3 pixeles por cuadro
	bit 0,(ix+000h)		;5176
	jr nz,L_517E		;517a
	neg		;517c
L_517E:
	ld (iy+003h),a		;517e   ; el paso a su lado
	ld a,(ix+002h)		;5181   ; la X de Wiz
	ld (iy+002h),a		;5184
	ld (iy+005h),001h		;5187   ; el tipo 1
suelta_atrapado:		; El enemigo atrapado sale disparado
	ld a,(0c0efh)		;518b   ; con un enemigo atrapado, sale con el disparo
	and a			;518e
	ret z			;518f
	ld iy,0c013h		;5190   ; 0xC013: los 4 enemigos (16 bytes cada uno)
	ld de,00010h		;5194
	ld b,004h		;5197
L_5199:
	ld a,(iy+000h)		;5199   ; el enemigo en estado 0x0A (atrapado)
	and 00eh		;519c   ; estado 0x0A-0x0B
	cp 00ah		;519e
	jr z,lanza_atrapado		;51a0   ; -> Pone al enemigo atrapado en el sitio de Wiz, lanzado
	add iy,de		;51a2   ; el siguiente
	djnz L_5199		;51a4
	ret			;51a6
lanza_atrapado:		; Pone al enemigo atrapado en el sitio de Wiz, lanzado
	bit 0,(ix+000h)		;51a7   ; estado 1 con el sentido de Wiz (0x10 a la izquierda)
	ld a,001h		;51ab
	jr z,L_51B1		;51ad
	or 010h		;51af
L_51B1:
	ld (iy+000h),a		;51b1   ; el estado
	ld a,(ix+001h)		;51b4   ; en la Y y la X de Wiz
	ld (iy+001h),a		;51b7
	ld a,(ix+002h)		;51ba
	ld (iy+002h),a		;51bd
	xor a			;51c0   ; suelto
	ld (0c0efh),a		;51c1   ; 0xC0EF: un enemigo atrapado va con Wiz
	jp puntos_del_enemigo		;51c4   ; -> Los puntos del enemigo IY (0x8282), su sonido y la cuenta para la vida extra
usa_objeto2:		; Objeto 2: la parada (todo quieto 0x300 cuadros)
	ld a,001h		;51c7   ; la parada: 0x300 cuadros
	ld (0c10ah),a		;51c9   ; 0xC10A: la parada (todo quieto)
	ld (0c149h),a		;51cc   ; 0xC149: el reloj parado
	ld hl,00300h		;51cf
	ld (0c10bh),hl		;51d2   ; 0xC10B: la cuenta de la parada
	ret			;51d5
usa_objeto3:		; Objeto 3: 0x200 cuadros (0xC10D)
	ld a,001h		;51d6   ; 0x200 cuadros
	ld (0c10dh),a		;51d8   ; 0xC10D: el objeto 3 en marcha
	ld hl,00200h		;51db
	ld (0c10eh),hl		;51de   ; 0xC10E: la cuenta del objeto 3
	ret			;51e1
usa_objeto4:		; Objeto 4: mata a todos los enemigos de la pantalla
	ld a,(0c0fah)		;51e2   ; si esta el enemigo grande, le da a el
	and a			;51e5
	jr z,L_51EF		;51e6
	ld iy,0c0fbh		;51e8   ; 0xC0FB: el enemigo grande: el estado
	jp L_586B		;51ec
L_51EF:
	ld b,004h		;51ef   ; todos los enemigos mueren
	ld iy,0c013h		;51f1   ; 0xC013: los 4 enemigos (16 bytes cada uno)
L_51F5:
	ld a,(iy+000h)		;51f5   ; vivo
	or a			;51f8
	jr z,L_5213		;51f9
	cp 00ah		;51fb   ; el atrapado sale disparado
	jr nz,L_5206		;51fd
	push bc			;51ff
	call lanza_atrapado		;5200   ; Pone al enemigo atrapado en el sitio de Wiz, lanzado
	pop bc			;5203
	jr L_5213		;5204
L_5206:
	ld (iy+000h),001h		;5206   ; muere
	push bc			;520a
	push ix		;520b
	call puntos_del_enemigo		;520d   ; con sus puntos
	pop ix		;5210
	pop bc			;5212
L_5213:
	ld de,00010h		;5213
	add iy,de		;5216
	djnz L_51F5		;5218
	ld hl,00000h		;521a   ; ningun enemigo por ningun lado
	ld (0c0e2h),hl		;521d   ; 0xC0E2: los enemigos por la izquierda
	ld a,(0c0f3h)		;5220   ; y 8 golpes al jefe
	cp 002h		;5223
	ret c			;5225
	ld a,008h		;5226
	ld iy,0c0f3h		;5228   ; 0xC0F3: el jefe: el estado
	jp golpe_al_jefe		;522c   ; -> Suma A golpes al jefe; con los de la tabla 0x829F, muere
usa_objeto5:		; Objeto 5: invencible 0x300 cuadros, con los sprites 0xA84E
	ld a,001h		;522f   ; invencible 0x300 cuadros
	ld (0c113h),a		;5231   ; 0xC113: el objeto 5 en marcha (invencible)
	ld hl,00300h		;5234
	ld (0c114h),hl		;5237   ; 0xC114: la cuenta del objeto 5
	call suelta_atrapado		;523a   ; El enemigo atrapado sale disparado
	ld hl,0a84eh		;523d   ; los dibujos de Wiz invencible en los sprites 0-7
	ld de,03800h		;5240
	ld bc,00100h		;5243
	call 0005ch		;5246   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM: 256 bytes de 0xA84E a 0x3800 (dibujos de sprites, el 0)
	ret			;5249
usa_objeto6:		; Objeto 6: el objeto 5 (0xC105) durante 0x500 cuadros
	ld hl,00500h		;524a   ; el objeto 5 vive 0x500 cuadros
	ld (0c116h),hl		;524d   ; 0xC116: la cuenta del objeto 5
	ld ix,0c105h		;5250   ; 0xC105: el objeto 5: el estado
	ld (ix+000h),004h		;5254   ; estado 4, en la Y 0x0C, X 0x28
	ld (ix+001h),00ch		;5258
	ld (ix+002h),028h		;525c
	ret			;5260
usa_objeto7:		; Objeto 7: quita los efectos de los premios (0xC14F-0xC151) y el paso lento
	ld b,003h		;5261   ; a cero 0xC14F, 0xC150 y 0xC151
	ld hl,0c14fh		;5263   ; 0xC14F: sin salto (bala de tipo 2 o premio 7)
	call a_cero		;5266   ; B bytes a cero desde HL
	ld a,0ffh		;5269   ; el paso normal
	ld (0c083h),a		;526b   ; 0xC083: el paso de Wiz (0xFF cada cuadro; 1 uno si y otro no)
	ld a,006h		;526e   ; el color 6
	ld (0c152h),a		;5270   ; 0xC152: el color del cuerpo de Wiz
	ret			;5273
gasta_objeto:		; Resta uno del objeto elegido; sin ninguno, deja de estar elegido
	ld a,(0c104h)		;5274   ; ningun objeto elegido
	and a			;5277
	ret z			;5278
	ld c,a			;5279
	ld hl,0c08fh		;527a   ; 0xC08F: los 10 objetos (cuantos de cada)
	ld b,000h		;527d
	add hl,bc			;527f
	dec (hl)			;5280   ; uno menos de los suyos
	cp 009h		;5281   ; el objeto 9 sigue elegido mientras quede alguno
	jr nz,L_528A		;5283
	ld a,(0c098h)		;5285   ; 0xC098: el objeto 9
	or a			;5288
	ret nz			;5289
L_528A:
	cp 008h		;528a   ; el objeto 8 gasta todas las llaves
	jr nz,L_5292		;528c
	xor a			;528e
	ld (0c097h),a		;528f   ; 0xC097: el objeto 8: las llaves (3 para el puente de la salida)
L_5292:
	xor a			;5292
	ld (0c104h),a		;5293   ; 0xC104: el objeto elegido
	ret			;5296
abre_puerta:		; La animacion de la puerta: las casillas 0x30 y 0x36 alternan y Wiz desaparece
	push de			;5297   ; la puerta: casillas 0x30, 0x36, 0x36, 0x30 y 0xB0, con pausas
	ld a,030h		;5298
	call pinta_puerta		;529a   ; Una puerta de 2x3 casillas desde A
	call pinta_mapa		;529d   ; Copia el mapa de RAM (19 filas x 28 columnas desde 0xC17B) a la pantalla 0x1842
	ld e,0b0h		;52a0
	call espera		;52a2   ; Espera E x 256 vueltas
	pop de			;52a5
	push de			;52a6
	ld a,036h		;52a7
	call pinta_puerta		;52a9   ; Una puerta de 2x3 casillas desde A
	call pinta_mapa		;52ac   ; Copia el mapa de RAM (19 filas x 28 columnas desde 0xC17B) a la pantalla 0x1842
	ld e,0b0h		;52af
	call espera		;52b1   ; Espera E x 256 vueltas
	pop de			;52b4
	ld a,(0c00dh)		;52b5   ; la primera vez Wiz se va (sprites fuera); despues se le pinta
	and a			;52b8
	jr nz,L_52C3		;52b9
	ld hl,01b20h		;52bb   ; 0x1B20: atributos de sprites, el 8
	call dos_fuera		;52be   ; Dos sprites fuera
	jr L_52C8		;52c1
L_52C3:
	push de			;52c3
	call pinta_wiz		;52c4   ; Los sprites de Wiz (sombrero y cuerpo) en 0x1B20
	pop de			;52c7
L_52C8:
	push de			;52c8
	ld a,036h		;52c9
	call pinta_puerta		;52cb   ; Una puerta de 2x3 casillas desde A
	call pinta_mapa		;52ce   ; Copia el mapa de RAM (19 filas x 28 columnas desde 0xC17B) a la pantalla 0x1842
	ld e,0b0h		;52d1
	call espera		;52d3   ; Espera E x 256 vueltas
	pop de			;52d6
	push de			;52d7
	ld a,030h		;52d8
	call pinta_puerta		;52da   ; Una puerta de 2x3 casillas desde A
	call pinta_mapa		;52dd   ; Copia el mapa de RAM (19 filas x 28 columnas desde 0xC17B) a la pantalla 0x1842
	ld e,0b0h		;52e0
	call espera		;52e2   ; Espera E x 256 vueltas
	pop de			;52e5
	ld a,0b0h		;52e6
	call pinta_puerta		;52e8   ; Una puerta de 2x3 casillas desde A
	call pinta_mapa		;52eb   ; Copia el mapa de RAM (19 filas x 28 columnas desde 0xC17B) a la pantalla 0x1842
	ld e,0b0h		;52ee
	call espera		;52f0   ; Espera E x 256 vueltas
	xor a			;52f3   ; la escena sigue
	ld (0c07fh),a		;52f4   ; 0xC07F: la escena parada (no se mueve nada)
	ret			;52f7
mira_puerta:		; Wiz sobre una puerta (casilla 0xB2) o sobre la 0xAA: a donde lleva
	ld a,(0c0efh)		;52f8   ; con un enemigo atrapado no se entra
	and a			;52fb
	ret nz			;52fc
	ld ix,0c004h		;52fd   ; 0xC004: Wiz: el estado (bit 0 el sentido; 2 de pie, 4 salto, 6 caida, 8 muerte)
	ld a,(ix+000h)		;5301   ; solo de pie
	sub 002h		;5304
	cp 006h		;5306
	ret nc			;5308
	ld h,(ix+001h)		;5309
	ld l,(ix+002h)		;530c
	call pixel_a_casilla		;530f   ; H = Y, L = X en pixeles -> fila y columna del mapa
	inc h			;5312   ; la casilla bajo los pies
	inc h			;5313
	call casilla		;5314   ; A = la casilla del mapa en (L fila, H columna)
	cp 0b2h		;5317   ; 0xB2: una puerta
	jr z,L_5321		;5319
	cp 0aah		;531b   ; 0xAA: la entrada a la zona del jefe
	ret nz			;531d
	jp entra_zona4		;531e   ; -> Entra en la zona 4, la del jefe (dibujo 0xB8A2)
L_5321:
	ld a,001h		;5321
	ld (0c08dh),a		;5323   ; 0xC08D: Wiz sobre una puerta
	ld a,(0c069h)		;5326   ; en la zona 0, las tres puertas de los tramos 0x1E, 0x3A y 0x5C
	and a			;5329
	jp nz,puerta_de_dentro		;532a   ; -> Las puertas de las zonas 1-2: la lista de la ronda (0xC4CC, 5 bytes cada una)
	ld a,(0c3dch)		;532d   ; 0xC3DC: el tramo (desde el principio)
	cp 01eh		;5330
	ld b,002h		;5332
	jr z,L_5341		;5334
	cp 03ah		;5336
	ld b,001h		;5338
	jr z,L_5341		;533a
	cp 05ch		;533c
	ret nz			;533e
	ld b,003h		;533f
L_5341:
	ld d,00bh		;5341   ; la puerta en la casilla (0x0B, 6) o, si Wiz esta abajo, (0x0B, 0x0F)
	ld e,006h		;5343
	ld a,(0c005h)		;5345   ; 0xC005: Wiz: la Y
	cp 060h		;5348
	jr c,L_5356		;534a
	ld e,00fh		;534c
	jr L_5356		;534e
entra_puerta:		; Abre la puerta y va a lo que diga 0xC062
	ld d,(iy+000h)		;5350
	ld e,(iy+001h)		;5353
L_5356:
	ld a,0ffh		;5356   ; la interrupcion sin juego mientras se abre
	ld (0c0cch),a		;5358   ; 0xC0CC: la interrupcion sin juego
	ld a,b			;535b
	ld (0c062h),a		;535c   ; 0xC062: la puerta pisada (que hace)
	xor a			;535f
	ld (0c00dh),a		;5360   ; 0xC00D: la cuenta de la escena
	call abre_puerta		;5363   ; La animacion de la puerta: las casillas 0x30 y 0x36 alternan y Wiz desaparece
	xor a			;5366
	ld (0c0cch),a		;5367   ; 0xC0CC: la interrupcion sin juego
	ld a,(0c062h)		;536a   ; 0: vuelve a la zona 0; 1: zona 1; 2: salas; 3: zona 3; 4: otra puerta; 5: salas por la puerta
	and a			;536d
	jp z,entra_en_ronda		;536e   ; -> Vuelve a la zona 0 donde se guardo
	dec a			;5371
	jp z,entra_zona1		;5372   ; -> Entra en la zona 1 (dibujo 0xB9CC)
	dec a			;5375
	jp z,entra_zona2		;5376   ; -> Entra en las salas (zona 2)
	dec a			;5379
	jp z,entra_zona3		;537a   ; -> La zona 3: sube con la pantalla (0x7C89)
	dec a			;537d
	jr z,puerta_a_otra		;537e   ; -> La puerta lleva a otra puerta de la misma sala
	dec a			;5380
	jp z,L_53FE		;5381
	ret			;5384
puerta_de_dentro:		; Las puertas de las zonas 1-2: la lista de la ronda (0xC4CC, 5 bytes cada una)
	cp 003h		;5385   ; en la zona 3 no hay puertas
	ret z			;5387
	ld d,h			;5388
	ld e,l			;5389
	push de			;538a
	call puertas_de_sala		;538b   ; las puertas de la sala
	pop de			;538e
	push hl			;538f
	pop iy		;5390
L_5392:
	ld a,(iy+000h)		;5392   ; 0xFF: el final de la lista
	cp 0ffh		;5395   ; 0xFF: el final de las puertas de la sala
	jr z,L_5401		;5397
	cp e			;5399   ; la puerta de la casilla de Wiz
	jr nz,L_5407		;539a
	ld a,(iy+001h)		;539c   ; la columna
	inc a			;539f
	cp d			;53a0
	jr nz,L_5407		;53a1
	ld a,(0c06ah)		;53a3   ; en la sala 9 hace falta el jefe 2 vencido
	cp 009h		;53a6   ; la sala 9 tiene condiciones
	jr nz,L_53BA		;53a8
	ld a,(0c078h)		;53aa   ; 0xC078: el jefe de la zona 2 vencido
	and a			;53ad   ; con el jefe 2 vencido, pasa
	jr nz,L_53E5		;53ae
	ld a,(iy+004h)		;53b0   ; o una de las puertas 0x2E-0x2F
	sub 02eh		;53b3   ; las puertas 0x2E y 0x2F no pasan
	cp 002h		;53b5
	ret c			;53b7
	jr L_53E5		;53b8
L_53BA:
	cp (iy+002h)		;53ba   ; el destino es otra sala
	jr nz,L_53E5		;53bd
	ld b,004h		;53bf
	jp entra_puerta		;53c1   ; -> Abre la puerta y va a lo que diga 0xC062
puerta_a_otra:		; La puerta lleva a otra puerta de la misma sala
	call puertas_de_sala		;53c4   ; HL = las puertas de la sala 0xC06A en 0xC4CC
	push hl			;53c7
	pop ix		;53c8
L_53CA:
	ld a,(ix+000h)		;53ca   ; 0xFF: el final
	cp 0ffh		;53cd
	ret z			;53cf
	ld a,(ix+004h)		;53d0   ; la puerta de llegada
	cp (iy+003h)		;53d3
	jr nz,L_53DE		;53d6
	call wiz_en_puerta		;53d8   ; Wiz en la casilla de la puerta IX
	jp wiz_entra		;53db   ; -> La entrada de Wiz por la puerta (animacion)
L_53DE:
	ld de,00005h		;53de   ; la puerta siguiente: 5 bytes
	add ix,de		;53e1
	jr L_53CA		;53e3
L_53E5:
	ld a,(iy+003h)		;53e5   ; el destino: 0xF0 la zona 0, 0xE0 la zona 3, otro la puerta de la sala
	cp 0f0h		;53e8
	ld b,000h		;53ea
	jp z,entra_puerta		;53ec   ; -> Abre la puerta y va a lo que diga 0xC062
	cp 0e0h		;53ef
	ld b,003h		;53f1
	jp z,entra_puerta		;53f3   ; -> Abre la puerta y va a lo que diga 0xC062
	ld (0c06ch),a		;53f6   ; 0xC06C: la puerta por la que se llega
	ld b,005h		;53f9
	jp entra_puerta		;53fb   ; -> Abre la puerta y va a lo que diga 0xC062
L_53FE:
	ld a,(iy+002h)		;53fe
L_5401:
	ld (0c06ah),a		;5401   ; 0xC06A: la sala
L_5404:
	jp entra_sala		;5404   ; la sala nueva
L_5407:
	push de			;5407   ; la puerta siguiente: 5 bytes
	ld de,00005h		;5408
	add iy,de		;540b
	pop de			;540d
	jp L_5392		;540e
entra_zona2:		; Entra en las salas (zona 2)
	ld a,(0c069h)		;5411   ; ya en las salas: otra sala
	cp 002h		;5414
	jp z,L_5404		;5416
	call guarda_posicion		;5419   ; guarda donde estaba fuera
	xor a			;541c
	ld (0c0e5h),a		;541d   ; 0xC0E5: el premio en pantalla
	ld a,002h		;5420   ; la zona 2, la puerta 1, la musica 2
	ld (0c069h),a		;5422   ; 0xC069: la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)
	dec a			;5425
	ld (0c06ch),a		;5426   ; 0xC06C: la puerta por la que se llega
	inc a			;5429
	ld (0c0cbh),a		;542a   ; 0xC0CB: la musica de la zona
	xor a			;542d
	jp L_5401		;542e
entra_zona1:		; Entra en la zona 1 (dibujo 0xB9CC)
	call quita_sprites		;5431   ; la zona 1
	call pinta_vidas		;5434   ; Las vidas: hasta 3 sombreros (sprites en 0x1B50)
	ld a,(0c069h)		;5437   ; 0xC069: la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)
	dec a			;543a
	jr z,L_5449		;543b
	ld a,001h		;543d
	ld (0c069h),a		;543f   ; 0xC069: la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)
	xor a			;5442
	ld (0c0e5h),a		;5443   ; 0xC0E5: el premio en pantalla
	call guarda_posicion		;5446   ; guarda donde estaba fuera
L_5449:
	call borra_mapa		;5449   ; El mapa de RAM a 0x40 (en blanco)
	call prepara_enemigos		;544c   ; Los 4 enemigos a cero y en espera; el jefe y lo demas quitado
	ld a,00ah		;544f   ; la sala 0x0A, la puerta 0x32
	ld (0c06ah),a		;5451   ; 0xC06A: la sala
	ld a,032h		;5454
	ld (0c06ch),a		;5456   ; 0xC06C: la puerta por la que se llega
	ld hl,0b9cch		;5459   ; el dibujo 0xB9CC con las casillas desde 0x9F
	ld a,09fh		;545c
	call pinta_dibujo		;545e   ; Un dibujo de 19 filas x 14 bytes (2 casillas por byte, + A) en el mapa
	call pinta_puertas		;5461   ; Las puertas de la sala; Wiz en la de llegada
	call wiz_entra		;5464   ; La entrada de Wiz por la puerta (animacion)
	ld a,(0c077h)		;5467   ; sin el jefe 1 vencido, el jefe; con el, el cofre si no se cogio
	and a			;546a
	jr nz,L_5474		;546b
	ld a,001h		;546d
	ld (0c0f2h),a		;546f   ; 0xC0F2: el jefe pedido
	jr L_547D		;5472
L_5474:
	ld a,(0c07ah)		;5474   ; 0xC07A: las llaves de la zona 1
	and a			;5477
	jr nz,L_547D		;5478
	call pon_cofre_jefe		;547a   ; El cofre del jefe vencido en la casilla (0x0E, 0x10)
L_547D:
	ld a,001h		;547d
	ld (0c0f0h),a		;547f   ; 0xC0F0: el jefe o el enemigo grande en marcha (no nacen enemigos y los que hay van mas rapidos)
	jp mapa_cambiado		;5482   ; -> Pide repintar el mapa de la pantalla (0xC0E1 = 1)
entra_zona4:		; Entra en la zona 4, la del jefe (dibujo 0xB8A2)
	ld a,004h		;5485   ; la zona 4
	ld (0c069h),a		;5487   ; 0xC069: la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)
	xor a			;548a
	ld (0c0e5h),a		;548b   ; 0xC0E5: el premio en pantalla
	call borra_mapa		;548e   ; El mapa de RAM a 0x40 (en blanco)
	call prepara_enemigos		;5491   ; Los 4 enemigos a cero y en espera; el jefe y lo demas quitado
	ld hl,0b8a2h		;5494   ; el dibujo 0xB8A2 con las casillas desde 0xCC
	ld a,0cch		;5497
	call pinta_dibujo		;5499   ; Un dibujo de 19 filas x 14 bytes (2 casillas por byte, + A) en el mapa
	ld ix,0c004h		;549c   ; Wiz en la Y 0x7F, X 0x40
	ld (ix+001h),07fh		;54a0
	ld (ix+002h),040h		;54a4
	ld a,(0c079h)		;54a8   ; sin el jefe 4 vencido, el jefe; con el, el cofre si no se cogio
	and a			;54ab
	jr nz,L_54B5		;54ac
	ld a,001h		;54ae
	ld (0c0f2h),a		;54b0   ; 0xC0F2: el jefe pedido
	jr L_54BE		;54b3
L_54B5:
	ld a,(0c07ch)		;54b5   ; 0xC07C: las llaves de la zona 4
	and a			;54b8
	jr nz,L_54BE		;54b9
	call pon_cofre_jefe		;54bb   ; El cofre del jefe vencido en la casilla (0x0E, 0x10)
L_54BE:
	ld a,001h		;54be
	ld (0c0f0h),a		;54c0   ; 0xC0F0: el jefe o el enemigo grande en marcha (no nacen enemigos y los que hay van mas rapidos)
	jp mapa_cambiado		;54c3   ; -> Pide repintar el mapa de la pantalla (0xC0E1 = 1)
wiz_sin_suelo:		; Wiz de pie sin suelo debajo: pasa a caer
	ld ix,0c004h		;54c6   ; solo de pie
	ld a,(ix+000h)		;54ca   ; el estado
	and 00eh		;54cd
	cp 002h		;54cf
	ret nz			;54d1
	ld h,(ix+001h)		;54d2   ; la posicion de Wiz
	ld l,(ix+002h)		;54d5
	call choques		;54d8   ; B = los choques de un objeto en (H = Y, L = X): bits 0-1 suelo, 2-3 techo, 4-5 lados, 7...
	and 083h		;54db   ; suelo debajo
	ret nz			;54dd
	ld a,(ix+000h)		;54de   ; sin suelo: estado 6-7
	and 001h		;54e1   ; con el sentido
	or 006h		;54e3
	ld (ix+000h),a		;54e5
	ret			;54e8

; ----------------------------------------------------------------------
; ===== CHOQUES =====
; ----------------------------------------------------------------------
choques_de_sprites:		; Si el VDP marca choque de sprites: Wiz con enemigos, balas, jefe, premios
	call disparo_al_jefe		;54e9   ; El disparo da al jefe: los golpes
	call 0013eh		;54ec   ; BIOS RDVDP - Reads VDP status register | el bit 5 del estado del VDP: dos sprites se tocan
	and 020h		;54ef
	ret z			;54f1
	call choques_objeto5		;54f2   ; El objeto 5 contra los enemigos
	call coge_premio		;54f5   ; Wiz toca el premio: los puntos y lo que hace (0xC0E9)
	call choca_objeto_que_cruza		;54f8   ; Wiz con el objeto que cruza: lo empuja
	call coge_vida_extra		;54fb   ; Wiz coge la vida extra que cae
	ld a,(0c05bh)		;54fe   ; con el truco de la M, Wiz no choca con nada
	and a			;5501
	ret nz			;5502
	ld ix,0c004h		;5503   ; 0xC004: Wiz: el estado (bit 0 el sentido; 2 de pie, 4 salto, 6 caida, 8 muerte)
	ld a,(ix+000h)		;5507   ; Wiz muerto o quitado no choca
	and 006h		;550a
	ret z			;550c
	ld iy,0c013h		;550d   ; 0xC013: los 4 enemigos (16 bytes cada uno)
	ld b,004h		;5511
L_5513:
	ld a,(iy+000h)		;5513   ; los enemigos vivos (estado 2-9)
	sub 002h		;5516
	cp 008h		;5518
	jr nc,L_5522		;551a
	call cerca_wiz		;551c   ; CY si estan cerca, con la Y de IX 16 mas abajo
	jp c,wiz_toca_enemigo		;551f   ; -> Wiz toca un enemigo: lo atrapa (tipo 4) o muere
L_5522:
	ld de,00010h		;5522
	add iy,de		;5525
	djnz L_5513		;5527
	ld iy,0c11dh		;5529   ; la bola del jefe
	ld a,(iy+000h)		;552d
	or a			;5530
	jr z,L_554C		;5531
	call cerca_wiz		;5533   ; CY si estan cerca, con la Y de IX 16 mas abajo
	jr nc,L_554C		;5536
	ld a,(0c113h)		;5538   ; invencible: la bola se va
	and a			;553b
	jp z,L_5AF0		;553c
	xor a			;553f
	ld (0c113h),a		;5540   ; 0xC113: el objeto 5 en marcha (invencible)
	ld (0c11dh),a		;5543   ; 0xC11D: la bola del jefe
	ld a,001h		;5546
	ld (0c161h),a		;5548   ; 0xC161: cargar los sprites 0-7 (0x9000)
	ret			;554b
L_554C:
	ld iy,0c16bh		;554c   ; la bala enemiga
	ld a,(iy+000h)		;5550
	or a			;5553
	jp z,L_55B4		;5554
	call cerca_wiz		;5557   ; CY si estan cerca, con la Y de IX 16 mas abajo
	jp nc,L_55B4		;555a
	ld a,(iy+004h)		;555d   ; la bala de tipo 0 mata
	or a			;5560
	jp z,L_5AF0		;5561
	cp 004h		;5564   ; la de tipo 4 deja a Wiz sin moverse 0x100 cuadros
	jr z,L_55A4		;5566
	xor a			;5568   ; las de tipo 1-3 son maldiciones: quitan los objetos 5 y 3, cambian el color de Wiz y dejan un mal
	ld (0c113h),a		;5569   ; 0xC113: el objeto 5 en marcha (invencible)
	ld (0c10dh),a		;556c   ; 0xC10D: el objeto 3 en marcha
	ld a,001h		;556f
	ld (0c161h),a		;5571   ; 0xC161: cargar los sprites 0-7 (0x9000)
	ld a,005h		;5574
	ld (0c105h),a		;5576   ; 0xC105: el objeto 5: el estado
	call quita_objeto_iy		;5579   ; El objeto de IY quitado (estado 0)
	ld c,(iy+004h)		;557c   ; el color del cuerpo de Wiz segun el premio
	ld b,000h		;557f
	ld hl,0829ah		;5581
	add hl,bc			;5584
	ld a,(hl)			;5585
	ld (0c152h),a		;5586   ; 0xC152: el color del cuerpo de Wiz
	ld a,(iy+004h)		;5589   ; 1: 0xC151; 2: 0xC14F; 3: el paso lento (0xC083)
	dec a			;558c
	jr nz,L_5594		;558d
	ld hl,0c151h		;558f   ; 0xC151: sin objetos salvo el 7 y el 8 (bala de tipo 1)
	jr L_55A0		;5592
L_5594:
	dec a			;5594
	jr nz,L_559C		;5595
	ld hl,0c14fh		;5597   ; 0xC14F: sin salto (bala de tipo 2 o premio 7)
	jr L_55A0		;559a
L_559C:
	dec a			;559c
	ld hl,0c083h		;559d   ; 0xC083: el paso de Wiz (0xFF cada cuadro; 1 uno si y otro no)
L_55A0:
	ld a,001h		;55a0   ; la marca del premio
	ld (hl),a			;55a2
	ret			;55a3
L_55A4:
	ld a,001h		;55a4
	ld (0c110h),a		;55a6   ; 0xC110: Wiz sin moverse (golpe)
	ld hl,00100h		;55a9
	ld (0c111h),hl		;55ac   ; 0xC111: la cuenta del golpe
quita_objeto_iy:		; El objeto de IY quitado (estado 0)
	ld (iy+000h),000h		;55af
	ret			;55b3
L_55B4:
	ld iy,0c0fbh		;55b4   ; el enemigo grande
	ld a,(iy+000h)		;55b8
	dec a			;55bb
	cp 004h		;55bc
	ret nc			;55be
	call cerca_grande		;55bf   ; CY si IX toca al enemigo grande (32 de alto)
	ret nc			;55c2
	ld a,(0c113h)		;55c3   ; mata a Wiz salvo invencible
	and a			;55c6
	jp z,mata_wiz		;55c7   ; -> Wiz muere: estado 8 y el sonido que baja (0x8E1F)
	ld (iy+000h),005h		;55ca   ; invencible: el enemigo grande muere, 200 puntos
	ld de,00000h		;55ce
	ld bc,00002h		;55d1
	call suma_puntos		;55d4   ; Suma los puntos de C, B, D, E (cifras) y da vida extra en cada tramo
	ld hl,08c15h		;55d7
	jp suena		;55da   ; -> Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
choques_objeto5:		; El objeto 5 contra los enemigos
	ld ix,0c105h		;55dd   ; el objeto 5 en marcha
	ld a,(ix+000h)		;55e1
	or a			;55e4
	ret z			;55e5
	ld a,(0c0fah)		;55e6   ; 0xC0FA: el enemigo grande en marcha
	and a			;55e9
	jp nz,L_563C		;55ea
	ld a,(0c11dh)		;55ed   ; 0xC11D: la bola del jefe
	and a			;55f0
	jp nz,L_565E		;55f1
	ld iy,0c013h		;55f4   ; 0xC013: los 4 enemigos (16 bytes cada uno)
	ld b,004h		;55f8
L_55FA:
	ld a,(iy+000h)		;55fa   ; contra los enemigos vivos
	cp 00ah		;55fd
	jr nc,L_5626		;55ff
	sub 002h		;5601
	cp 008h		;5603
	jr nc,L_560D		;5605
	call cerca		;5607   ; CY si los objetos IX e IY estan a menos de 12 pixeles
	jp c,enemigo_muerto		;560a   ; -> El enemigo muere: sus puntos (0x8282) y la vida extra cada 8
L_560D:
	ld de,00010h		;560d
	add iy,de		;5610
	djnz L_55FA		;5612
	ld iy,0c16bh		;5614   ; y contra la bala
	ld a,(iy+000h)		;5618
	or a			;561b
	ret z			;561c
	call cerca		;561d   ; CY si los objetos IX e IY estan a menos de 12 pixeles
	ret nc			;5620
	ld (iy+000h),000h		;5621
	ret			;5625
L_5626:
	call cerca		;5626   ; el enemigo queda atrapado
	jr nc,L_560D		;5629
	ld a,(0c004h)		;562b   ; 0xC004: Wiz: el estado (bit 0 el sentido; 2 de pie, 4 salto, 6 caida, 8 muerte)
	and 001h		;562e
	or 010h		;5630
	ld (iy+000h),a		;5632
	xor a			;5635
	ld (0c0efh),a		;5636   ; 0xC0EF: un enemigo atrapado va con Wiz
	jp puntos_del_enemigo		;5639   ; -> Los puntos del enemigo IY (0x8282), su sonido y la cuenta para la vida extra
L_563C:
	ld iy,0c0fbh		;563c   ; contra el enemigo grande
	ld a,(iy+000h)		;5640
	dec a			;5643
	cp 004h		;5644
	ret nc			;5646
	call cerca_grande_iy		;5647   ; CY si IX toca al enemigo grande (sin sumar 16 a la Y de IX)
	ret nc			;564a
	ld (iy+000h),005h		;564b   ; lo mata: 200 puntos
	ld hl,08c15h		;564f
	call suena		;5652   ; Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
	ld de,00000h		;5655
	ld bc,00002h		;5658
	jp suma_puntos		;565b   ; -> Suma los puntos de C, B, D, E (cifras) y da vida extra en cada tramo
L_565E:
	ld iy,0c11dh		;565e   ; 0xC11D: la bola del jefe
	call cerca		;5662   ; CY si los objetos IX e IY estan a menos de 12 pixeles
	ret nc			;5665
	ld (iy+000h),000h		;5666
	ret			;566a
coge_premio:		; Wiz toca el premio: los puntos y lo que hace (0xC0E9)
	ld ix,0c004h		;566b   ; 0xC004: Wiz: el estado (bit 0 el sentido; 2 de pie, 4 salto, 6 caida, 8 muerte)
	ld a,(0c0e5h)		;566f   ; el premio en pantalla
	and a			;5672   ; en pantalla
	ret z			;5673
	ld hl,(0c0e6h)		;5674   ; 0xC0E6: el premio: la Y
	ld a,(ix+001h)		;5677   ; a menos de 12 pixeles de Wiz
	sub l			;567a   ; la Y a menos de 12 (Wiz es de 32 de alto)
	add a,01ch		;567b
	cp 018h		;567d
	ret nc			;567f
	ld a,(ix+002h)		;5680   ; la X a menos de 12
	sub h			;5683
	add a,00ch		;5684
	cp 018h		;5686
	ret nc			;5688
	ld hl,08cf5h		;5689   ; el sonido del premio
	call suena		;568c   ; Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
	ld a,(0c0e9h)		;568f   ; los puntos del premio
	call puntos_del_premio		;5692   ; Los puntos del premio A (tabla 0x7D49)
	xor a			;5695   ; quitado
	ld (0c0e5h),a		;5696   ; 0xC0E5: el premio en pantalla
	ld a,(0c0e9h)		;5699   ; 0-2: solo puntos; 3: el paso lento; 4: el TIME de nuevo; 5: un objeto de cada; 6: el TIME a 4 veces; 7: sin salto
	cp 000h		;569c   ; 0, 1, 2: solo puntos
	jr z,L_56BC		;569e
	cp 001h		;56a0
	jr z,L_56BC		;56a2
	cp 002h		;56a4
	jr z,L_56BC		;56a6
	cp 003h		;56a8   ; 3
	jr z,L_56BD		;56aa
	cp 004h		;56ac   ; 4
	jr z,L_56C3		;56ae
	cp 005h		;56b0   ; 5
	jr z,todos_los_objetos		;56b2   ; -> Un objeto mas de cada uno de los 8 primeros
	cp 006h		;56b4   ; 6
	jr z,L_56D0		;56b6
	cp 007h		;56b8   ; 7
	jr z,L_56D6		;56ba
L_56BC:
	ret			;56bc
L_56BD:
	ld a,001h		;56bd
	ld (0c083h),a		;56bf   ; 0xC083: el paso de Wiz (0xFF cada cuadro; 1 uno si y otro no)
	ret			;56c2
L_56C3:
	jp pon_tiempo		;56c3   ; -> El TIME de salida (0x8646)
todos_los_objetos:		; Un objeto mas de cada uno de los 8 primeros
	ld hl,0c08fh		;56c6   ; los 8 primeros objetos + 1
	ld b,008h		;56c9
L_56CB:
	inc (hl)			;56cb   ; uno mas
	inc hl			;56cc
	djnz L_56CB		;56cd   ; los 8
	ret			;56cf
L_56D0:
	ld a,0ffh		;56d0
	ld (0c150h),a		;56d2   ; 0xC150: el TIME a 4 veces (premio 6)
	ret			;56d5
L_56D6:
	ld a,0ffh		;56d6
	ld (0c14fh),a		;56d8   ; 0xC14F: sin salto (bala de tipo 2 o premio 7)
	ret			;56db
puntos_del_premio:		; Los puntos del premio A (tabla 0x7D49)
	push hl			;56dc   ; 0x7D49: los puntos de cada premio (millares y centenas)
	add a,a			;56dd   ; 2 bytes por premio
	ld l,a			;56de
	ld h,000h		;56df
	ld bc,07d49h		;56e1
	add hl,bc			;56e4
	ld c,(hl)			;56e5   ; C: los millares (0xC065)
	inc hl			;56e6
	ld d,(hl)			;56e7   ; D: las centenas (0xC064)
	ld e,000h		;56e8
	ld b,e			;56ea
	call suma_puntos		;56eb   ; Suma los puntos de C, B, D, E (cifras) y da vida extra en cada tramo
	pop hl			;56ee
	ret			;56ef
choca_objeto_que_cruza:		; Wiz con el objeto que cruza: lo empuja
	ld a,(0c0ffh)		;56f0   ; el objeto que cruza en pantalla
	and a			;56f3   ; en marcha
	ret z			;56f4
	ld ix,0c004h		;56f5   ; 0xC004: Wiz: el estado (bit 0 el sentido; 2 de pie, 4 salto, 6 caida, 8 muerte)
	ld a,(ix+000h)		;56f9   ; Wiz vivo
	and 006h		;56fc
	ret z			;56fe
	ld iy,0c101h		;56ff   ; Wiz a menos de 12 pixeles
	ld a,(ix+001h)		;5703   ; la Y a menos de 12 (con 16 de alto mas)
	sub (iy+001h)		;5706
	add a,01ch		;5709
	cp 018h		;570b
	ret nc			;570d
	ld a,(ix+002h)		;570e   ; la X, 16 pixeles a la derecha
	sub (iy+002h)		;5711
	sub 010h		;5714
	add a,00ch		;5716
	cp 018h		;5718
	ret nc			;571a
	ld a,(ix+000h)		;571b   ; Wiz cae
	and 001h		;571e
	or 006h		;5720   ; cae
	ld (ix+000h),a		;5722
	ld a,008h		;5725   ; y espera 8 cuadros
	ld (0c157h),a		;5727   ; 0xC157: la espera de la caida
	ret			;572a
coge_vida_extra:		; Wiz coge la vida extra que cae
	ld iy,0c14ch		;572b   ; la vida extra
	ld a,(iy+000h)		;572f
	or a			;5732
	ret z			;5733
	ld ix,0c004h		;5734   ; 0xC004: Wiz: el estado (bit 0 el sentido; 2 de pie, 4 salto, 6 caida, 8 muerte)
	ld a,(ix+000h)		;5738
	and 006h		;573b
	ret z			;573d
	call cerca_wiz		;573e   ; CY si estan cerca, con la Y de IX 16 mas abajo
	ret nc			;5741
	ld (iy+000h),000h		;5742   ; una vida mas
	inc (ix+008h)		;5746
	jp pinta_vidas_ya		;5749   ; -> Pide repintar las vidas (0xC159 = 1)
coge_cofre:		; Wiz toca el cofre abierto: el objeto que tenga
	ld iy,0c61fh		;574c   ; el cofre abierto
	ld a,(iy+000h)		;5750   ; abierto
	or a			;5753
	ret z			;5754
	ld ix,0c004h		;5755   ; 0xC004: Wiz: el estado (bit 0 el sentido; 2 de pie, 4 salto, 6 caida, 8 muerte)
	ld h,(ix+001h)		;5759   ; solo en las filas de arriba (Y < 0x5A)
	cp 05ah		;575c   ; Wiz arriba
	ret nc			;575e
	ld a,(ix+000h)		;575f   ; Wiz de pie o saltando
	sub 002h		;5762
	cp 006h		;5764
	ret nc			;5766
	ld l,(ix+002h)		;5767
	call pixel_a_casilla		;576a   ; la casilla bajo Wiz: el cofre abierto (0xE4 en adelante, 0xBB, 0xDC o 0xD4)
	inc h			;576d   ; 2 filas mas abajo: los pies
	inc h			;576e
	call casilla		;576f   ; A = la casilla del mapa en (L fila, H columna)
	cp 0e4h		;5772
	jr nc,L_5781		;5774
	cp 0bbh		;5776
	jr z,L_5781		;5778
	cp 0dch		;577a
	jr z,L_5781		;577c
	cp 0d4h		;577e
	ret nz			;5780
L_5781:
	call cierra_cofre		;5781   ; el cofre se cierra y da su objeto (iy+7)
	ld c,(iy+007h)		;5784   ; el objeto del cofre
	ld b,000h		;5787
	ld hl,0c08fh		;5789   ; 0xC08F: los 10 objetos (cuantos de cada)
	add hl,bc			;578c
	inc (hl)			;578d   ; uno mas en el marcador
	ld (iy+000h),000h		;578e   ; el cofre cerrado
	ld a,(iy+007h)		;5792   ; las llaves se cuentan tambien por zonas
	cp 008h		;5795   ; el objeto 8
	jr nz,L_57BD		;5797
	ld hl,0c07ah		;5799   ; 0xC07A: las llaves de la zona 1
	ld a,(0c069h)		;579c   ; 0xC069: la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)
	dec a			;579f   ; por zonas: 0xC07A, 0xC07B, 0xC07C
	jr z,L_57A7		;57a0
	inc hl			;57a2
	dec a			;57a3
	jr z,L_57A7		;57a4
	inc hl			;57a6
L_57A7:
	inc (hl)			;57a7
pinta_objeto8:		; El dibujo del objeto 8 segun las llaves que haya: una, dos o tres (0xBAD6)
	ld a,(0c097h)		;57a8   ; el dibujo del objeto 8 segun las llaves (32 bytes de 0xBAD6 por cada una)
	ld bc,00020h		;57ab
	ld hl,0bad6h		;57ae
L_57B1:
	dec a			;57b1   ; 32 bytes por dibujo
	jr z,L_57B7		;57b2
	add hl,bc			;57b4
	jr L_57B1		;57b5
L_57B7:
	ld de,016a0h		;57b7   ; en los patrones del marcador
	call 0005ch		;57ba   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM: BC bytes de HL a 0x16A0 (patrones, tercio 3 caracter 0xD4)
L_57BD:
	jp mapa_cambiado		;57bd   ; -> Pide repintar el mapa de la pantalla (0xC0E1 = 1)
cierra_cofre:		; Quita el cofre y devuelve lo que habia debajo
	xor a			;57c0   ; nada en el cofre
	ld (0c61fh),a		;57c1   ; 0xC61F: el cofre que se abre (8 bytes)
	ld (0c0d8h),a		;57c4   ; 0xC0D8: el cofre en pantalla
	ld d,(iy+002h)		;57c7
	ld e,(iy+001h)		;57ca
	call direccion_mapa		;57cd   ; la casilla del cofre
	push de			;57d0
	pop ix		;57d1
	ld a,(ix+000h)		;57d3   ; encaja en la esquina de arriba a la izquierda
	cp 0bbh		;57d6
	jr nc,L_57DE		;57d8
	inc ix		;57da
	jr L_57E7		;57dc
L_57DE:
	ld a,(ix+001h)		;57de   ; la de la derecha, del cofre
	cp 0bbh		;57e1
	jr nc,L_57E7		;57e3
	dec ix		;57e5   ; una columna a la izquierda
L_57E7:
	ld a,(iy+003h)		;57e7   ; devuelve las 4 casillas
	ld (ix+000h),a		;57ea
	ld a,(iy+004h)		;57ed
	ld (ix+001h),a		;57f0
	ld a,(iy+005h)		;57f3
	ld (ix+020h),a		;57f6
	ld a,(iy+006h)		;57f9
	ld (ix+021h),a		;57fc
	ret			;57ff
movimientos_cuadro:		; Los choques del disparo con el mapa, el cofre y los enemigos
	call wiz_toca_jefe		;5800   ; Wiz invencible toca al jefe
	ld ix,0c165h		;5803   ; el disparo en marcha
	ld a,(ix+000h)		;5807
	and a			;580a
	ret z			;580b
	call disparo_contra_mapa		;580c   ; contra el mapa
	call abre_cofre		;580f   ; contra el cofre
	ld a,(0c0fah)		;5812   ; contra el enemigo grande
	and a			;5815
	jp nz,L_5856		;5816
	ld iy,0c013h		;5819   ; 0xC013: los 4 enemigos (16 bytes cada uno)
	ld b,004h		;581d
L_581F:
	ld a,(iy+000h)		;581f   ; contra los enemigos vivos
	sub 002h		;5822
	cp 008h		;5824
	jr nc,L_582E		;5826
	call cerca		;5828   ; CY si los objetos IX e IY estan a menos de 12 pixeles
	jp c,disparo_toca_enemigo		;582b   ; -> El disparo da a un enemigo: los golpes que aguanta (0x8292)
L_582E:
	ld de,00010h		;582e
	add iy,de		;5831
	djnz L_581F		;5833
	ld iy,0c16bh		;5835   ; contra la bala enemiga
	ld a,(iy+000h)		;5839
	and a			;583c
	ret z			;583d
	call cerca		;583e   ; CY si los objetos IX e IY estan a menos de 12 pixeles
	ret nc			;5841
	ld a,(ix+005h)		;5842   ; el disparo normal se gasta y la bala de premio se queda
	or a			;5845
	jr nz,L_5851		;5846
	ld (ix+000h),000h		;5848
	ld a,(iy+004h)		;584c
	and a			;584f
	ret nz			;5850
L_5851:
	ld (iy+000h),000h		;5851
	ret			;5855
L_5856:
	ld iy,0c0fbh		;5856   ; 0xC0FB: el enemigo grande: el estado
	ld a,(iy+000h)		;585a
	dec a			;585d
	cp 004h		;585e
	ret nc			;5860
	call cerca_grande_iy		;5861   ; CY si IX toca al enemigo grande (sin sumar 16 a la Y de IX)
	ret nc			;5864
	ld a,(ix+005h)		;5865   ; el disparo normal le hace un golpe
	and a			;5868
	jr z,L_587E		;5869
L_586B:
	ld (iy+000h),005h		;586b
	ld hl,08c15h		;586f
	call suena		;5872   ; Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
	ld de,00000h		;5875
	ld bc,00002h		;5878
	jp suma_puntos		;587b   ; -> Suma los puntos de C, B, D, E (cifras) y da vida extra en cada tramo
L_587E:
	ld (ix+000h),000h		;587e   ; 8 golpes y muere (0x8C15); si no, el sonido del golpe (0x8CF5)
	ld a,(0c088h)		;5882   ; 0xC088: los golpes al enemigo grande
	inc a			;5885
	ld (0c088h),a		;5886   ; 0xC088: los golpes al enemigo grande
	cp 008h		;5889
	jr nc,L_586B		;588b
	ld hl,08cf5h		;588d
	jp suena		;5890   ; -> Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
cerca:		; CY si los objetos IX e IY estan a menos de 12 pixeles
	ld a,(ix+001h)		;5893
L_5896:
	sub (iy+001h)		;5896   ; la Y a menos de 12
	add a,00ch		;5899
	cp 018h		;589b
	ret nc			;589d
L_589E:
	ld a,(ix+002h)		;589e   ; la X a menos de 12
	sub (iy+002h)		;58a1
	add a,00ch		;58a4
	cp 018h		;58a6
	ret			;58a8
cerca_wiz:		; CY si estan cerca, con la Y de IX 16 mas abajo
	ld a,(ix+001h)		;58a9   ; Wiz es de 32 de alto: su Y + 16
	add a,010h		;58ac
	jr L_5896		;58ae
cerca_grande:		; CY si IX toca al enemigo grande (32 de alto)
	ld a,(ix+001h)		;58b0   ; IX con 16 mas
	add a,010h		;58b3
	jr L_58BA		;58b5
cerca_grande_iy:		; CY si IX toca al enemigo grande (sin sumar 16 a la Y de IX)
	ld a,(ix+001h)		;58b7
L_58BA:
	sub (iy+001h)		;58ba   ; la Y a menos de 16 (el enemigo grande es de dos sprites)
	add a,008h		;58bd
	cp 020h		;58bf
	ret nc			;58c1
	jr L_589E		;58c2
disparo_contra_mapa:		; El disparo rompe o se para en las casillas
	ld a,(0c069h)		;58c4   ; en las zonas 1-3 siempre; en las otras, solo con el bloque de la columna
	dec a			;58c7
	cp 003h		;58c8
	jr c,L_58D1		;58ca
	ld a,(0c0d6h)		;58cc   ; 0xC0D6: el bloque de la columna en marcha
	and a			;58cf
	ret z			;58d0
L_58D1:
	ld h,(ix+001h)		;58d1
	ld l,(ix+002h)		;58d4
	call pixel_a_casilla		;58d7   ; H = Y, L = X en pixeles -> fila y columna del mapa
	ld a,(ix+003h)		;58da   ; el disparo de tipo 9 o mas mira una columna mas a la izquierda
	cp 009h		;58dd
	jr c,L_58E2		;58df
	dec l			;58e1
L_58E2:
	inc l			;58e2
	ld b,000h		;58e3
	call disparo_en_casilla		;58e5   ; la casilla y la de debajo
	inc h			;58e8
	call disparo_en_casilla		;58e9   ; Lo que hace el disparo en una casilla
	ld a,b			;58ec   ; si dio en algo, repinta el mapa; el disparo normal se gasta
	and a			;58ed
	ret z			;58ee
	call mapa_cambiado		;58ef   ; Pide repintar el mapa de la pantalla (0xC0E1 = 1)
	ld a,(ix+005h)		;58f2
	and a			;58f5
	ret nz			;58f6
	ld (ix+000h),000h		;58f7
	ret			;58fb
disparo_en_casilla:		; Lo que hace el disparo en una casilla
	call casilla		;58fc   ; 0xC2 la plataforma; 0xC0 y 0xC1 bloques que se rompen
	cp 0c2h		;58ff
	call z,arranca_plataforma		;5901   ; El disparo en la casilla 0xC2 pone en marcha la plataforma
	cp 0c0h		;5904
	call z,rompe_bloque		;5906   ; El disparo golpea un bloque: a los 3 golpes, la casilla de debajo
	cp 0c1h		;5909
	call z,rompe_bloque		;590b   ; El disparo golpea un bloque: a los 3 golpes, la casilla de debajo
	ld d,a			;590e   ; 0xA0-0xA5 y 0xC2-0xC6 y 0xBF paran el disparo
	sub 0a0h		;590f
	cp 006h		;5911
	call c,para_disparo		;5913   ; Quita el disparo (salvo el de tipo 5)
	ld a,d			;5916
	sub 0c2h		;5917
	cp 005h		;5919
	ld d,a			;591b
	call c,para_disparo		;591c   ; Quita el disparo (salvo el de tipo 5)
	ld a,d			;591f
	cp 0bfh		;5920
	call z,para_disparo		;5922   ; Quita el disparo (salvo el de tipo 5)
	ld a,d			;5925   ; 0x02 tambien se rompe
	dec a			;5926
	dec a			;5927
	call z,rompe_bloque		;5928   ; El disparo golpea un bloque: a los 3 golpes, la casilla de debajo
	ret			;592b
para_disparo:		; Quita el disparo (salvo el de tipo 5)
	ld a,(0c16ah)		;592c   ; el disparo de tipo 5 atraviesa
	cp 005h		;592f
	ret z			;5931
	xor a			;5932
	ld (0c165h),a		;5933   ; 0xC165: el disparo: el estado
	ret			;5936
arranca_plataforma:		; El disparo en la casilla 0xC2 pone en marcha la plataforma
	ld d,a			;5937
	ld a,(0c06dh)		;5938   ; la plataforma quieta (1) se pone en marcha (2)
	dec a			;593b
	ld a,d			;593c
	ret nz			;593d
	ld a,002h		;593e
	ld (0c06dh),a		;5940   ; 0xC06D: la plataforma de la sala (5 bytes)
	ld a,d			;5943
	ret			;5944
rompe_bloque:		; El disparo golpea un bloque: a los 3 golpes, la casilla de debajo
	push af			;5945
	push hl			;5946
	push bc			;5947
	push hl			;5948
	ld d,a			;5949
	ld a,(0c069h)		;594a   ; en las salas: 4 golpes y la casilla 0x40 (vacia)
	cp 002h		;594d
	jr nz,L_5964		;594f
	ld a,(0c14ah)		;5951   ; 0xC14A: los bloques rotos en la sala
	inc a			;5954
	ld (0c14ah),a		;5955   ; 0xC14A: los bloques rotos en la sala
	cp 004h		;5958
	jr c,L_59B1		;595a
	xor a			;595c
	ld (0c14ah),a		;595d   ; 0xC14A: los bloques rotos en la sala
	ld a,040h		;5960
	jr L_59A2		;5962
L_5964:
	ld a,d			;5964   ; 0xC1: el bloque del premio
	cp 0c1h		;5965
	call z,suelta_premio		;5967   ; El bloque roto suelta el premio
	ld a,(0c5c7h)		;596a   ; la casilla dentro del bloque de 5x5 (0xC5C7, 0xC5C8)
	sub h			;596d
	neg		;596e
	ld c,a			;5970
	ld a,l			;5971
	ld d,a			;5972
	ld a,(0c5c8h)		;5973   ; 0xC5C8: el bloque: la columna
	sub d			;5976
	neg		;5977
	ld de,00005h		;5979   ; fila x 5 + columna
	ld b,008h		;597c
	ld h,a			;597e
	ld l,d			;597f
L_5980:
	add hl,hl			;5980   ; HL x 2; con acarreo, + 5: H x 5 en 8 vueltas
	jr nc,L_5984		;5981
	add hl,de			;5983
L_5984:
	djnz L_5980		;5984
	ld a,(ix+005h)		;5986   ; el disparo normal: 3 golpes por casilla (0xC5F1)
	or a			;5989
	jr nz,L_599C		;598a
	push hl			;598c
	ld de,0c5f1h		;598d   ; 0xC5F1: los golpes de cada bloque
	add hl,de			;5990
	ld b,000h		;5991
	add hl,bc			;5993
	ld a,(hl)			;5994
	inc a			;5995
	ld (hl),a			;5996
	cp 003h		;5997
	pop hl			;5999
	jr c,L_59B1		;599a
L_599C:
	ld de,0c5c9h		;599c   ; lo que hay debajo: la copia del bloque (0xC5C9)
	add hl,de			;599f
	add hl,bc			;59a0
	ld a,(hl)			;59a1
L_59A2:
	pop hl			;59a2   ; las coordenadas guardadas
	pop bc			;59a3
	ld d,l			;59a4   ; D = la columna, E = la fila
	ld e,h			;59a5
	push af			;59a6   ; la casilla en el mapa
	call direccion_mapa		;59a7   ; la casilla nueva en el mapa
	pop af			;59aa
	ex de,hl			;59ab
	ld (hl),a			;59ac   ; la casilla nueva
	inc b			;59ad   ; B <> 0: dio en algo
	pop hl			;59ae
	pop af			;59af
	ret			;59b0
L_59B1:
	pop hl			;59b1   ; sin cambiar nada
	pop bc			;59b2
	pop hl			;59b3
	pop af			;59b4
	inc b			;59b5   ; B <> 0: dio en algo
	ret			;59b6
suelta_premio:		; El bloque roto suelta el premio
	ld a,(0c0e5h)		;59b7   ; solo un premio por bloque
	and a			;59ba
	ret nz			;59bb
	ld a,(0c0d7h)		;59bc   ; 0xC0D7: el bloque cae hacia arriba
	and a			;59bf
	ret nz			;59c0
	push hl			;59c1
	ld a,h			;59c2
	ld h,l			;59c3
	ld l,a			;59c4
	call casilla_a_pixel		;59c5   ; la casilla en pixeles
	ld (0c0e6h),hl		;59c8   ; 0xC0E6: el premio: la Y
	ld a,0ffh		;59cb
	ld (0c0e5h),a		;59cd   ; 0xC0E5: el premio en pantalla
	ld (0c0d7h),a		;59d0   ; 0xC0D7: el bloque cae hacia arriba
	ld hl,(0c08ah)		;59d3   ; el bit 5 del byte del tramo: el premio ya salio
	set 5,(hl)		;59d6
	pop hl			;59d8
	ret			;59d9
casilla_del_disparo:		; A = la casilla bajo el disparo
	ld h,(ix+001h)		;59da
	ld l,(ix+002h)		;59dd
	call pixel_a_casilla		;59e0   ; H = Y, L = X en pixeles -> fila y columna del mapa
	call casilla		;59e3   ; A = la casilla del mapa en (L fila, H columna)
	ret			;59e6
abre_cofre:		; El disparo en el cofre: se abre y muestra su objeto (tabla 0x82B1)
	ld a,(0c0d8h)		;59e7   ; el cofre en pantalla
	and a			;59ea
	ret z			;59eb
	call casilla_del_disparo		;59ec   ; la casilla bajo el disparo: una de las 4 del cofre (0xE0-0xE3)
	cp 0e0h		;59ef
	jr z,L_5A06		;59f1
	cp 0e1h		;59f3
	jr nz,L_59FA		;59f5
	dec l			;59f7
	jr L_5A06		;59f8
L_59FA:
	cp 0e2h		;59fa   ; 0xE2: abajo a la izquierda
	jr nz,L_5A01		;59fc
	dec h			;59fe
	jr L_5A06		;59ff
L_5A01:
	cp 0e3h		;5a01   ; 0xE3: abajo a la derecha
	ret nz			;5a03
	dec h			;5a04
	dec l			;5a05
L_5A06:
	ld d,l			;5a06   ; la casilla de arriba a la izquierda
	ld e,h			;5a07
	call direccion_mapa		;5a08   ; DE = 0xC179 + E x 32 + D (el mapa en RAM)
	ex de,hl			;5a0b
	push hl			;5a0c   ; IY = la casilla del cofre
	pop iy		;5a0d
	ld hl,0c61bh		;5a0f   ; devuelve lo que habia debajo
	ld a,(hl)			;5a12   ; las 4 casillas de debajo
	ld (iy+000h),a		;5a13
	inc hl			;5a16
	ld a,(hl)			;5a17
	ld (iy+001h),a		;5a18
	inc hl			;5a1b
	ld a,(hl)			;5a1c
	ld (iy+020h),a		;5a1d
	inc hl			;5a20
	ld a,(hl)			;5a21
	ld (iy+021h),a		;5a22
	call mapa_cambiado		;5a25   ; Pide repintar el mapa de la pantalla (0xC0E1 = 1)
	ld a,(ix+005h)		;5a28   ; el disparo normal se gasta
	or a			;5a2b
	jr nz,L_5A32		;5a2c
	ld (ix+000h),000h		;5a2e
L_5A32:
	ld iy,0c61fh		;5a32   ; el cofre abierto: un objeto
	ld (iy+000h),001h		;5a36
	ld de,(0c619h)		;5a3a   ; 0xC619: el cofre: la casilla
	ld a,(0c069h)		;5a3e   ; dos casillas mas arriba (en las salas, una)
	cp 002h		;5a41
	jr nz,L_5A50		;5a43
	ld a,(0c06ah)		;5a45   ; 0xC06A: la sala
	cp 009h		;5a48
	jr z,L_5A50		;5a4a
	ld a,0feh		;5a4c
	jr L_5A52		;5a4e
L_5A50:
	ld a,0fch		;5a50
L_5A52:
	add a,e			;5a52   ; mas arriba
	ld e,a			;5a53
	ld (iy+001h),e		;5a54   ; la casilla del objeto
	ld (iy+002h),d		;5a57
	call direccion_mapa		;5a5a   ; DE = 0xC179 + E x 32 + D (el mapa en RAM)
	push de			;5a5d   ; IX = la casilla del objeto
	pop ix		;5a5e
	ld a,(0c069h)		;5a60   ; el objeto: en la zona 0, el del byte del tramo (bits 0-2)
	and a			;5a63   ; la zona 0
	jr z,L_5A7A		;5a64
	cp 002h		;5a66   ; las salas
	jr z,L_5A6E		;5a68
	ld a,008h		;5a6a   ; en las zonas 1, 3 y 4, el 8; en las salas, el 9 (el 8 en la sala 9)
	jr L_5A7F		;5a6c
L_5A6E:
	ld a,(0c06ah)		;5a6e   ; 0xC06A: la sala
	cp 009h		;5a71
	ld a,009h		;5a73
	jr nz,L_5A7F		;5a75
	dec a			;5a77
	jr L_5A7F		;5a78
L_5A7A:
	ld a,(0c3e7h)		;5a7a   ; 0xC3E7: el TIME, la segunda cifra
	and 007h		;5a7d
L_5A7F:
	ld (iy+007h),a		;5a7f
	ld hl,082b1h		;5a82   ; 0x82B1: los dibujos de cada objeto (6 bytes: 4 casillas)
	ld de,00006h		;5a85
L_5A88:
	or a			;5a88   ; 6 bytes por objeto
	jr z,L_5A8F		;5a89
	add hl,de			;5a8b
	dec a			;5a8c
	jr L_5A88		;5a8d
L_5A8F:
	ld a,(ix+000h)		;5a8f   ; guarda lo que hay debajo y pone el objeto
	ld (iy+003h),a		;5a92
	ld a,(hl)			;5a95   ; la casilla 1
	ld (ix+000h),a		;5a96
	ld a,(ix+001h)		;5a99
	ld (iy+004h),a		;5a9c
	inc hl			;5a9f
	ld a,(hl)			;5aa0   ; la 2
	ld (ix+001h),a		;5aa1
	ld a,(ix+020h)		;5aa4
	ld (iy+005h),a		;5aa7
	inc hl			;5aaa
	ld a,(hl)			;5aab   ; la 3
	ld (ix+020h),a		;5aac
	ld a,(ix+021h)		;5aaf
	ld (iy+006h),a		;5ab2
	inc hl			;5ab5
	ld a,(hl)			;5ab6   ; la 4
	ld (ix+021h),a		;5ab7
	ld a,(0c069h)		;5aba   ; 0xC069: la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)
	cp 002h		;5abd   ; en las salas
	ret nz			;5abf
	ld hl,0c4aeh		;5ac0   ; en las salas, el cofre queda cogido (0xC4AE)
	ld a,(0c06ah)		;5ac3   ; 0xC06A: la sala
	ld c,a			;5ac6   ; sala x 3
	rlca			;5ac7
	add a,c			;5ac8
	ld c,a			;5ac9
	ld b,000h		;5aca
	add hl,bc			;5acc
	xor a			;5acd
	ld (hl),a			;5ace   ; el cofre de la sala ya cogido
	ret			;5acf
wiz_toca_enemigo:		; Wiz toca un enemigo: lo atrapa (tipo 4) o muere
	ld a,(0c113h)		;5ad0   ; invencible: el enemigo muere
	and a			;5ad3
	jr nz,enemigo_muerto		;5ad4   ; -> El enemigo muere: sus puntos (0x8282) y la vida extra cada 8
	ld a,(iy+003h)		;5ad6   ; el enemigo de tipo 4 se queda con Wiz
	cp 004h		;5ad9
	jp nz,L_5AF0		;5adb
	ld a,(0c0efh)		;5ade   ; 0xC0EF: un enemigo atrapado va con Wiz
	and a			;5ae1
	jr nz,L_5AF0		;5ae2
	ld a,001h		;5ae4
	ld (0c0efh),a		;5ae6   ; 0xC0EF: un enemigo atrapado va con Wiz
	ld (iy+000h),00ah		;5ae9
	jp un_enemigo_menos		;5aed   ; -> Resta uno de los enemigos de su lado (0xC0E2)
L_5AF0:
	ld a,(0c113h)		;5af0   ; 0xC113: el objeto 5 en marcha (invencible)
	and a			;5af3
	jp nz,quita_objeto_iy		;5af4   ; -> El objeto de IY quitado (estado 0)
mata_wiz:		; Wiz muere: estado 8 y el sonido que baja (0x8E1F)
	ld ix,0c004h		;5af7   ; Wiz muere: estado 8 y 0x18 cuadros quieto
	ld (ix+005h),018h		;5afb
	ld (ix+000h),008h		;5aff
	ld (ix+003h),000h		;5b03
	ld (ix+006h),000h		;5b07
	ld (ix+007h),000h		;5b0b
	xor a			;5b0f   ; se acaban los efectos
	ld (0c0efh),a		;5b10   ; 0xC0EF: un enemigo atrapado va con Wiz
	ld (0c113h),a		;5b13   ; 0xC113: el objeto 5 en marcha (invencible)
	ld (0c105h),a		;5b16   ; 0xC105: el objeto 5: el estado
	ld hl,08e1fh		;5b19   ; el sonido que baja (0x8E1F, 9 cuadros)
	jp suena		;5b1c   ; -> Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
disparo_toca_enemigo:		; El disparo da a un enemigo: los golpes que aguanta (0x8292)
	ld a,(ix+005h)		;5b1f   ; el disparo normal se gasta
	or a			;5b22
	jr nz,enemigo_muerto		;5b23   ; -> El enemigo muere: sus puntos (0x8282) y la vida extra cada 8
	ld (ix+000h),000h		;5b25
	inc (iy+00fh)		;5b29   ; un golpe mas; los que aguanta cada tipo (0x8292)
	ld a,(iy+00fh)		;5b2c
	ld b,000h		;5b2f
	ld c,(iy+003h)		;5b31
	ld hl,08292h		;5b34
	add hl,bc			;5b37
	sub (hl)			;5b38
	jr nc,enemigo_muerto		;5b39   ; -> El enemigo muere: sus puntos (0x8282) y la vida extra cada 8
	ld hl,08cf5h		;5b3b   ; aun vivo: el sonido del golpe
	jp suena		;5b3e   ; -> Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
enemigo_muerto:		; El enemigo muere: sus puntos (0x8282) y la vida extra cada 8
	ld (iy+000h),001h		;5b41   ; el enemigo muere: estado 1 y 8 cuadros
	ld (iy+006h),008h		;5b45
	ld a,(iy+003h)		;5b49
	cp 006h		;5b4c   ; se resta de su lado
	call c,un_enemigo_menos		;5b4e   ; Resta uno de los enemigos de su lado (0xC0E2)
puntos_del_enemigo:		; Los puntos del enemigo IY (0x8282), su sonido y la cuenta para la vida extra
	ld ix,08282h		;5b51   ; 0x8282: los puntos de cada tipo (2 cifras)
	ld b,000h		;5b55
	ld c,(iy+003h)		;5b57   ; el tipo
	sla c		;5b5a   ; x 2
	add ix,bc		;5b5c
	ld d,(ix+000h)		;5b5e   ; D: las centenas (0xC064)
	ld e,(ix+001h)		;5b61   ; E: las decenas (0xC063; la pantalla pone el 0 de las unidades)
	push de			;5b64
	ld hl,08c15h		;5b65   ; el sonido de enemigo muerto
	call suena		;5b68   ; Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
	pop de			;5b6b
	ld bc,00000h		;5b6c   ; las demas cifras a 0
	call suma_puntos		;5b6f   ; Suma los puntos de C, B, D, E (cifras) y da vida extra en cada tramo
	ld a,(0c14bh)		;5b72   ; cada 8 enemigos, la vida extra (si no hay ya una)
	inc a			;5b75   ; un enemigo mas
	ld (0c14bh),a		;5b76   ; 0xC14B: los enemigos muertos (de 8 en 8 sale la vida)
	and 007h		;5b79   ; cada 8
	ret nz			;5b7b
	ld a,(0c064h)		;5b7c   ; solo con la cifra de las centenas a 0
	and a			;5b7f
	ret nz			;5b80
pide_vida_extra:		; En la zona 0, la vida extra empieza a caer
	ld a,(0c069h)		;5b81   ; 0xC069: la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)
	and a			;5b84
	ret nz			;5b85
L_5B86:
	ld a,(0c14ch)		;5b86   ; 0xC14C: la vida extra que cae
	and a			;5b89
	ret nz			;5b8a
	ld ix,0c14ch		;5b8b   ; 0xC14C: la vida extra que cae
	ld (ix+000h),001h		;5b8f   ; la vida extra sale de la Y 0x18, X 0xE0
	ld (ix+001h),018h		;5b93
	ld (ix+002h),0e0h		;5b97
	ret			;5b9b
disparo_al_jefe:		; El disparo da al jefe: los golpes
	ld a,(0c165h)		;5b9c   ; el disparo en marcha y no en explosion
	and a			;5b9f
	ret z			;5ba0
	cp 002h		;5ba1
	ret z			;5ba3
	ld iy,0c0f3h		;5ba4   ; el jefe vivo (estado 2 o mas)
	ld a,(iy+000h)		;5ba8
	cp 002h		;5bab
	ret c			;5bad
	ld h,(iy+002h)		;5bae
	ld l,(iy+001h)		;5bb1
	call casilla_a_pixel		;5bb4   ; la casilla del jefe en pixeles
	ld ix,0c165h		;5bb7   ; 0xC165: el disparo: el estado
	ld a,(ix+001h)		;5bbb   ; dentro del jefe (32x32)
	sub l			;5bbe
	cp 020h		;5bbf
	ret nc			;5bc1
	ld a,(ix+002h)		;5bc2
	sub h			;5bc5
	cp 020h		;5bc6
	ret nc			;5bc8
	ld (ix+000h),000h		;5bc9
	ld a,(ix+005h)		;5bcd   ; el disparo 0: 1 golpe; el 1: 8; el resto: 10 y explota
	or a			;5bd0
	jr nz,L_5BD7		;5bd1
	ld a,001h		;5bd3
	jr golpe_al_jefe		;5bd5   ; -> Suma A golpes al jefe; con los de la tabla 0x829F, muere
L_5BD7:
	dec a			;5bd7
	jr nz,L_5BDE		;5bd8
	ld a,008h		;5bda
	jr golpe_al_jefe		;5bdc   ; -> Suma A golpes al jefe; con los de la tabla 0x829F, muere
L_5BDE:
	ld a,00ah		;5bde   ; el disparo del objeto 9 explota: 10 golpes
	ld (ix+000h),002h		;5be0
	ld (ix+003h),00ah		;5be4
golpe_al_jefe:		; Suma A golpes al jefe; con los de la tabla 0x829F, muere
	add a,(iy+005h)		;5be8   ; los golpes que aguanta el jefe de cada zona (0x829F)
	ld (iy+005h),a		;5beb
	ld hl,0829fh		;5bee
	ld a,(0c069h)		;5bf1   ; 0xC069: la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)
	ld c,a			;5bf4
	ld b,000h		;5bf5
	add hl,bc			;5bf7
	ld a,(hl)			;5bf8
	sub (iy+005h)		;5bf9
	jr c,L_5C17		;5bfc
	cp 00ah		;5bfe   ; con menos de 10 por aguantar la cara cambia de color
	jr nc,L_5C11		;5c00
	ld a,(0c146h)		;5c02   ; 0xC146: el color de la cara del jefe
	and a			;5c05
	jr nz,L_5C11		;5c06
	call color_del_jefe		;5c08   ; A = el color de la cara del jefe de la zona (tabla 0x8266)
	ld (0c146h),a		;5c0b   ; 0xC146: el color de la cara del jefe
	call colorea_cara_jefe		;5c0e   ; Los colores de la cara del jefe en los tercios 2 y 3 (0xC146)
L_5C11:
	ld hl,08c15h		;5c11
	jp suena		;5c14   ; -> Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
L_5C17:
	ld (iy+000h),001h		;5c17   ; el jefe muere: estado 1
	ld (iy+004h),000h		;5c1b
	xor a			;5c1f
	ld (0c11dh),a		;5c20   ; 0xC11D: la bola del jefe
	ld hl,08c49h		;5c23   ; la musica del jefe vencido
	jp suena		;5c26   ; -> Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
wiz_toca_jefe:		; Wiz invencible toca al jefe: golpe
	ld a,(0c113h)		;5c29   ; invencible
	and a			;5c2c
	ret z			;5c2d
	ld a,(0c069h)		;5c2e   ; solo en las zonas 0 y 1
	cp 002h		;5c31
	ret nc			;5c33
	ld iy,0c0f3h		;5c34   ; 0xC0F3: el jefe: el estado
	ld a,(iy+000h)		;5c38
	cp 002h		;5c3b
	ret c			;5c3d
	ld ix,0c004h		;5c3e   ; 0xC004: Wiz: el estado (bit 0 el sentido; 2 de pie, 4 salto, 6 caida, 8 muerte)
	ld a,(ix+000h)		;5c42
	sub 002h		;5c45
	cp 006h		;5c47
	ret nc			;5c49
	ld h,(iy+002h)		;5c4a
	ld l,(iy+001h)		;5c4d
	call casilla_a_pixel		;5c50   ; (H, L) casilla -> pixeles
	ld a,(ix+001h)		;5c53
	sub l			;5c56
	cp 010h		;5c57
	ret nc			;5c59
	ld a,(ix+002h)		;5c5a
	sub h			;5c5d
	cp 020h		;5c5e
	ret nc			;5c60
	ld a,001h		;5c61   ; un golpe
	jp golpe_al_jefe		;5c63   ; -> Suma A golpes al jefe; con los de la tabla 0x829F, muere
mueve_objeto5:		; El objeto 5 persigue al enemigo mas cercano o a Wiz
	ld ix,0c105h		;5c66   ; 0xC105: el objeto 5: el estado
	ld a,(ix+000h)		;5c6a   ; estados 1-3: persigue; 4: entra; 5: se va
	or a			;5c6d   ; en marcha
	ret z			;5c6e
	cp 004h		;5c6f   ; 1-3
	jr c,L_5C7C		;5c71
	jp z,L_5D2A		;5c73
	cp 005h		;5c76   ; 5
	jp z,L_5D41		;5c78
	ret			;5c7b
L_5C7C:
	ld hl,(0c116h)		;5c7c   ; la cuenta del objeto 5
	dec hl			;5c7f
	ld (0c116h),hl		;5c80   ; 0xC116: la cuenta del objeto 5
	ld a,h			;5c83
	or l			;5c84
	jr nz,L_5C8C		;5c85
	ld (ix+000h),005h		;5c87
	ret			;5c8b
L_5C8C:
	ld a,(0c0fah)		;5c8c   ; 0xC0FA: el enemigo grande en marcha
	and a			;5c8f   ; con el enemigo grande, a por el
	jp nz,L_5CF1		;5c90
	ld a,(0c11dh)		;5c93   ; 0xC11D: la bola del jefe
	and a			;5c96   ; con la bola del jefe, a por ella
	jp nz,L_5CEB		;5c97
	ld iy,0c013h		;5c9a   ; el primer enemigo vivo
	ld a,(ix+000h)		;5c9e
	or a			;5ca1
	ret z			;5ca2
	ld b,004h		;5ca3   ; los 4 enemigos
	ld de,00010h		;5ca5
L_5CA8:
	ld a,(iy+000h)		;5ca8   ; vivo
	sub 002h		;5cab
	cp 00ah		;5cad
	jp c,L_5CFC		;5caf
	add iy,de		;5cb2   ; el siguiente
	djnz L_5CA8		;5cb4
	ld b,000h		;5cb6   ; sin enemigos, se acerca a Wiz un pixel en cada eje
	ld iy,0c004h		;5cb8   ; 0xC004: Wiz: el estado (bit 0 el sentido; 2 de pie, 4 salto, 6 caida, 8 muerte)
	ld a,(iy+001h)		;5cbc   ; la Y de Wiz contra la suya
	sub (ix+001h)		;5cbf
	jr z,L_5CD1		;5cc2
	ld a,001h		;5cc4   ; un pixel hacia Wiz
	jr nc,L_5CCA		;5cc6
	neg		;5cc8
L_5CCA:
	inc b			;5cca   ; un eje mas
	add a,(ix+001h)		;5ccb
	ld (ix+001h),a		;5cce
L_5CD1:
	ld a,(ix+002h)		;5cd1   ; la X
	sub (iy+002h)		;5cd4
	jr z,L_5CE6		;5cd7
	ld a,001h		;5cd9   ; un pixel hacia el
	jr c,L_5CE0		;5cdb
	neg		;5cdd
	inc b			;5cdf
L_5CE0:
	add a,(ix+002h)		;5ce0
	ld (ix+002h),a		;5ce3
L_5CE6:
	inc b			;5ce6   ; el estado: 1 + los ejes en que se movio
	ld (ix+000h),b		;5ce7
	ret			;5cea
L_5CEB:
	ld iy,0c11dh		;5ceb   ; 0xC11D: la bola del jefe
	jr L_5CFC		;5cef
L_5CF1:
	ld iy,0c0fbh		;5cf1   ; 0xC0FB: el enemigo grande: el estado
	ld a,(iy+000h)		;5cf5
	dec a			;5cf8
	cp 004h		;5cf9
	ret nc			;5cfb
L_5CFC:
	ld a,(ix+001h)		;5cfc   ; se acerca al enemigo un pixel en cada eje
	sub (iy+001h)		;5cff
	jr z,L_5D10		;5d02
	ld a,001h		;5d04
	jr c,L_5D0A		;5d06
	neg		;5d08
L_5D0A:
	add a,(ix+001h)		;5d0a
	ld (ix+001h),a		;5d0d
L_5D10:
	ld a,(ix+002h)		;5d10   ; la X
	sub (iy+002h)		;5d13
	ret z			;5d16
	ld b,003h		;5d17   ; el estado: 2 o 3 segun el lado
	ld a,001h		;5d19
	jr c,L_5D20		;5d1b
	dec b			;5d1d
	neg		;5d1e
L_5D20:
	add a,(ix+002h)		;5d20   ; la X nueva
	ld (ix+002h),a		;5d23
	ld (ix+000h),b		;5d26   ; el estado (el sentido)
	ret			;5d29
L_5D2A:
	ld iy,0c004h		;5d2a   ; entra en diagonal hasta la Y 0x8F
	ld a,(ix+001h)		;5d2e
	cp 08fh		;5d31
	jr z,L_5D3C		;5d33
	inc (ix+001h)		;5d35
	inc (ix+002h)		;5d38
	ret			;5d3b
L_5D3C:
	ld (ix+000h),003h		;5d3c
	ret			;5d40
L_5D41:
	ld a,(ix+001h)		;5d41   ; se va en diagonal hacia arriba
	cp 010h		;5d44
	jr c,L_5D56		;5d46
	ld a,(ix+002h)		;5d48
	cp 0e0h		;5d4b
	jr nc,L_5D56		;5d4d
	dec (ix+001h)		;5d4f
	inc (ix+002h)		;5d52
	ret			;5d55
L_5D56:
	ld (ix+000h),000h		;5d56
	ret			;5d5a
mueve_objeto_que_cruza:		; El objeto que cruza avanza 2 pixeles hasta salir
	ld a,(0c0ffh)		;5d5b   ; el objeto que cruza en marcha
	and a			;5d5e
	ret z			;5d5f
	ld ix,0c101h		;5d60   ; 0xC101: el objeto que cruza: el estado
	ld a,(ix+000h)		;5d64
	or a			;5d67
	ret z			;5d68
	ld a,(ix+002h)		;5d69   ; 2 pixeles por cuadro hasta la X 0xD0
	add a,002h		;5d6c
	ld (ix+002h),a		;5d6e
	cp 0d0h		;5d71
	ret c			;5d73
	xor a			;5d74
	ld (0c0ffh),a		;5d75   ; 0xC0FF: el objeto que cruza en marcha
	ld (0c101h),a		;5d78   ; 0xC101: el objeto que cruza: el estado
	ld (0c100h),a		;5d7b   ; 0xC100: el objeto que cruza pedido
	ld a,001h		;5d7e   ; ya cruzo: no vuelve en esta zona
	ld (0c11ch),a		;5d80
	ret			;5d83
pinta_objeto_que_cruza:		; Sus dos sprites en 0x1B10
	ld hl,01b10h		;5d84   ; el sprite 4
	ld ix,0c101h		;5d87   ; 0xC101: el objeto que cruza: el estado
	ld a,(ix+000h)		;5d8b
	or a			;5d8e
	jp z,dos_fuera		;5d8f   ; -> Dos sprites fuera
	ld a,048h		;5d92   ; dibujo 0x48 color 0x0E y, al lado, 0x4C
	ld c,00eh		;5d94
	call pon_sprite		;5d96   ; Escribe un sprite en HL: Y (ix+1), X (ix+2), dibujo B, color C
	ld a,(ix+001h)		;5d99
	call escribe_vram		;5d9c   ; WRTVRM de A en HL y HL + 1
	ld a,(ix+002h)		;5d9f
	add a,00eh		;5da2
	call escribe_vram		;5da4   ; WRTVRM de A en HL y HL + 1
	ld a,04ch		;5da7
	call escribe_vram		;5da9   ; WRTVRM de A en HL y HL + 1
	ld a,00eh		;5dac
	jp escribe_vram		;5dae   ; -> WRTVRM de A en HL y HL + 1
mueve_enemigo_grande:		; El enemigo grande vuela, cambia de sentido al azar y suelta balas
	ld a,(0c0deh)		;5db1   ; uno de cada 4 cuadros
	and 003h		;5db4
	ret nz			;5db6
	ld iy,0c0fbh		;5db7   ; 0xC0FB: el enemigo grande: el estado
	ld a,(iy+000h)		;5dbb
	or a			;5dbe
	ret z			;5dbf
	cp 005h		;5dc0   ; estados 1-4: vuela; 5: cae
	jr c,L_5DC8		;5dc2
	jp z,L_5E88		;5dc4
	ret			;5dc7
L_5DC8:
	ld a,(0c10ah)		;5dc8   ; quieto con la parada
	and a			;5dcb
	ret nz			;5dcc
	ld a,003h		;5dcd   ; 3 pixeles arriba o abajo segun el bit 0
	bit 0,(iy+000h)		;5dcf
	jr z,L_5DD7		;5dd3
	neg		;5dd5
L_5DD7:
	add a,(iy+001h)		;5dd7   ; la Y nueva
	ld (iy+001h),a		;5dda
	ld d,a			;5ddd
	call aleatorio		;5dde   ; al azar (1 de 16) o fuera de la franja 0x10-0x87, cambia de estado (0x827E)
	and 00fh		;5de1   ; 1 de cada 16
	ld a,d			;5de3
	jr z,L_5DEC		;5de4
	sub 010h		;5de6   ; o fuera de 0x10-0x87
	cp 078h		;5de8
	jr c,L_5DFA		;5dea
L_5DEC:
	ld hl,0827eh		;5dec   ; 0x827E: el estado siguiente
	ld b,000h		;5def
	ld c,(iy+000h)		;5df1
	dec c			;5df4   ; el estado - 1 de indice
	add hl,bc			;5df5
	ld a,(hl)			;5df6
	ld (iy+000h),a		;5df7   ; el estado nuevo
L_5DFA:
	ld a,(iy+000h)		;5dfa   ; estados 1-2 hacia la izquierda, 3-4 a la derecha
	cp 003h		;5dfd
	ld a,002h		;5dff
	jr nc,L_5E05		;5e01
	neg		;5e03
L_5E05:
	add a,(iy+002h)		;5e05
	ld (iy+002h),a		;5e08
	cp 0e0h		;5e0b   ; al llegar al borde 0xE0
	jr c,L_5E27		;5e0d
	ld a,(0c069h)		;5e0f   ; 0xC069: la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)
	cp 002h		;5e12
	jr nz,L_5E1D		;5e14   ; en las salas, rebota
	dec (iy+000h)		;5e16
	dec (iy+000h)		;5e19
	ret			;5e1c
L_5E1D:
	ld (iy+000h),000h		;5e1d   ; fuera: se quita y vuelve la musica
	call pon_musica_zona		;5e21   ; La musica de la zona (0xC0CB, tabla 0x873D)
	jp L_5E97		;5e24
L_5E27:
	ld a,(iy+000h)		;5e27   ; al borde izquierdo, da la vuelta
	cp 003h		;5e2a
	jr nc,L_5E3D		;5e2c
	ld a,(iy+002h)		;5e2e
	cp 010h		;5e31
	jr nc,L_5E3D		;5e33
	ld a,(iy+000h)		;5e35
	add a,002h		;5e38
	ld (iy+000h),a		;5e3a
L_5E3D:
	ld a,(iy+002h)		;5e3d   ; a la derecha de 0x60 mira a un lado y a la izquierda al otro
	cp 060h		;5e40   ; a la derecha de 0x60
	ld a,000h		;5e42
	jr nc,L_5E47		;5e44
	inc a			;5e46
L_5E47:
	ld (iy+003h),a		;5e47   ; el sentido de la cara
	ld a,(iy+002h)		;5e4a   ; mas alla de 0x90 y a la altura de Wiz, suelta una bala hacia abajo
	cp 090h		;5e4d   ; a la derecha de 0x90
	ret c			;5e4f
	ld ix,0c004h		;5e50   ; 0xC004: Wiz: el estado (bit 0 el sentido; 2 de pie, 4 salto, 6 caida, 8 muerte)
	ld a,(ix+001h)		;5e54   ; a la altura de Wiz
	sub (iy+001h)		;5e57
	add a,010h		;5e5a
	cp 020h		;5e5c
	ret nc			;5e5e
	ld a,(iy+003h)		;5e5f   ; mirando a la izquierda
	and a			;5e62
	ret nz			;5e63
	ld ix,0c16bh		;5e64   ; 0xC16B: la bala enemiga: el estado
	ld a,(ix+000h)		;5e68   ; sin otra bala
	and a			;5e6b
	ret nz			;5e6c
	ld (ix+000h),001h		;5e6d   ; la bala: 8 pixeles mas abajo, paso 0xFF, tipo 4
	ld a,(iy+001h)		;5e71   ; la bala 8 mas abajo
	add a,008h		;5e74
	ld (ix+001h),a		;5e76
	ld a,(iy+002h)		;5e79
	ld (ix+002h),a		;5e7c
	ld (ix+003h),0ffh		;5e7f   ; paso 0xFF: hacia la izquierda
	ld (ix+004h),004h		;5e83   ; tipo 4: deja a Wiz sin moverse
	ret			;5e87
L_5E88:
	ld a,(iy+001h)		;5e88   ; muerto: cae 4 pixeles hasta 0x90
	add a,004h		;5e8b
	ld (iy+001h),a		;5e8d
	cp 090h		;5e90
	ret c			;5e92
quita_enemigo_grande:		; Quita el enemigo grande y vuelve la musica
	ld (iy+000h),000h		;5e93
L_5E97:
	xor a			;5e97   ; la musica de la zona otra vez
	ld (0c0f0h),a		;5e98   ; 0xC0F0: el jefe o el enemigo grande en marcha (no nacen enemigos y los que hay van mas rapidos)
	ld (0c0fah),a		;5e9b   ; 0xC0FA: el enemigo grande en marcha
	ld a,001h		;5e9e
	ld (0c160h),a		;5ea0   ; 0xC160: cargar los sprites 18-21 (0x9240)
	ld a,(0c069h)		;5ea3   ; 0xC069: la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)
	cp 002h		;5ea6
	ld a,001h		;5ea8
	jr nz,L_5EAE		;5eaa
	ld a,002h		;5eac
L_5EAE:
	ld (0c0cbh),a		;5eae   ; 0xC0CB: la musica de la zona
	call pon_musica_zona		;5eb1   ; La musica de la zona (0xC0CB, tabla 0x873D)
	ret			;5eb4
cuenta_efectos:		; Las cuentas de la parada, el golpe y la invencibilidad
	ld a,(0c10ah)		;5eb5   ; la parada (objeto 2)
	and a			;5eb8
	jr z,L_5ECF		;5eb9
	ld hl,(0c10bh)		;5ebb   ; 0xC10B: la cuenta de la parada
	ld a,h			;5ebe
	or l			;5ebf
	jr z,L_5EC8		;5ec0
	dec hl			;5ec2
	ld (0c10bh),hl		;5ec3   ; 0xC10B: la cuenta de la parada
	jr L_5ECF		;5ec6
L_5EC8:
	xor a			;5ec8
	ld (0c10ah),a		;5ec9   ; 0xC10A: la parada (todo quieto)
	ld (0c149h),a		;5ecc   ; 0xC149: el reloj parado
L_5ECF:
	ld a,(0c110h)		;5ecf   ; el golpe
	and a			;5ed2
	jr z,L_5EE6		;5ed3
	ld hl,(0c111h)		;5ed5   ; 0xC111: la cuenta del golpe
	ld a,h			;5ed8
	or l			;5ed9
	jr z,L_5EE2		;5eda
	dec hl			;5edc
	ld (0c111h),hl		;5edd   ; 0xC111: la cuenta del golpe
	jr L_5EE6		;5ee0
L_5EE2:
	xor a			;5ee2
	ld (0c110h),a		;5ee3   ; 0xC110: Wiz sin moverse (golpe)
L_5EE6:
	ld a,(0c113h)		;5ee6   ; la invencibilidad
	and a			;5ee9
	ret z			;5eea
	ld hl,(0c114h)		;5eeb   ; 0xC114: la cuenta del objeto 5
	ld a,h			;5eee
	or l			;5eef
	jr z,L_5EF7		;5ef0
	dec hl			;5ef2
	ld (0c114h),hl		;5ef3   ; 0xC114: la cuenta del objeto 5
	ret			;5ef6
L_5EF7:
	xor a			;5ef7   ; se acaba: los sprites de Wiz otra vez
	ld (0c113h),a		;5ef8   ; 0xC113: el objeto 5 en marcha (invencible)
	ld a,001h		;5efb
	ld (0c161h),a		;5efd   ; 0xC161: cargar los sprites 0-7 (0x9000)
	ret			;5f00
mueve_plataforma:		; La plataforma de la sala va y viene (0xC06D) y lleva a Wiz
	ld a,(0c0deh)		;5f01   ; cada 16 cuadros
	and 00fh		;5f04
	cp 00fh		;5f06
	ret nz			;5f08
	ld ix,0c06dh		;5f09   ; la plataforma en marcha (estado 2 o mas)
	ld a,(ix+000h)		;5f0d
	cp 002h		;5f10
	ret c			;5f12
	ld d,(ix+002h)		;5f13   ; su casilla en el mapa
	ld e,(ix+001h)		;5f16
	call direccion_mapa		;5f19   ; DE = 0xC179 + E x 32 + D (el mapa en RAM)
	push de			;5f1c
	pop iy		;5f1d
	ld a,040h		;5f1f   ; la borra (3 casillas 0x40)
	call pon_tres		;5f21   ; Pone A en 3 casillas seguidas de IY
	ld a,001h		;5f24   ; una casilla a un lado segun el bit 0
	inc iy		;5f26
	bit 0,(ix+000h)		;5f28
	jr nz,L_5F34		;5f2c
	neg		;5f2e
	dec iy		;5f30
	dec iy		;5f32
L_5F34:
	add a,(ix+002h)		;5f34
	ld (ix+002h),a		;5f37
	push af			;5f3a
	ld a,0c2h		;5f3b   ; y la pinta en el sitio nuevo (0xC2)
	call pon_tres		;5f3d   ; Pone A en 3 casillas seguidas de IY
	call lleva_a_wiz		;5f40   ; La plataforma arrastra a Wiz 8 pixeles
	pop af			;5f43
	cp (ix+003h)		;5f44   ; en los extremos (ix+3, ix+4) da la vuelta
	jr z,L_5F4E		;5f47
	cp (ix+004h)		;5f49
	jr nz,L_5F56		;5f4c
L_5F4E:
	ld a,001h		;5f4e   ; da la vuelta: cambia el bit 0 del sentido
	xor (ix+000h)		;5f50
	ld (ix+000h),a		;5f53
L_5F56:
	call mapa_cambiado		;5f56   ; Pide repintar el mapa de la pantalla (0xC0E1 = 1)
	ret			;5f59
pon_tres:		; Pone A en 3 casillas seguidas de IY
	ld (iy+000h),a		;5f5a   ; las tres casillas de la plataforma
	ld (iy+001h),a		;5f5d
	ld (iy+002h),a		;5f60
	ret			;5f63
lleva_a_wiz:		; La plataforma arrastra a Wiz 8 pixeles
	ld iy,0c004h		;5f64   ; Wiz de pie sobre ella (bit 7 del choque)
	ld h,(iy+001h)		;5f68
	ld l,(iy+002h)		;5f6b
	call choques		;5f6e   ; B = los choques de un objeto en (H = Y, L = X): bits 0-1 suelo, 2-3 techo, 4-5 lados, 7...
	ld d,a			;5f71
	and 003h		;5f72
	ret nz			;5f74
	ld a,d			;5f75
	and 080h		;5f76
	ret z			;5f78
	ld a,008h		;5f79   ; se mueve con ella 8 pixeles
	bit 0,(ix+000h)		;5f7b
	jr nz,L_5F83		;5f7f
	neg		;5f81
L_5F83:
	add a,(iy+002h)		;5f83   ; Wiz con ella
	ld (iy+002h),a		;5f86
	ret			;5f89
busca_plataforma:		; En la zona 3, la plataforma de la altura que entra (tabla 0x7CBC)
	ld ix,07cbch		;5f8a   ; las plataformas de la zona 3: 6 bytes por plataforma hasta 0xFF
L_5F8E:
	ld a,(ix+000h)		;5f8e
	inc a			;5f91
	ret z			;5f92
	ld a,c			;5f93   ; subiendo, la altura; bajando, la altura - 0x12
	cp 012h		;5f94
	ld b,000h		;5f96
	jr nz,L_5F9C		;5f98
	ld b,012h		;5f9a
L_5F9C:
	ld a,(0c125h)		;5f9c   ; 0xC125: la altura en la zona 3
	sub b			;5f9f
	cp (ix+000h)		;5fa0
	jr z,L_5FAC		;5fa3
	ld de,00006h		;5fa5
	add ix,de		;5fa8
	jr L_5F8E		;5faa
L_5FAC:
	ld b,004h		;5fac   ; un hueco libre entre las 4
	ld iy,0c127h		;5fae   ; 0xC127: las 4 plataformas de la zona 3 (6 bytes)
L_5FB2:
	ld a,(iy+001h)		;5fb2   ; un hueco libre (ix+1 = 0)
	or a			;5fb5
	jr z,L_5FC0		;5fb6
	ld de,00006h		;5fb8   ; 6 bytes por plataforma
	add iy,de		;5fbb
	djnz L_5FB2		;5fbd
	ret			;5fbf
L_5FC0:
	push ix		;5fc0   ; copia los 6 bytes y la fila
	pop hl			;5fc2
	push iy		;5fc3
	pop de			;5fc5
	push bc			;5fc6
	ld bc,00006h		;5fc7
	ldir		;5fca
	pop bc			;5fcc
	ld (iy+002h),c		;5fcd
	ret			;5fd0
mueve_plataformas:		; Las 4 plataformas de la zona 3
	ld a,(0c0deh)		;5fd1   ; cada 16 cuadros
	and 00fh		;5fd4
	cp 00fh		;5fd6
	ret nz			;5fd8
	ld ix,0c127h		;5fd9   ; 0xC127: las 4 plataformas de la zona 3 (6 bytes)
	ld b,004h		;5fdd
L_5FDF:
	push bc			;5fdf
	ld a,(ix+001h)		;5fe0
	or a			;5fe3
	call nz,mueve_una_plataforma		;5fe4   ; Una plataforma de la zona 3: va y viene entre dos columnas
	ld de,00006h		;5fe7
	add ix,de		;5fea
	pop bc			;5fec
	djnz L_5FDF		;5fed
	ret			;5fef
mueve_una_plataforma:		; Una plataforma de la zona 3: va y viene entre dos columnas
	di			;5ff0   ; la borra (4 casillas 0x40)
	ld a,040h		;5ff1
	call pon_cuatro		;5ff3   ; Pone A en 4 casillas de la plataforma
	ld a,001h		;5ff6
	bit 0,(ix+001h)		;5ff8
	jr nz,L_6000		;5ffc
	neg		;5ffe
L_6000:
	add a,(ix+003h)		;6000
	ld (ix+003h),a		;6003
	push af			;6006
	ld a,0a1h		;6007   ; y la pinta mas alla (0xA1)
	call pon_cuatro		;6009   ; Pone A en 4 casillas de la plataforma
	call lleva_a_wiz3		;600c   ; La plataforma de la zona 3 lleva a Wiz
	pop af			;600f
	cp (ix+004h)		;6010   ; en los extremos da la vuelta
	jr z,L_601A		;6013
	cp (ix+005h)		;6015
	jr nz,L_6022		;6018
L_601A:
	ld a,001h		;601a   ; da la vuelta
	xor (ix+001h)		;601c
	ld (ix+001h),a		;601f
L_6022:
	ei			;6022
	jp mapa_cambiado		;6023   ; -> Pide repintar el mapa de la pantalla (0xC0E1 = 1)
lleva_a_wiz3:		; La plataforma de la zona 3 lleva a Wiz
	ld iy,0c004h		;6026   ; 0xC004: Wiz: el estado (bit 0 el sentido; 2 de pie, 4 salto, 6 caida, 8 muerte)
	ld a,(iy+000h)		;602a   ; Wiz de pie sobre ella
	and 0feh		;602d
	cp 002h		;602f
	ret nz			;6031
	ld h,(iy+001h)		;6032
	ld l,(iy+002h)		;6035
	push hl			;6038
	call choques		;6039   ; B = los choques de un objeto en (H = Y, L = X): bits 0-1 suelo, 2-3 techo, 4-5 lados, 7...
	pop hl			;603c
	and 080h		;603d
	ret z			;603f
	call pixel_a_casilla		;6040   ; en su fila
	ld a,h			;6043
	add a,004h		;6044
	cp (ix+002h)		;6046
	ret nz			;6049
	ld a,008h		;604a   ; se mueve con ella 8 pixeles
	bit 0,(ix+001h)		;604c
	jr nz,L_6054		;6050
	neg		;6052
L_6054:
	add a,(iy+002h)		;6054   ; Wiz con ella
	ld (iy+002h),a		;6057
	ret			;605a
pon_cuatro:		; Pone A en 4 casillas de la plataforma
	ld d,(ix+003h)		;605b
	ld e,(ix+002h)		;605e
	ld c,a			;6061
	call direccion_mapa		;6062   ; la casilla de la plataforma
	ld a,c			;6065
	push de			;6066
	pop hl			;6067
	ld (hl),a			;6068
	inc hl			;6069
	ld (hl),a			;606a
	inc hl			;606b
	ld (hl),a			;606c
	inc hl			;606d
	ld (hl),a			;606e
	call mapa_cambiado		;606f   ; Pide repintar el mapa de la pantalla (0xC0E1 = 1)
	ret			;6072

; ----------------------------------------------------------------------
; ===== ENEMIGOS =====
; ----------------------------------------------------------------------
mueve_enemigos:		; Uno de los 4 enemigos en cada cuadro (0xC0DE): nace, anda, salta, cae o muere
	ld a,(0c07fh)		;6073   ; en una escena parada no se mueve nada
	and a			;6076
	ret nz			;6077
	ld a,(0c0fah)		;6078   ; el enemigo grande
	and a			;607b
	call nz,mueve_enemigo_grande		;607c   ; El enemigo grande vuela, cambia de sentido al azar y suelta balas
	ld a,(0c061h)		;607f   ; con 0xC061 = 1, la partida que sigue a acabar el juego, ningun enemigo nace ni se mueve
	and a			;6082
	ret nz			;6083
	ld a,(0c069h)		;6084   ; en la zona 3, en la ronda 1 y 2 solo se mueven 1 de cada 4 cuadros
	cp 003h		;6087
	ld a,(0c0deh)		;6089   ; 0xC0DE: la cuenta de cuadros (16 bits)
	jr nz,L_609D		;608c
	and 003h		;608e
	jr z,L_609D		;6090
	ld b,a			;6092
	ld a,(0c003h)		;6093   ; 0xC003: la ronda (0-2)
	cp 002h		;6096
	ret c			;6098
	ld a,b			;6099
	cp 001h		;609a
	ret nz			;609c
L_609D:
	and 003h		;609d   ; el enemigo de este cuadro: 0xC0DE & 3
	add a,a			;609f
	add a,a			;60a0
	add a,a			;60a1
	add a,a			;60a2
	ld e,a			;60a3
	ld d,000h		;60a4
	ld iy,0c013h		;60a6   ; 0xC013: los 4 enemigos (16 bytes cada uno)
	add iy,de		;60aa
	ld a,(iy+000h)		;60ac   ; vivo y fuera de la pantalla: se quita
	and 00fh		;60af
	dec a			;60b1
	cp 009h		;60b2
	jr nc,L_60CD		;60b4
	ld a,(iy+001h)		;60b6
	cp 010h		;60b9
	jp c,quita_enemigo		;60bb   ; -> Quita el enemigo y prepara el siguiente (espera al azar)
	cp 0a0h		;60be
	jp nc,quita_enemigo		;60c0   ; -> Quita el enemigo y prepara el siguiente (espera al azar)
	ld a,(iy+002h)		;60c3
	sub 010h		;60c6
	cp 0d1h		;60c8
	jp nc,quita_enemigo		;60ca   ; -> Quita el enemigo y prepara el siguiente (espera al azar)
L_60CD:
	ld a,(iy+000h)		;60cd   ; estado 0: nace; 1: muere; 2: anda; 4: salta; 6: cae; 8: vuela; 0x0A: atrapado
	and a			;60d0
	jp z,nace_enemigo		;60d1   ; -> Un enemigo nuevo segun su tipo, por la izquierda o la derecha
	and 00eh		;60d4
	jp z,enemigo_muere		;60d6   ; -> El enemigo muerto sube y se va
	ld d,a			;60d9
	ld a,(0c10ah)		;60da   ; con la parada no se mueve
	and a			;60dd
	ret nz			;60de
	ld a,d			;60df
	cp 002h		;60e0
	jp z,enemigo_anda		;60e2   ; -> El enemigo anda segun su tipo (6: vuela con 0x821E; 7: con 0x823E)
	cp 004h		;60e5
	jp z,enemigo_vuela		;60e7   ; -> El enemigo sube con la tabla 0x81D1
	cp 006h		;60ea
	jp z,enemigo_cae		;60ec   ; -> La caida del enemigo, 4 pixeles por cuadro
	cp 008h		;60ef
	jp z,enemigo_salta		;60f1   ; -> El salto del enemigo (tabla 0x81D1)
	cp 00ah		;60f4
	ret nz			;60f6
	ld a,(0c005h)		;60f7   ; atrapado: va pegado a Wiz
	ld (iy+001h),a		;60fa
	ld a,(0c006h)		;60fd   ; 0xC006: Wiz: la X
	ld (iy+002h),a		;6100
	ret			;6103
nace_enemigo:		; Un enemigo nuevo segun su tipo, por la izquierda o la derecha
	ld a,(0c069h)		;6104   ; en las salas los enemigos no vuelven
	cp 002h		;6107
	ret z			;6109
	ld a,(0c124h)		;610a   ; en la zona 3 acabada no nacen
	and a			;610d
	ret nz			;610e
	ld a,(iy+006h)		;610f   ; espera para nacer
	and a			;6112
	jr z,L_6131		;6113
	ld a,(0c0f0h)		;6115   ; con el jefe o el enemigo grande en marcha no nacen (no baja la espera)
	and a			;6118
	ret nz			;6119
	ld a,(0c003h)		;611a   ; en la zona 3, ronda 1, solo nacen por encima de la altura 0x50
	or a			;611d
	jr nz,L_612D		;611e
	ld a,(0c069h)		;6120   ; 0xC069: la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)
	cp 003h		;6123
	jr nz,L_612D		;6125
	ld a,(0c125h)		;6127   ; 0xC125: la altura en la zona 3
	cp 050h		;612a
	ret c			;612c
L_612D:
	dec (iy+006h)		;612d
	ret			;6130
L_6131:
	ld a,(iy+003h)		;6131   ; el tipo 6 nace volando por la derecha a una Y al azar
	cp 006h		;6134   ; el tipo 6
	jr nz,L_6154		;6136
	ld c,030h		;6138
	call aleatorio		;613a   ; A = un numero al azar (el registro R mezclado con 0xC011)
	and 00fh		;613d   ; la Y al azar desde 0x30
	add a,c			;613f
	ld (iy+001h),a		;6140
	ld (iy+002h),0e0h		;6143   ; la X a la derecha
	ld (iy+000h),002h		;6147   ; estado 2
	ld (iy+00ah),000h		;614b
	ld (iy+009h),000h		;614f
	ret			;6153
L_6154:
	cp 007h		;6154   ; el tipo 7 por arriba (Y 0x20), por la izquierda o al azar por la derecha
	jr nz,L_617A		;6156
	ld a,(0c003h)		;6158   ; 0xC003: la ronda (0-2)
	and a			;615b
	jr z,L_616B		;615c
	call aleatorio		;615e   ; A = un numero al azar (el registro R mezclado con 0xC011)
	and 001h		;6161
	jr z,L_616B		;6163
	ld a,0e0h		;6165
	ld b,002h		;6167
	jr L_616F		;6169
L_616B:
	ld a,010h		;616b
	ld b,003h		;616d
L_616F:
	ld (iy+000h),b		;616f   ; el estado (el lado)
	ld (iy+001h),020h		;6172   ; la Y 0x20: arriba
	ld (iy+002h),a		;6176   ; la X de su lado
	ret			;6179
L_617A:
	cp 005h		;617a   ; los demas: por la izquierda (X 0x14) el tipo 5; por la derecha (X 0xE0) los otros
	ld c,000h		;617c
	jr nz,L_6184		;617e
	ld d,014h		;6180
	jr L_6186		;6182
L_6184:
	ld d,0e0h		;6184
L_6186:
	ld e,047h		;6186   ; la Y 0x47 (arriba) o 0x8F (abajo) segun cuantos haya por cada lado (maximo 3)
	ld hl,0c0e2h		;6188   ; 0xC0E2: los enemigos por la izquierda
	sub 003h		;618b   ; tipos 3 y 4: el lado de abajo
	cp 002h		;618d
	jr c,L_619D		;618f
	call aleatorio		;6191   ; A = un numero al azar (el registro R mezclado con 0xC011)
	and 001h		;6194   ; al azar
	jr z,L_619D		;6196
	ld a,(hl)			;6198   ; menos de 3 por ese lado
	cp 003h		;6199
	jr c,L_61B1		;619b
L_619D:
	inc hl			;619d   ; ya hay 3: espera al azar
	ld a,(hl)			;619e
	cp 003h		;619f
	jr c,L_61AE		;61a1
	call aleatorio		;61a3   ; A = un numero al azar (el registro R mezclado con 0xC011)
	and 03fh		;61a6
	add a,015h		;61a8
	ld (iy+006h),a		;61aa
	ret			;61ad
L_61AE:
	ld e,08fh		;61ae
	inc c			;61b0
L_61B1:
	ld (iy+001h),e		;61b1   ; la Y, la X y el lado
	ld (iy+002h),d		;61b4
	ld (iy+004h),c		;61b7
	ld a,(iy+003h)		;61ba   ; el tipo 5 sale con el estado 3 (mirando al otro lado)
	cp 005h		;61bd
	ld a,002h		;61bf
	jr nz,L_61C4		;61c1
	inc a			;61c3
L_61C4:
	ld (iy+000h),a		;61c4
	ld b,000h		;61c7   ; uno mas en su lado
	ld hl,0c0e2h		;61c9   ; 0xC0E2: los enemigos por la izquierda
	add hl,bc			;61cc
	inc (hl)			;61cd
	ret			;61ce
enemigo_muere:		; El enemigo muerto sube y se va
	ld a,(iy+003h)		;61cf   ; muerto: los tipos 4 y 6 o mas suben; el resto sube y se va de lado
	cp 004h		;61d2
	jr c,L_61E3		;61d4
	cp 005h		;61d6
	jr z,L_61E3		;61d8
	ld a,(iy+001h)		;61da
	add a,00ch		;61dd
	ld (iy+001h),a		;61df
	ret			;61e2
L_61E3:
	ld a,(iy+002h)		;61e3   ; se aparta de Wiz 8 pixeles y sube 12
	ld ix,0c004h		;61e6   ; 0xC004: Wiz: el estado (bit 0 el sentido; 2 de pie, 4 salto, 6 caida, 8 muerte)
	cp (ix+002h)		;61ea
	ld a,008h		;61ed
	jr nc,L_61F3		;61ef
	neg		;61f1
L_61F3:
	add a,(iy+002h)		;61f3   ; se aparta de Wiz
	ld (iy+002h),a		;61f6
	ld a,(iy+001h)		;61f9   ; sube 12 pixeles
	sub 00ch		;61fc
	ld (iy+001h),a		;61fe
	ret			;6201
enemigo_aterriza:		; El enemigo toca el suelo
	ld a,(iy+001h)		;6202   ; en el suelo: encaja la Y y anda
	call encaja_en_fila		;6205   ; A = la Y encajada en la fila de 16 pixeles
	ld (iy+001h),a		;6208
L_620B:
	ld (iy+000h),002h		;620b
	ret			;620f
enemigo_anda:		; El enemigo anda segun su tipo (6: vuela con 0x821E; 7: con 0x823E)
	ld a,(iy+003h)		;6210   ; el tipo 6 vuela en ola (0x821E) y dispara si Wiz esta debajo
	cp 006h		;6213
	jr c,L_6282		;6215
	cp 006h		;6217
	jr nz,L_624F		;6219
	ld hl,0821eh		;621b
	call enemigo_ola		;621e   ; Sube y baja con la tabla HL y avanza 2 pixeles
	ld a,(0c16bh)		;6221   ; 0xC16B: la bala enemiga: el estado
	and a			;6224
	jr nz,L_6240		;6225
	ld ix,0c004h		;6227   ; 0xC004: Wiz: el estado (bit 0 el sentido; 2 de pie, 4 salto, 6 caida, 8 muerte)
	ld a,(ix+001h)		;622b
	add a,010h		;622e
	sub (iy+001h)		;6230
	jr nc,L_6240		;6233
	ld (iy+00ah),001h		;6235   ; 0x0A cuadros de espera antes de otra bala
	ld (iy+009h),00ah		;6239
	jp dispara_enemigo		;623d   ; -> El enemigo suelta una bala (0xC16B)
L_6240:
	ld a,(iy+009h)		;6240   ; la espera entre balas
	or a			;6243
	jr z,L_624B		;6244
	dec a			;6246
	ld (iy+009h),a		;6247
	ret			;624a
L_624B:
	ld (iy+00ah),a		;624b
	ret			;624e
L_624F:
	inc (iy+005h)		;624f   ; el tipo 7: uno de cada dos cuadros, la ola de 0x823E
	ld a,(iy+007h)		;6252
	xor 001h		;6255
	ld (iy+007h),a		;6257
	ret z			;625a
	ld hl,0823eh		;625b
enemigo_ola:		; Sube y baja con la tabla HL y avanza 2 pixeles
	ld a,(iy+006h)		;625e   ; 32 pasos de ola
	and 01fh		;6261
	ld c,a			;6263
	ld b,000h		;6264
	add hl,bc			;6266
	ld a,(hl)			;6267
	add a,(iy+001h)		;6268
	ld (iy+001h),a		;626b
	inc (iy+006h)		;626e
	ld a,002h		;6271   ; 2 pixeles a su lado
	bit 0,(iy+000h)		;6273
	jr nz,L_627B		;6277
	neg		;6279
L_627B:
	add a,(iy+002h)		;627b   ; la X
	ld (iy+002h),a		;627e
	ret			;6281
L_6282:
	ld h,(iy+001h)		;6282   ; sin suelo, cae
	ld l,(iy+002h)		;6285
	call choques_arriba		;6288   ; Los choques de un objeto 16 pixeles mas arriba
	ld b,a			;628b
	and 003h		;628c
	jp z,enemigo_cae_si		;628e   ; -> El enemigo sin suelo cae
	ld a,(iy+003h)		;6291   ; los tipos 0-2 dan la vuelta en las paredes
	cp 003h		;6294
	call c,enemigo_da_vuelta		;6296   ; El enemigo choca con una pared y se da la vuelta
	ld a,(iy+003h)		;6299   ; el tipo 1 salta al acabar su cuenta (ix+0D)
	cp 001h		;629c
	jr nz,L_62A8		;629e
	dec (iy+00dh)		;62a0
	jp z,enemigo_cae_si		;62a3   ; -> El enemigo sin suelo cae
	jr L_62E3		;62a6
L_62A8:
	cp 002h		;62a8   ; el tipo 2 salta si Wiz esta abajo
	jr nz,L_62B4		;62aa
	dec (iy+00dh)		;62ac
	jp z,enemigo_salta_si		;62af   ; -> El enemigo de tipo 2 salta si Wiz esta abajo
	jr L_62E3		;62b2
L_62B4:
	cp 003h		;62b4   ; el tipo 3 siempre salta
	jp z,enemigo_a_saltar		;62b6   ; -> Pone al enemigo a saltar
	cp 004h		;62b9   ; el tipo 4 salta al llegar cerca de Wiz
	jp nz,L_62DB		;62bb
	ld a,(0c0f0h)		;62be   ; 0xC0F0: el jefe o el enemigo grande en marcha (no nacen enemigos y los que hay van mas rapidos)
	and a			;62c1
	jp nz,enemigo_a_saltar		;62c2   ; -> Pone al enemigo a saltar
	ld ix,0c004h		;62c5   ; 0xC004: Wiz: el estado (bit 0 el sentido; 2 de pie, 4 salto, 6 caida, 8 muerte)
	ld a,(ix+001h)		;62c9
	cp 07fh		;62cc
	ret z			;62ce
	ld a,(iy+002h)		;62cf
	sub (ix+002h)		;62d2
	cp 014h		;62d5
	jp c,enemigo_a_saltar		;62d7   ; -> Pone al enemigo a saltar
	ret			;62da
L_62DB:
	cp 005h		;62db   ; el tipo 5 va a 5 pixeles por cuadro
	jr nz,L_62E3		;62dd
	ld a,005h		;62df
	jr L_62F1		;62e1
L_62E3:
	ld a,(0c0f0h)		;62e3   ; el paso: 2 (4 con el jefe o el enemigo grande en marcha)
	rlca			;62e6   ; x 2
	add a,002h		;62e7
	bit 0,(iy+000h)		;62e9   ; el sentido
	jr nz,L_62F1		;62ed
	neg		;62ef
L_62F1:
	add a,(iy+002h)		;62f1   ; la X nueva
	ld (iy+002h),a		;62f4
	dec (iy+005h)		;62f7   ; cada tanto dispara
	ret nz			;62fa
	ld a,(iy+003h)		;62fb   ; los tipos 0 y 5 no disparan
	or a			;62fe
	ret z			;62ff
	cp 005h		;6300
	ret z			;6302
	ld a,(0c10dh)		;6303   ; 0xC10D: el objeto 3 en marcha
	and a			;6306
	ret nz			;6307
	ld a,(0c16bh)		;6308   ; 0xC16B: la bala enemiga: el estado
	and a			;630b
	ret nz			;630c
	ld b,000h		;630d   ; si es el unico de su lado
	ld c,(iy+004h)		;630f   ; su lado
	ld hl,0c0e2h		;6312   ; 0xC0E2: los enemigos por la izquierda
	add hl,bc			;6315
	ld a,(hl)			;6316
	cp 001h		;6317   ; el unico de su lado
	ret nz			;6319
dispara_enemigo:		; El enemigo suelta una bala (0xC16B)
	ld a,001h		;631a   ; la bala: en la Y y la X del enemigo
	ld (0c16bh),a		;631c   ; 0xC16B: la bala enemiga: el estado
	ld a,(iy+001h)		;631f
	ld (0c16ch),a		;6322   ; 0xC16C: la bala enemiga: la Y
	ld a,(iy+002h)		;6325
	ld (0c16dh),a		;6328   ; 0xC16D: la bala enemiga: la X
	ld a,(iy+003h)		;632b   ; el tipo 6 apunta a Wiz; los demas, a donde miran
	cp 006h		;632e
	jr nz,L_633E		;6330
	ld a,(0c006h)		;6332   ; 0xC006: Wiz: la X
	cp (iy+002h)		;6335
	ld a,001h		;6338
	jr nc,L_6348		;633a
	jr L_6346		;633c
L_633E:
	ld a,001h		;633e   ; el sentido del enemigo
	bit 0,(iy+000h)		;6340
	jr nz,L_6348		;6344
L_6346:
	neg		;6346
L_6348:
	ld (0c16eh),a		;6348   ; 0xC16E: la bala enemiga: el paso
L_634B:
	call aleatorio		;634b   ; la caida de la bala al azar (0-3)
	and 007h		;634e
	cp 004h		;6350
	jr nc,L_634B		;6352
	ld (0c16fh),a		;6354   ; 0xC16F: la bala enemiga: la caida
	ret			;6357
enemigo_da_vuelta:		; El enemigo choca con una pared y se da la vuelta
	ld a,(0c0f9h)		;6358   ; no con el enemigo grande
	and a			;635b
	ret nz			;635c
	ld a,020h		;635d   ; el bit de pared del lado al que mira
	bit 0,(iy+000h)		;635f
	jr z,L_6366		;6363
	rrca			;6365
L_6366:
	and b			;6366   ; hay pared al lado que mira?
	jr nz,L_6374		;6367
	bit 0,(iy+000h)		;6369   ; o al otro (el bit 1)
	ld a,002h		;636d
	jr z,L_6372		;636f
	rrca			;6371
L_6372:
	and b			;6372
	ret nz			;6373
L_6374:
	ld a,(iy+000h)		;6374   ; da la vuelta
	xor 001h		;6377
	ld (iy+000h),a		;6379
	ret			;637c
enemigo_salta_si:		; El enemigo de tipo 2 salta si Wiz esta abajo
	ld a,(0c069h)		;637d   ; solo en la zona 0 y con Wiz no abajo del todo
	and a			;6380
	jp nz,L_62E3		;6381
	ld a,(0c005h)		;6384   ; 0xC005: Wiz: la Y
	cp 07fh		;6387
	jp z,L_62E3		;6389
	ld a,(iy+001h)		;638c
	cp 080h		;638f
	jp c,L_62E3		;6391
	ld hl,0c0e2h		;6394   ; si hay menos de 3 por la izquierda, salta
	ld a,(hl)			;6397
	cp 003h		;6398
	jp nc,L_62E3		;639a
	ld (iy+000h),008h		;639d
	ld (iy+006h),000h		;63a1
	ret			;63a5
enemigo_salta:		; El salto del enemigo (tabla 0x81D1)
	ld l,(iy+006h)		;63a6   ; 0x81D1: la curva del salto (0x80 el final)
	ld h,000h		;63a9
	ld bc,081d1h		;63ab
	add hl,bc			;63ae
	ld a,(hl)			;63af
	ld d,a			;63b0
	cp 080h		;63b1
	jp z,enemigo_aterriza		;63b3   ; -> El enemigo toca el suelo
	cp 0e8h		;63b6   ; bajando, mira el suelo
	jr nc,L_63CA		;63b8
	ld h,(iy+001h)		;63ba
	ld l,(iy+002h)		;63bd
	push de			;63c0
	call choques_arriba		;63c1   ; Los choques de un objeto 16 pixeles mas arriba
	pop de			;63c4
	and 001h		;63c5
	jp nz,enemigo_aterriza		;63c7   ; -> El enemigo toca el suelo
L_63CA:
	ld a,d			;63ca   ; la Y con el paso y la X un pixel
	add a,(iy+001h)		;63cb
	ld (iy+001h),a		;63ce
	inc (iy+006h)		;63d1
	ld a,001h		;63d4
	bit 0,(iy+000h)		;63d6
	jr nz,L_63DE		;63da
	neg		;63dc
L_63DE:
	add a,(iy+002h)		;63de   ; la X con el paso
	ld (iy+002h),a		;63e1
	ret			;63e4
enemigo_a_saltar:		; Pone al enemigo a saltar
	ld a,(iy+000h)		;63e5   ; estado 4-5: salta
	and 001h		;63e8
	or 004h		;63ea
	ld (iy+000h),a		;63ec
	ld (iy+006h),000h		;63ef
	ret			;63f3
enemigo_vuela:		; El enemigo sube con la tabla 0x81D1
	ld a,(iy+002h)		;63f4   ; vuela 2 pixeles a la izquierda con la curva
	sub 002h		;63f7   ; 2 pixeles a la izquierda
	ld (iy+002h),a		;63f9
	ld l,(iy+006h)		;63fc   ; el paso de la curva
	ld h,000h		;63ff
	ld bc,081d1h		;6401
	add hl,bc			;6404
	ld a,(hl)			;6405
	cp 080h		;6406   ; 0x80: aterriza
	jp z,L_620B		;6408
	add a,(iy+001h)		;640b   ; la Y con el paso
	ld (iy+001h),a		;640e
	inc (iy+006h)		;6411   ; el paso siguiente
	ret			;6414
enemigo_cae_si:		; El enemigo sin suelo cae
	ld a,(0c069h)		;6415   ; solo en la zona 0
	and a			;6418
	ret nz			;6419
	ld a,(iy+001h)		;641a   ; en la mitad de abajo, sigue andando
	cp 080h		;641d
	jp nc,L_62E3		;641f
	ld a,(iy+000h)		;6422   ; estado 6-7: cae con 2 cuadros de espera
	and 001h		;6425
	or 006h		;6427
	ld (iy+000h),a		;6429
	ld a,002h		;642c
	ld (iy+00ch),a		;642e
enemigo_cae:		; La caida del enemigo, 4 pixeles por cuadro
	ld a,(iy+00ch)		;6431   ; la espera antes de caer
	or a			;6434
	jr z,L_643D		;6435
	dec a			;6437   ; un cuadro menos
	ld (iy+00ch),a		;6438
	jr L_644B		;643b
L_643D:
	ld h,(iy+001h)		;643d   ; con suelo debajo, aterriza
	ld l,(iy+002h)		;6440
	call choques_arriba		;6443   ; Los choques de un objeto 16 pixeles mas arriba
	and 003h		;6446
	jp nz,enemigo_aterriza		;6448   ; -> El enemigo toca el suelo
L_644B:
	ld a,(iy+001h)		;644b   ; 4 pixeles por cuadro
	add a,004h		;644e
	ld (iy+001h),a		;6450
	ret			;6453
quita_enemigo:		; Quita el enemigo y prepara el siguiente (espera al azar)
	ld a,(iy+003h)		;6454   ; los tipos 0-5 vivos restan de su lado
	cp 006h		;6457
	jr nc,enemigo_en_espera		;6459   ; -> El enemigo vacio, con una espera al azar y el tipo del siguiente
	ld a,(iy+000h)		;645b
	and 00fh		;645e
	dec a			;6460
	call nz,un_enemigo_menos		;6461   ; Resta uno de los enemigos de su lado (0xC0E2)
enemigo_en_espera:		; El enemigo vacio, con una espera al azar y el tipo del siguiente
	ld (iy+000h),000h		;6464   ; vacio y una espera al azar de 0x15-0x54 cuadros
	call aleatorio		;6468   ; A = un numero al azar (el registro R mezclado con 0xC011)
	and 03fh		;646b   ; la espera al azar
	add a,015h		;646d
	ld (iy+006h),a		;646f
	ld (iy+005h),003h		;6472   ; 3 cuadros de paso
	call tipo_de_enemigo		;6476   ; el tipo del siguiente
	ld (iy+003h),a		;6479   ; el tipo
	ld (iy+00fh),000h		;647c   ; sin golpes
	dec a			;6480   ; los tipos 1 y 2: la cuenta para saltar (0x0A)
	cp 002h		;6481   ; los tipos 1 y 2
	ret nc			;6483
	ld (iy+00dh),00ah		;6484   ; la cuenta del salto
	ret			;6488
un_enemigo_menos:		; Resta uno de los enemigos de su lado (0xC0E2)
	ld c,(iy+004h)		;6489
	ld b,000h		;648c
	ld hl,0c0e2h		;648e   ; 0xC0E2: los enemigos por la izquierda
	add hl,bc			;6491
	dec (hl)			;6492
	ret			;6493
tipo_de_enemigo:		; A = el tipo del enemigo que nace (del tramo o de la zona 3)
	ld a,(0c069h)		;6494   ; en la zona 0, el tipo del byte del tramo (bits 0-2)
	or a			;6497
	jr z,L_64A5		;6498
	cp 003h		;649a   ; en la zona 3, el de la lista de alturas (0xC072)
	ret nz			;649c
	ld hl,(0c072h)		;649d   ; 0xC072: el puntero de la zona 3
	inc hl			;64a0
	ld a,(hl)			;64a1
	and 007h		;64a2
	ret			;64a4
L_64A5:
	call byte_del_tramo		;64a5   ; A = el byte de atributos del tramo que esta entrando (el siguiente al de 0xC3D9)
	and 007h		;64a8
	ret			;64aa
pinta_enemigo_grande:		; Los 4 sprites del enemigo grande en 0x1B64
	ld ix,0c0fbh		;64ab   ; 0xC0FB: el enemigo grande: el estado
	ld hl,01b64h		;64af   ; el sprite 25
	ld b,000h		;64b2
	ld a,(ix+003h)		;64b4   ; el bit 7 del color (EC: 32 pixeles a la izquierda) si mira al otro lado
	or a			;64b7
	jr z,L_64BC		;64b8
	ld b,080h		;64ba
L_64BC:
	ld a,(ix+000h)		;64bc   ; 0: quitado; 1-4: vuela; 5: muerto
	or a			;64bf
	jr z,L_64CA		;64c0
	cp 005h		;64c2
	jr c,L_64D7		;64c4
	jp z,L_64F6		;64c6
	ret			;64c9
L_64CA:
	call sprite_fuera		;64ca   ; quitado: los 4 sprites fuera
	call sprite_fuera		;64cd   ; Sprite fuera (Y = 0xD1) y HL al siguiente
	call sprite_fuera		;64d0   ; Sprite fuera (Y = 0xD1) y HL al siguiente
	call sprite_fuera		;64d3   ; Sprite fuera (Y = 0xD1) y HL al siguiente
	ret			;64d6
L_64D7:
	ld a,048h		;64d7   ; los dibujos 0x48/0x4C arriba (color 1) y 0x50/0x54 abajo (6 y 0x0F)
	or b			;64d9   ; los dibujos de arriba (con el bit de espejo)
	ld d,a			;64da
	ld a,04ch		;64db
	or b			;64dd
	ld e,a			;64de
	push bc			;64df
	ld bc,00101h		;64e0   ; colores 1 y 1
	call pon_dos_sprites		;64e3   ; Dos sprites, uno encima del otro: D y E dibujos, B y C colores
	pop bc			;64e6
	ld a,050h		;64e7   ; los de abajo
	or b			;64e9
	ld d,a			;64ea
	ld a,054h		;64eb
	or b			;64ed
	ld e,a			;64ee
	ld bc,0060fh		;64ef   ; colores 6 y 0x0F
	call pon_dos_sprites		;64f2   ; Dos sprites, uno encima del otro: D y E dibujos, B y C colores
	ret			;64f5
L_64F6:
	ld a,048h		;64f6   ; muerto: abajo con 0x0E y 0x0F
	or b			;64f8
	ld d,a			;64f9
	ld a,04ch		;64fa
	or b			;64fc
	ld e,a			;64fd
	push bc			;64fe
	ld bc,00101h		;64ff
	call pon_dos_sprites		;6502   ; Dos sprites, uno encima del otro: D y E dibujos, B y C colores
	pop bc			;6505
	ld a,050h		;6506
	or b			;6508
	ld d,a			;6509
	ld a,054h		;650a
	or b			;650c
	ld e,a			;650d
	ld bc,00e0fh		;650e
	call pon_dos_sprites		;6511   ; Dos sprites, uno encima del otro: D y E dibujos, B y C colores
	ret			;6514
pon_dos_sprites:		; Dos sprites, uno encima del otro: D y E dibujos, B y C colores
	ld a,(ix+001h)		;6515   ; arriba: Y, X, dibujo D, color B
	call escribe_vram		;6518   ; WRTVRM de A en HL y HL + 1
	ld a,(ix+002h)		;651b
	call escribe_vram		;651e   ; WRTVRM de A en HL y HL + 1
	ld a,d			;6521
	call escribe_vram		;6522   ; WRTVRM de A en HL y HL + 1
	ld a,b			;6525
	call escribe_vram		;6526   ; WRTVRM de A en HL y HL + 1
	ld a,(ix+001h)		;6529   ; abajo (16 pixeles mas): Y, X, dibujo E, color C
	add a,010h		;652c
	call escribe_vram		;652e   ; WRTVRM de A en HL y HL + 1
	ld a,(ix+002h)		;6531
	call escribe_vram		;6534   ; WRTVRM de A en HL y HL + 1
	ld a,e			;6537
	call escribe_vram		;6538   ; WRTVRM de A en HL y HL + 1
	ld a,c			;653b
	call escribe_vram		;653c   ; WRTVRM de A en HL y HL + 1
	ret			;653f
pinta_enemigos:		; El enemigo grande y uno de los 4 enemigos (por turno)
	call pinta_enemigo_grande		;6540   ; Los 4 sprites del enemigo grande en 0x1B64
	call enemigo_de_turno		;6543   ; IX = el enemigo de este cuadro (0xC099)
pinta_enemigo:		; El sprite del enemigo IX segun su tipo y estado
	ld h,01bh		;6546   ; el sprite del enemigo: 0x1B00 + (ix+0B)
	ld l,(ix+00bh)		;6548
	ld a,(ix+000h)		;654b
	and 00fh		;654e
	jp z,sprite_fuera		;6550   ; -> Sprite fuera (Y = 0xD1) y HL al siguiente
	dec a			;6553   ; 1: muriendo; 2-3: anda; 4-5: salta; 6-7: cae; 8: vuela; 9: nada
	jp z,L_65D4		;6554
	cp 003h		;6557
	jr c,L_6570		;6559
	cp 005h		;655b
	jp c,L_6606		;655d
	cp 007h		;6560
	jp c,L_6615		;6562
	cp 009h		;6565
	jp c,L_6623		;6567
	cp 009h		;656a
	jp z,sprite_fuera		;656c   ; -> Sprite fuera (Y = 0xD1) y HL al siguiente
	ret			;656f
L_6570:
	dec a			;6570   ; el dibujo segun el tipo (y el bit 2 de la cuenta para andar)
	rrca			;6571
	ld b,a			;6572
	ld a,(ix+003h)		;6573
	cp 003h		;6576
	jr nz,L_657F		;6578
	ld a,058h		;657a
	jp L_6625		;657c
L_657F:
	cp 002h		;657f   ; el tipo 2: 0x40 o 0x44 segun el paso
	jr nz,L_658E		;6581
	ld a,(ix+005h)		;6583
	and 004h		;6586
	ld a,040h		;6588
	jr z,L_65CE		;658a
	jr L_65D0		;658c
L_658E:
	cp 004h		;658e   ; el tipo 4: 0xF0
	jr nz,L_6597		;6590
	ld a,0f0h		;6592
	jp L_6625		;6594
L_6597:
	cp 005h		;6597   ; el tipo 5: unos dibujos de 0x8279 segun la cuenta
	jr nz,L_65B4		;6599
	ld a,(ix+005h)		;659b
	and 007h		;659e
	cp 003h		;65a0
	jp c,sprite_fuera		;65a2   ; -> Sprite fuera (Y = 0xD1) y HL al siguiente
	sub 003h		;65a5
	ld c,a			;65a7
	ld b,000h		;65a8
	push hl			;65aa
	ld hl,08279h		;65ab
	add hl,bc			;65ae
	ld a,(hl)			;65af
	pop hl			;65b0
	jp L_6625		;65b1
L_65B4:
	cp 006h		;65b4   ; el tipo 6: 0x50 o 0x54
	jr nz,L_65C5		;65b6
	ld a,(ix+00ah)		;65b8
	and a			;65bb
	ld a,050h		;65bc
	jp z,L_6625		;65be
	add a,004h		;65c1
	jr L_6625		;65c3
L_65C5:
	ld a,(ix+005h)		;65c5   ; los demas: 0x28 o 0x2C segun el paso
	and 004h		;65c8
	ld a,028h		;65ca
	jr z,L_65D0		;65cc
L_65CE:
	add a,004h		;65ce
L_65D0:
	or b			;65d0
	jp L_6625		;65d1
L_65D4:
	push hl			;65d4   ; muriendo: el dibujo de 0x826B mirando a Wiz
	ld hl,0826bh		;65d5
	ld c,(ix+003h)		;65d8
	ld b,000h		;65db
	add hl,bc			;65dd
	ld a,(hl)			;65de
	pop hl			;65df
	ld b,a			;65e0
	ld a,(ix+003h)		;65e1
	cp 004h		;65e4
	ld a,b			;65e6
	jr z,L_65FC		;65e7
	jr nc,L_6625		;65e9
	ld a,(ix+002h)		;65eb
	ld iy,0c004h		;65ee   ; 0xC004: Wiz: el estado (bit 0 el sentido; 2 de pie, 4 salto, 6 caida, 8 muerte)
	cp (iy+002h)		;65f2
	ld a,b			;65f5
	jr nc,L_6625		;65f6
	or 080h		;65f8
	jr L_6625		;65fa
L_65FC:
	bit 4,(ix+000h)		;65fc   ; el bit 4: mirando al otro lado
	jr z,L_6625		;6600
	or 080h		;6602
	jr L_6625		;6604
L_6606:
	ld a,(ix+003h)		;6606   ; saltando: 0x5C el tipo 3, si no 0x38
	cp 003h		;6609
	jr nz,L_6611		;660b
	ld a,05ch		;660d
	jr L_6625		;660f
L_6611:
	ld a,038h		;6611
	jr L_6625		;6613
L_6615:
	push hl			;6615   ; cayendo: el dibujo de 0x8273
	ld c,(ix+003h)		;6616
	ld b,000h		;6619
	ld hl,08273h		;661b
	add hl,bc			;661e
	ld a,(hl)			;661f
	pop hl			;6620
	jr L_6625		;6621
L_6623:
	ld a,040h		;6623
L_6625:
	push hl			;6625   ; el color del tipo (0x825E)
	ld hl,0825eh		;6626   ; 0x825E: el color de cada tipo
	ld c,(ix+003h)		;6629
	ld b,000h		;662c
	add hl,bc			;662e
	ld c,(hl)			;662f   ; C = el color
	pop hl			;6630
	jp pon_sprite		;6631   ; -> Escribe un sprite en HL: Y (ix+1), X (ix+2), dibujo B, color C
enemigo_de_turno:		; IX = el enemigo de este cuadro (0xC099)
	ld a,(0c099h)		;6634   ; uno distinto por cuadro: 0xC013 + (0xC099 & 3) x 16
	and 003h		;6637
	rlca			;6639
	rlca			;663a
	rlca			;663b
	rlca			;663c
	ld ix,0c013h		;663d   ; 0xC013: los 4 enemigos (16 bytes cada uno)
	ld e,a			;6641
	ld d,000h		;6642
	add ix,de		;6644
	ret			;6646
pinta_wiz:		; Los sprites de Wiz (sombrero y cuerpo) en 0x1B20
	ld ix,0c004h		;6647   ; 0xC004: Wiz: el estado (bit 0 el sentido; 2 de pie, 4 salto, 6 caida, 8 muerte)
	call pinta_atrapado		;664b   ; el enemigo atrapado
	ld hl,01b20h		;664e   ; los sprites 8 y 9
	ld a,(ix+000h)		;6651
	and a			;6654
	jr z,dos_fuera		;6655   ; -> Dos sprites fuera
	ld a,(ix+008h)		;6657   ; sin vidas, quitado
	and a			;665a
	jr nz,L_6666		;665b
	ld (ix+000h),a		;665d
dos_fuera:		; Dos sprites fuera
	call sprite_fuera		;6660   ; Sprite fuera (Y = 0xD1) y HL al siguiente
	jp sprite_fuera		;6663   ; -> Sprite fuera (Y = 0xD1) y HL al siguiente
L_6666:
	ld a,(0c069h)		;6666   ; la zona 7: el vuelo del final
	cp 007h		;6669
	jp z,wiz_vuela_final		;666b   ; -> En la zona 7, Wiz sale volando (tabla 0x816C)
	ld a,(0c113h)		;666e   ; invencible: otros sprites
	and a			;6671
	jp nz,pinta_wiz_invencible		;6672   ; -> Wiz invencible: 4 sprites que parpadean
	ld a,(ix+001h)		;6675
	call escribe_vram		;6678   ; WRTVRM de A en HL y HL + 1
	ld a,(ix+002h)		;667b
	call escribe_vram		;667e   ; WRTVRM de A en HL y HL + 1
	ld a,(ix+000h)		;6681   ; muerto: los dibujos de la muerte
	cp 008h		;6684
	jp z,L_66EE		;6686
	and 006h		;6689   ; de pie: 0 o 8 (el paso) mirando a su lado
	sub 002h		;668b
	jr nz,L_66AA		;668d
	ld a,(ix+003h)		;668f
	and a			;6692
	jr z,L_66A0		;6693
	ld a,(ix+005h)		;6695
	and 008h		;6698
	ld a,000h		;669a
	jr z,L_66A0		;669c
	add a,008h		;669e
L_66A0:
	bit 0,(ix+000h)		;66a0   ; el bit 0: el sentido; al reves, el dibujo con el bit 7 (los espejos desde el 32)
	jr z,L_66C7		;66a4
	or 080h		;66a6
	jr L_66C7		;66a8
L_66AA:
	cp 002h		;66aa   ; saltando 0x18; cayendo 0x10, 0x18 o 0x20 segun la cuenta
	ld a,018h		;66ac
	jr nz,L_66A0		;66ae
	ld a,(ix+005h)		;66b0
	cp 00ah		;66b3
	jr c,L_66C3		;66b5
	cp 01eh		;66b7
	jr c,L_66BF		;66b9
	ld a,020h		;66bb
	jr L_66A0		;66bd
L_66BF:
	ld a,018h		;66bf
	jr L_66A0		;66c1
L_66C3:
	ld a,010h		;66c3
	jr L_66A0		;66c5
L_66C7:
	ld c,a			;66c7   ; el sombrero (color 0x0B) y, 15 pixeles mas abajo, el cuerpo (dibujo + 4) con su color (0xC152)
	call escribe_vram		;66c8   ; WRTVRM de A en HL y HL + 1
	ld a,00bh		;66cb
	call escribe_vram		;66cd   ; WRTVRM de A en HL y HL + 1
	ld a,(ix+001h)		;66d0
	add a,00fh		;66d3
	call escribe_vram		;66d5   ; WRTVRM de A en HL y HL + 1
	ld a,(ix+002h)		;66d8
	call escribe_vram		;66db   ; WRTVRM de A en HL y HL + 1
	ld a,c			;66de
	add a,004h		;66df
	call escribe_vram		;66e1   ; WRTVRM de A en HL y HL + 1
	ld a,(0c152h)		;66e4   ; 0xC152: el color del cuerpo de Wiz
	call escribe_vram		;66e7   ; WRTVRM de A en HL y HL + 1
	call dos_fuera		;66ea   ; Dos sprites fuera
	ret			;66ed
L_66EE:
	ld a,(ix+005h)		;66ee   ; la muerte: 0x68, 0x70 y 0x78 segun la cuenta
	cp 010h		;66f1
	jr nc,L_6704		;66f3
	cp 00ah		;66f5
	jr nc,L_6700		;66f7
	or a			;66f9
	jr z,L_6708		;66fa
	ld a,078h		;66fc
	jr L_66C7		;66fe
L_6700:
	ld a,070h		;6700
	jr L_66C7		;6702
L_6704:
	ld a,068h		;6704
	jr L_66C7		;6706
L_6708:
	ld a,070h		;6708
	call escribe_vram		;670a   ; WRTVRM de A en HL y HL + 1
	inc hl			;670d
	ld a,0d1h		;670e
	call escribe_vram		;6710   ; WRTVRM de A en HL y HL + 1
	ret			;6713
wiz_vuela_final:		; En la zona 7, Wiz sale volando (tabla 0x816C)
	ld a,(ix+009h)		;6714   ; la zona 7: sube con la tabla 0x816C
	ld c,a			;6717
	ld b,000h		;6718
	push hl			;671a
	ld hl,0816ch		;671b
	add hl,bc			;671e
	ld a,(hl)			;671f
	pop hl			;6720
	cp 080h		;6721
	jr z,L_6736		;6723
	add a,(ix+001h)		;6725
	ld (ix+001h),a		;6728
	ld a,080h		;672b
	ld c,00bh		;672d
	call pon_sprite		;672f   ; Escribe un sprite en HL: Y (ix+1), X (ix+2), dibujo B, color C
	inc (ix+009h)		;6732
	ret			;6735
L_6736:
	ld a,008h		;6736   ; al acabar, la zona 8
	ld (0c069h),a		;6738   ; 0xC069: la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)
	ld a,090h		;673b
	ld (0c00dh),a		;673d   ; 0xC00D: la cuenta de la escena
	ret			;6740
pinta_atrapado:		; El enemigo atrapado junto a Wiz (dibujo 0x38, color 0x0D)
	ld hl,01b74h		;6741   ; el sprite 29
	ld a,(0c0efh)		;6744   ; 0xC0EF: un enemigo atrapado va con Wiz
	or a			;6747
	jp z,sprite_fuera		;6748   ; -> Sprite fuera (Y = 0xD1) y HL al siguiente
	ld a,038h		;674b   ; el dibujo 0x38, color 0x0D, mirando como Wiz
	bit 0,(ix+000h)		;674d
	jr z,L_6755		;6751
	or 080h		;6753
L_6755:
	ld c,00dh		;6755
	jp pon_sprite		;6757   ; -> Escribe un sprite en HL: Y (ix+1), X (ix+2), dibujo B, color C
pinta_wiz_invencible:		; Wiz invencible: 4 sprites que parpadean
	ld a,(0c0deh)		;675a   ; los dibujos 0-0x0C o 0x10-0x1C cada 4 cuadros
	and 004h		;675d
	ld b,000h		;675f
	jr z,L_6765		;6761
	ld b,010h		;6763
L_6765:
	xor a			;6765
	add a,b			;6766
	ld d,a			;6767
	ld a,004h		;6768
	add a,b			;676a
	ld e,a			;676b
	push bc			;676c
	ld bc,00b0bh		;676d
	call pon_dos_sprites		;6770   ; Dos sprites, uno encima del otro: D y E dibujos, B y C colores
	pop bc			;6773
	ld a,008h		;6774
	add a,b			;6776
	ld d,a			;6777
	ld a,00ch		;6778
	add a,b			;677a
	ld e,a			;677b
	ld bc,00606h		;677c
	call pon_dos_sprites		;677f   ; Dos sprites, uno encima del otro: D y E dibujos, B y C colores
	ret			;6782
mueve_jefe:		; El jefe: anda, salta, lanza bolas o muere a trozos
	ld ix,0c0f3h		;6783   ; el jefe en marcha
	ld a,(ix+000h)		;6787   ; en marcha
	or a			;678a
	ret z			;678b
	ld a,(0c003h)		;678c   ; la espera entre pasos: 0x1C, 0x14 o 0x0F segun la ronda
	or a			;678f
	ld b,01ch		;6790   ; la ronda 1: 0x1C
	jr z,L_679B		;6792
	dec a			;6794
	ld b,014h		;6795   ; la ronda 2: 0x14
	jr z,L_679B		;6797
	ld b,00fh		;6799   ; la ronda 3: 0x0F
L_679B:
	ld a,(0c087h)		;679b   ; 0xC087: la espera del jefe
	cp b			;679e
	jr nc,L_67A6		;679f
	ld hl,0c087h		;67a1   ; 0xC087: la espera del jefe
	inc (hl)			;67a4
	ret			;67a5
L_67A6:
	xor a			;67a6
	ld (0c087h),a		;67a7   ; 0xC087: la espera del jefe
	ld a,(ix+000h)		;67aa   ; estado 1: muere
	dec a			;67ad
	jp z,jefe_muere		;67ae   ; -> El jefe se deshace: borra bits de la cara al azar, con sonido
	cp 004h		;67b1   ; estados 2-3: cada 64 cuadros abre la boca y lanza la bola
	jr nc,L_67C6		;67b3
	ld a,(0c0deh)		;67b5   ; 0xC0DE: la cuenta de cuadros (16 bits)
	and 040h		;67b8
	rlca			;67ba
	rlca			;67bb
	ld (ix+003h),a		;67bc
	or a			;67bf
	jr z,L_67C6		;67c0
	call jefe_dispara		;67c2   ; El jefe lanza su bola (0xC11D) hacia Wiz
	ret			;67c5
L_67C6:
	ld a,(0c10ah)		;67c6   ; con la parada no se mueve
	and a			;67c9
	ret nz			;67ca
	call pinta_jefe_mapa		;67cb   ; el jefe en el mapa
	ld a,(ix+000h)		;67ce
	and 00eh		;67d1
	cp 002h		;67d3
	jr z,L_67DC		;67d5
	cp 004h		;67d7
	jr z,jefe_salta		;67d9   ; -> El salto del jefe (tabla 0x81E6)
	ret			;67db
L_67DC:
	ld a,(0c069h)		;67dc   ; estados 2-3: anda; 4-5: salta
	and a			;67df
	dec a			;67e0
	jr z,L_67E9		;67e1
	ld a,(ix+004h)		;67e3   ; la cuenta de pasos; a cero, salta
	or a			;67e6
	jr z,L_6825		;67e7
L_67E9:
	dec (ix+004h)		;67e9
jefe_a_su_lado:		; El jefe una casilla a su lado; en los bordes da la vuelta
	ld a,001h		;67ec   ; una casilla a su lado
	bit 0,(ix+000h)		;67ee
	jr nz,L_67F6		;67f2
	neg		;67f4
L_67F6:
	add a,(ix+002h)		;67f6
	ld (ix+002h),a		;67f9
	sub 006h		;67fc   ; en los bordes (0x06-0x14) da la vuelta
	cp 00fh		;67fe
	ret c			;6800
	ld a,(ix+000h)		;6801
	xor 001h		;6804
	ld (ix+000h),a		;6806
	and 001h		;6809   ; y la cara mira al otro lado
	jp z,pinta_cara_jefe		;680b   ; -> La cara del jefe en los tercios 2 y 3 de los patrones (0x9946, 0x1E0 bytes)
	di			;680e
	ld de,00b00h		;680f   ; los colores del lado contrario
	call colorea_jefe		;6812   ; Los colores de la cara del jefe (0x9946 + 0x10)
	ld de,01300h		;6815
	call colorea_jefe		;6818   ; Los colores de la cara del jefe (0x9946 + 0x10)
	ei			;681b
	ret			;681c
colorea_jefe:		; Los colores de la cara del jefe (0x9946 + 0x10)
	ld b,00fh		;681d
	ld hl,09946h		;681f
	jp sprites_espejo		;6822   ; -> B dibujos de 32 bytes copiados al reves (mirando al otro lado)
L_6825:
	ld a,(ix+000h)		;6825   ; salta
	and 001h		;6828
	or 004h		;682a
	ld (ix+000h),a		;682c
	ld (ix+004h),000h		;682f
	ret			;6833
jefe_salta:		; El salto del jefe (tabla 0x81E6)
	ld hl,081e6h		;6834   ; 0x81E6: la curva del salto
	ld b,000h		;6837   ; el paso del salto
	ld c,(ix+004h)		;6839
	add hl,bc			;683c
	ld a,(hl)			;683d
	cp 080h		;683e   ; 0x80: aterriza
	jr z,L_684F		;6840
	add a,(ix+001h)		;6842   ; la Y con el paso
	ld (ix+001h),a		;6845
	call jefe_a_su_lado		;6848   ; y una casilla a su lado
	inc (ix+004h)		;684b   ; el paso siguiente
	ret			;684e
L_684F:
	call aleatorio		;684f   ; en el suelo: 0x0A-0x11 pasos antes del siguiente salto
	and 007h		;6852
	add a,00ah		;6854
	ld (ix+004h),a		;6856
	ld a,(ix+000h)		;6859
	and 001h		;685c
	or 002h		;685e
	ld (ix+000h),a		;6860
	ret			;6863
pinta_jefe_mapa:		; El dibujo del jefe en el mapa (0x81F8) en su sitio
	ld hl,081f8h		;6864   ; 0x81F8: el dibujo del jefe en el mapa (bloque)
	ld d,(ix+002h)		;6867
	ld e,(ix+001h)		;686a
	call pinta_bloque		;686d   ; Bloque de HL (ancho, alto y bytes) en la pantalla
	ret			;6870
jefe_muere:		; El jefe se deshace: borra bits de la cara al azar, con sonido
	ld c,0feh		;6871   ; cada paso borra bits al azar de la cara (tercios 2 y 3)
	ld hl,00b00h		;6873
L_6876:
	inc (ix+004h)		;6876
	ld a,(ix+004h)		;6879
	cp 00fh		;687c   ; a los 15 pasos, acaba
	jp nc,L_68AF		;687e
	push hl			;6881
	ld hl,08c49h		;6882   ; el sonido de cada paso
	call suena		;6885   ; Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
	pop hl			;6888
	ld de,001e0h		;6889
	push hl			;688c
L_688D:
	call aleatorio		;688d   ; un bit al azar
	and 007h		;6890
	inc a			;6892
	ld b,a			;6893
	ld a,c			;6894
L_6895:
	rlca			;6895
	djnz L_6895		;6896
	ld b,a			;6898
	call 0004ah		;6899   ; BIOS RDVRM - Reads the content of VRAM | RDVRM: el byte de la cara
	and b			;689c
	call escribe_vram		;689d   ; WRTVRM de A en HL y HL + 1
	dec de			;68a0
	ld a,d			;68a1
	or e			;68a2
	jr nz,L_688D		;68a3
	pop hl			;68a5
	ld a,h			;68a6
	add a,008h		;68a7
	ld h,a			;68a9
	cp 018h		;68aa
	jr c,L_6876		;68ac
	ret			;68ae
L_68AF:
	call pinta_jefe_mapa		;68af   ; el jefe en el mapa
	xor a			;68b2   ; el jefe acabado
	ld (0c0f1h),a		;68b3   ; 0xC0F1: el jefe en marcha
	ld (0c0f3h),a		;68b6   ; 0xC0F3: el jefe: el estado
	ld (0c0f2h),a		;68b9   ; 0xC0F2: el jefe pedido
	ld a,(0c069h)		;68bc   ; en las zonas 1, 2 y 4 queda vencido
	dec a			;68bf
	jr z,L_68C8		;68c0
	dec a			;68c2
	jr z,L_68C8		;68c3
	cp 002h		;68c5
	ret nz			;68c7
L_68C8:
	ld a,(0c069h)		;68c8   ; 0xC069: la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)
	ld hl,0c077h		;68cb   ; 0xC077: el jefe de la zona 1 vencido
	dec a			;68ce
	jr z,L_68D6		;68cf
	inc hl			;68d1
	dec a			;68d2
	jr z,L_68D6		;68d3
	inc hl			;68d5
L_68D6:
	ld a,001h		;68d6
	ld (hl),a			;68d8
	ld (0c07fh),a		;68d9   ; escena parada: el bonus de 5000 y el cofre
	call bonus_del_dragon		;68dc   ; DRAGON DIED! y BONUS 5000 PTS: 5000 puntos fijos, de 10 en 10 (el TIME no se toca)
	call pon_cofre_jefe		;68df   ; El cofre del jefe vencido en la casilla (0x0E, 0x10)
	xor a			;68e2
	ld (0c07fh),a		;68e3   ; 0xC07F: la escena parada (no se mueve nada)
	ret			;68e6
mueve_salida:		; La zona 5: la pantalla corre sola y Wiz con ella; al final, el mensaje
	ld a,(0c0deh)		;68e7   ; cada 8 cuadros
	and 007h		;68ea
	ret nz			;68ec
	ld a,(0c069h)		;68ed   ; 0xC069: la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)
	cp 005h		;68f0
	ret nz			;68f2
	ld a,(0c0d2h)		;68f3   ; la cuenta de la salida
	and a			;68f6
	ret z			;68f7
	dec a			;68f8
	ld (0c0d2h),a		;68f9   ; 0xC0D2: la cuenta de la salida
	cp 017h		;68fc   ; al principio, los dibujos de la salida
	jr c,L_6903		;68fe
	call pinta_salida		;6900   ; Los dibujos de la salida (0xBF2E, 0xBF8E) en los tres tercios
L_6903:
	ld bc,0025fh		;6903   ; el mapa una columna a la izquierda
	ld de,0c179h		;6906   ; 0xC179: el mapa de la pantalla en RAM (32 x 19)
	ld hl,0c17ah		;6909   ; 0xC17A: el mapa de la pantalla, +1
	ldir		;690c
	ld de,(0c0d3h)		;690e   ; la columna de la salida
	ld hl,0c196h		;6912   ; 0xC196: el mapa, columna 29
	call mete_columna		;6915   ; Copia una columna de 19 casillas de DE al mapa en HL (el 0 no se copia)
	ld (0c0d3h),de		;6918   ; 0xC0D3: el puntero de la salida
	ld a,(0c006h)		;691c   ; Wiz se queda en su sitio
	sub 008h		;691f
	ld (0c006h),a		;6921   ; 0xC006: Wiz: la X
	call pinta_mapa		;6924   ; Copia el mapa de RAM (19 filas x 28 columnas desde 0xC17B) a la pantalla 0x1842
	ld a,(0c0d2h)		;6927   ; 0xC0D2: la cuenta de la salida
	and a			;692a
	ret nz			;692b
	call pinta_wiz		;692c   ; acabada: Wiz de nuevo
	xor a			;692f
	ld (0c07fh),a		;6930   ; 0xC07F: la escena parada (no se mueve nada)
	ld a,(0c097h)		;6933   ; con menos de 3 llaves (objeto 8): SORRY! RETURN TO EARTH!, Wiz se va y vuelve a empezar la misma ronda
	cp 003h		;6936
	ret nc			;6938
	ld hl,0860dh		;6939
	call pinta_textos		;693c   ; Textos (columna, fila, texto) hasta 0xFF
	ld a,001h		;693f
	ld (0c05dh),a		;6941   ; 0xC05D: 1: repetir la misma ronda (RETURN TO EARTH)
	ld (0c07fh),a		;6944   ; 0xC07F: la escena parada (no se mueve nada)
	jp a_zona7		;6947   ; -> Pasa a la zona 7 (Wiz se va volando)
pinta_salida:		; Los dibujos de la salida (0xBF2E, 0xBF8E) en los tres tercios
	ld de,00180h		;694a   ; el mismo dibujo en las filas 0x180, 0x980 y 0x1180 (un tercio cada una)
	call copia_salida		;694d   ; Copia los patrones y colores de la salida a un tercio
	ld de,00980h		;6950
	call copia_salida		;6953   ; Copia los patrones y colores de la salida a un tercio
	ld de,01180h		;6956
copia_salida:		; Copia los patrones y colores de la salida a un tercio
	push de			;6959   ; 0x60 bytes de patrones
	ld hl,0bf2eh		;695a
	ld bc,00060h		;695d
	call 0005ch		;6960   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop de			;6963
	set 5,d		;6964   ; y sus colores (+0x2000)
	ld hl,0bf8eh		;6966
	ld bc,00060h		;6969
	jp 0005ch		;696c   ; BIOS LDIRVM - Block transfers to VRAM from memory
pon_puente:		; El objeto 8: pone las casillas del puente una a una (0x8112)
	ld a,(0c0d1h)		;696f   ; el objeto 8 en marcha
	and a			;6972
	ret z			;6973
	ld a,(0c0deh)		;6974   ; cada 64 cuadros un tramo
	and 03fh		;6977
	ret nz			;6979
	ld a,(0c0d0h)		;697a   ; 5 tramos
	cp 005h		;697d
	jr c,L_6986		;697f
	xor a			;6981
	ld (0c0d1h),a		;6982   ; 0xC0D1: el objeto 8 pedido
	ret			;6985
L_6986:
	ld ix,08112h		;6986   ; 0x8112: la casilla de cada tramo (columna, fila)
	sla a		;698a
	ld e,a			;698c
	ld d,000h		;698d
	add ix,de		;698f
	ld d,(ix+000h)		;6991
	ld e,(ix+001h)		;6994
	call direccion_mapa		;6997   ; DE = 0xC179 + E x 32 + D (el mapa en RAM)
	push de			;699a
	pop ix		;699b
	ld (ix+000h),0ceh		;699d   ; las casillas 0xCE y 0xCD
	ld (ix+001h),0cdh		;69a1
	ld hl,0c0d0h		;69a5   ; 0xC0D0: el tramo del objeto 8
	inc (hl)			;69a8
	ld hl,08ecdh		;69a9   ; un sonido por tramo
	call suena		;69ac   ; Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
	jp mapa_cambiado		;69af   ; -> Pide repintar el mapa de la pantalla (0xC0E1 = 1)
parpadea_mensaje:		; En la zona 5 parpadea el mensaje 0x8305
	ld a,(0c0deh)		;69b2   ; cada 16 cuadros
	and 00fh		;69b5
	ret nz			;69b7
	ld a,(0c069h)		;69b8   ; 0xC069: la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)
	cp 005h		;69bb
	ret nz			;69bd
	ld a,(0c0d2h)		;69be   ; 0xC0D2: la cuenta de la salida
	and a			;69c1
	ret nz			;69c2
	ld hl,08305h		;69c3   ; el mensaje 0x8305 o el 0x830F, alternos
	ld bc,0000ah		;69c6
	ld a,(0c0deh)		;69c9   ; 0xC0DE: la cuenta de cuadros (16 bits)
	and 010h		;69cc
	jr z,pinta_mensaje		;69ce   ; -> Un bloque de mensaje de HL en la fila 0x10, columna 0x18
	add hl,bc			;69d0
pinta_mensaje:		; Un bloque de mensaje de HL en la fila 0x10, columna 0x18
	ld de,01810h		;69d1   ; en la fila 0x10, columna 0x18
	call pinta_bloque		;69d4   ; Bloque de HL (ancho, alto y bytes) en la pantalla
	ret			;69d7
mensaje_final:		; El texto del final (0x841B) letra a letra
	ld a,(0c080h)		;69d8   ; el texto del final pedido
	and a			;69db
	ret z			;69dc
	ld hl,0841bh		;69dd   ; 0x841B: 25 lineas de 11 letras
	ld e,004h		;69e0
	ld b,019h		;69e2
L_69E4:
	push bc			;69e4
	ld a,b			;69e5
	ld d,00ah		;69e6
	cp 00dh		;69e8   ; la linea 0x0D: el texto de la ronda 3 se queda aqui
	jr nz,L_69FB		;69ea
	ld a,(0c003h)		;69ec   ; 0xC003: la ronda (0-2)
	cp 002h		;69ef
	jr z,L_6A20		;69f1
	ld hl,0841bh		;69f3
	ld de,00a04h		;69f6
	jr L_6A18		;69f9
L_69FB:
	ld (0c081h),a		;69fb   ; 11 letras, una cada 0x20 esperas
	ld b,00bh		;69fe
L_6A00:
	push de			;6a00
	ld e,020h		;6a01
	call espera		;6a03   ; Espera E x 256 vueltas
	pop de			;6a06
	ld a,(0c081h)		;6a07   ; 0xC081: la fila del mensaje del final
	cp 00dh		;6a0a   ; las primeras lineas se borran con espacios (0x40)
	ld a,040h		;6a0c
	jr c,L_6A11		;6a0e
	ld a,(hl)			;6a10
L_6A11:
	call pinta_caracter		;6a11   ; A en la pantalla (fila E, columna D); D + 1
	inc hl			;6a14
	djnz L_6A00		;6a15
	inc e			;6a17
L_6A18:
	pop bc			;6a18
	djnz L_69E4		;6a19
	xor a			;6a1b
	ld (0c080h),a		;6a1c   ; 0xC080: el mensaje del final
	ret			;6a1f
L_6A20:
	pop bc			;6a20
	xor a			;6a21
	ld (0c080h),a		;6a22   ; 0xC080: el mensaje del final
	ret			;6a25
final_de_ronda:		; La zona 6: siguiente ronda o, tras la tercera, los puntos de las vidas y los creditos
	ld a,(0c069h)		;6a26   ; la zona 6
	cp 006h		;6a29
	ret nz			;6a2b
	ld a,(0c080h)		;6a2c   ; 0xC080: el mensaje del final
	and a			;6a2f
	ret nz			;6a30
	ld a,(0c003h)		;6a31   ; rondas 1 y 2: la siguiente
	cp 002h		;6a34
	jr nc,L_6A76		;6a36
	inc a			;6a38
	ld (0c003h),a		;6a39   ; 0xC003: la ronda (0-2)
	ld hl,08ecdh		;6a3c   ; el sonido 0x8ECD (el de los objetos)
	call suena		;6a3f   ; Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
	ld a,(0c003h)		;6a42   ; el mensaje 0x8323 (ronda 1) o 0x832D (ronda 2)
	dec a			;6a45
	ld hl,08323h		;6a46
	jr z,L_6A4E		;6a49
	ld hl,0832dh		;6a4b
L_6A4E:
	call pinta_mensaje		;6a4e   ; Un bloque de mensaje de HL en la fila 0x10, columna 0x18
	ld de,00300h		;6a51
	call espera_larga		;6a54   ; Espera D x 256 vueltas de E
	ld hl,085cah		;6a57   ; el texto 0x85CA
	call pinta_textos		;6a5a   ; Textos (columna, fila, texto) hasta 0xFF
	xor a			;6a5d
	ld (0c05dh),a		;6a5e   ; 0xC05D: 1: repetir la misma ronda (RETURN TO EARTH)
a_zona7:		; Pasa a la zona 7 (Wiz se va volando)
	ld de,00c00h		;6a61   ; la zona 7: Wiz sale volando
	call espera_larga		;6a64   ; Espera D x 256 vueltas de E
	ld a,007h		;6a67
	ld (0c069h),a		;6a69   ; 0xC069: la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)
	xor a			;6a6c
	ld (0c00dh),a		;6a6d   ; 0xC00D: la cuenta de la escena
	ld hl,08e1fh		;6a70   ; el sonido que baja (0x8E1F): Wiz sale volando
	jp suena		;6a73   ; -> Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
L_6A76:
	ld de,00600h		;6a76   ; ronda 3: los mensajes 0x8319 y 0x8305
	call espera_larga		;6a79   ; Espera D x 256 vueltas de E
	ld hl,08319h		;6a7c
	call pinta_mensaje		;6a7f   ; Un bloque de mensaje de HL en la fila 0x10, columna 0x18
	ld de,00800h		;6a82
	call espera_larga		;6a85   ; Espera D x 256 vueltas de E
	ld hl,08305h		;6a88
	call pinta_mensaje		;6a8b   ; Un bloque de mensaje de HL en la fila 0x10, columna 0x18
	call pinta_mapa		;6a8e   ; Copia el mapa de RAM (19 filas x 28 columnas desde 0xC17B) a la pantalla 0x1842
	ld hl,084cfh		;6a91   ; el texto del final 0x84CF
	call pinta_textos		;6a94   ; Textos (columna, fila, texto) hasta 0xFF
	ld c,064h		;6a97   ; 100 x 10: 1000 sumas de 100 puntos con sonido
L_6A99:
	push bc			;6a99
	ld hl,08cf5h		;6a9a
	call suena		;6a9d   ; Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
	pop bc			;6aa0
	ld b,00ah		;6aa1   ; 10 sumas
L_6AA3:
	push bc			;6aa3
	ld bc,00000h		;6aa4
	ld de,00100h		;6aa7
	call suma_puntos		;6aaa   ; Suma los puntos de C, B, D, E (cifras) y da vida extra en cada tramo
	call pinta_puntos		;6aad   ; Los puntos (y el record si los pasan)
	pop bc			;6ab0
	ld e,00ah		;6ab1
	call espera		;6ab3   ; Espera E x 256 vueltas
	djnz L_6AA3		;6ab6
	dec c			;6ab8
	jr nz,L_6A99		;6ab9
	ld hl,08d2bh		;6abb   ; la musica del final de la partida
	call suena		;6abe   ; Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
	ld hl,082fdh		;6ac1   ; 4 casillas de 0x82FD en el mapa (fila 14)
	ld ix,0c34fh		;6ac4   ; 0xC34F: el mapa, fila 14 columna 22
	ld de,00020h		;6ac8
	ld b,004h		;6acb
L_6ACD:
	ld a,(hl)			;6acd
	ld (ix+000h),a		;6ace
	inc hl			;6ad1
	ld a,(hl)			;6ad2
	ld (ix+001h),a		;6ad3
	add ix,de		;6ad6
	inc hl			;6ad8
	djnz L_6ACD		;6ad9
	ld hl,01b20h		;6adb   ; 0x1B20: atributos de sprites, el 8
	call dos_fuera		;6ade   ; Dos sprites fuera
	call quita_sprites		;6ae1   ; Los 32 sprites fuera
	call pinta_mapa		;6ae4   ; Copia el mapa de RAM (19 filas x 28 columnas desde 0xC17B) a la pantalla 0x1842
	xor a			;6ae7   ; los creditos
	ld (0c05eh),a		;6ae8   ; 0xC05E: la linea de los creditos
	call creditos		;6aeb   ; Los creditos suben por la pantalla (textos de 0x6BA8)
L_6AEE:
	call algun_boton		;6aee   ; espera un boton
	jr z,L_6AEE		;6af1
	ld a,001h		;6af3
	ld (0c082h),a		;6af5   ; 0xC082: la partida acabada
	ld a,(0c061h)		;6af8   ; alterna 0xC061 en cada final
	xor 001h		;6afb
	ld (0c061h),a		;6afd   ; 0xC061: alterna en cada final; con 1, sin enemigos
	xor a			;6b00
	ld (0c003h),a		;6b01   ; 0xC003: la ronda (0-2)
	ret			;6b04
pinta_titulo:		; El dibujo del titulo (0xBCFE) en los tres tercios
	ld de,00300h		;6b05   ; el titulo en los tres tercios
	call copia_titulo		;6b08   ; Los patrones del titulo y sus colores por filas (tabla 0x8523)
	ld de,00b00h		;6b0b
	call copia_titulo		;6b0e   ; Los patrones del titulo y sus colores por filas (tabla 0x8523)
	ld de,01300h		;6b11
copia_titulo:		; Los patrones del titulo y sus colores por filas (tabla 0x8523)
	push de			;6b14
	ld hl,0bcfeh		;6b15   ; 0xBCFE: 0x230 bytes de patrones del titulo
	ld bc,00230h		;6b18
	call 0005ch		;6b1b   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop de			;6b1e
	set 5,d		;6b1f
	ex de,hl			;6b21   ; los colores: una tabla de (fila, color) en 0x8523
	ld bc,00230h		;6b22
	xor a			;6b25
	ld (0c060h),a		;6b26   ; 0xC060: la fila del dibujo del final
	ld ix,08523h		;6b29
L_6B2D:
	ld a,c			;6b2d   ; cada 8 bytes, la fila siguiente
	and 007h		;6b2e
	ld a,(0c060h)		;6b30   ; 0xC060: la fila del dibujo del final
	jr nz,L_6B39		;6b33
	inc a			;6b35
	ld (0c060h),a		;6b36   ; 0xC060: la fila del dibujo del final
L_6B39:
	cp (ix+000h)		;6b39   ; al pasar la fila de la tabla, el color siguiente
	jr c,L_6B42		;6b3c
	inc ix		;6b3e
	inc ix		;6b40
L_6B42:
	ld a,(ix+001h)		;6b42   ; el color de la fila
	call escribe_vram		;6b45   ; WRTVRM de A en HL y HL + 1
	dec bc			;6b48   ; los 0x230 bytes
	ld a,b			;6b49
	or c			;6b4a
	jr nz,L_6B2D		;6b4b
	ret			;6b4d
creditos:		; Los creditos suben por la pantalla (textos de 0x6BA8)
	ld b,018h		;6b4e   ; 0x18 pasos
L_6B50:
	push bc			;6b50
	ld de,00300h		;6b51
	call espera_larga		;6b54   ; Espera D x 256 vueltas de E
	ld hl,0c199h		;6b57   ; el mapa sube una fila
	ld de,0c179h		;6b5a   ; 0xC179: el mapa de la pantalla en RAM (32 x 19)
	ld b,012h		;6b5d
L_6B5F:
	push bc			;6b5f
	ld bc,00020h		;6b60
	ldir		;6b63
	pop bc			;6b65
	djnz L_6B5F		;6b66
	ld bc,00020h		;6b68   ; la fila de abajo en blanco
	ld hl,0c3b9h		;6b6b   ; 0xC3B9: el mapa, fila 18
L_6B6E:
	ld (hl),040h		;6b6e
	inc hl			;6b70
	djnz L_6B6E		;6b71
	ld a,(0c05eh)		;6b73   ; de la linea 8 en adelante, el texto de la tabla 0x6BA8
	cp 008h		;6b76
	jr c,L_6B98		;6b78
	sub 008h		;6b7a
	sla a		;6b7c
	ld c,a			;6b7e
	ld b,000h		;6b7f
	ld ix,06ba8h		;6b81
	add ix,bc		;6b85
	ld h,(ix+001h)		;6b87
	ld l,(ix+000h)		;6b8a
	ld a,(hl)			;6b8d
	or a			;6b8e
	jr z,L_6B98		;6b8f
	ld c,a			;6b91   ; su longitud y sus letras, en la fila 18 columna 4
	inc hl			;6b92
	ld de,0c3bdh		;6b93   ; 0xC3BD: el mapa, fila 18 columna 4
	ldir		;6b96
L_6B98:
	call pinta_mapa		;6b98   ; el mapa a la pantalla
	pop bc			;6b9b
	ld a,(0c05eh)		;6b9c   ; 0xC05E: la linea de los creditos
	inc a			;6b9f
	ld (0c05eh),a		;6ba0   ; 0xC05E: la linea de los creditos
	dec b			;6ba3
	jp nz,L_6B50		;6ba4
	ret			;6ba7

; ----------------------------------------------------------------------
; DATOS creditos_punteros: Los creditos (0x6B4E): 16 punteros a las lineas,
;   desde la linea 8 de la subida
;   0x6ba8..0x6bc8  (32 bytes)
DATA_creditos_punteros:
	defb 0c8h,06bh,0e0h,06bh,0e1h,06bh,0f6h,06bh,0f7h,06bh,010h,06ch,011h,06ch,02ah,06ch	; 6ba8  .k.k.k.k.k.l.l*l
	defb 02bh,06ch,042h,06ch,043h,06ch,05ah,06ch,05bh,06ch,06eh,06ch,06fh,06ch,070h,06ch	; 6bb8  +lBlClZl[lnlolpl

; ----------------------------------------------------------------------
; DATOS creditos_textos: Las lineas de los creditos: longitud y letras (0x40
;   espacio, 0x5D guion, 0x5F punto); "WIZARD-WIZ HAS COME TO / RESCUE THE
;   BEAUTIFUL / PRINCESS.WITH YOUR HELP / HIS DEEDS WILL BE RECOR- / DED IN
;   HISTORY AND HIS / NAME WILL LIVE ON AS A / FRIEND OF JUSTICE."; un 0 es
;   una linea en blanco
;   0x6bc8..0x6c71  (169 bytes)
DATA_creditos_textos:
	defb 017h,040h,057h,049h,05ah,041h,052h,044h,05dh,057h,049h,05ah,040h,048h,041h,053h	; 6bc8  .@WIZARD]WIZ@HAS
	defb 040h,043h,04fh,04dh,045h,040h,054h,04fh,000h,014h,052h,045h,053h,043h,055h,045h	; 6bd8  @COME@TO..RESCUE
	defb 040h,054h,048h,045h,040h,042h,045h,041h,055h,054h,049h,046h,055h,04ch,000h,018h	; 6be8  @THE@BEAUTIFUL..
	defb 050h,052h,049h,04eh,043h,045h,053h,053h,05fh,057h,049h,054h,048h,040h,059h,04fh	; 6bf8  PRINCESS_WITH@YO
	defb 055h,052h,040h,048h,045h,04ch,050h,00eh,000h,018h,048h,049h,053h,040h,044h,045h	; 6c08  UR@HELP...HIS@DE
	defb 045h,044h,053h,040h,057h,049h,04ch,04ch,040h,042h,045h,040h,052h,045h,043h,04fh	; 6c18  EDS@WILL@BE@RECO
	defb 052h,05dh,000h,016h,044h,045h,044h,040h,049h,04eh,040h,048h,049h,053h,054h,04fh	; 6c28  R]..DED@IN@HISTO
	defb 052h,059h,040h,041h,04eh,044h,040h,048h,049h,053h,000h,016h,04eh,041h,04dh,045h	; 6c38  RY@AND@HIS..NAME
	defb 040h,057h,049h,04ch,04ch,040h,04ch,049h,056h,045h,040h,04fh,04eh,040h,041h,053h	; 6c48  @WILL@LIVE@ON@AS
	defb 040h,041h,000h,012h,046h,052h,049h,045h,04eh,044h,040h,04fh,046h,040h,04ah,055h	; 6c58  @A..FRIEND@OF@JU
	defb 053h,054h,049h,043h,045h,05fh,000h,000h,000h	; 6c68  STICE_...

; ======================================================================
; CODIGO 0x6c71..0x7059  (1000 bytes)
; ======================================================================


mueve_zona8:		; La zona 8: Wiz baja; tras RETURN TO EARTH la misma ronda otra vez, si no la siguiente con los dragones y las llaves a cero
	ld a,(0c069h)		;6c71   ; la zona 8
	cp 008h		;6c74
	ret nz			;6c76
	ld a,(0c00dh)		;6c77   ; la cuenta de bajar
	and a			;6c7a
	jr z,L_6C88		;6c7b
	dec a			;6c7d
	ld (0c00dh),a		;6c7e   ; 0xC00D: la cuenta de la escena
	call baja_zona3		;6c81   ; el mapa baja una fila
	call mapa_cambiado		;6c84   ; Pide repintar el mapa de la pantalla (0xC0E1 = 1)
	ret			;6c87
L_6C88:
	ld a,(0c05dh)		;6c88   ; 0xC05D = 1 (RETURN TO EARTH): la misma ronda desde el principio, con los dragones vencidos y las llaves
	and a			;6c8b
	jr z,L_6CA3		;6c8c
	xor a			;6c8e
	ld (0c05dh),a		;6c8f   ; 0xC05D: 1: repetir la misma ronda (RETURN TO EARTH)
	ld a,001h		;6c92   ; repite la entrada
	ld (0c08ch),a		;6c94   ; 0xC08C: repetir la entrada
	call carga_graficos		;6c97   ; los graficos y el dibujo del objeto 8
	call pinta_objeto8		;6c9a   ; El dibujo del objeto 8 segun las llaves que haya: una, dos o tres (0xBAD6)
	call empieza_ronda		;6c9d   ; la ronda desde el principio
	jp entra_en_ronda		;6ca0   ; -> Vuelve a la zona 0 donde se guardo
L_6CA3:
	ld b,008h		;6ca3   ; las 8 marcas de jefes vencidos y llaves a cero
	ld hl,0c077h		;6ca5   ; 0xC077: el jefe de la zona 1 vencido
	call a_cero		;6ca8   ; B bytes a cero desde HL
	call carga_graficos		;6cab   ; los graficos de nuevo
	call pinta_objeto8		;6cae   ; El dibujo del objeto 8 segun las llaves que haya: una, dos o tres (0xBAD6)
	ld a,001h		;6cb1   ; vuelve a empezar la ronda (siguiente)
	ld (0c05ch),a		;6cb3   ; 0xC05C: volver a empezar la ronda
	ld (0c08ch),a		;6cb6   ; 0xC08C: repetir la entrada
	call empieza_ronda		;6cb9   ; La ronda: los tramos (0x7A46), las puertas (0x7E21), los cofres (0x811C) y el TIME
	call vuelve_a_entrar		;6cbc   ; Sprites, vidas y la zona 0 desde la posicion guardada, con la entrada de Wiz
	ret			;6cbf
bonus_del_dragon:		; DRAGON DIED! y BONUS 5000 PTS: 5000 puntos fijos, de 10 en 10 (el TIME no se toca)
	ld hl,08502h		;6cc0   ; DRAGON DIED! y BONUS 5000 PTS (texto 0x8502)
	call pinta_textos		;6cc3   ; Textos (columna, fila, texto) hasta 0xFF
	ld e,050h		;6cc6
	call espera		;6cc8   ; Espera E x 256 vueltas
	ld c,032h		;6ccb   ; 50 x 10: 500 sumas de 10 puntos (la cifra de las decenas) con sonido
L_6CCD:
	push bc			;6ccd
	ld hl,08cf5h		;6cce
	call suena		;6cd1   ; Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
	pop bc			;6cd4
	ld b,00ah		;6cd5
L_6CD7:
	push bc			;6cd7
	ld bc,00000h		;6cd8
	ld de,00001h		;6cdb
	call suma_puntos		;6cde   ; Suma los puntos de C, B, D, E (cifras) y da vida extra en cada tramo
	call pinta_puntos		;6ce1   ; Los puntos (y el record si los pasan)
	pop bc			;6ce4
	ld e,00ah		;6ce5
	call espera		;6ce7   ; Espera E x 256 vueltas
	djnz L_6CD7		;6cea
	dec c			;6cec
	jr nz,L_6CCD		;6ced
	ret			;6cef
pon_cofre_jefe:		; El cofre del jefe vencido en la casilla (0x0E, 0x10)
	ld de,00e10h		;6cf0   ; el cofre en la fila 0x0E, columna 0x10
	ld (0c619h),de		;6cf3   ; 0xC619: el cofre: la casilla
	call direccion_mapa		;6cf7   ; DE = 0xC179 + E x 32 + D (el mapa en RAM)
	push de			;6cfa
	pop ix		;6cfb
	ld (ix+000h),0e0h		;6cfd
	ld (ix+001h),0e1h		;6d01
	ld (ix+020h),0e2h		;6d05
	ld (ix+021h),0e3h		;6d09
	ld a,040h		;6d0d   ; debajo, 4 casillas en blanco
	ld (0c61bh),a		;6d0f   ; 0xC61B: lo que habia debajo del cofre (4 casillas)
	ld (0c61ch),a		;6d12
	ld (0c61dh),a		;6d15
	ld (0c61eh),a		;6d18
	ld a,001h		;6d1b
	ld (0c0d8h),a		;6d1d   ; 0xC0D8: el cofre en pantalla
	ld (0c0e1h),a		;6d20   ; 0xC0E1: el mapa cambiado (hay que pintarlo)
	ret			;6d23
jefe_dispara:		; El jefe lanza su bola (0xC11D) hacia Wiz
	ld a,(0c11dh)		;6d24   ; sin otra bola en marcha
	and a			;6d27
	ret nz			;6d28
	ld b,002h		;6d29   ; la bola: el paso 2 a la derecha
	ld h,(ix+002h)		;6d2b
	ld l,(ix+001h)		;6d2e
	call casilla_a_pixel		;6d31   ; (H, L) casilla -> pixeles
	bit 0,(ix+000h)		;6d34   ; mirando al otro lado, 32 pixeles mas alla
	jr z,L_6D3E		;6d38
	ld a,020h		;6d3a
	add a,h			;6d3c
	ld h,a			;6d3d
L_6D3E:
	ld iy,0c004h		;6d3e   ; 0xC004: Wiz: el estado (bit 0 el sentido; 2 de pie, 4 salto, 6 caida, 8 muerte)
	ld a,(0c006h)		;6d42   ; hacia Wiz: el paso -2 si esta a la izquierda
	sub h			;6d45
	jr nc,L_6D4E		;6d46
	neg		;6d48
	dec b			;6d4a
	dec b			;6d4b
	dec b			;6d4c
	dec b			;6d4d
L_6D4E:
	ld a,(iy+001h)		;6d4e   ; sube (1) o baja (2) segun la Y de Wiz
	sub l			;6d51
	ld c,001h		;6d52
	jr nc,L_6D57		;6d54
	inc c			;6d56
L_6D57:
	ld a,010h		;6d57
	add a,l			;6d59
	ld l,a			;6d5a
	ld iy,0c11dh		;6d5b   ; la bola: estado, Y, X, paso
	ld (iy+000h),c		;6d5f
	ld (iy+001h),l		;6d62
	ld (iy+002h),h		;6d65
	ld (iy+003h),b		;6d68
	ld hl,08c49h		;6d6b   ; el sonido del jefe
	jp suena		;6d6e   ; -> Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
mueve_bola_jefe:		; La bola del jefe
	ld ix,0c11dh		;6d71   ; 0xC11D: la bola del jefe
	ld a,(ix+000h)		;6d75
	or a			;6d78
	ret z			;6d79
	ld a,(ix+002h)		;6d7a   ; fuera de la pantalla, se quita
	sub 010h		;6d7d
	cp 0d0h		;6d7f
	jr nc,L_6D8C		;6d81
	ld a,(ix+001h)		;6d83
	sub 010h		;6d86
	cp 097h		;6d88
	jr c,L_6D91		;6d8a
L_6D8C:
	ld (ix+000h),000h		;6d8c
	ret			;6d90
L_6D91:
	ld a,(ix+003h)		;6d91   ; la X con su paso; la Y baja o sube un pixel
	add a,(ix+002h)		;6d94
	ld (ix+002h),a		;6d97
	ld a,(ix+000h)		;6d9a
	dec a			;6d9d
	ret z			;6d9e
	dec (ix+001h)		;6d9f
	ret			;6da2
pinta_bola_jefe:		; El sprite de la bola del jefe
	ld ix,0c11dh		;6da3   ; 0xC11D: la bola del jefe
	ld hl,01b18h		;6da7   ; el sprite 6
	ld a,(ix+000h)		;6daa
	or a			;6dad
	jp z,dos_fuera		;6dae   ; -> Dos sprites fuera
	jp L_4471		;6db1
pinta_jefe:		; El jefe en el mapa segun su estado (0x8337, 0x26 bytes cada dibujo)
	ld ix,0c0f3h		;6db4   ; el jefe vivo
	ld a,(ix+000h)		;6db8
	cp 002h		;6dbb
	ret c			;6dbd
	ld hl,01b18h		;6dbe   ; 0x1B18: atributos de sprites, el 6
	ld a,(ix+004h)		;6dc1   ; el dibujo: la boca abierta (bit 0 de ix+3) y su sentido
	and 001h		;6dc4
	bit 0,(ix+003h)		;6dc6
	jr z,L_6DCE		;6dca
	ld a,002h		;6dcc
L_6DCE:
	bit 0,(ix+000h)		;6dce   ; mirando al otro lado: 3 dibujos mas alla
	jr z,L_6DD6		;6dd2
	add a,003h		;6dd4
L_6DD6:
	ld hl,08337h		;6dd6   ; 0x8337: 0x26 bytes por dibujo
	ld bc,00026h		;6dd9
	or a			;6ddc
L_6DDD:
	jr z,L_6DE3		;6ddd   ; el dibujo A
	add hl,bc			;6ddf
	dec a			;6de0
	jr L_6DDD		;6de1
L_6DE3:
	ld d,(ix+002h)		;6de3   ; en su casilla del mapa
	ld e,(ix+001h)		;6de6
	call pinta_bloque		;6de9   ; Bloque de HL (ancho, alto y bytes) en la pantalla
	ret			;6dec
pon_musica_zona:		; La musica de la zona (0xC0CB, tabla 0x873D)
	ld a,(0c0cbh)		;6ded   ; 0x873D: la musica de cada zona
	add a,a			;6df0
	ld e,a			;6df1
	ld d,000h		;6df2
	ld hl,0873dh		;6df4
	add hl,de			;6df7
	ld a,(hl)			;6df8
	inc hl			;6df9
	ld h,(hl)			;6dfa
	ld l,a			;6dfb
	jp suena		;6dfc   ; -> Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)

; ----------------------------------------------------------------------
; ===== SONIDO =====
; ----------------------------------------------------------------------
toca_sonido:		; Cada cuadro: los tres canales
	ld a,(0c09ah)		;6dff   ; el sonido encendido
	and a			;6e02
	ret z			;6e03
	ld ix,0c09bh		;6e04   ; 0xC09B: el canal A del sonido (16 bytes)
	call toca_canal		;6e08   ; Un canal: cuando acaba la nota, la siguiente
	ld ix,0c0abh		;6e0b   ; 0xC0AB: el canal B del sonido
	call toca_canal		;6e0f   ; Un canal: cuando acaba la nota, la siguiente
	ld ix,0c0bbh		;6e12   ; 0xC0BB: el canal C del sonido
toca_canal:		; Un canal: cuando acaba la nota, la siguiente
	dec (ix+003h)		;6e16   ; la cuenta de la nota; a cero, la siguiente
	ret nz			;6e19
	call cierra_canal		;6e1a   ; calla el canal
	ld l,(ix+004h)		;6e1d
	ld h,(ix+005h)		;6e20
L_6E23:
	ld a,(hl)			;6e23   ; el byte: 0xF_ orden; 0x0_ silencio; 0x1_-0xE_ nota (octava y nota)
	inc hl			;6e24   ; B = el byte
	ld b,a			;6e25
	and 0f0h		;6e26   ; 0x0_: silencio
	jr z,L_6E54		;6e28
	cp 0f0h		;6e2a   ; 0xF_: orden
	jr z,L_6E61		;6e2c
	sub 010h		;6e2e   ; la octava x 24 + la nota x 2: el indice en la tabla de periodos 0x95CE
	ld d,a			;6e30   ; (alto - 1) x 1,5 = la octava x 24 (el alto viene x 16)
	rrca			;6e31
	add a,d			;6e32
	ld d,a			;6e33
	ld a,b			;6e34
	and 00fh		;6e35   ; + la nota x 2
	add a,a			;6e37
	add a,d			;6e38
	ld e,a			;6e39
	ld d,000h		;6e3a
	push hl			;6e3c
	ld hl,095ceh		;6e3d
	add hl,de			;6e40
	ld e,(hl)			;6e41   ; el periodo
	inc hl			;6e42
	ld a,(ix+000h)		;6e43   ; el registro del periodo del canal (fino y grueso)
	call 00093h		;6e46   ; BIOS WRTPSG - Writes data to PSG-register
	di			;6e49
	ld e,(hl)			;6e4a   ; el grueso
	inc a			;6e4b   ; el registro siguiente
	call 00093h		;6e4c   ; BIOS WRTPSG - Writes data to PSG-register
	di			;6e4f
	call abre_canal		;6e50   ; abre el canal
	pop hl			;6e53   ; HL = la lista
L_6E54:
	ld a,(hl)			;6e54   ; el byte siguiente: la duracion
	inc hl			;6e55
	ld (ix+003h),a		;6e56
	ld (ix+004h),l		;6e59
	ld (ix+005h),h		;6e5c
	ei			;6e5f
	ret			;6e60
L_6E61:
	ld a,b			;6e61   ; 0xF0-0xFD: el volumen (registro 8 + canal) con el byte siguiente
	and 00fh		;6e62   ; 0xF0-0xFD: escribe el registro del PSG del nibble bajo con el byte siguiente
	cp 00eh		;6e64   ; 0xFE
	jr z,L_6E73		;6e66
	jr nc,L_6E8F		;6e68   ; 0xFF
	ld e,(hl)			;6e6a
	inc hl			;6e6b
	call 00093h		;6e6c   ; BIOS WRTPSG - Writes data to PSG-register
	di			;6e6f
	jp L_6E23		;6e70   ; el byte siguiente
L_6E73:
	ld a,(ix+002h)		;6e73   ; 0xFE: repite (cuenta, direccion)
	and a			;6e76
	jr nz,L_6E7D		;6e77
	ld a,(hl)			;6e79
	ld (ix+002h),a		;6e7a
L_6E7D:
	inc hl			;6e7d   ; la cuenta de la repeticion
	dec (ix+002h)		;6e7e
	jr z,L_6E8A		;6e81
	ld a,(hl)			;6e83   ; la direccion: vuelve atras
	inc hl			;6e84
	ld h,(hl)			;6e85
	ld l,a			;6e86
	jp L_6E23		;6e87
L_6E8A:
	inc hl			;6e8a   ; acabada la repeticion, sigue
	inc hl			;6e8b
	jp L_6E23		;6e8c
L_6E8F:
	ld a,(ix+001h)		;6e8f   ; 0xFF: salta a la direccion (vuelta) si el canal es de musica
	and a			;6e92
	jr z,L_6E9C		;6e93
	ld a,(hl)			;6e95
	inc hl			;6e96
	ld h,(hl)			;6e97
	ld l,a			;6e98
	jp L_6E23		;6e99
L_6E9C:
	push ix		;6e9c   ; el efecto acabado: el canal vuelve a la musica guardada (8 bytes mas alla)
	pop de			;6e9e
	ld hl,00008h		;6e9f
	ld c,l			;6ea2
	ld b,h			;6ea3
	add hl,de			;6ea4
	ldir		;6ea5
	ret			;6ea7
abre_canal:		; Quita el bit del canal en el mezclador (suena)
	push hl			;6ea8
	call bit_del_canal		;6ea9   ; A = el bit del canal en el mezclador; HL = su copia
	cpl			;6eac
	and (hl)			;6ead
	jr L_6EB5		;6eae
cierra_canal:		; Pone el bit del canal en el mezclador (calla)
	push hl			;6eb0
	call bit_del_canal		;6eb1   ; A = el bit del canal en el mezclador; HL = su copia
	or (hl)			;6eb4
L_6EB5:
	ld (hl),a			;6eb5
	pop hl			;6eb6
	ld e,a			;6eb7
	ld a,007h		;6eb8   ; el registro 7: el mezclador
	jp 00093h		;6eba   ; BIOS WRTPSG - Writes data to PSG-register
bit_del_canal:		; A = el bit del canal en el mezclador; HL = su copia
	ld a,(ix+000h)		;6ebd   ; el canal 0 -> bit 1; 1 -> 2; 2 -> 3 (con el acarreo)
	cp 001h		;6ec0
	adc a,000h		;6ec2
	ld hl,0c053h		;6ec4   ; 0xC053: la copia del registro 7 del PSG (el mezclador)
	ret			;6ec7
suena:		; Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
	di			;6ec8   ; con el sonido apagado (demostracion) no suena nada
	ld a,(0c09ah)		;6ec9   ; 0xC09A: el sonido encendido
	and a			;6ecc
	ret z			;6ecd
	push bc			;6ece
	push de			;6ecf
	push iy		;6ed0
	ld b,(hl)			;6ed2   ; el primer byte: los canales que usa
	inc hl			;6ed3
	ld iy,0c09bh		;6ed4   ; 0xC09B: el canal A del sonido (16 bytes)
	call suena_canal		;6ed8   ; Un canal de la musica HL
	ld iy,0c0abh		;6edb   ; 0xC0AB: el canal B del sonido
	call suena_canal		;6edf   ; Un canal de la musica HL
	ld iy,0c0bbh		;6ee2   ; 0xC0BB: el canal C del sonido
	call suena_canal		;6ee6   ; Un canal de la musica HL
	ld a,0b8h		;6ee9   ; el mezclador: tonos de los tres canales abiertos, ruido cerrado
	ld (0c053h),a		;6eeb   ; 0xC053: la copia del registro 7 del PSG (el mezclador)
	ld e,a			;6eee
	ld a,007h		;6eef
	call 00093h		;6ef1   ; BIOS WRTPSG - Writes data to PSG-register
	pop iy		;6ef4
	pop de			;6ef6
	pop bc			;6ef7
	ret			;6ef8
suena_canal:		; Un canal de la musica HL
	inc b			;6ef9   ; B: los canales que quedan; si no le toca, nada
	djnz L_6F10		;6efa
	ld a,(iy+001h)		;6efc   ; el canal de efecto (iy+1 <> 0): guarda la musica que tenia
	and a			;6eff
	jr z,L_6F10		;6f00
	push hl			;6f02
	push iy		;6f03
	pop de			;6f05
	ld hl,00008h		;6f06
	ld c,l			;6f09
	ld b,h			;6f0a
	add hl,de			;6f0b
	ex de,hl			;6f0c
	ldir		;6f0d
	pop hl			;6f0f
L_6F10:
	ld e,(hl)			;6f10   ; la direccion de la lista del canal
	inc hl			;6f11   ; la direccion de la lista
	ld d,(hl)			;6f12
	inc hl			;6f13
	ld (iy+001h),b		;6f14   ; iy+1: 1 si es efecto; la cuenta a 1 para empezar ya
	ld (iy+002h),000h		;6f17   ; sin repeticion
	ld (iy+003h),001h		;6f1b   ; la cuenta: suena ya
	ld (iy+004h),e		;6f1f   ; el puntero
	ld (iy+005h),d		;6f22
	ld (iy+006h),e		;6f25   ; guarda tambien el principio (para repetir)
	ld (iy+007h),d		;6f28   ; y el principio
	ld a,(iy+000h)		;6f2b   ; el volumen del canal a 0x0F
	rrca			;6f2e   ; el registro del volumen: 8 + el canal
	add a,008h		;6f2f
	ld e,00fh		;6f31   ; el volumen 0x0F
	call 00093h		;6f33   ; BIOS WRTPSG - Writes data to PSG-register
	di			;6f36
	ret			;6f37
calla:		; Volumen 0 en los tres canales
	ld a,008h		;6f38   ; los registros 8, 9 y 10: el volumen de cada canal a E
	call 00093h		;6f3a   ; BIOS WRTPSG - Writes data to PSG-register
	di			;6f3d
	ld a,009h		;6f3e
	call 00093h		;6f40   ; BIOS WRTPSG - Writes data to PSG-register
	di			;6f43
	ld a,00ah		;6f44
	jp 00093h		;6f46   ; BIOS WRTPSG - Writes data to PSG-register

; ----------------------------------------------------------------------
; ===== TITULO =====
; ----------------------------------------------------------------------
prepara_titulo:		; La pantalla del titulo
	ld a,0ffh		;6f49   ; la interrupcion solo con el sonido
	ld (0c0cch),a		;6f4b   ; 0xC0CC: la interrupcion sin juego
	call borra_pantalla		;6f4e   ; La pantalla de nombres a 0x40 (en blanco)
	ld (06febh),a		;6f51   ; escribe en la ROM: no hace nada
	ld bc,00107h		;6f54   ; R#7 = 1: el borde negro
	call 00047h		;6f57   ; BIOS WRTVDP - Writes data in the VDP-register
	call quita_sprites		;6f5a   ; Los 32 sprites fuera
	call carga_sprites		;6f5d   ; Los dibujos de los sprites (0x9000) y sus espejos
	jp pinta_titulo		;6f60   ; -> El dibujo del titulo (0xBCFE) en los tres tercios
titulo:		; El titulo: colores que cambian, los trucos y el boton; sin el, la demostracion
	call prepara_titulo		;6f63   ; La pantalla del titulo
	ld hl,0858ch		;6f66   ; los textos del titulo (0x858C)
	call pinta_textos		;6f69   ; Textos (columna, fila, texto) hasta 0xFF
	ld de,00605h		;6f6c
	ld hl,0852dh		;6f6f   ; el dibujo 0x852D en la fila 5 columna 6
	call pinta_bloque		;6f72   ; Bloque de HL (ancho, alto y bytes) en la pantalla
	ld a,080h		;6f75   ; 0x80 vueltas hasta la demostracion
	ld (0c001h),a		;6f77   ; 0xC001: la cuenta del titulo hasta la demostracion
L_6F7A:
	ld e,040h		;6f7a   ; la espera de cada vuelta
	call espera		;6f7c   ; Espera E x 256 vueltas
	ld a,(0c089h)		;6f7f   ; el color de las dos filas de la palabra cambia: 0x8589, tres colores
	cp 003h		;6f82
	jr c,L_6F8A		;6f84
	xor a			;6f86
	ld (0c089h),a		;6f87   ; 0xC089: el color del titulo
L_6F8A:
	ld hl,08589h		;6f8a
	ld c,a			;6f8d
	ld b,000h		;6f8e
	add hl,bc			;6f90
	ld a,(hl)			;6f91
	ld hl,02300h		;6f92   ; el tercio 1, desde 0x2300: 0xB8 bytes
	call rellena_b8		;6f95   ; 0xB8 bytes de A en la VRAM
	ld hl,02b00h		;6f98   ; el tercio 2, desde 0x2B00
	call rellena_b8		;6f9b   ; 0xB8 bytes de A en la VRAM
	ld hl,0c089h		;6f9e   ; 0xC089: el color del titulo
	inc (hl)			;6fa1
	call pinta_m		;6fa2   ; la M del truco
	call truco_palanca		;6fa5   ; el truco de la palanca
	ld a,(0c05bh)		;6fa8   ; con la M, el boton B elige la ronda de salida (1-3)
	and a			;6fab
	jr z,L_6FCA		;6fac
	ld a,003h		;6fae
	call 000d8h		;6fb0   ; BIOS GTTRIG - Returns current trigger status
	cp 0ffh		;6fb3
	jr nz,L_6FCA		;6fb5
	ld a,(0c003h)		;6fb7   ; 0xC003: la ronda (0-2)
	inc a			;6fba
	cp 003h		;6fbb
	jr c,L_6FC0		;6fbd
	xor a			;6fbf
L_6FC0:
	ld (0c003h),a		;6fc0   ; 0xC003: la ronda (0-2)
	inc a			;6fc3   ; la cifra en la fila 0, columna 2
	ld de,00200h		;6fc4
	call pinta_caracter		;6fc7   ; A en la pantalla (fila E, columna D); D + 1
L_6FCA:
	ld hl,0c001h		;6fca   ; acabadas las vueltas, la demostracion
	dec (hl)			;6fcd
	jr nz,L_6FD6		;6fce
	ld a,001h		;6fd0
	ld (0c000h),a		;6fd2   ; 0xC000: la demostracion en curso
	ret			;6fd5
L_6FD6:
	call algun_boton		;6fd6   ; un boton: la partida
	jr z,L_6F7A		;6fd9
	ld a,001h		;6fdb
	ld (0c002h),a		;6fdd   ; 0xC002: bit 0: la partida sigue (quedan vidas)
	xor a			;6fe0   ; 0xC0D5: las teclas 1, 5 y 0 pulsadas a la vez
	ld (0c0d5h),a		;6fe1   ; 0xC0D5: el truco 1-5-0
	ld (0c000h),a		;6fe4   ; 0xC000: la demostracion en curso
	ld de,00002h		;6fe7   ; el 1 (fila 0, bit 1)
	call tecla_pulsada		;6fea   ; NZ si en la fila D de la matriz esta pulsado el bit E
	ret z			;6fed
	ld de,00020h		;6fee   ; el 5 (fila 0, bit 5)
	call tecla_pulsada		;6ff1   ; NZ si en la fila D de la matriz esta pulsado el bit E
	ret z			;6ff4
	ld de,00001h		;6ff5   ; el 0 (fila 0, bit 0)
	call tecla_pulsada		;6ff8   ; NZ si en la fila D de la matriz esta pulsado el bit E
	ret z			;6ffb
	ld a,001h		;6ffc   ; las tres: el truco
	ld (0c0d5h),a		;6ffe   ; 0xC0D5: el truco 1-5-0
	ret			;7001
rellena_b8:		; 0xB8 bytes de A en la VRAM
	ld b,0b8h		;7002
L_7004:
	call escribe_vram		;7004   ; B bytes de A
	djnz L_7004		;7007
	ret			;7009
truco_palanca:		; El truco de la palanca 1: 6 direcciones de la tabla 0x81F1 encienden la M (0xC05B)
	ld a,001h		;700a   ; GTSTCK 1: la palanca 1
	call 000d5h		;700c   ; BIOS GTSTCK - Returns the joystick status
	or a			;700f
	ld d,a			;7010
	jr nz,L_7018		;7011
	xor a			;7013   ; suelta: lista para la siguiente
	ld (0c076h),a		;7014   ; 0xC076: la palanca 1 ya leida
	ret			;7017
L_7018:
	ld a,(0c076h)		;7018   ; una vez por pulsacion
	and a			;701b
	ret nz			;701c
	ld a,001h		;701d
	ld (0c076h),a		;701f   ; 0xC076: la palanca 1 ya leida
	ld a,(0c075h)		;7022   ; la direccion que toca (0x81F1)
	ld hl,081f1h		;7025
	ld c,a			;7028
	ld b,000h		;7029
	add hl,bc			;702b
	ld a,(hl)			;702c
	cp d			;702d   ; distinta: vuelve a empezar
	jr z,L_7035		;702e
	xor a			;7030
	ld (0c075h),a		;7031   ; 0xC075: el paso del truco de la palanca
	ret			;7034
L_7035:
	inc c			;7035   ; la siguiente; con las 6, la M cambia
	ld a,c			;7036
	ld (0c075h),a		;7037   ; 0xC075: el paso del truco de la palanca
	cp 006h		;703a
	ret c			;703c
	ld a,(0c05bh)		;703d   ; 0xC05B: el truco de invencible (la M del titulo)
	xor 001h		;7040
	ld (0c05bh),a		;7042   ; 0xC05B: el truco de invencible (la M del titulo)
	ret			;7045
pinta_m:		; La M del truco en el titulo (o un espacio)
	ld (040a3h),a		;7046   ; escribe en la ROM: no hace nada
	ld a,(0c05bh)		;7049   ; 0xC05B: el truco de invencible (la M del titulo)
	and a			;704c
	ld a,04dh		;704d   ; 0x4D la M; 0x40 un espacio
	jr nz,L_7053		;704f
	ld a,040h		;7051
L_7053:
	ld de,00100h		;7053   ; en la fila 0, columna 1
	jp pinta_caracter		;7056   ; -> A en la pantalla (fila E, columna D); D + 1

; ----------------------------------------------------------------------
; DATOS sin_llamar_7059: 19 bytes de codigo que no llama nadie: sumaria a los
;   puntos tantas veces como vidas (ld hl,0xC00C ... call 0x70FB)
;   0x7059..0x706c  (19 bytes)
DATA_sin_llamar_7059:
	defb 021h,00ch,0c0h,00eh,001h,011h,000h,000h,07eh,0a7h,0c8h,0c5h,0d5h,0cdh,0fbh,070h	; 7059  !.......~......p
	defb 0d1h,0c1h,0c9h	; 7069

; ======================================================================
; CODIGO 0x706c..0x718c  (288 bytes)
; ======================================================================


pinta_1up:		; El 1UP del marcador, que parpadea
	ld hl,084a1h		;706c   ; 0x84A1 (1UP) o 0x863B (en blanco), en la fila 0 columna 4
	ld de,00400h		;706f
	ld a,(0c0e0h)		;7072   ; 0xC0E0: el parpadeo del 1UP
	and a			;7075
	jp nz,pinta_texto		;7076   ; -> Texto de HL (longitud y bytes) en la pantalla (fila E, columna D)
	ld hl,0863bh		;7079
	jp pinta_texto		;707c   ; -> Texto de HL (longitud y bytes) en la pantalla (fila E, columna D)
espera_ready:		; La cuenta del READY: el texto y la ronda
	ld hl,(0c15eh)		;707f   ; la cuenta del READY
	dec hl			;7082
	ld (0c15eh),hl		;7083   ; 0xC15E: la espera del READY
	ld a,l			;7086
	or h			;7087
	jp z,pinta_mapa		;7088   ; acabada: el mapa
	ld a,l			;708b   ; cada 32 cuadros: el texto que parpadea
	and 01fh		;708c
	jr z,L_70A8		;708e
	cp 00ch		;7090
	ret nz			;7092
	ld hl,08631h		;7093   ; los textos 0x8631 y la ronda en (0x13, 0x0A)
	call pinta_textos		;7096   ; Textos (columna, fila, texto) hasta 0xFF
	ld de,0130ah		;7099
	ld a,(0c003h)		;709c   ; 0xC003: la ronda (0-2)
	inc a			;709f
	call pinta_caracter		;70a0   ; A en la pantalla (fila E, columna D); D + 1
	ld hl,0862ah		;70a3   ; READY (0x862A) o en blanco (0x863B), en (0x0D, 8)
	jr L_70AB		;70a6
L_70A8:
	ld hl,0863bh		;70a8
L_70AB:
	ld de,00d08h		;70ab
	jp pinta_texto		;70ae   ; -> Texto de HL (longitud y bytes) en la pantalla (fila E, columna D)
pinta_puntos:		; Los puntos (y el record si los pasan)
	ld a,(0c0dch)		;70b1   ; los puntos cambiaron
	and a			;70b4
	ret z			;70b5
	xor a			;70b6
	ld (0c0dch),a		;70b7   ; 0xC0DC: los puntos cambiados
	ld de,00201h		;70ba   ; en la fila 1, columna 2
	ld hl,0c068h		;70bd   ; 0xC068: los puntos (la cifra alta)
	push hl			;70c0
	call pinta_cifras		;70c1   ; 6 cifras desde HL hacia atras en la pantalla DE (sin ceros a la izquierda)
	pop de			;70c4
	ld hl,0c05ah		;70c5   ; los puntos contra el record
	ld b,006h		;70c8
L_70CA:
	ld a,(de)			;70ca   ; cifra a cifra, de la alta a la baja
	cp (hl)			;70cb
	ret c			;70cc   ; menor: no pasa
	jr nz,L_70D4		;70cd
	dec de			;70cf   ; igual: la siguiente
	dec hl			;70d0
	djnz L_70CA		;70d1
	ret			;70d3
L_70D4:
	ld c,b			;70d4   ; pasan: se copian al record
	ld b,000h		;70d5
	ex de,hl			;70d7
	lddr		;70d8
pinta_record:		; El record en la fila 1
	ld de,00c01h		;70da   ; el record en la fila 1, columna 0x0C
	ld hl,0c05ah		;70dd   ; 0xC05A: el record (la cifra alta)
pinta_cifras:		; 6 cifras desde HL hacia atras en la pantalla DE (sin ceros a la izquierda)
	ld b,006h		;70e0
L_70E2:
	ld a,(hl)			;70e2   ; los ceros de la izquierda en blanco
	dec hl			;70e3   ; de la cifra alta a la baja
	and a			;70e4
	jr nz,L_70F2		;70e5
	ld a,040h		;70e7   ; 0: un espacio
	call pinta_caracter		;70e9   ; A en la pantalla (fila E, columna D); D + 1
	djnz L_70E2		;70ec   ; las 6
	jr L_70F7		;70ee
L_70F0:
	ld a,(hl)			;70f0
	dec hl			;70f1
L_70F2:
	call pinta_caracter		;70f2   ; A en la pantalla (fila E, columna D); D + 1
	djnz L_70F0		;70f5
L_70F7:
	xor a			;70f7   ; y el 0 final (los puntos van por decenas)
	jp pinta_caracter		;70f8   ; -> A en la pantalla (fila E, columna D); D + 1
suma_puntos:		; Suma los puntos de C, B, D, E (cifras) y da vida extra en cada tramo
	ld hl,0c063h		;70fb   ; las 6 cifras: cada una con la suya y el acarreo
	ld a,006h		;70fe
L_7100:
	push af			;7100   ; la cifra con el acarreo
	ld a,e			;7101
	add a,(hl)			;7102
L_7103:
	ld (hl),a			;7103   ; mayor de 9: resta 10 y lleva una
	sub 00ah		;7104
	jr c,L_710B		;7106
	inc d			;7108
	jr L_7103		;7109
L_710B:
	inc hl			;710b   ; la cifra siguiente
	ld e,d			;710c   ; los sumandos corren: E <- D <- C <- B
	ld d,c			;710d
	ld c,b			;710e
	ld b,000h		;710f
	pop af			;7111
	dec a			;7112
	jr nz,L_7100		;7113
	ld a,0ffh		;7115   ; pintar los puntos
	ld (0c0dch),a		;7117   ; 0xC0DC: los puntos cambiados
	ld de,0c068h		;711a   ; los puntos de 0xC066 contra la proxima vida (0xC084)
	ld hl,0c086h		;711d   ; 0xC086: la proxima vida (cifra alta)
	ld b,003h		;7120
L_7122:
	ld a,(de)			;7122   ; los puntos contra la proxima vida, cifra a cifra
	dec de			;7123
	cp (hl)			;7124
	dec hl			;7125
	ret c			;7126
	jr nz,L_712B		;7127
	djnz L_7122		;7129
L_712B:
	ld hl,0c084h		;712b   ; la proxima vida 20.000 mas alla
	ld c,002h		;712e
	ld b,003h		;7130
	call suma_cifras		;7132   ; Suma C a B cifras de HL con acarreo
	jr z,L_713A		;7135
	dec hl			;7137
	ld (hl),0ffh		;7138
L_713A:
	ld hl,08e37h		;713a   ; el sonido de la vida extra
	call suena		;713d   ; Pone a sonar la musica o efecto de HL (numero de canales y una lista por canal)
	ld hl,0c00ch		;7140   ; una vida mas
	inc (hl)			;7143
pinta_vidas_ya:		; Pide repintar las vidas (0xC159 = 1)
	ld a,001h		;7144
	ld (0c159h),a		;7146   ; 0xC159: pintar las vidas
	ret			;7149
suma_cifras:		; Suma C a B cifras de HL con acarreo
	ld a,(hl)			;714a   ; la cifra + C
	add a,c			;714b
	ld c,0ffh		;714c
L_714E:
	inc c			;714e   ; C cuenta las decenas: el acarreo
	ld (hl),a			;714f
	sub 00ah		;7150
	jr nc,L_714E		;7152
	inc hl			;7154   ; la siguiente
	djnz suma_cifras		;7155
	inc c			;7157   ; Z si no hubo acarreo de la ultima
	dec c			;7158
	ret			;7159
pinta_vidas:		; Las vidas: hasta 3 sombreros (sprites en 0x1B50)
	ld a,(0c00ch)		;715a   ; las vidas que quedan (hasta 3 a la vista)
	ld d,a			;715d
	ld a,004h		;715e
	sub d			;7160
	jr nc,L_7164		;7161
	xor a			;7163
L_7164:
	ld d,a			;7164
	ld b,003h		;7165
	ld c,010h		;7167
	ld hl,01b50h		;7169   ; los sprites 20-22, en la Y 0xA8 desde la X 0x10
L_716C:
	ld a,d			;716c   ; el sombrero si quedan mas de B vidas
	cp b			;716d
	ld a,0d1h		;716e
	jr nc,L_7174		;7170
	ld a,0a8h		;7172   ; la Y 0xA8: el marcador
L_7174:
	call escribe_vram		;7174   ; WRTVRM de A en HL y HL + 1
	ld a,c			;7177
	call escribe_vram		;7178   ; WRTVRM de A en HL y HL + 1
	ld a,064h		;717b   ; el dibujo 0x64, color 0x0B
	call escribe_vram		;717d   ; WRTVRM de A en HL y HL + 1
	ld a,00bh		;7180
	call escribe_vram		;7182   ; WRTVRM de A en HL y HL + 1
	ld a,c			;7185
	add a,010h		;7186
	ld c,a			;7188
	djnz L_716C		;7189
	ret			;718b

; ----------------------------------------------------------------------
; DATOS sin_llamar_718c: 13 bytes de codigo que no llama nadie: dos topes (B
;   hasta 6, A hasta 7)
;   0x718c..0x7199  (13 bytes)
DATA_sin_llamar_718c:
	defb 078h,0feh,007h,0d8h,006h,006h,0c9h,0feh,008h,0d8h,03eh,007h,0c9h	; 718c  x.........>..

; ======================================================================
; CODIGO 0x7199..0x7a3e  (2213 bytes)
; ======================================================================


boton_de_salto:		; NZ con el boton de salto (en la demostracion, al azar)
	ld a,(0c000h)		;7199   ; en la partida, el mando
	and a			;719c
	jr nz,L_71A4		;719d
	call lee_salto		;719f   ; NZ con arriba o el boton 2
	and a			;71a2
	ret			;71a3
L_71A4:
	ld a,(0c0deh)		;71a4   ; en la demostracion, al azar cada 16 cuadros
	and 00fh		;71a7
	ret nz			;71a9
	call aleatorio		;71aa   ; A = un numero al azar (el registro R mezclado con 0xC011)
	and 003h		;71ad
	jp nz,si		;71af   ; -> A = 0xFF y NZ
	xor a			;71b2
	ret			;71b3
algun_boton:		; NZ con un boton (espacio o boton 1)
	call lee_boton		;71b4   ; NZ con el espacio o el boton 1
	and a			;71b7
	ret			;71b8
tecla_de_objeto:		; NZ con abajo (cambiar de objeto)
	call lee_abajo		;71b9   ; NZ con abajo en el teclado o la palanca 1
	and a			;71bc
	ret			;71bd
lee_salto:		; NZ con arriba o el boton 2
	xor a			;71be   ; GTSTCK 0: las teclas de cursor
	call 000d5h		;71bf   ; BIOS GTSTCK - Returns the joystick status
	and a			;71c2
	jr z,L_71CB		;71c3
	sub 003h		;71c5   ; 1, 2 u 8: arriba
	cp 005h		;71c7
	jr nc,si		;71c9   ; -> A = 0xFF y NZ
L_71CB:
	ld a,003h		;71cb   ; GTTRIG 3: el boton B de la palanca 1
	call 000d8h		;71cd   ; BIOS GTTRIG - Returns current trigger status
	cp 0ffh		;71d0
	jp z,si		;71d2   ; -> A = 0xFF y NZ
	ld a,001h		;71d5   ; GTSTCK 1: la palanca 1
	call 000d5h		;71d7   ; BIOS GTSTCK - Returns the joystick status
	or a			;71da
	jr z,L_71E3		;71db
	sub 003h		;71dd
	cp 005h		;71df
	jr nc,si		;71e1   ; -> A = 0xFF y NZ
L_71E3:
	xor a			;71e3
	ret			;71e4
lee_abajo:		; NZ con abajo en el teclado o la palanca 1
	ld a,(0c000h)		;71e5   ; 0xC000: la demostracion en curso
	and a			;71e8
	xor 001h		;71e9
	ret z			;71eb
	xor a			;71ec   ; abajo en el teclado o la palanca (no en la demostracion)
	call 000d5h		;71ed   ; BIOS GTSTCK - Returns the joystick status
	and a			;71f0
	jr z,L_71F8		;71f1
	cp 005h		;71f3
	jp z,si		;71f5   ; -> A = 0xFF y NZ
L_71F8:
	ld a,001h		;71f8
	call 000d5h		;71fa   ; BIOS GTSTCK - Returns the joystick status
	and a			;71fd
	jr z,L_71E3		;71fe
	cp 005h		;7200
	jp z,si		;7202   ; -> A = 0xFF y NZ
	jr L_71E3		;7205
lee_boton:		; NZ con el espacio o el boton 1
	xor a			;7207   ; GTTRIG 0: el espacio
	call 000d8h		;7208   ; BIOS GTTRIG - Returns current trigger status
	cp 0ffh		;720b
	jr z,si		;720d   ; -> A = 0xFF y NZ
	ld a,001h		;720f   ; GTTRIG 1: el boton A de la palanca 1
	call 000d8h		;7211   ; BIOS GTTRIG - Returns current trigger status
	cp 0ffh		;7214
	jp nz,L_71E3		;7216
si:		; A = 0xFF y NZ
	ld a,0ffh		;7219   ; el boton pulsado
	and a			;721b
	ret			;721c
tecla_pulsada:		; NZ si en la fila D de la matriz esta pulsado el bit E
	ld a,d			;721d   ; SNSMAT: el bit E de la fila D (pulsado = 0)
	call 00141h		;721e   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cpl			;7221
	and e			;7222
	ret z			;7223
	ld a,0ffh		;7224
	ret			;7226
demo_anda:		; En la demostracion: anda a la derecha pasado el cuadro 0x3C
	ld a,(0c0deh)		;7227   ; la demostracion anda a la derecha desde el cuadro 0x3C
	cp 03ch		;722a
	jr c,L_7231		;722c
	ld a,001h		;722e
	ret			;7230
L_7231:
	xor a			;7231
	ret			;7232
direccion:		; A = el sentido del mando: 1 derecha, 0xFF izquierda, 0 nada
	ld a,(0c000h)		;7233   ; en la demostracion, sin mando
	and a			;7236
	jr nz,demo_anda		;7237   ; -> En la demostracion: anda a la derecha pasado el cuadro 0x3C
	xor a			;7239   ; GTSTCK 0, y si no la palanca 1
	call 000d5h		;723a   ; BIOS GTSTCK - Returns the joystick status
	call sentido_del_mando		;723d   ; A = 1 derecha, 0xFF izquierda, 0 nada, del valor de GTSTCK
	and a			;7240
	ret nz			;7241
	ld a,001h		;7242
	call 000d5h		;7244   ; BIOS GTSTCK - Returns the joystick status
sentido_del_mando:		; A = 1 derecha, 0xFF izquierda, 0 nada, del valor de GTSTCK
	and a			;7247   ; 5-8: izquierda (0xFF); 2-4: derecha (1); 1: nada
	ret z			;7248
	dec a			;7249
	bit 2,a		;724a
	jr nz,L_7254		;724c
	and 003h		;724e
	ret z			;7250
	ld a,001h		;7251
	ret			;7253
L_7254:
	and 003h		;7254   ; la mitad izquierda: 0xFF
	ret z			;7256
	ld a,0ffh		;7257
	ret			;7259
prepara_pantalla:		; SCREEN 2, 16x16 sprites y los graficos
	call 00072h		;725a   ; BIOS INIGRP - Switches to SCREEN 2 (high resolution screen with 256*192 pixels) | INIGRP: SCREEN 2
	ld bc,00107h		;725d   ; R#7 = 1: el borde negro
	call 00047h		;7260   ; BIOS WRTVDP - Writes data in the VDP-register
	ld bc,0e201h		;7263   ; R#1 = 0xE2: pantalla encendida, interrupciones, sprites de 16x16
	call 00047h		;7266   ; BIOS WRTVDP - Writes data in the VDP-register
	call borra_pantalla		;7269   ; La pantalla de nombres a 0x40 (en blanco)
	call carga_sprites		;726c   ; Los dibujos de los sprites (0x9000) y sus espejos
carga_graficos:		; Los patrones y colores de los tres tercios
	ld de,00000h		;726f
	call carga_tercio		;7272   ; los tres tercios
	ld d,008h		;7275
	call carga_tercio		;7277   ; Los patrones (0x9646) y los colores (0x9E46, 0x9FF6) de un tercio
	ld d,010h		;727a
carga_tercio:		; Los patrones (0x9646) y los colores (0x9E46, 0x9FF6) de un tercio
	push de			;727c
	ld hl,09646h		;727d   ; 0x9646: los 256 patrones
	ld bc,00800h		;7280   ; los 256 patrones
	call 0005ch		;7283   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop hl			;7286   ; HL = el tercio
	push hl			;7287
	set 5,h		;7288   ; los colores: 0xF0 (blanco sobre transparente)
	ld bc,00300h		;728a   ; los colores de los caracteres 0-0x5F
	ld a,0f0h		;728d
	call 00056h		;728f   ; BIOS FILVRM - Fills VRAM with value
	pop de			;7292
	push de			;7293
	set 5,d		;7294   ; los colores del marcador desde el caracter 0x0A
	ld e,050h		;7296   ; el caracter 0x0A
	ld hl,09e46h		;7298
	ld bc,001b0h		;729b   ; 54 caracteres
	call 0005ch		;729e   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop de			;72a1
	push de			;72a2
	ld hl,02500h		;72a3   ; los colores desde el caracter 0xA0 (0x9FF6)
	add hl,de			;72a6   ; el caracter 0xA0 (0x500 + 0x2000)
	ex de,hl			;72a7
	ld hl,09ff6h		;72a8
	ld bc,00300h		;72ab   ; 96 caracteres
	call 0005ch		;72ae   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop de			;72b1
	ret			;72b2
carga_sprites:		; Los dibujos de los sprites (0x9000) y sus espejos
	ld hl,09000h		;72b3   ; los sprites 0-31 de 0x9000
	ld de,03800h		;72b6
	ld bc,00400h		;72b9
	push hl			;72bc
	call 0005ch		;72bd   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM: 1024 bytes de 0x9000 a 0x3800 (dibujos de sprites, el 0)
	pop hl			;72c0
	ld de,03c00h		;72c1   ; sus espejos desde el 32
	ld b,012h		;72c4
	call sprites_espejo		;72c6   ; B dibujos de 32 bytes copiados al reves (mirando al otro lado)
	ld hl,09400h		;72c9   ; los de 0x9400 desde el 50
	ld de,03e40h		;72cc
	ld bc,001c0h		;72cf
	jp 0005ch		;72d2   ; BIOS LDIRVM - Block transfers to VRAM from memory
sprites_espejo:		; B dibujos de 32 bytes copiados al reves (mirando al otro lado)
	push bc			;72d5   ; el espejo de un sprite de 16x16: las dos mitades cambiadas
	push hl			;72d6
	ld bc,00010h		;72d7
	add hl,bc			;72da
	call espejo_16		;72db   ; 16 bytes con los bits al reves
	ex (sp),hl			;72de
	call espejo_16		;72df   ; 16 bytes con los bits al reves
	pop hl			;72e2
	pop bc			;72e3
	djnz sprites_espejo		;72e4
	ret			;72e6
espejo_16:		; 16 bytes con los bits al reves
	ld c,010h		;72e7
L_72E9:
	push bc			;72e9
	push de			;72ea
	ld d,(hl)			;72eb   ; los bits del byte al reves
	inc hl			;72ec
	ex (sp),hl			;72ed
	xor a			;72ee
	ld b,008h		;72ef
L_72F1:
	rr d		;72f1
	rla			;72f3
	djnz L_72F1		;72f4
	call escribe_vram		;72f6   ; WRTVRM de A en HL y HL + 1
	ex de,hl			;72f9
	pop hl			;72fa
	pop bc			;72fb
	dec c			;72fc
	jr nz,L_72E9		;72fd
	ret			;72ff
prepara_partida:		; La pantalla de la partida: marcador, puntos, vidas
	call borra_pantalla		;7300   ; La pantalla de nombres a 0x40 (en blanco)
	call pinta_puntos		;7303   ; Los puntos (y el record si los pasan)
	call pinta_record		;7306   ; el record
	call pinta_marcador		;7309   ; el marcador
	call borra_variables		;730c   ; las variables a cero
	call carga_sprites		;730f   ; Los dibujos de los sprites (0x9000) y sus espejos
	call prepara_enemigos		;7312   ; Los 4 enemigos a cero y en espera; el jefe y lo demas quitado
	call prepara_wiz		;7315   ; Wiz de pie; sin partida, quitado
	call pinta_vidas		;7318   ; Las vidas: hasta 3 sombreros (sprites en 0x1B50)
	call quita_disparos		;731b   ; El disparo y la bala enemiga quitados
	ld a,0ffh		;731e
	ld (0c083h),a		;7320   ; 0xC083: el paso de Wiz (0xFF cada cuadro; 1 uno si y otro no)
	xor a			;7323
	ld (0c149h),a		;7324   ; 0xC149: el reloj parado
	ret			;7327
nueva_partida:		; Puntos a cero, 3 vidas (15 con el truco 1-5-0), los objetos de salida
	ld hl,0c063h		;7328   ; los puntos a cero
	ld b,02ch		;732b
	call a_cero		;732d   ; B bytes a cero desde HL
	ld a,002h		;7330   ; la primera vida extra a 20.000
	ld (0c084h),a		;7332   ; 0xC084: la cifra de la proxima vida
	ld a,(0c0d5h)		;7335   ; 3 vidas; con el truco 1-5-0, 15
	and a			;7338
	ld a,003h		;7339
	jr z,L_733F		;733b
	add a,00ch		;733d
L_733F:
	ld (0c00ch),a		;733f   ; 0xC00C: las vidas
	ld hl,082a4h		;7342   ; 0x82A4: los objetos con que se empieza
	ld de,0c08fh		;7345   ; 0xC08F: los 10 objetos (cuantos de cada)
	ld bc,0000ah		;7348
	ldir		;734b
	ld a,(0c0d5h)		;734d   ; con el truco, uno mas de cada
	and a			;7350
	call nz,todos_los_objetos		;7351   ; Un objeto mas de cada uno de los 8 primeros
empieza_ronda:		; La ronda: los tramos (0x7A46), las puertas (0x7E21), los cofres (0x811C) y el TIME
	xor a			;7354
	ld (0c069h),a		;7355   ; 0xC069: la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)
	ld (0c0cfh),a		;7358   ; 0xC0CF: el objeto 8 en marcha
	ld a,001h		;735b   ; la musica 1
	ld (0c0cbh),a		;735d   ; 0xC0CB: la musica de la zona
	call copia_tramos		;7360   ; La lista de tramos de la ronda (0x7A46 + ronda x 0xC1) a 0xC3ED
	ld hl,07e21h		;7363   ; las puertas de la ronda: 0xFB bytes por ronda (0x7E21)
	ld de,0c4cch		;7366   ; 0xC4CC: las puertas de la ronda
	ld bc,000fbh		;7369
	ld a,(0c003h)		;736c   ; 0xC003: la ronda (0-2)
	or a			;736f
L_7370:
	jr z,L_7376		;7370   ; 0xFB bytes por ronda
	add hl,bc			;7372
	dec a			;7373
	jr L_7370		;7374
L_7376:
	ldir		;7376
	ld hl,0811ch		;7378   ; los cofres de las salas (0x811C)
	ld de,0c4aeh		;737b   ; 0xC4AE: los cofres de las salas (3 bytes por sala)
	ld bc,0001eh		;737e
	ldir		;7381
	ld hl,0c3f5h		;7383   ; el principio de la lista de tramos, en el tramo 4
	ld (0c3d9h),hl		;7386   ; 0xC3D9: el puntero de la lista de tramos
	ld hl,00004h		;7389
	ld (0c3dch),hl		;738c   ; 0xC3DC: el tramo (desde el principio)
	xor a			;738f
	ld (0c3dbh),a		;7390   ; 0xC3DB: la columna dentro del tramo (0-7)
pon_tiempo:		; El TIME de salida (0x8646)
	ld hl,08646h		;7393   ; TIME 10000 (0x8646)
	ld de,0c3e6h		;7396   ; 0xC3E6: el TIME (5 cifras)
	ld bc,00007h		;7399
	ldir		;739c
	xor a			;739e
	ld (0c149h),a		;739f   ; 0xC149: el reloj parado
	ret			;73a2
pinta_marcador:		; Los textos del marcador (0x849F)
	ld hl,0849fh		;73a3
pinta_textos:		; Textos (columna, fila, texto) hasta 0xFF
	ld a,(hl)			;73a6   ; 0xFF: el final
	ld d,a			;73a7
	inc a			;73a8
	ret z			;73a9
	inc hl			;73aa
	ld e,(hl)			;73ab
	inc hl			;73ac
	call pinta_texto		;73ad   ; Texto de HL (longitud y bytes) en la pantalla (fila E, columna D)
	jr pinta_textos		;73b0   ; -> Textos (columna, fila, texto) hasta 0xFF
copia_tramos:		; La lista de tramos de la ronda (0x7A46 + ronda x 0xC1) a 0xC3ED
	ld hl,07a46h		;73b2   ; 0x7A46: 0xC1 bytes por ronda
	ld de,0c3edh		;73b5   ; 0xC3ED: la lista de tramos del exterior
	ld bc,000c1h		;73b8
	ld a,(0c003h)		;73bb   ; 0xC003: la ronda (0-2)
	or a			;73be
	jr z,L_73C6		;73bf
	add hl,bc			;73c1
	dec a			;73c2
	jr z,L_73C6		;73c3
	add hl,bc			;73c5
L_73C6:
	ldir		;73c6
	ret			;73c8
pinta_caracter:		; A en la pantalla (fila E, columna D); D + 1
	push bc			;73c9
	push de			;73ca
	push hl			;73cb
	ld b,a			;73cc
	call direccion_pantalla		;73cd   ; DE = 0x1800 + E x 32 + D
	ld a,b			;73d0
	ex de,hl			;73d1
	call 0004dh		;73d2   ; BIOS WRTVRM - Writes data in VRAM
	pop hl			;73d5
	pop de			;73d6
	inc d			;73d7
	pop bc			;73d8
	ret			;73d9
direccion_pantalla:		; DE = 0x1800 + E x 32 + D
	push bc			;73da   ; la pantalla
	ld bc,01800h		;73db
	call fila_columna		;73de   ; DE = BC + E x 32 + D
	pop bc			;73e1
	ret			;73e2
direccion_mapa:		; DE = 0xC179 + E x 32 + D (el mapa en RAM)
	push bc			;73e3   ; el mapa en RAM
	ld bc,0c179h		;73e4   ; 0xC179: el mapa de la pantalla en RAM (32 x 19)
	call fila_columna		;73e7   ; DE = BC + E x 32 + D
	pop bc			;73ea
	ret			;73eb
fila_columna:		; DE = BC + E x 32 + D
	push hl			;73ec
	ld h,e			;73ed
	xor a			;73ee
	srl h		;73ef   ; E x 32
	rra			;73f1
	srl h		;73f2
	rra			;73f4
	srl h		;73f5
	rra			;73f7
	ld l,a			;73f8
	ld e,d			;73f9
	ld d,000h		;73fa
	add hl,de			;73fc   ; + D + la base
	add hl,bc			;73fd
	ex de,hl			;73fe
	pop hl			;73ff
	ret			;7400
casilla_a_pixel:		; (H, L) casilla -> pixeles
	inc l			;7401   ; (fila + 1) x 8 - 1: la Y
	add hl,hl			;7402
	add hl,hl			;7403
	add hl,hl			;7404
	dec l			;7405
	ret			;7406
borra_variables:		; 0x8D bytes de variables a cero
	ld hl,0c0cdh		;7407   ; 0xC0CD-0xC159 a cero
	ld b,08dh		;740a
	call a_cero		;740c   ; B bytes a cero desde HL
	ld a,001h		;740f
	ld (0c0dch),a		;7411   ; 0xC0DC: los puntos cambiados
	ld a,006h		;7414   ; el color del cuerpo: 6
	ld (0c152h),a		;7416   ; 0xC152: el color del cuerpo de Wiz
	xor a			;7419
	ld (0c104h),a		;741a   ; 0xC104: el objeto elegido
quita_sprites:		; Los 32 sprites fuera
	ld hl,01b00h		;741d   ; los 32 sprites fuera
	ld b,020h		;7420
L_7422:
	ld a,0d1h		;7422
	call escribe_vram		;7424   ; WRTVRM de A en HL y HL + 1
	inc hl			;7427
	inc hl			;7428
	inc hl			;7429
	djnz L_7422		;742a
	ret			;742c
prepara_enemigos:		; Los 4 enemigos a cero y en espera; el jefe y lo demas quitado
	ld hl,00000h		;742d   ; ningun enemigo por ningun lado
	ld (0c0e2h),hl		;7430   ; 0xC0E2: los enemigos por la izquierda
	ld hl,0c013h		;7433   ; los 4 enemigos (0x40 bytes) a cero
	push hl			;7436
	ld b,040h		;7437
	call a_cero		;7439   ; B bytes a cero desde HL
	pop iy		;743c
	ld c,040h		;743e   ; cada uno en su sprite (8, 9, 10, 11 x 4) con su espera (0x32, 0x5A, 0x82, 0xAA)
	ld l,032h		;7440
	ld b,004h		;7442
L_7444:
	push bc			;7444
	push hl			;7445
	call enemigo_en_espera		;7446   ; El enemigo vacio, con una espera al azar y el tipo del siguiente
	pop hl			;7449
	pop bc			;744a
	ld (iy+006h),l		;744b
	ld a,l			;744e
	add a,028h		;744f
	ld l,a			;7451
	ld (iy+00bh),c		;7452
	ld a,c			;7455
	add a,004h		;7456
	ld c,a			;7458
	push bc			;7459
	push hl			;745a
	push iy		;745b
	pop ix		;745d
	call pinta_enemigo		;745f   ; El sprite del enemigo IX segun su tipo y estado
	pop hl			;7462
	pop bc			;7463
	ld de,00010h		;7464
	add iy,de		;7467
	djnz L_7444		;7469
	ld b,013h		;746b   ; 0xC0F1-0xC103 a cero: el jefe y el enemigo grande
	ld hl,0c0f1h		;746d   ; 0xC0F1: el jefe en marcha
	call a_cero		;7470   ; B bytes a cero desde HL
	xor a			;7473
	ld (0c06dh),a		;7474   ; 0xC06D: la plataforma de la sala (5 bytes)
	ld (0c0f0h),a		;7477   ; 0xC0F0: el jefe o el enemigo grande en marcha (no nacen enemigos y los que hay van mas rapidos)
	ld (0c11dh),a		;747a   ; 0xC11D: la bola del jefe
	ld (0c14ah),a		;747d   ; 0xC14A: los bloques rotos en la sala
	ld (0c100h),a		;7480   ; 0xC100: el objeto que cruza pedido
	ld (0c0ffh),a		;7483   ; 0xC0FF: el objeto que cruza en marcha
	ld (0c101h),a		;7486   ; 0xC101: el objeto que cruza: el estado
	call quita_disparos		;7489   ; El disparo y la bala enemiga quitados
	jp quita_plataformas		;748c   ; -> Las plataformas de la zona 3 quitadas
prepara_wiz:		; Wiz de pie; sin partida, quitado
	ld ix,0c004h		;748f   ; Wiz de pie
	ld (ix+004h),001h		;7493
	call wiz_de_pie		;7497   ; Wiz quieto en la Y 0x0F, X 0x58, estado 3
	ld a,(0c002h)		;749a   ; sin partida, quitado
	rrca			;749d
	ret c			;749e
	ld (ix+000h),000h		;749f
	ld (ix+008h),000h		;74a3
	ret			;74a7
quita_disparos:		; El disparo y la bala enemiga quitados
	xor a			;74a8
	ld (0c165h),a		;74a9   ; 0xC165: el disparo: el estado
	ld (0c16bh),a		;74ac   ; 0xC16B: la bala enemiga: el estado
	ret			;74af
prepara_sonido:		; Los registros del PSG (0x95C0) y los canales a cero (0x865B)
	ld a,0bfh		;74b0   ; el mezclador: todo callado
	ld (0c053h),a		;74b2   ; 0xC053: la copia del registro 7 del PSG (el mezclador)
	ld hl,095c0h		;74b5   ; los 14 registros del PSG (0x95C0)
	xor a			;74b8
L_74B9:
	ld e,(hl)			;74b9
	inc hl			;74ba
	call 00093h		;74bb   ; BIOS WRTPSG - Writes data to PSG-register
	di			;74be
	inc a			;74bf
	cp 00eh		;74c0
	jr c,L_74B9		;74c2
	xor a			;74c4
	ld (0c0cbh),a		;74c5   ; 0xC0CB: la musica de la zona
	ld hl,0865bh		;74c8   ; los tres canales en silencio (0x865B, 0x8663, 0x866B)
	ld de,0c09bh		;74cb   ; 0xC09B: el canal A del sonido (16 bytes)
	call copia_canal		;74ce   ; Los 8 bytes de un canal de HL a DE
	ld hl,08663h		;74d1
	ld de,0c0abh		;74d4   ; 0xC0AB: el canal B del sonido
	call copia_canal		;74d7   ; Los 8 bytes de un canal de HL a DE
	ld hl,0866bh		;74da
	ld de,0c0bbh		;74dd   ; 0xC0BB: el canal C del sonido
copia_canal:		; Los 8 bytes de un canal de HL a DE
	ld bc,00008h		;74e0   ; los 8 bytes del canal
	ldir		;74e3
	ret			;74e5
borra_pantalla:		; La pantalla de nombres a 0x40 (en blanco)
	ld hl,01800h		;74e6   ; 0x40: el espacio
	ld bc,00300h		;74e9
	ld a,040h		;74ec
	jp 00056h		;74ee   ; BIOS FILVRM - Fills VRAM with value
entra_en_ronda:		; Vuelve a la zona 0 donde se guardo
	call vuelve_posicion		;74f1   ; la posicion guardada
vuelve_a_entrar:		; Sprites, vidas y la zona 0 desde la posicion guardada, con la entrada de Wiz
	call quita_sprites		;74f4   ; Los 32 sprites fuera
	call pinta_vidas		;74f7   ; Las vidas: hasta 3 sombreros (sprites en 0x1B50)
	call entra_zona0		;74fa   ; La zona 0: el mapa de la posicion guardada, columna a columna
	ld a,001h		;74fd   ; los sprites del enemigo grande y de dentro
	ld (0c147h),a		;74ff   ; 0xC147: cargar los sprites 10-12 (0x9140)
	ld (0c160h),a		;7502   ; 0xC160: cargar los sprites 18-21 (0x9240)
	ld (0c153h),a		;7505   ; 0xC153: se pone a 1 al entrar (nadie lo lee)
	ld a,(0c08ch)		;7508   ; 0xC08C: repetir la entrada
	and a			;750b
	jr nz,L_7520		;750c
	ld hl,00b06h		;750e   ; Wiz en la casilla (0x0B, 6); en el tramo 0x3A en la fila 0x0F
	ld a,(0c3dch)		;7511   ; 0xC3DC: el tramo (desde el principio)
	cp 03ah		;7514
	jr nz,L_751A		;7516
	ld l,00fh		;7518
L_751A:
	call wiz_en_casilla		;751a   ; Wiz en la casilla HL
	call wiz_entra		;751d   ; la entrada de Wiz
L_7520:
	xor a			;7520
	ld (0c08ch),a		;7521   ; 0xC08C: repetir la entrada
	ld (0c124h),a		;7524   ; 0xC124: la zona 3 acabada
	ld (0c0f0h),a		;7527   ; 0xC0F0: el jefe o el enemigo grande en marcha (no nacen enemigos y los que hay van mas rapidos)
	ld (0c07fh),a		;752a   ; 0xC07F: la escena parada (no se mueve nada)
	ret			;752d
entra_zona0:		; La zona 0: el mapa de la posicion guardada, columna a columna
	xor a			;752e   ; la zona 0, la musica 1
	ld (0c069h),a		;752f   ; 0xC069: la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)
	inc a			;7532
	ld (0c0cbh),a		;7533   ; 0xC0CB: la musica de la zona
	call wiz_de_pie		;7536   ; Wiz quieto en la Y 0x0F, X 0x58, estado 3
	ld hl,(0c3d9h)		;7539   ; 4 tramos atras (la pantalla son 28 columnas)
	ld de,00008h		;753c
	and a			;753f
	sbc hl,de		;7540
	ld de,0c3edh		;7542   ; 0xC3ED: la lista de tramos del exterior
	and a			;7545
	push hl			;7546
	sbc hl,de		;7547
	pop hl			;7549
	ld de,(0c3dch)		;754a   ; 0xC3DC: el tramo (desde el principio)
	dec de			;754e
	dec de			;754f
	dec de			;7550
	dec de			;7551
	jr nc,L_755A		;7552
	ld hl,0c3edh		;7554   ; sin llegar al principio de la lista
	ld de,00000h		;7557
L_755A:
	ld (0c3d9h),hl		;755a   ; 0xC3D9: el puntero de la lista de tramos
	ld (0c3dch),de		;755d   ; 0xC3DC: el tramo (desde el principio)
	ld a,(0c3dbh)		;7561   ; la columna que entra
	ld b,a			;7564
	ld a,(hl)			;7565
	ld (0c3e5h),a		;7566   ; 0xC3E5: el tramo que entra
	call columna_n_del_tramo		;7569   ; HL = la columna B del tramo A
	ld (0c3e3h),hl		;756c   ; 0xC3E3: el puntero de la columna que entra
	ld a,0ffh		;756f   ; sin pintar mientras se monta
	ld (0c0dbh),a		;7571   ; 0xC0DB: no pintar el mapa
	call borra_mapa		;7574   ; El mapa de RAM a 0x40 (en blanco)
	ld b,01fh		;7577   ; 31 columnas desplazadas: el mapa entero
L_7579:
	push bc			;7579
	call desplaza_izquierda		;757a   ; Una columna hacia la izquierda: corre el mapa y mete la columna de la derecha
	pop bc			;757d
	djnz L_7579		;757e
	xor a			;7580
	ld (0c0dbh),a		;7581   ; 0xC0DB: no pintar el mapa
	call desplaza_izquierda		;7584   ; y la ultima, pintando
	jp pon_musica_zona		;7587   ; -> La musica de la zona (0xC0CB, tabla 0x873D)
entra_sala:		; Entra en una sala (zona 2)
	call quita_sprites		;758a   ; Los 32 sprites fuera
	call pinta_vidas		;758d   ; Las vidas: hasta 3 sombreros (sprites en 0x1B50)
	call pinta_sala		;7590   ; La sala 0xC06A: el dibujo (0xAACE), enemigos, cofre y plataforma
	jp wiz_entra		;7593   ; -> La entrada de Wiz por la puerta (animacion)
pinta_sala:		; La sala 0xC06A: el dibujo (0xAACE), enemigos, cofre y plataforma
	call borra_mapa		;7596   ; el mapa en blanco y sin enemigos
	call prepara_enemigos		;7599   ; Los 4 enemigos a cero y en espera; el jefe y lo demas quitado
	ld a,002h		;759c   ; la musica 2
	ld (0c0cbh),a		;759e   ; 0xC0CB: la musica de la zona
	call pon_musica_zona		;75a1   ; La musica de la zona (0xC0CB, tabla 0x873D)
	ld a,001h		;75a4
	ld (0c160h),a		;75a6   ; 0xC160: cargar los sprites 18-21 (0x9240)
	call pinta_paredes		;75a9   ; las paredes de los lados
	ld hl,0aaceh		;75ac   ; 0xAACE: 0x10A bytes por sala (19 x 14)
	ld a,(0c06ah)		;75af   ; 0xC06A: la sala
	ld de,0010ah		;75b2
	inc a			;75b5
L_75B6:
	dec a			;75b6   ; 0x10A bytes por sala
	jr z,L_75BC		;75b7
	add hl,de			;75b9
	jr L_75B6		;75ba
L_75BC:
	ld a,0c2h		;75bc   ; las casillas desde 0xC2
	call pinta_dibujo		;75be   ; Un dibujo de 19 filas x 14 bytes (2 casillas por byte, + A) en el mapa
	call enemigos_de_sala		;75c1   ; Los 4 enemigos de la sala (0x7D81, 16 bytes por sala)
	call cofre_de_sala		;75c4   ; El cofre de la sala (0xC4AE)
	call plataforma_de_sala		;75c7   ; La plataforma de la sala (0x813A, 5 bytes por sala)
	call pinta_puertas		;75ca   ; Las puertas de la sala; Wiz en la de llegada
	call pinta_mapa		;75cd   ; Copia el mapa de RAM (19 filas x 28 columnas desde 0xC17B) a la pantalla 0x1842
	ld a,(0c06ah)		;75d0   ; la sala 8: el enemigo grande
	cp 008h		;75d3
	jp nz,L_75DF		;75d5
	xor a			;75d8
	ld (0c160h),a		;75d9   ; 0xC160: cargar los sprites 18-21 (0x9240)
	jp pide_enemigo_grande_ya		;75dc   ; -> Pide el enemigo grande con la musica 4
L_75DF:
	cp 009h		;75df   ; la sala 9: el jefe o su cofre
	ret nz			;75e1
	ld a,(0c078h)		;75e2   ; 0xC078: el jefe de la zona 2 vencido
	and a			;75e5
	jr z,L_75F0		;75e6
	ld a,(0c07bh)		;75e8   ; 0xC07B: las llaves de la zona 2
	and a			;75eb
	ret nz			;75ec
	jp pon_cofre_jefe		;75ed   ; -> El cofre del jefe vencido en la casilla (0x0E, 0x10)
L_75F0:
	ld a,001h		;75f0
	ld (0c0f2h),a		;75f2   ; 0xC0F2: el jefe pedido
	ret			;75f5
pinta_paredes:		; Las paredes de la sala (0xB832/0xB84A segun la sala)
	ld hl,00610h		;75f6   ; 3 columnas de 8 bytes, en los tres tercios
	ld b,003h		;75f9
L_75FB:
	push bc			;75fb   ; la columna
	ld de,00000h		;75fc
	push hl			;75ff
	add hl,de			;7600   ; el tercio 1
	ex de,hl			;7601
	call copia_pared		;7602   ; Un dibujo de pared con su color
	pop hl			;7605
	push hl			;7606
	ld de,00800h		;7607   ; el tercio 2
	add hl,de			;760a
	ex de,hl			;760b
	call copia_pared		;760c   ; Un dibujo de pared con su color
	pop hl			;760f
	push hl			;7610
	ld de,01000h		;7611   ; el tercio 3
	add hl,de			;7614
	ex de,hl			;7615
	call copia_pared		;7616   ; Un dibujo de pared con su color
	pop hl			;7619
	ld de,00008h		;761a   ; 8 bytes: el caracter siguiente
	add hl,de			;761d
	pop bc			;761e
	djnz L_75FB		;761f   ; las 3
	ret			;7621
copia_pared:		; Un dibujo de pared con su color
	push de			;7622
	push de			;7623
	ld hl,0b832h		;7624   ; 0xB832: los patrones de la pared
	call pared_de_sala		;7627   ; HL + 0, 8 o 0x10 segun la sala
	ld bc,00008h		;762a
	call 0005ch		;762d   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop de			;7630
	set 5,d		;7631
	ld hl,0b84ah		;7633   ; 0xB84A: sus colores
	call pared_de_sala		;7636   ; HL + 0, 8 o 0x10 segun la sala
	ld bc,00008h		;7639
	call 0005ch		;763c   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop de			;763f
	ret			;7640
pared_de_sala:		; HL + 0, 8 o 0x10 segun la sala
	ld b,000h		;7641   ; salas 0-2: la primera; 3-5: la segunda; 6 en adelante: la tercera
	ld a,(0c06ah)		;7643   ; 0xC06A: la sala
	cp 003h		;7646
	jr nc,L_764E		;7648
	ld c,000h		;764a
	jr L_7658		;764c
L_764E:
	cp 006h		;764e   ; salas 3-5
	jr nc,L_7656		;7650
	ld c,008h		;7652
	jr L_7658		;7654
L_7656:
	ld c,010h		;7656
L_7658:
	add hl,bc			;7658
	ret			;7659
pinta_dibujo:		; Un dibujo de 19 filas x 14 bytes (2 casillas por byte, + A) en el mapa
	ld ix,0c17bh		;765a   ; desde la columna 2
	ld b,013h		;765e
	ld c,a			;7660
L_7661:
	push bc			;7661
	ld b,00eh		;7662
L_7664:
	ld a,(hl)			;7664   ; el nibble alto: la casilla de la izquierda (0 = nada)
	and 0f0h		;7665
	rrca			;7667
	rrca			;7668
	rrca			;7669
	rrca			;766a
	or a			;766b
	jr z,L_7672		;766c
	add a,c			;766e
	ld (ix+000h),a		;766f
L_7672:
	ld a,(hl)			;7672   ; el bajo: la de la derecha
	and 00fh		;7673
	jr z,L_767B		;7675
	add a,c			;7677
	ld (ix+001h),a		;7678
L_767B:
	inc hl			;767b   ; el byte siguiente
	inc ix		;767c   ; dos casillas por byte
	inc ix		;767e
	djnz L_7664		;7680
	inc ix		;7682   ; al final de la fila, la siguiente (4 columnas de borde)
	inc ix		;7684   ; 4 casillas de borde: la fila siguiente
	inc ix		;7686
	inc ix		;7688
	pop bc			;768a
	djnz L_7661		;768b   ; las 19 filas
	ret			;768d
enemigos_de_sala:		; Los 4 enemigos de la sala (0x7D81, 16 bytes por sala)
	ld a,(0c06ah)		;768e   ; 0x7D81: 16 bytes por sala (4 enemigos de 4 bytes)
	rlca			;7691
	rlca			;7692
	rlca			;7693
	rlca			;7694
	ld c,a			;7695
	ld b,000h		;7696
	ld hl,07d81h		;7698
	add hl,bc			;769b
	ld de,0c013h		;769c   ; 0xC013: los 4 enemigos (16 bytes cada uno)
	ld b,004h		;769f
L_76A1:
	push bc			;76a1   ; los 4 primeros bytes de cada enemigo
	ld bc,00004h		;76a2   ; 4 bytes: estado, Y, X, tipo
	ldir		;76a5
	push hl			;76a7
	ld hl,0000ch		;76a8   ; los 12 restantes del enemigo se saltan
	add hl,de			;76ab
	ex de,hl			;76ac
	pop hl			;76ad
	pop bc			;76ae
	djnz L_76A1		;76af
	ret			;76b1
cofre_de_sala:		; El cofre de la sala (0xC4AE)
	ld hl,0c4aeh		;76b2   ; lo que habia debajo del cofre: blanco
	ld a,040h		;76b5
	ld (0c61bh),a		;76b7   ; 0xC61B: lo que habia debajo del cofre (4 casillas)
	ld (0c61ch),a		;76ba
	ld (0c61dh),a		;76bd
	ld (0c61eh),a		;76c0
	ld a,(0c06ah)		;76c3   ; 0xC4AE + sala x 3: (hay cofre, columna, fila)
	ld c,a			;76c6
	rlca			;76c7
	add a,c			;76c8
	ld c,a			;76c9
	ld b,000h		;76ca
	add hl,bc			;76cc
	ld a,(hl)			;76cd
	or a			;76ce
	ret z			;76cf
	inc hl			;76d0
	ld a,(hl)			;76d1
	ld d,a			;76d2
	inc hl			;76d3
	ld a,(hl)			;76d4
	ld e,a			;76d5
	ld (0c619h),de		;76d6   ; 0xC619: el cofre: la casilla
	ld a,001h		;76da
	ld (0c0d8h),a		;76dc   ; 0xC0D8: el cofre en pantalla
	call direccion_mapa		;76df   ; DE = 0xC179 + E x 32 + D (el mapa en RAM)
	push de			;76e2
	pop iy		;76e3
	ld (iy+000h),0e0h		;76e5   ; las 4 casillas del cofre
	ld (iy+001h),0e1h		;76e9
	ld (iy+020h),0e2h		;76ed
	ld (iy+021h),0e3h		;76f1
	ret			;76f5
plataforma_de_sala:		; La plataforma de la sala (0x813A, 5 bytes por sala)
	ld hl,0813ah		;76f6   ; 0x813A: 5 bytes por sala
	ld a,(0c06ah)		;76f9   ; 0xC06A: la sala
	ld c,a			;76fc
	add a,a			;76fd
	add a,a			;76fe
	add a,c			;76ff
	ld c,a			;7700
	ld b,000h		;7701
	add hl,bc			;7703
	ld a,(hl)			;7704
	or a			;7705
	ret z			;7706
	ld de,0c06dh		;7707   ; a 0xC06D
	ld bc,00005h		;770a
	ldir		;770d
	ld ix,0c06dh		;770f   ; 0xC06D: la plataforma de la sala (5 bytes)
	ld d,(ix+002h)		;7713
	ld e,(ix+001h)		;7716
	call direccion_mapa		;7719   ; DE = 0xC179 + E x 32 + D (el mapa en RAM)
	push de			;771c
	pop iy		;771d
	ld a,0c2h		;771f   ; pintada con 0xC2
	jp pon_tres		;7721   ; -> Pone A en 3 casillas seguidas de IY
puertas_de_sala:		; HL = las puertas de la sala 0xC06A en 0xC4CC
	ld hl,0c4cch		;7724   ; la lista 0xC4CC: 5 bytes por puerta, 0xFF entre sala y sala
	ld c,000h		;7727
	ld de,00005h		;7729
L_772C:
	ld a,(0c06ah)		;772c   ; 0xC06A: la sala
	cp c			;772f
	ret z			;7730
	ld a,(hl)			;7731
	cp 0ffh		;7732
	jr nz,L_773A		;7734
	inc c			;7736
	inc hl			;7737
	jr L_772C		;7738
L_773A:
	add hl,de			;773a
	jr L_772C		;773b
pinta_puertas:		; Las puertas de la sala; Wiz en la de llegada
	call puertas_de_sala		;773d   ; las puertas de la sala
	push hl			;7740
	pop ix		;7741
	ld a,(0c06ch)		;7743   ; 0xC06C: la puerta por la que se llega
	ld b,a			;7746
L_7747:
	ld a,(ix+000h)		;7747   ; (columna, fila, destino, ...) hasta 0xFF
	cp 0ffh		;774a
	ret z			;774c
	ld d,a			;774d
	ld a,(ix+001h)		;774e
	ld e,a			;7751
	ld a,0b0h		;7752   ; la puerta cerrada (0xB0)
	call pinta_puerta		;7754   ; Una puerta de 2x3 casillas desde A
	ld a,(ix+004h)		;7757   ; la de llegada: Wiz ahi
	cp b			;775a
	call z,wiz_en_puerta		;775b   ; Wiz en la casilla de la puerta IX
	inc ix		;775e
	inc ix		;7760
	inc ix		;7762
	inc ix		;7764
	inc ix		;7766
	jr L_7747		;7768
pinta_puerta:		; Una puerta de 2x3 casillas desde A
	push af			;776a   ; 6 casillas seguidas: A, A+1 arriba; A+2, A+3; A+4, A+5 abajo
	call direccion_mapa		;776b   ; DE = 0xC179 + E x 32 + D (el mapa en RAM)
	pop af			;776e
	push de			;776f
	ex (sp),iy		;7770
	ld (iy+000h),a		;7772
	inc a			;7775
	ld (iy+001h),a		;7776
	inc a			;7779
	ld (iy+020h),a		;777a
	inc a			;777d
	ld (iy+021h),a		;777e
	inc a			;7781
	ld (iy+040h),a		;7782
	inc a			;7785
	ld (iy+041h),a		;7786
	pop iy		;7789
	ret			;778b
wiz_en_puerta:		; Wiz en la casilla de la puerta IX
	ld h,(ix+000h)		;778c
	ld l,(ix+001h)		;778f
wiz_en_casilla:		; Wiz en la casilla HL
	ld (0c154h),hl		;7792   ; la casilla de entrada
	call casilla_a_pixel		;7795   ; (H, L) casilla -> pixeles
	ld iy,0c004h		;7798   ; 0xC004: Wiz: el estado (bit 0 el sentido; 2 de pie, 4 salto, 6 caida, 8 muerte)
	ld (iy+001h),l		;779c
	ld (iy+002h),h		;779f
	ld a,(iy+000h)		;77a2   ; de pie
	and 001h		;77a5
	or 002h		;77a7
	ld (iy+000h),a		;77a9
	ret			;77ac
wiz_entra:		; La entrada de Wiz por la puerta (animacion)
	ld hl,(0c154h)		;77ad   ; la escena parada mientras entra
	ld d,h			;77b0
	ld e,l			;77b1
	ld a,001h		;77b2
	ld (0c00dh),a		;77b4   ; 0xC00D: la cuenta de la escena
	ld (0c07fh),a		;77b7   ; 0xC07F: la escena parada (no se mueve nada)
	push de			;77ba
	call pinta_enemigo_grande		;77bb   ; el enemigo grande y los enemigos en su sitio
	ld ix,0c013h		;77be   ; 0xC013: los 4 enemigos (16 bytes cada uno)
	ld b,004h		;77c2
L_77C4:
	push bc			;77c4
	call pinta_enemigo		;77c5   ; El sprite del enemigo IX segun su tipo y estado
	ld de,00010h		;77c8
	add ix,de		;77cb
	pop bc			;77cd
	djnz L_77C4		;77ce
	pop de			;77d0
	jp abre_puerta		;77d1   ; la puerta se abre y aparece Wiz
entra_zona3:		; La zona 3: sube con la pantalla (0x7C89)
	ld a,(0c069h)		;77d4   ; desde la zona 0, guarda donde estaba
	and a			;77d7
	call z,guarda_posicion		;77d8   ; Guarda el puntero de tramos y la columna (0xC3D9, 5 bytes) en 0xC3DE
	ld a,003h		;77db
	ld (0c069h),a		;77dd   ; 0xC069: la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)
	ld (0c0cbh),a		;77e0   ; 0xC0CB: la musica de la zona
	xor a			;77e3
	ld (0c0e5h),a		;77e4   ; 0xC0E5: el premio en pantalla
	ld hl,07c89h		;77e7   ; 0x7C89: las alturas de la zona 3
	ld (0c072h),hl		;77ea   ; 0xC072: el puntero de la zona 3
	xor a			;77ed
	ld (0c074h),a		;77ee   ; 0xC074: la fila de 8 de la zona 3
	ld (0c125h),a		;77f1   ; 0xC125: la altura en la zona 3
	ld (0c124h),a		;77f4   ; 0xC124: la zona 3 acabada
	call prepara_enemigos		;77f7   ; Los 4 enemigos a cero y en espera; el jefe y lo demas quitado
	ld ix,0c004h		;77fa   ; Wiz en la Y 0x76, X 0x77
	ld (ix+000h),002h		;77fe
	ld (ix+001h),076h		;7802
	ld (ix+002h),077h		;7806
	ld b,013h		;780a   ; 19 filas: la pantalla entera
L_780C:
	push bc			;780c
	call sube_zona3		;780d   ; La pantalla baja una fila y entra la de arriba
	pop bc			;7810
	djnz L_780C		;7811
	ld a,001h		;7813   ; pintar el mapa y los sprites
	ld (0c0e1h),a		;7815   ; 0xC0E1: el mapa cambiado (hay que pintarlo)
	ld (0c148h),a		;7818   ; 0xC148: cargar los sprites 10-12 (0xB862)
	ld (0c160h),a		;781b   ; 0xC160: cargar los sprites 18-21 (0x9240)
	jp pon_musica_zona		;781e   ; -> La musica de la zona (0xC0CB, tabla 0x873D)
quita_plataformas:		; Las plataformas de la zona 3 quitadas
	ld hl,0c128h		;7821   ; las 4 plataformas quitadas
	ld de,00006h		;7824
	ld b,004h		;7827
	xor a			;7829
L_782A:
	ld (hl),a			;782a   ; ix+1 de cada plataforma a 0
	add hl,de			;782b
	djnz L_782A		;782c
	ret			;782e
mueve_zona3:		; La zona 3 sube o baja con Wiz
	ld a,(0c069h)		;782f   ; 0xC069: la zona (0 la de desplazamiento; 1-5 las de dentro; 6-8 el final)
	cp 003h		;7832
	ret nz			;7834
	ld ix,0c004h		;7835   ; 0xC004: Wiz: el estado (bit 0 el sentido; 2 de pie, 4 salto, 6 caida, 8 muerte)
	ld a,(ix+001h)		;7839   ; Wiz por encima de la Y 0x57: la pantalla baja
	cp 057h		;783c
	jr nc,L_785B		;783e
	ld a,(ix+000h)		;7840   ; solo de pie o andando
	sub 002h		;7843
	cp 002h		;7845
	ret nc			;7847
	call sube_zona3		;7848   ; La pantalla baja una fila y entra la de arriba
	call mapa_cambiado		;784b   ; Pide repintar el mapa de la pantalla (0xC0E1 = 1)
	ld ix,0c004h		;784e   ; Wiz se queda en su sitio: 8 pixeles mas abajo
	ld a,008h		;7852
	add a,(ix+001h)		;7854
	ld (ix+001h),a		;7857
	ret			;785a
L_785B:
	cp 06fh		;785b   ; por debajo de 0x6F y cayendo, la pantalla sube
	jr c,L_7878		;785d
	ld a,(ix+000h)		;785f
	and 00eh		;7862
	cp 006h		;7864
	ret nz			;7866
	ld a,(0c125h)		;7867   ; 0xC125: la altura en la zona 3
	cp 014h		;786a
	jr c,L_7878		;786c
	call baja_zona3		;786e   ; La pantalla sube una fila y entra la de abajo
	call mapa_cambiado		;7871   ; Pide repintar el mapa de la pantalla (0xC0E1 = 1)
	ld (0c126h),a		;7874   ; 0xC126: Wiz quieto en la zona 3
	ret			;7877
L_7878:
	xor a			;7878
	ld (0c126h),a		;7879   ; 0xC126: Wiz quieto en la zona 3
	ret			;787c
sube_zona3:		; La pantalla baja una fila y entra la de arriba
	ld hl,0c3b8h		;787d   ; el mapa una fila abajo
	ld de,0c3d8h		;7880   ; 0xC3D8: el final del mapa
	ld b,012h		;7883
L_7885:
	push bc			;7885
	ld bc,00020h		;7886
	lddr		;7889
	pop bc			;788b
	djnz L_7885		;788c
	ld iy,0c179h		;788e   ; 0xC179: el mapa de la pantalla en RAM (32 x 19)
	ld hl,(0c072h)		;7892   ; la fila nueva arriba
	ld a,(0c074h)		;7895   ; 0xC074: la fila de 8 de la zona 3
	call fila_de_zona3		;7898   ; HL = la fila de dibujo (0xB532, 0x80 por bloque, 0x10 por fila)
	call pinta_fila3		;789b   ; Una fila de 16 bytes (2 casillas por byte + 0x9F) en el mapa
	ld a,(0c074h)		;789e   ; 8 filas por cada entrada de la lista
	inc a			;78a1
	ld (0c074h),a		;78a2   ; 0xC074: la fila de 8 de la zona 3
	cp 008h		;78a5
	jr c,L_78B5		;78a7
	xor a			;78a9
	ld (0c074h),a		;78aa   ; 0xC074: la fila de 8 de la zona 3
	ld hl,(0c072h)		;78ad   ; 0xC072: el puntero de la zona 3
	inc hl			;78b0
	inc hl			;78b1
	ld (0c072h),hl		;78b2   ; 0xC072: el puntero de la zona 3
L_78B5:
	ld a,(0c125h)		;78b5   ; un paso mas de altura
	inc a			;78b8
	ld (0c125h),a		;78b9   ; 0xC125: la altura en la zona 3
	call vuelta_zona3		;78bc   ; En la ronda 3, sin los interruptores, la zona 3 vuelve atras
	ld c,001h		;78bf   ; las plataformas bajan
	call mueve_plataformas3		;78c1   ; Las plataformas siguen a la pantalla
	ld c,000h		;78c4   ; las nuevas que entren
	call busca_plataforma		;78c6   ; En la zona 3, la plataforma de la altura que entra (tabla 0x7CBC)
	ld a,(0c10ah)		;78c9   ; con la parada los enemigos se mueven con la pantalla
	and a			;78cc
	ret z			;78cd
	ld hl,0c014h		;78ce   ; 0xC014: enemigo 1: la Y
	ld de,00010h		;78d1
	ld b,004h		;78d4
L_78D6:
	ld a,008h		;78d6   ; los enemigos 8 pixeles mas abajo
	add a,(hl)			;78d8
	ld (hl),a			;78d9
	add hl,de			;78da
	djnz L_78D6		;78db
	ret			;78dd
vuelta_zona3:		; En la ronda 3, sin los interruptores, la zona 3 vuelve atras
	ld a,(0c125h)		;78de   ; en la altura 0x91
	cp 091h		;78e1
	ret nz			;78e3
	ld a,(0c003h)		;78e4   ; de la ronda 3 en adelante
	cp 002h		;78e7
	ret c			;78e9
	ld a,(0c07dh)		;78ea   ; sin los dos interruptores
	ld b,a			;78ed
	ld a,(0c07eh)		;78ee   ; 0xC07E: el interruptor de abajo de la zona 3
	and b			;78f1
	ret nz			;78f2
	ld a,048h		;78f3   ; vuelve a la altura 0x48 (0x7C9B)
	ld (0c125h),a		;78f5   ; 0xC125: la altura en la zona 3
	xor a			;78f8
	ld (0c074h),a		;78f9   ; 0xC074: la fila de 8 de la zona 3
	ld hl,07c9bh		;78fc
	ld (0c072h),hl		;78ff   ; 0xC072: el puntero de la zona 3
	ret			;7902
baja_zona3:		; La pantalla sube una fila y entra la de abajo
	ld hl,0c199h		;7903   ; el mapa una fila arriba
	ld de,0c179h		;7906   ; 0xC179: el mapa de la pantalla en RAM (32 x 19)
	ld b,012h		;7909
L_790B:
	push bc			;790b
	ld bc,00020h		;790c
	ldir		;790f
	pop bc			;7911
	djnz L_790B		;7912
	ld b,014h		;7914   ; la fila 20 por debajo
	call fila_anterior3		;7916   ; El puntero B filas atras
	call fila_de_zona3		;7919   ; HL = la fila de dibujo (0xB532, 0x80 por bloque, 0x10 por fila)
	ld iy,0c3b9h		;791c   ; 0xC3B9: el mapa, fila 18
	call pinta_fila3		;7920   ; Una fila de 16 bytes (2 casillas por byte + 0x9F) en el mapa
	ld b,001h		;7923   ; una fila atras
	call fila_anterior3		;7925   ; El puntero B filas atras
	ld (0c072h),hl		;7928   ; 0xC072: el puntero de la zona 3
	ld (0c074h),a		;792b   ; 0xC074: la fila de 8 de la zona 3
	ld a,(0c125h)		;792e   ; un paso menos
	dec a			;7931
	ld (0c125h),a		;7932   ; 0xC125: la altura en la zona 3
	ld c,0ffh		;7935   ; las plataformas suben
	call mueve_plataformas3		;7937   ; Las plataformas siguen a la pantalla
	ld c,012h		;793a
	call busca_plataforma		;793c   ; En la zona 3, la plataforma de la altura que entra (tabla 0x7CBC)
	ld hl,0c014h		;793f   ; 0xC014: enemigo 1: la Y
	ld de,00010h		;7942
	ld b,004h		;7945
L_7947:
	ld a,0f8h		;7947   ; los enemigos 8 pixeles mas arriba
	add a,(hl)			;7949
	ld (hl),a			;794a
	add hl,de			;794b
	djnz L_7947		;794c
	ret			;794e
mueve_plataformas3:		; Las plataformas siguen a la pantalla
	ld ix,0c127h		;794f   ; 0xC127: las 4 plataformas de la zona 3 (6 bytes)
	ld b,004h		;7953
L_7955:
	ld a,(ix+001h)		;7955   ; las 4 plataformas en marcha
	or a			;7958
	call nz,mueve_plataforma3		;7959   ; Una plataforma de la zona 3 sube o baja una fila; fuera de la pantalla se quita
	ld de,00006h		;795c   ; 6 bytes por plataforma
	add ix,de		;795f
	djnz L_7955		;7961
	ret			;7963
mueve_plataforma3:		; Una plataforma de la zona 3 sube o baja una fila; fuera de la pantalla se quita
	ld a,c			;7964   ; fuera por arriba o por abajo, se quita
	add a,(ix+002h)		;7965
	cp 0ffh		;7968
	jr z,L_7974		;796a
	cp 013h		;796c
	jr nc,L_7974		;796e
	ld (ix+002h),a		;7970
	ret			;7973
L_7974:
	ld (ix+001h),000h		;7974
	ret			;7978
fila_de_zona3:		; HL = la fila de dibujo (0xB532, 0x80 por bloque, 0x10 por fila)
	ld b,a			;7979
	ld a,(hl)			;797a   ; el bloque de la lista: 0xFF es el final (0xC124)
	ld hl,0b532h		;797b   ; 0xB532: 0x80 bytes por bloque, 0x10 por fila
	ld de,00080h		;797e
	inc a			;7981
	jr z,L_7994		;7982
L_7984:
	dec a			;7984   ; 0x80 bytes por bloque
	jr z,L_798A		;7985
	add hl,de			;7987
	jr L_7984		;7988
L_798A:
	ld de,00010h		;798a   ; 0x10 bytes por fila
	ld a,b			;798d
	inc a			;798e
L_798F:
	dec a			;798f
	ret z			;7990
	add hl,de			;7991
	jr L_798F		;7992
L_7994:
	ld a,001h		;7994
	ld (0c124h),a		;7996   ; 0xC124: la zona 3 acabada
	ret			;7999
fila_anterior3:		; El puntero B filas atras
	ld hl,(0c072h)		;799a   ; 0xC072: el puntero de la zona 3
	ld a,(0c074h)		;799d   ; 0xC074: la fila de 8 de la zona 3
L_79A0:
	dec a			;79a0   ; una fila atras
	cp 0ffh		;79a1
	jr nz,L_79A9		;79a3
	ld a,007h		;79a5   ; por debajo de 0: la fila 7 del bloque anterior
	dec hl			;79a7
	dec hl			;79a8
L_79A9:
	djnz L_79A0		;79a9
	ret			;79ab
pinta_fila3:		; Una fila de 16 bytes (2 casillas por byte + 0x9F) en el mapa
	ld bc,0109fh		;79ac   ; 16 bytes, 32 casillas desde 0x9F
L_79AF:
	ld a,(0c124h)		;79af   ; con la zona acabada, en blanco
	and a			;79b2
	jr nz,L_79BF		;79b3   ; la zona acabada: en blanco
	ld a,(hl)			;79b5   ; el nibble alto: la casilla de la izquierda
	and 0f0h		;79b6
	rrca			;79b8
	rrca			;79b9
	rrca			;79ba
	rrca			;79bb
	or a			;79bc
	jr nz,L_79C3		;79bd
L_79BF:
	ld a,040h		;79bf
	jr L_79C4		;79c1
L_79C3:
	add a,c			;79c3
L_79C4:
	ld (iy+000h),a		;79c4
	ld a,(0c124h)		;79c7   ; 0xC124: la zona 3 acabada
	and a			;79ca
	jr nz,L_79D2		;79cb
	ld a,(hl)			;79cd
	and 00fh		;79ce
	jr nz,L_79D6		;79d0
L_79D2:
	ld a,040h		;79d2
	jr L_79D7		;79d4
L_79D6:
	add a,c			;79d6
L_79D7:
	ld (iy+001h),a		;79d7   ; la de la derecha
	inc iy		;79da   ; dos casillas
	inc iy		;79dc
	inc hl			;79de
	djnz L_79AF		;79df   ; las 16 parejas
	ret			;79e1
pinta_texto:		; Texto de HL (longitud y bytes) en la pantalla (fila E, columna D)
	push bc			;79e2
	ld b,(hl)			;79e3   ; la longitud
	inc hl			;79e4
	call copia_a_pantalla		;79e5   ; LDIRVM de B bytes a la pantalla en (D, E)
	pop bc			;79e8
	ret			;79e9
pinta_bloque:		; Bloque de HL (ancho, alto y bytes) en la pantalla
	push bc			;79ea
	push de			;79eb
	ld c,(hl)			;79ec   ; ancho y alto
	inc hl			;79ed
	ld b,(hl)			;79ee
	inc hl			;79ef
L_79F0:
	call copia_a_pantalla		;79f0   ; LDIRVM de B bytes a la pantalla en (D, E)
	inc e			;79f3   ; la fila siguiente
	dec c			;79f4
	jr nz,L_79F0		;79f5
	pop de			;79f7
	pop bc			;79f8
	ret			;79f9
copia_a_pantalla:		; LDIRVM de B bytes a la pantalla en (D, E)
	push bc			;79fa
	push de			;79fb
	push hl			;79fc
	call direccion_pantalla		;79fd   ; la direccion en la pantalla
	ld c,b			;7a00
	ld b,000h		;7a01
	add hl,bc			;7a03
	ex (sp),hl			;7a04
	call 0005ch		;7a05   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop hl			;7a08
	pop de			;7a09
	pop bc			;7a0a
	ret			;7a0b
aleatorio:		; A = un numero al azar (el registro R mezclado con 0xC011)
	push hl			;7a0c
	ld hl,0c011h		;7a0d   ; 0xC011: la semilla del aleatorio
	ld a,r		;7a10   ; el registro R: el refresco de la memoria, que cambia con cada instruccion
	xor (hl)			;7a12
	rrca			;7a13   ; mezclado con el anterior y rotado
	ld (hl),a			;7a14
	pop hl			;7a15
	ret			;7a16
a_cero:		; B bytes a cero desde HL
	ld (hl),000h		;7a17   ; un 0
	inc hl			;7a19
	djnz a_cero		;7a1a
	ret			;7a1c
borra_mapa:		; El mapa de RAM a 0x40 (en blanco)
	ld hl,0c179h		;7a1d   ; 0xC179: el mapa de la pantalla en RAM (32 x 19)
	ld bc,00260h		;7a20
L_7A23:
	ld (hl),040h		;7a23   ; 0x40: el espacio
	inc hl			;7a25
	dec bc			;7a26
	ld a,b			;7a27
	or c			;7a28
	jr nz,L_7A23		;7a29
	ret			;7a2b
espera_larga:		; Espera D x 256 vueltas de E
	inc d			;7a2c
L_7A2D:
	call espera		;7a2d   ; Espera E x 256 vueltas
	dec d			;7a30
	jr nz,L_7A2D		;7a31
	ret			;7a33
espera:		; Espera E x 256 vueltas
	push bc			;7a34
	ld b,000h		;7a35
L_7A37:
	djnz L_7A37		;7a37   ; 256 vueltas de djnz
	pop bc			;7a39
	dec e			;7a3a
	jr nz,espera		;7a3b   ; -> Espera E x 256 vueltas
	ret			;7a3d

; ----------------------------------------------------------------------
; DATOS sin_leer_7a3e: 8 bytes que no lee ningun codigo: 02 E2 06 80 00 36 07
;   0D (valores de registros del VDP)
;   0x7a3e..0x7a46  (8 bytes)

; ----------------------------------------------------------------------
; ===== DATOS =====
; ----------------------------------------------------------------------
DATA_sin_leer_7a3e:
	defb 002h,0e2h,006h,080h,000h,036h,007h,00dh	; 7a3e  .....6..

; ----------------------------------------------------------------------
; DATOS tramos_rondas: La zona 0 de cada ronda: 3 listas de 0xC1 bytes (0x73B2
;   copia la de la ronda a 0xC3ED). Cada tramo, 2 bytes: el numero (0-8, sus 8
;   columnas en 0xA2F6) y los bits (0-2 el tipo de enemigo, 4 enemigo grande,
;   5 premio ya salido, 6 bloque, 7 cofre); 0xFF el final
;   0x7a46..0x7c89  (579 bytes)
DATA_tramos_rondas:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,002h,000h,004h,040h,005h,000h,003h,080h	; 7a46  ...........@....
	defb 000h,000h,000h,000h,002h,000h,004h,080h,005h,000h,003h,000h,000h,000h,000h,000h	; 7a56  ................
	defb 002h,041h,004h,000h,005h,003h,003h,080h,000h,002h,002h,000h,003h,002h,000h,000h	; 7a66  .A..............
	defb 002h,001h,004h,000h,005h,042h,007h,040h,005h,002h,004h,003h,005h,083h,003h,043h	; 7a76  .....B.@.......C
	defb 000h,010h,001h,040h,000h,001h,000h,081h,001h,001h,000h,001h,000h,002h,001h,002h	; 7a86  ...@............
	defb 002h,001h,004h,040h,005h,001h,003h,080h,001h,001h,000h,000h,001h,001h,001h,000h	; 7a96  ...@............
	defb 000h,002h,001h,000h,001h,002h,000h,000h,002h,002h,004h,042h,005h,000h,006h,081h	; 7aa6  ...........B....
	defb 005h,003h,004h,042h,005h,003h,003h,002h,000h,003h,002h,043h,004h,003h,005h,083h	; 7ab6  ...B.......C....
	defb 003h,016h,000h,006h,002h,002h,004h,002h,005h,006h,004h,006h,005h,002h,003h,082h	; 7ac6  ................
	defb 000h,003h,002h,001h,003h,003h,000h,002h,002h,000h,004h,002h,005h,000h,003h,082h	; 7ad6  ................
	defb 000h,000h,000h,002h,000h,000h,000h,002h,002h,003h,004h,001h,005h,001h,004h,083h	; 7ae6  ................
	defb 005h,003h,007h,002h,005h,003h,003h,002h,000h,006h,000h,002h,000h,006h,000h,002h	; 7af6  ................
	defb 0ffh,000h,000h,002h,001h,003h,000h,000h,001h,002h,000h,004h,041h,005h,000h,003h	; 7b06  ............A...
	defb 081h,008h,000h,002h,002h,003h,000h,008h,002h,000h,002h,000h,082h,001h,002h,000h	; 7b16  ................
	defb 002h,002h,042h,004h,002h,005h,002h,003h,082h,001h,003h,000h,003h,000h,003h,008h	; 7b26  ..B.............
	defb 003h,008h,004h,000h,003h,002h,044h,007h,003h,005h,084h,004h,003h,005h,044h,003h	; 7b36  ......D.......D.
	defb 043h,008h,003h,002h,043h,003h,003h,008h,003h,002h,093h,003h,002h,008h,003h,002h	; 7b46  C...C...........
	defb 042h,003h,003h,008h,001h,002h,003h,003h,081h,008h,006h,002h,041h,003h,006h,008h	; 7b56  B...........A...
	defb 001h,002h,006h,004h,003h,005h,006h,004h,003h,005h,006h,004h,042h,005h,006h,006h	; 7b66  ............B...
	defb 082h,005h,000h,003h,041h,000h,003h,000h,003h,002h,003h,004h,014h,005h,004h,004h	; 7b76  ....A...........
	defb 004h,005h,002h,004h,004h,005h,002h,003h,004h,000h,000h,001h,000h,000h,000h,001h	; 7b86  ................
	defb 080h,000h,001h,001h,001h,000h,001h,001h,001h,000h,002h,001h,002h,000h,002h,001h	; 7b96  ................
	defb 082h,000h,003h,001h,003h,000h,003h,001h,003h,002h,014h,003h,004h,001h,004h,000h	; 7ba6  ................
	defb 084h,002h,002h,007h,042h,005h,002h,003h,002h,000h,006h,002h,046h,003h,006h,000h	; 7bb6  ....B.......F...
	defb 006h,0ffh,000h,001h,000h,002h,000h,001h,000h,002h,002h,001h,003h,042h,000h,002h	; 7bc6  .............B..
	defb 002h,002h,004h,083h,005h,006h,004h,043h,005h,006h,004h,013h,005h,006h,004h,043h	; 7bd6  .......C.......C
	defb 005h,006h,004h,003h,005h,006h,004h,003h,005h,006h,003h,004h,000h,004h,002h,002h	; 7be6  ................
	defb 004h,042h,005h,005h,004h,085h,005h,045h,007h,002h,005h,086h,004h,006h,005h,042h	; 7bf6  .B.....E.......B
	defb 004h,005h,005h,002h,004h,045h,005h,006h,003h,085h,000h,002h,002h,004h,004h,002h	; 7c06  .....E..........
	defb 005h,006h,004h,005h,005h,006h,004h,005h,005h,086h,003h,008h,000h,000h,002h,008h	; 7c16  ................
	defb 004h,000h,005h,003h,004h,003h,005h,003h,004h,003h,005h,016h,004h,042h,005h,006h	; 7c26  .............B..
	defb 006h,082h,005h,005h,004h,042h,005h,005h,003h,002h,000h,001h,002h,041h,004h,000h	; 7c36  .....B.......A..
	defb 005h,080h,004h,003h,005h,005h,004h,006h,005h,003h,004h,003h,005h,003h,003h,003h	; 7c46  ................
	defb 000h,096h,000h,006h,002h,006h,004h,002h,005h,002h,004h,006h,005h,043h,004h,005h	; 7c56  .............C..
	defb 005h,082h,003h,003h,008h,043h,008h,003h,008h,003h,002h,014h,004h,042h,005h,004h	; 7c66  .....C.......B..
	defb 004h,002h,005h,004h,007h,083h,005h,004h,003h,003h,000h,005h,000h,005h,000h,005h	; 7c76  ................
	defb 000h,005h,0ffh	; 7c86

; ----------------------------------------------------------------------
; DATOS zona3_alturas: La zona 3: 2 bytes por bloque de 8 filas (el dibujo en
;   0xB532, el tipo de enemigo) hasta 0xFF; la ronda 3 vuelve a 0x7C9B sin los
;   interruptores
;   0x7c89..0x7cbc  (51 bytes)
DATA_zona3_alturas:
	defb 000h,007h,001h,007h,002h,007h,003h,007h,001h,007h,002h,006h,001h,006h,001h,007h	; 7c89  ................
	defb 003h,007h,003h,006h,002h,006h,003h,006h,001h,007h,003h,007h,002h,007h,000h,007h	; 7c99  ................
	defb 003h,007h,003h,007h,003h,007h,002h,007h,004h,007h,005h,007h,005h,007h,005h,007h	; 7ca9  ................
	defb 005h,007h,0ffh	; 7cb9

; ----------------------------------------------------------------------
; DATOS zona3_plataformas: Las plataformas de la zona 3: 22 de 6 bytes
;   (altura, estado, fila, columna, extremos) y 0xFF
;   0x7cbc..0x7d41  (133 bytes)
DATA_zona3_plataformas:
	defb 00ah,002h,000h,00fh,00ah,014h,011h,003h,000h,011h,00eh,013h,019h,002h,000h,00ah	; 7cbc  ................
	defb 006h,017h,01dh,003h,000h,00fh,009h,014h,021h,002h,000h,011h,00ch,015h,029h,003h	; 7ccc  ........!.....).
	defb 000h,014h,00dh,017h,031h,002h,000h,00fh,00ch,014h,039h,003h,000h,011h,00dh,013h	; 7cdc  ....1.....9.....
	defb 041h,002h,000h,00ah,005h,00ch,046h,003h,000h,014h,00dh,017h,04bh,002h,000h,00ah	; 7cec  A.....F.....K...
	defb 006h,00dh,050h,003h,000h,00fh,005h,017h,05ah,002h,000h,010h,009h,014h,060h,003h	; 7cfc  ..P.....Z.....`.
	defb 000h,00fh,005h,017h,06ah,002h,000h,011h,00dh,017h,070h,003h,000h,008h,005h,017h	; 7d0c  ....j.....p.....
	defb 081h,002h,000h,012h,00dh,014h,086h,003h,000h,00bh,005h,00fh,08bh,002h,000h,012h	; 7d1c  ................
	defb 00fh,016h,090h,003h,000h,00eh,00ch,012h,095h,002h,000h,008h,006h,00eh,09ah,003h	; 7d2c  ................
	defb 000h,014h,00ch,017h,0ffh	; 7d3c

; ----------------------------------------------------------------------
; DATOS premios_colores: El color de cada uno de los 8 premios de los bloques
;   (0x48C4)
;   0x7d41..0x7d49  (8 bytes)
DATA_premios_colores:
	defb 00fh,00fh,00fh,004h,007h,009h,00dh,007h	; 7d41  ........

; ----------------------------------------------------------------------
; DATOS premios_puntos: Los puntos de cada premio: 2 cifras (millares,
;   centenas) para 0x70FB: 100 300 500 100 100 100 100 100
;   0x7d49..0x7d59  (16 bytes)
DATA_premios_puntos:
	defb 000h,001h,000h,003h,000h,005h,000h,001h,000h,001h,000h,001h,000h,001h,000h,001h	; 7d49  ................

; ----------------------------------------------------------------------
; DATOS bloques_columna: Los 8 bloques que se rompen: 5 casillas cada uno (las
;   columnas que entran con el bit 6 del tramo)
;   0x7d59..0x7d81  (40 bytes)
DATA_bloques_columna:
	defb 000h,000h,000h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 7d59  ................
	defb 0c0h,0c1h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 7d69  ................
	defb 0c0h,0c0h,0c0h,000h,000h,000h,0c0h,0c0h	; 7d79  ........

; ----------------------------------------------------------------------
; DATOS salas_enemigos: Los enemigos de cada una de las 10 salas: 4 de 4 bytes
;   (estado, Y, X, tipo)
;   0x7d81..0x7e21  (160 bytes)
DATA_salas_enemigos:
	defb 002h,02fh,0b0h,000h,002h,087h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d81  ./..............
	defb 003h,05fh,018h,000h,002h,05fh,078h,000h,003h,08fh,068h,001h,002h,08fh,080h,001h	; 7d91  ._..._x...h.....
	defb 002h,04fh,020h,000h,003h,03fh,0c0h,002h,000h,000h,000h,000h,000h,000h,000h,000h	; 7da1  .O ..?..........
	defb 002h,05fh,070h,002h,002h,03fh,0a0h,002h,000h,000h,000h,000h,000h,000h,000h,000h	; 7db1  ._p..?..........
	defb 002h,05fh,080h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7dc1  ._..............
	defb 002h,05fh,080h,001h,003h,05fh,080h,002h,002h,08fh,060h,002h,003h,08fh,090h,001h	; 7dd1  ._..._....`.....
	defb 002h,05fh,090h,002h,003h,05fh,068h,001h,002h,08fh,080h,002h,003h,08fh,080h,000h	; 7de1  ._..._h.........
	defb 003h,06fh,090h,002h,002h,057h,0b0h,001h,000h,000h,000h,000h,000h,000h,000h,000h	; 7df1  .o...W..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e01  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e11  ................

; ----------------------------------------------------------------------
; DATOS puertas_rondas: Las puertas de cada ronda: 3 listas de 0xFB bytes; por
;   sala, puertas de 5 bytes (columna, fila, sala o 0xF0/0xE0, puerta de
;   llegada, numero) y 0xFF
;   0x7e21..0x8112  (753 bytes)
DATA_puertas_rondas:
	defb 004h,003h,001h,0f0h,001h,013h,003h,000h,004h,002h,003h,00eh,001h,008h,003h,01bh	; 7e21  ................
	defb 00eh,000h,001h,004h,0ffh,008h,003h,000h,0f0h,005h,00fh,003h,000h,002h,006h,007h	; 7e31  ................
	defb 009h,000h,002h,007h,01ah,009h,000h,003h,008h,005h,00fh,002h,00fh,009h,008h,00fh	; 7e41  ................
	defb 007h,025h,00ah,00bh,00fh,000h,0f0h,00bh,0ffh,006h,007h,003h,012h,00ch,016h,005h	; 7e51  .%..............
	defb 002h,00ch,00dh,01ah,005h,000h,002h,00eh,004h,00eh,001h,009h,00fh,01bh,00eh,001h	; 7e61  ................
	defb 008h,010h,0ffh,012h,00fh,001h,008h,011h,01bh,001h,002h,00ch,012h,003h,00fh,004h	; 7e71  ................
	defb 017h,013h,01bh,00fh,003h,015h,014h,003h,002h,003h,015h,015h,0ffh,012h,005h,000h	; 7e81  ................
	defb 0f0h,016h,003h,009h,003h,013h,017h,013h,009h,005h,019h,018h,0ffh,005h,009h,004h	; 7e91  ................
	defb 018h,019h,014h,009h,000h,0e0h,01ah,017h,009h,006h,020h,01bh,01ah,009h,004h,017h	; 7ea1  .......... .....
	defb 01ch,005h,00fh,007h,026h,01dh,00fh,00fh,002h,00fh,01eh,019h,00fh,006h,021h,01fh	; 7eb1  ....&.........!.
	defb 0ffh,003h,009h,005h,01bh,020h,004h,00fh,005h,01fh,021h,007h,00fh,003h,012h,022h	; 7ec1  ..... ....!...."
	defb 00ah,00fh,001h,008h,023h,01ah,00fh,002h,00fh,024h,0ffh,004h,004h,007h,02dh,025h	; 7ed1  ....#....$....-%
	defb 004h,00fh,005h,01dh,026h,011h,00fh,008h,02ah,027h,019h,00fh,007h,025h,02dh,0ffh	; 7ee1  ....&...*'...%-.
	defb 01ah,003h,004h,017h,028h,010h,006h,000h,0f0h,029h,004h,009h,007h,027h,02ah,01ah	; 7ef1  ....(....)...'*.
	defb 009h,009h,02ch,02bh,0ffh,00fh,003h,008h,02bh,02ch,003h,009h,000h,0e0h,02eh,01bh	; 7f01  ..,+....+,......
	defb 009h,000h,0f0h,02fh,0ffh,003h,00ah,000h,0f0h,032h,0ffh,004h,003h,000h,003h,001h	; 7f11  .../.....2......
	defb 013h,003h,000h,003h,002h,003h,00eh,001h,0f0h,003h,01bh,00eh,001h,005h,004h,0ffh	; 7f21  ................
	defb 008h,003h,000h,0f0h,005h,00fh,003h,001h,00ah,006h,007h,009h,000h,0f0h,007h,01ah	; 7f31  ................
	defb 009h,002h,00dh,008h,005h,00fh,000h,003h,009h,008h,00fh,000h,004h,00ah,00bh,00fh	; 7f41  ................
	defb 002h,00fh,00bh,0ffh,006h,007h,001h,008h,00ch,016h,005h,001h,005h,00dh,01ah,005h	; 7f51  ................
	defb 000h,001h,00eh,004h,00eh,003h,015h,00fh,01bh,00eh,008h,029h,010h,0ffh,012h,00fh	; 7f61  ...........)....
	defb 004h,018h,011h,01bh,001h,002h,00ch,012h,003h,00fh,002h,00ch,013h,01bh,00fh,002h	; 7f71  ................
	defb 00ch,014h,003h,002h,002h,00ch,015h,0ffh,012h,005h,008h,028h,016h,003h,009h,005h	; 7f81  ...........(....
	defb 019h,017h,013h,009h,009h,02ch,018h,0ffh,005h,009h,000h,001h,019h,014h,009h,000h	; 7f91  .....,..........
	defb 0f0h,01ah,017h,009h,006h,020h,01bh,01ah,009h,006h,022h,01ch,005h,00fh,001h,006h	; 7fa1  ..... ....".....
	defb 01dh,00fh,00fh,007h,026h,01eh,019h,00fh,004h,016h,01fh,0ffh,003h,009h,001h,006h	; 7fb1  ....&...........
	defb 020h,004h,00fh,002h,00dh,021h,007h,00fh,008h,029h,022h,00ah,00fh,005h,01eh,023h	; 7fc1   ....!...)"....#
	defb 01ah,00fh,009h,02eh,024h,0ffh,004h,004h,000h,0f0h,025h,004h,00fh,003h,011h,026h	; 7fd1  ....$.....%....&
	defb 011h,00fh,000h,0f0h,027h,019h,00fh,008h,028h,02dh,0ffh,01ah,003h,009h,02ch,028h	; 7fe1  ....'...(-....,(
	defb 010h,006h,005h,01ch,029h,004h,009h,001h,00bh,02ah,01ah,009h,007h,025h,02bh,0ffh	; 7ff1  ....)....*...%+.
	defb 00fh,003h,009h,02ch,02ch,003h,009h,000h,0f0h,02eh,01bh,009h,000h,0e0h,02fh,0ffh	; 8001  ...,,........./.
	defb 003h,00ah,000h,0f0h,032h,0ffh,004h,003h,001h,0f0h,001h,013h,003h,005h,01eh,002h	; 8011  ....2...........
	defb 003h,00eh,007h,027h,003h,01bh,00eh,003h,014h,004h,0ffh,008h,003h,001h,005h,005h	; 8021  ...'............
	defb 00fh,003h,000h,0e0h,006h,007h,009h,003h,015h,007h,01ah,009h,001h,00ah,008h,005h	; 8031  ................
	defb 00fh,007h,026h,009h,008h,00fh,001h,008h,00ah,00bh,00fh,000h,0f0h,00bh,0ffh,006h	; 8041  ..&.............
	defb 007h,000h,001h,00ch,016h,005h,004h,017h,00dh,01ah,005h,006h,024h,00eh,004h,00eh	; 8051  ............$...
	defb 005h,019h,00fh,01bh,00eh,005h,01dh,010h,0ffh,012h,00fh,008h,029h,011h,01bh,001h	; 8061  ............)...
	defb 008h,02bh,012h,003h,00fh,008h,02ah,013h,01bh,00fh,003h,013h,014h,003h,002h,001h	; 8071  .+....*.........
	defb 007h,015h,0ffh,012h,005h,009h,02ch,016h,003h,009h,002h,00fh,017h,013h,009h,002h	; 8081  ......,.........
	defb 00fh,018h,0ffh,005h,009h,005h,01fh,019h,014h,009h,000h,001h,01ah,017h,009h,000h	; 8091  ................
	defb 0f0h,01bh,01ah,009h,000h,0e0h,01ch,005h,00fh,002h,010h,01dh,00fh,00fh,000h,001h	; 80a1  ................
	defb 01eh,019h,00fh,006h,020h,01fh,0ffh,003h,009h,008h,028h,020h,004h,00fh,000h,001h	; 80b1  .... .....( ....
	defb 021h,007h,00fh,009h,02fh,022h,00ah,00fh,003h,015h,023h,01ah,00fh,008h,02ah,024h	; 80c1  !.../"....#...*$
	defb 0ffh,004h,004h,001h,005h,025h,004h,00fh,007h,02dh,026h,011h,00fh,000h,001h,027h	; 80d1  .....%...-&....'
	defb 019h,00fh,007h,026h,02dh,0ffh,01ah,003h,009h,02eh,028h,010h,006h,003h,012h,029h	; 80e1  ...&-.....(....)
	defb 004h,009h,003h,011h,02ah,01ah,009h,008h,02ah,02bh,0ffh,00fh,003h,008h,02ah,02ch	; 80f1  ....*...*+....*,
	defb 003h,009h,000h,003h,02eh,01bh,009h,005h,019h,02fh,0ffh,003h,00ah,002h,0f0h,032h	; 8101  ........./.....2
	defb 0ffh	; 8111

; ----------------------------------------------------------------------
; DATOS puente: Las 5 casillas (columna, fila) del puente que tienden las
;   llaves (objeto 8)
;   0x8112..0x811c  (10 bytes)
DATA_puente:
	defb 00bh,010h,00dh,00eh,00fh,00eh,011h,00eh,013h,010h	; 8112  ..........

; ----------------------------------------------------------------------
; DATOS salas_cofres: Los cofres de las 10 salas: (hay, columna, fila); se
;   copian a 0xC4AE
;   0x811c..0x813a  (30 bytes)
DATA_salas_cofres:
	defb 001h,019h,00ah,001h,018h,010h,001h,018h,00fh,001h,00ah,010h,001h,01ah,004h,001h	; 811c  ................
	defb 00eh,006h,001h,01bh,004h,001h,006h,005h,001h,004h,004h,000h,000h,000h	; 812c  ..............

; ----------------------------------------------------------------------
; DATOS salas_plataformas: La plataforma de cada sala: 5 bytes (estado, fila,
;   columna, extremos); 0 = ninguna
;   0x813a..0x816c  (50 bytes)
DATA_salas_plataformas:
	defb 003h,006h,00ch,00ah,00fh,000h,000h,000h,000h,000h,001h,00eh,00fh,009h,014h,000h	; 813a  ................
	defb 000h,000h,000h,000h,001h,008h,00dh,007h,016h,000h,000h,000h,000h,000h,001h,006h	; 814a  ................
	defb 009h,003h,017h,001h,007h,01ah,008h,01ah,003h,009h,00fh,007h,015h,000h,000h,000h	; 815a  ................
	defb 000h,000h	; 816a

; ----------------------------------------------------------------------
; DATOS curva_salto: La curva del salto en pixeles por cuadro hasta 0x80: Wiz
;   salta desde 0x8172; la muerte lee un byte de cada dos desde 0x816C; el
;   vuelo del final, todos desde 0x816C
;   0x816c..0x8195  (41 bytes)
DATA_curva_salto:
	defb 0fbh,0fbh,0fbh,0fbh,0fbh,0fch,0fch,0fdh,0fdh,0feh,0feh,0ffh,0ffh,0ffh,0ffh,000h	; 816c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,002h,002h,003h	; 817c  ................
	defb 003h,004h,004h,005h,005h,005h,005h,005h,080h	; 818c  .........

; ----------------------------------------------------------------------
; DATOS curva_disparo5: La curva del disparo del objeto 9 (tipo 5): el paso de
;   la Y en cada cuadro
;   0x8195..0x81d1  (60 bytes)
DATA_curva_disparo5:
	defb 0fbh,0fbh,0fbh,0fbh,0fbh,0fch,0fch,0fdh,0fdh,0feh,0feh,0ffh,0ffh,0ffh,0ffh,000h	; 8195  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,002h,002h,003h	; 81a5  ................
	defb 003h,004h,004h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h	; 81b5  ................
	defb 005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h,005h	; 81c5  ............

; ----------------------------------------------------------------------
; DATOS curva_enemigo: La curva del salto de los enemigos, hasta 0x80
;   0x81d1..0x81e6  (21 bytes)
DATA_curva_enemigo:
	defb 0e8h,0eeh,0f4h,0f8h,0fch,0fdh,0feh,0ffh,000h,000h,000h,000h,001h,002h,003h,004h	; 81d1  ................
	defb 008h,00ch,012h,018h,080h	; 81e1

; ----------------------------------------------------------------------
; DATOS curva_jefe: La curva del salto del jefe, hasta 0x80
;   0x81e6..0x81f1  (11 bytes)
DATA_curva_jefe:
	defb 0feh,0feh,0ffh,000h,000h,000h,000h,001h,002h,002h,080h	; 81e6  ...........

; ----------------------------------------------------------------------
; DATOS truco_palanca: Las 6 direcciones del truco de la palanca 1 en el
;   titulo: 5 5 3 1 1 7 (abajo, abajo, derecha, arriba, arriba, izquierda)
;   0x81f1..0x81f7  (6 bytes)
DATA_truco_palanca:
	defb 005h,005h,003h,001h,001h,007h	; 81f1

; ----------------------------------------------------------------------
; DATOS truco_fin: 0xFF detras del truco (no se lee: la cuenta para en 6)
;   0x81f7..0x81f8  (1 bytes)
DATA_truco_fin:
	defb 0ffh	; 81f7

; ----------------------------------------------------------------------
; DATOS jefe_vacio: El jefe en el mapa sin dibujo: 6 x 6 casillas 0x40 (se
;   pinta debajo en cada paso)
;   0x81f8..0x821e  (38 bytes)
DATA_jefe_vacio:
	defb 006h,006h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h	; 81f8  ..@@@@@@@@@@@@@@
	defb 040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h	; 8208  @@@@@@@@@@@@@@@@
	defb 040h,040h,040h,040h,040h,040h	; 8218

; ----------------------------------------------------------------------
; DATOS ola_tipo6: La ola del enemigo de tipo 6: 32 pasos de Y
;   0x821e..0x823e  (32 bytes)
DATA_ola_tipo6:
	defb 0f9h,0f9h,0fch,0fdh,0feh,0ffh,0ffh,000h,000h,001h,001h,002h,003h,004h,007h,007h	; 821e  ................
	defb 007h,007h,004h,003h,002h,001h,001h,000h,000h,0ffh,0ffh,0feh,0fdh,0fch,0f9h,0f9h	; 822e  ................

; ----------------------------------------------------------------------
; DATOS ola_tipo7: La ola del enemigo de tipo 7
;   0x823e..0x825e  (32 bytes)
DATA_ola_tipo7:
	defb 000h,000h,000h,000h,000h,010h,010h,010h,010h,00eh,00ah,008h,004h,002h,001h,000h	; 823e  ................
	defb 000h,0ffh,0feh,0fch,0f8h,0f6h,0f2h,0f0h,0f0h,0f0h,0f0h,000h,000h,000h,000h,000h	; 824e  ................

; ----------------------------------------------------------------------
; DATOS enemigos_colores: El color de cada tipo de enemigo (0-7)
;   0x825e..0x8266  (8 bytes)
DATA_enemigos_colores:
	defb 009h,006h,004h,00fh,00dh,004h,00fh,005h	; 825e  ........

; ----------------------------------------------------------------------
; DATOS jefe_colores: El color de la cara del jefe en cada zona (0-4; 0 sin
;   jefe)
;   0x8266..0x826b  (5 bytes)
DATA_jefe_colores:
	defb 000h,0c0h,070h,000h,0d0h	; 8266

; ----------------------------------------------------------------------
; DATOS enemigos_muertos: El dibujo de cada tipo al morir
;   0x826b..0x8273  (8 bytes)
DATA_enemigos_muertos:
	defb 034h,034h,034h,034h,038h,0d4h,054h,034h	; 826b  44448.T4

; ----------------------------------------------------------------------
; DATOS enemigos_caen: El dibujo de cada tipo al caer
;   0x8273..0x8279  (6 bytes)
DATA_enemigos_caen:
	defb 028h,028h,040h,058h,038h,0d4h	; 8273

; ----------------------------------------------------------------------
; DATOS tipo5_dibujos: Los dibujos del enemigo de tipo 5
;   0x8279..0x827e  (5 bytes)
DATA_tipo5_dibujos:
	defb 0c8h,0cch,0d0h,0d4h,0c8h	; 8279

; ----------------------------------------------------------------------
; DATOS grande_estados: El estado siguiente del enemigo grande al cambiar de
;   rumbo
;   0x827e..0x8282  (4 bytes)
DATA_grande_estados:
	defb 002h,001h,004h,003h	; 827e

; ----------------------------------------------------------------------
; DATOS enemigos_puntos: Los puntos de cada tipo de enemigo: 2 cifras
;   (centenas, decenas): 100 100 300 120 150 100 200 200
;   0x8282..0x8292  (16 bytes)
DATA_enemigos_puntos:
	defb 001h,000h,001h,000h,003h,000h,001h,002h,001h,005h,001h,000h,002h,000h,002h,000h	; 8282  ................

; ----------------------------------------------------------------------
; DATOS enemigos_golpes: Los golpes que aguanta cada tipo
;   0x8292..0x829a  (8 bytes)
DATA_enemigos_golpes:
	defb 001h,002h,00ah,002h,003h,001h,001h,001h	; 8292  ........

; ----------------------------------------------------------------------
; DATOS balas_colores: El color de cada bala o premio que cae (0x16F)
;   0x829a..0x829f  (5 bytes)
DATA_balas_colores:
	defb 006h,004h,007h,00dh,006h	; 829a

; ----------------------------------------------------------------------
; DATOS jefe_golpes: Los golpes que aguanta el jefe de cada zona
;   0x829f..0x82a4  (5 bytes)
DATA_jefe_golpes:
	defb 000h,013h,01dh,000h,031h	; 829f

; ----------------------------------------------------------------------
; DATOS objetos_iniciales: Los objetos con que se empieza la partida (10)
;   0x82a4..0x82ae  (10 bytes)
DATA_objetos_iniciales:
	defb 001h,000h,000h,000h,000h,000h,000h,001h,000h,000h	; 82a4  ..........

; ----------------------------------------------------------------------
; DATOS objetos_iniciales_fin: Un 0 que no se lee
;   0x82ae..0x82af  (1 bytes)
DATA_objetos_iniciales_fin:
	defb 000h	; 82ae

; ----------------------------------------------------------------------
; DATOS objetos_dibujos: Los dibujos de los 11 objetos: ancho 2, alto 2 y 4
;   casillas (el marcador y lo que sale del cofre)
;   0x82af..0x82f1  (66 bytes)
DATA_objetos_dibujos:
	defb 002h,002h,0f0h,0f1h,0f2h,0f3h,002h,002h,0e4h,0e5h,0e6h,0e7h,002h,002h,0f8h,0f9h	; 82af  ................
	defb 0fah,0fbh,002h,002h,0f4h,0f5h,0f6h,0f7h,002h,002h,0fch,0fdh,0feh,0ffh,002h,002h	; 82bf  ................
	defb 0e8h,0e9h,0eah,0ebh,002h,002h,0ech,0edh,0eeh,0efh,002h,002h,0bbh,0bdh,0bch,0beh	; 82cf  ................
	defb 002h,002h,0d4h,0d6h,0d5h,0d7h,002h,002h,0dch,0ddh,0deh,0dfh,002h,002h,0d8h,0d9h	; 82df  ................
	defb 0dah,0dbh	; 82ef

; ----------------------------------------------------------------------
; DATOS objeto_vacio: El hueco de un objeto que no hay: 4 casillas en blanco
;   0x82f1..0x82f7  (6 bytes)
DATA_objeto_vacio:
	defb 002h,002h,040h,040h,040h,040h	; 82f1

; ----------------------------------------------------------------------
; DATOS cofre_cerrado: El cofre cerrado: 0xE0-0xE3
;   0x82f7..0x82fd  (6 bytes)
DATA_cofre_cerrado:
	defb 002h,002h,0e0h,0e1h,0e2h,0e3h	; 82f7

; ----------------------------------------------------------------------
; DATOS final_casillas: 4 parejas de casillas que se ponen en el mapa al
;   acabar la ronda 3
;   0x82fd..0x8305  (8 bytes)
DATA_final_casillas:
	defb 00ah,00ch,00bh,00dh,0b6h,0b8h,0b7h,0b9h	; 82fd  ........

; ----------------------------------------------------------------------
; DATOS mensajes_bloques: 5 bloques de 4 x 2 casillas (2 de ancho y alto + 8):
;   los rotulos de la salida y del final
;   0x8305..0x8337  (50 bytes)
DATA_mensajes_bloques:
	defb 004h,002h,030h,032h,031h,033h,034h,035h,036h,037h,004h,002h,038h,03ah,039h,03bh	; 8305  ..02134567..8:9;
	defb 03ch,03dh,03eh,03fh,004h,002h,028h,02ah,029h,02bh,02ch,02dh,02eh,02fh,004h,002h	; 8315  <=>?..(*)+,-./..
	defb 024h,026h,025h,027h,034h,035h,036h,037h,004h,002h,0bah,0c8h,0c9h,0d3h,034h,035h	; 8325  $&%'4567......45
	defb 036h,037h	; 8335

; ----------------------------------------------------------------------
; DATOS jefe_dibujos: Los 6 dibujos del jefe: 6 x 6 casillas (boca cerrada o
;   abierta, mirando a un lado u otro, y uno mas)
;   0x8337..0x841b  (228 bytes)
DATA_jefe_dibujos:
	defb 006h,006h,060h,062h,064h,066h,040h,040h,061h,063h,065h,067h,040h,040h,068h,06ah	; 8337  ..`bdf@@aceg@@hj
	defb 06ch,06eh,070h,072h,069h,06bh,06dh,06fh,071h,073h,074h,076h,078h,07ah,07ch,07eh	; 8347  lnprikmoqstvxz|~
	defb 075h,077h,079h,07bh,07dh,07fh,006h,006h,060h,062h,064h,066h,040h,040h,061h,063h	; 8357  uwy{}...`bdf@@ac
	defb 065h,067h,040h,040h,068h,06ah,06ch,06eh,070h,072h,069h,06bh,06dh,06fh,071h,073h	; 8367  eg@@hjlnprikmoqs
	defb 080h,082h,084h,086h,07ch,07eh,081h,083h,085h,087h,07dh,07fh,006h,006h,088h,08ah	; 8377  ....|~....}.....
	defb 08ch,08eh,040h,040h,089h,08bh,08dh,08fh,040h,040h,090h,092h,094h,096h,070h,072h	; 8387  ..@@....@@....pr
	defb 091h,093h,095h,097h,071h,073h,098h,09ah,078h,07ah,07ch,07eh,099h,09bh,079h,07bh	; 8397  ....qs..xz|~..y{
	defb 07dh,07fh,006h,006h,040h,040h,064h,066h,060h,062h,040h,040h,065h,067h,061h,063h	; 83a7  }...@@df`b@@egac
	defb 070h,072h,06ch,06eh,068h,06ah,071h,073h,06dh,06fh,069h,06bh,07ch,07eh,078h,07ah	; 83b7  prlnhjqsmoik|~xz
	defb 074h,076h,07dh,07fh,079h,07bh,075h,077h,006h,006h,040h,040h,064h,066h,060h,062h	; 83c7  tv}.y{uw..@@df`b
	defb 040h,040h,065h,067h,061h,063h,070h,072h,06ch,06eh,068h,06ah,071h,073h,06dh,06fh	; 83d7  @@egacprlnhjqsmo
	defb 069h,06bh,07ch,07eh,084h,086h,080h,082h,07dh,07fh,085h,087h,081h,083h,006h,006h	; 83e7  ik|~....}.......
	defb 040h,040h,08ch,08eh,088h,08ah,040h,040h,08dh,08fh,089h,08bh,070h,072h,094h,096h	; 83f7  @@....@@....pr..
	defb 090h,092h,071h,073h,095h,097h,091h,093h,07ch,07eh,078h,07ah,098h,09ah,07dh,07fh	; 8407  ..qs....|~xz..}.
	defb 079h,07bh,099h,09bh	; 8417

; ----------------------------------------------------------------------
; DATOS dibujo_final: El dibujo del final: 12 lineas de 11 casillas, que se
;   pintan una a una (0x69D8)
;   0x841b..0x849f  (132 bytes)
DATA_dibujo_final:
	defb 040h,040h,00fh,00fh,040h,040h,040h,00fh,00fh,040h,040h,040h,00fh,00fh,00fh,00fh	; 841b  @@..@@@..@@@....
	defb 040h,00fh,00fh,00fh,00fh,040h,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 842b  @....@..........
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 843b  ................
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 844b  ................
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,040h,00fh,00fh	; 845b  .............@..
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,040h,040h,040h,00fh,00fh,00fh,00fh,00fh,00fh	; 846b  .......@@@......
	defb 00fh,040h,040h,040h,040h,040h,00fh,00fh,00fh,00fh,00fh,040h,040h,040h,040h,040h	; 847b  .@@@@@.....@@@@@
	defb 040h,040h,00fh,00fh,00fh,040h,040h,040h,040h,040h,040h,040h,040h,040h,00fh,040h	; 848b  @@...@@@@@@@@@.@
	defb 040h,040h,040h,040h	; 849b

; ----------------------------------------------------------------------
; DATOS textos_marcador: Los textos del marcador (columna, fila, longitud,
;   letras): SCORE, HI-SCORE, TIME
;   0x849f..0x84c2  (35 bytes)
DATA_textos_marcador:
	defb 004h,000h,005h,053h,043h,04fh,052h,045h,00ch,000h,008h,048h,049h,05dh,053h,043h	; 849f  ...SCORE...HI]SC
	defb 04fh,052h,045h,018h,000h,004h,054h,049h,04dh,045h,018h,001h,005h,001h,000h,000h	; 84af  ORE...TIME......
	defb 000h,000h,0ffh	; 84bf

; ----------------------------------------------------------------------
; DATOS game_over: GAME OVER: una entrada de lista (0x0A, 0x17) cuyo texto usa
;   el codigo en 0x84C4 con su propia posicion
;   0x84c2..0x84cf  (13 bytes)
DATA_game_over:
	defb 00ah,017h,009h,047h,041h,04dh,045h,040h,04fh,056h,045h,052h,0ffh	; 84c2  ...GAME@OVER.

; ----------------------------------------------------------------------
; DATOS textos_bonus: CONGRATULATIONS y BONUS ... PTS
;   0x84cf..0x84f5  (38 bytes)
DATA_textos_bonus:
	defb 008h,006h,00fh,043h,04fh,04eh,047h,052h,041h,054h,055h,04ch,041h,054h,049h,04fh	; 84cf  ...CONGRATULATIO
	defb 04eh,053h,008h,008h,010h,042h,04fh,04eh,055h,053h,040h,001h,000h,000h,000h,000h	; 84df  NS...BONUS@.....
	defb 000h,040h,050h,054h,053h,0ffh	; 84ef

; ----------------------------------------------------------------------
; DATOS textos_time_over: TIME OVER
;   0x84f5..0x8502  (13 bytes)
DATA_textos_time_over:
	defb 00ch,008h,009h,054h,049h,04dh,045h,040h,04fh,056h,045h,052h,0ffh	; 84f5  ...TIME@OVER.

; ----------------------------------------------------------------------
; DATOS textos_dragon: DRAGON DIED! y BONUS ... PTS
;   0x8502..0x8523  (33 bytes)
DATA_textos_dragon:
	defb 009h,006h,00ch,044h,052h,041h,047h,04fh,04eh,040h,044h,049h,045h,044h,05eh,008h	; 8502  ...DRAGON@DIED^.
	defb 008h,00eh,042h,04fh,04eh,055h,053h,040h,005h,000h,000h,000h,040h,050h,054h,053h	; 8512  ..BONUS@....@PTS
	defb 0ffh	; 8522

; ----------------------------------------------------------------------
; DATOS titulo_colores_filas: Los colores del titulo: 5 parejas (fila, color)
;   0x8523..0x852d  (10 bytes)
DATA_titulo_colores_filas:
	defb 018h,080h,02ch,040h,035h,050h,03eh,070h,047h,0f0h	; 8523  ..,@5P>pG.

; ----------------------------------------------------------------------
; DATOS titulo_dibujo: El nombre del titulo: 5 filas de 18 casillas
;   0x852d..0x8589  (92 bytes)
DATA_titulo_dibujo:
	defb 005h,012h,040h,060h,061h,040h,062h,063h,064h,065h,077h,078h,079h,07ah,07bh,07ch	; 852d  ..@`a@bcdewxyz{|
	defb 07dh,07eh,07fh,080h,066h,067h,068h,069h,06ah,06bh,06ch,06dh,081h,082h,083h,084h	; 853d  }~..fghijklm....
	defb 085h,086h,087h,088h,089h,08ah,040h,040h,040h,06eh,040h,06fh,070h,071h,072h,08bh	; 854d  ......@@@n@opqr.
	defb 08ch,08dh,08eh,08fh,090h,091h,092h,093h,040h,040h,040h,040h,040h,073h,074h,075h	; 855d  ........@@@@@stu
	defb 076h,094h,095h,096h,097h,098h,099h,09ah,09bh,09ch,040h,040h,040h,040h,040h,040h	; 856d  v.........@@@@@@
	defb 040h,040h,040h,09dh,09eh,09fh,0a0h,0a1h,0a2h,0a3h,0a4h,0a5h	; 857d  @@@.........

; ----------------------------------------------------------------------
; DATOS titulo_colores: Los 3 colores con que cambia el nombre
;   0x8589..0x858c  (3 bytes)
DATA_titulo_colores:
	defb 090h,080h,060h	; 8589

; ----------------------------------------------------------------------
; DATOS textos_titulo: PUSH SPACE KEY, (c) SONY CORP. y (c) SEIBU KAIHATSU
;   0x858c..0x85ca  (62 bytes)
DATA_textos_titulo:
	defb 006h,00fh,010h,040h,040h,050h,055h,053h,048h,040h,053h,050h,041h,043h,045h,040h	; 858c  ...@@PUSH@SPACE@
	defb 04bh,045h,059h,007h,013h,010h,05ch,001h,009h,008h,006h,040h,053h,04fh,04eh,059h	; 859c  KEY...\....@SONY
	defb 040h,043h,04fh,052h,050h,05fh,005h,015h,014h,05ch,001h,009h,008h,006h,040h,053h	; 85ac  @CORP_...\....@S
	defb 045h,049h,042h,055h,040h,04bh,041h,049h,048h,041h,054h,053h,055h,0ffh	; 85bc  EIBU@KAIHATSU.

; ----------------------------------------------------------------------
; DATOS textos_princesa: SORRY! I'M NOT / REALLY A PRINCESS. / TRY NEXT ROUND!
;   0x85ca..0x8604  (58 bytes)
DATA_textos_princesa:
	defb 008h,007h,00fh,053h,04fh,052h,052h,059h,05eh,040h,040h,049h,05bh,04dh,040h,04eh	; 85ca  ...SORRY^@@I[M@N
	defb 04fh,054h,007h,009h,012h,052h,045h,041h,04ch,04ch,059h,040h,041h,040h,050h,052h	; 85da  OT...REALLY@A@PR
	defb 049h,04eh,043h,045h,053h,053h,05fh,008h,00bh,00fh,054h,052h,059h,040h,04eh,045h	; 85ea  INCESS_...TRY@NE
	defb 058h,054h,040h,052h,04fh,055h,04eh,044h,05eh,0ffh	; 85fa  XT@ROUND^.

; ----------------------------------------------------------------------
; DATOS texto_player: "PLAYER 1" (longitud 8): no lo lee nadie
;   0x8604..0x860d  (9 bytes)
DATA_texto_player:
	defb 008h,050h,04ch,041h,059h,045h,052h,040h,001h	; 8604  .PLAYER@.

; ----------------------------------------------------------------------
; DATOS textos_earth: SORRY! / RETURN TO EARTH!
;   0x860d..0x862a  (29 bytes)
DATA_textos_earth:
	defb 00ch,007h,006h,053h,04fh,052h,052h,059h,05eh,007h,009h,010h,052h,045h,054h,055h	; 860d  ...SORRY^...RETU
	defb 052h,04eh,040h,054h,04fh,040h,045h,041h,052h,054h,048h,05eh,0ffh	; 861d  RN@TO@EARTH^.

; ----------------------------------------------------------------------
; DATOS texto_ready: READY!
;   0x862a..0x8631  (7 bytes)
DATA_texto_ready:
	defb 006h,052h,045h,041h,044h,059h,05eh	; 862a

; ----------------------------------------------------------------------
; DATOS texto_round: ROUND
;   0x8631..0x863b  (10 bytes)
DATA_texto_round:
	defb 00dh,00ah,006h,052h,04fh,055h,04eh,044h,040h,0ffh	; 8631  ...ROUND@.

; ----------------------------------------------------------------------
; DATOS texto_blanco: 6 espacios (lo que borra el READY)
;   0x863b..0x8642  (7 bytes)
DATA_texto_blanco:
	defb 006h,040h,040h,040h,040h,040h,040h	; 863b

; ----------------------------------------------------------------------
; DATOS sin_leer_8642: 4 bytes que no lee nadie
;   0x8642..0x8646  (4 bytes)
DATA_sin_leer_8642:
	defb 003h,000h,000h,000h	; 8642

; ----------------------------------------------------------------------
; DATOS time_inicial: El TIME de salida: 0 0 0 0 1 (10000) y dos ceros
;   0x8646..0x864d  (7 bytes)
DATA_time_inicial:
	defb 000h,000h,000h,000h,001h,000h,000h	; 8646

; ----------------------------------------------------------------------
; DATOS musica_0: La musica 0, el silencio: cabecera (0xFF = musica en bucle;
;   los tres canales a 0x8654) y su lista: registro 7 = 0xBF (todo cerrado),
;   0x80 cuadros callado y vuelta
;   0x864d..0x865b  (14 bytes)

; ----------------------------------------------------------------------
; ===== SONIDO =====
; ----------------------------------------------------------------------
DATA_musica_0:
	defb 0ffh,054h,086h,054h,086h,054h,086h,0f7h,0bfh,000h,080h,0ffh,054h,086h	; 864d  .T.T.T......T.

; ----------------------------------------------------------------------
; DATOS canales_callados: Los 3 canales al arrancar: 8 bytes cada uno
;   (registro del canal, tipo, cuenta, nota, puntero)
;   0x865b..0x8673  (24 bytes)
DATA_canales_callados:
	defb 000h,0ffh,000h,001h,054h,086h,054h,086h,002h,0ffh,000h,001h,054h,086h,054h,086h	; 865b  ....T.T.....T.T.
	defb 004h,0ffh,000h,001h,054h,086h,054h,086h	; 866b  ....T.T.

; ----------------------------------------------------------------------
; DATOS musica_jefe: La musica del jefe
;   0x8673..0x86bd  (74 bytes)
DATA_musica_jefe:
	defb 0ffh,07ah,086h,07ah,086h,07ah,086h,029h,00eh,029h,00eh,027h,00eh,029h,00eh,029h	; 8673  .z.z.z.).).'.).)
	defb 00eh,039h,00eh,02bh,00eh,03bh,00eh,020h,00eh,024h,00eh,025h,00eh,024h,00eh,029h	; 8683  .9.+.;. .$.%.$.)
	defb 00eh,027h,00eh,024h,00eh,020h,00eh,029h,00eh,029h,00eh,027h,00eh,029h,00eh,029h	; 8693  .'.$. .).).'.).)
	defb 00eh,039h,00eh,02bh,00eh,03bh,00eh,029h,00eh,02bh,00eh,030h,00eh,032h,00eh,02bh	; 86a3  .9.+.;.).+.0.2.+
	defb 00eh,032h,00eh,033h,00eh,034h,00eh,0ffh,07ah,086h	; 86b3  .2.3.4..z.

; ----------------------------------------------------------------------
; DATOS sonido_86bd: Efecto (0x00) de la ronda acabada
;   0x86bd..0x873d  (128 bytes)
DATA_sonido_86bd:
	defb 000h,0c4h,086h,0e3h,086h,02ah,087h,057h,020h,000h,020h,057h,020h,000h,020h,059h	; 86bd  .....*.W . W . Y
	defb 020h,000h,020h,05bh,020h,059h,020h,050h,020h,000h,020h,05bh,020h,000h,020h,059h	; 86cd   . [ Y P . [ . Y
	defb 020h,000h,020h,057h,040h,0ffh,054h,020h,050h,008h,052h,008h,054h,008h,055h,008h	; 86dd   . W@.T P.R.T.U.
	defb 054h,020h,050h,008h,052h,008h,054h,008h,055h,007h,000h,001h,055h,020h,050h,008h	; 86ed  T P.R.T.U...U P.
	defb 052h,008h,054h,008h,055h,008h,057h,020h,055h,01fh,000h,001h,055h,020h,057h,008h	; 86fd  R.T.U.W U...U W.
	defb 055h,008h,054h,008h,055h,008h,054h,020h,055h,008h,054h,008h,052h,008h,054h,008h	; 870d  U.T.U.T U.T.R.T.
	defb 052h,020h,054h,008h,052h,008h,050h,008h,052h,008h,050h,040h,0ffh,010h,040h,014h	; 871d  R T.R.P.R.P@..@.
	defb 040h,015h,040h,017h,020h,010h,020h,015h,040h,014h,040h,012h,040h,010h,040h,0ffh	; 872d  @.@. . .@.@.@.@.

; ----------------------------------------------------------------------
; DATOS musicas_zonas: La musica de cada zona (0xC0CB): 6 punteros
;   0x873d..0x8749  (12 bytes)
DATA_musicas_zonas:
	defb 04dh,086h,049h,087h,01dh,08bh,024h,08bh,08dh,08fh,073h,086h	; 873d  M.I...$...s.

; ----------------------------------------------------------------------
; DATOS musica_1: La musica 1 (la zona 0): cabecera y las tres listas (0x8750,
;   0x888B, 0x89E6)
;   0x8749..0x8b1d  (980 bytes)
DATA_musica_1:
	defb 0ffh,050h,087h,08bh,088h,0e6h,089h,049h,006h,000h,003h,049h,006h,000h,003h,04bh	; 8749  .P.....I...I...K
	defb 006h,000h,003h,050h,006h,000h,00ch,049h,006h,000h,003h,04bh,006h,000h,003h,050h	; 8759  ...P...I...K...P
	defb 006h,000h,003h,047h,006h,000h,003h,047h,006h,000h,003h,04bh,006h,000h,003h,050h	; 8769  ...G...G...K...P
	defb 006h,000h,00ch,047h,006h,000h,003h,04bh,006h,000h,003h,050h,006h,000h,003h,045h	; 8779  ...G...K...P...E
	defb 006h,000h,003h,045h,006h,000h,003h,04bh,006h,000h,003h,050h,006h,000h,00ch,04bh	; 8789  ...E...K...P...K
	defb 006h,000h,003h,049h,006h,000h,003h,04bh,006h,000h,003h,044h,006h,000h,003h,044h	; 8799  ...I...K...D...D
	defb 006h,000h,003h,045h,006h,000h,003h,047h,006h,000h,00ch,044h,006h,000h,003h,045h	; 87a9  ...E...G...D...E
	defb 006h,000h,003h,047h,006h,000h,003h,049h,006h,000h,003h,049h,006h,000h,003h,04bh	; 87b9  ...G...I...I...K
	defb 006h,000h,003h,050h,006h,000h,00ch,049h,006h,000h,003h,04bh,006h,000h,003h,050h	; 87c9  ...P...I...K...P
	defb 006h,000h,003h,047h,006h,000h,003h,047h,006h,000h,003h,04bh,006h,000h,003h,050h	; 87d9  ...G...G...K...P
	defb 006h,000h,00ch,047h,006h,000h,003h,04bh,006h,000h,003h,050h,006h,000h,003h,045h	; 87e9  ...G...K...P...E
	defb 006h,000h,003h,045h,006h,000h,003h,049h,006h,000h,003h,050h,006h,000h,00ch,04bh	; 87f9  ...E...I...P...K
	defb 006h,000h,003h,049h,006h,000h,003h,04bh,006h,000h,003h,050h,006h,000h,003h,045h	; 8809  ...I...K...P...E
	defb 006h,000h,003h,046h,006h,000h,003h,046h,006h,000h,003h,047h,006h,000h,003h,047h	; 8819  ...F...F...G...G
	defb 006h,000h,003h,048h,006h,000h,003h,048h,006h,000h,003h,049h,006h,000h,003h,049h	; 8829  ...H...H...I...I
	defb 006h,000h,003h,04bh,006h,000h,003h,050h,006h,000h,00ch,049h,006h,000h,003h,04bh	; 8839  ...K...P...I...K
	defb 006h,000h,003h,050h,006h,000h,003h,047h,006h,000h,003h,047h,006h,000h,003h,04bh	; 8849  ...P...G...G...K
	defb 006h,000h,003h,050h,006h,000h,00ch,047h,006h,000h,003h,04bh,006h,000h,003h,050h	; 8859  ...P...G...K...P
	defb 006h,000h,003h,045h,006h,000h,003h,045h,006h,000h,003h,049h,006h,000h,003h,050h	; 8869  ...E...E...I...P
	defb 006h,000h,00ch,04bh,006h,000h,003h,049h,006h,000h,003h,04bh,006h,000h,04bh,0ffh	; 8879  ...K...I...K..K.
	defb 050h,087h,045h,006h,000h,003h,045h,006h,000h,003h,047h,006h,000h,003h,049h,006h	; 8889  P.E...E...G...I.
	defb 000h,00ch,045h,006h,000h,003h,047h,006h,000h,003h,049h,006h,000h,003h,044h,006h	; 8899  ..E...G...I...D.
	defb 000h,003h,044h,006h,000h,003h,047h,006h,000h,003h,049h,006h,000h,00ch,044h,006h	; 88a9  ..D...G...I...D.
	defb 000h,003h,047h,006h,000h,003h,049h,006h,000h,003h,045h,006h,000h,003h,042h,006h	; 88b9  ..G...I...E...B.
	defb 000h,003h,047h,006h,000h,003h,049h,006h,000h,00ch,047h,006h,000h,003h,042h,006h	; 88c9  ..G...I...G...B.
	defb 000h,003h,047h,006h,000h,003h,044h,006h,000h,003h,044h,006h,000h,003h,042h,006h	; 88d9  ..G...D...D...B.
	defb 000h,003h,044h,006h,000h,00ch,044h,006h,000h,003h,042h,006h,000h,003h,044h,006h	; 88e9  ..D...D...B...D.
	defb 000h,003h,045h,006h,000h,003h,045h,006h,000h,003h,047h,006h,000h,003h,049h,006h	; 88f9  ..E...E...G...I.
	defb 000h,00ch,045h,006h,000h,003h,047h,006h,000h,003h,049h,006h,000h,003h,044h,006h	; 8909  ..E...G...I...D.
	defb 000h,003h,044h,006h,000h,003h,047h,006h,000h,003h,049h,006h,000h,00ch,044h,006h	; 8919  ..D...G...I...D.
	defb 000h,003h,047h,006h,000h,003h,049h,006h,000h,003h,045h,006h,000h,003h,045h,006h	; 8929  ..G...I...E...E.
	defb 000h,003h,045h,006h,000h,003h,049h,006h,000h,00ch,047h,006h,000h,003h,045h,006h	; 8939  ..E...I...G...E.
	defb 000h,003h,047h,006h,000h,003h,049h,006h,000h,003h,042h,006h,000h,003h,043h,006h	; 8949  ..G...I...B...C.
	defb 000h,003h,043h,006h,000h,003h,044h,006h,000h,003h,044h,006h,000h,003h,048h,006h	; 8959  ..C...D...D...H.
	defb 000h,003h,048h,006h,000h,003h,045h,006h,000h,003h,045h,006h,000h,003h,047h,006h	; 8969  ..H...E...E...G.
	defb 000h,003h,049h,006h,000h,00ch,045h,006h,000h,003h,047h,006h,000h,003h,049h,006h	; 8979  ..I...E...G...I.
	defb 000h,003h,044h,006h,000h,003h,044h,006h,000h,003h,047h,006h,000h,003h,049h,006h	; 8989  ..D...D...G...I.
	defb 000h,00ch,044h,006h,000h,003h,047h,006h,000h,003h,049h,006h,000h,003h,042h,006h	; 8999  ..D...G...I...B.
	defb 000h,003h,042h,006h,000h,003h,045h,006h,000h,003h,049h,006h,000h,00ch,047h,006h	; 89a9  ..B...E...I...G.
	defb 000h,003h,045h,006h,000h,003h,047h,006h,000h,003h,050h,006h,000h,003h,052h,006h	; 89b9  ..E...G...P...R.
	defb 000h,003h,050h,006h,000h,003h,04bh,006h,000h,003h,04ah,006h,000h,003h,049h,006h	; 89c9  ..P...K...J...I.
	defb 000h,003h,048h,006h,000h,003h,047h,006h,000h,003h,0ffh,08bh,088h,000h,009h,035h	; 89d9  ..H...G........5
	defb 006h,000h,00ch,032h,006h,000h,003h,029h,006h,000h,003h,032h,006h,000h,003h,034h	; 89e9  ...2...)...2...4
	defb 006h,000h,003h,035h,006h,000h,003h,000h,009h,037h,006h,000h,00ch,032h,006h,000h	; 89f9  ...5.....7...2..
	defb 003h,035h,006h,000h,003h,030h,006h,000h,003h,034h,006h,000h,003h,034h,006h,000h	; 8a09  .5...0...4...4..
	defb 003h,000h,009h,032h,006h,000h,00ch,029h,006h,000h,003h,02bh,006h,000h,003h,03bh	; 8a19  ...2...)...+...;
	defb 006h,000h,003h,039h,006h,000h,003h,037h,006h,000h,00ch,034h,006h,000h,00ch,030h	; 8a29  ...9...7...4...0
	defb 006h,000h,003h,027h,006h,000h,003h,030h,006h,000h,003h,032h,006h,000h,003h,034h	; 8a39  ...'...0...2...4
	defb 006h,000h,00ch,035h,006h,000h,00ch,032h,006h,000h,003h,029h,006h,000h,003h,032h	; 8a49  ...5...2...)...2
	defb 006h,000h,003h,034h,006h,000h,003h,035h,006h,000h,00ch,037h,006h,000h,00ch,032h	; 8a59  ...4...5...7...2
	defb 006h,000h,003h,035h,006h,000h,003h,030h,006h,000h,003h,034h,006h,000h,003h,035h	; 8a69  ...5...0...4...5
	defb 006h,000h,00ch,032h,006h,000h,00ch,025h,006h,000h,003h,02bh,006h,000h,003h,03bh	; 8a79  ...2...%...+...;
	defb 006h,000h,003h,039h,006h,000h,003h,037h,006h,000h,003h,040h,006h,000h,003h,035h	; 8a89  ...9...7...@...5
	defb 006h,000h,003h,036h,006h,000h,003h,036h,006h,000h,003h,037h,006h,000h,003h,037h	; 8a99  ...6...6...7...7
	defb 006h,000h,003h,038h,006h,000h,003h,038h,006h,000h,00ch,035h,006h,000h,00ch,032h	; 8aa9  ...8...8...5...2
	defb 006h,000h,003h,029h,006h,000h,003h,032h,006h,000h,003h,034h,006h,000h,003h,035h	; 8ab9  ...)...2...4...5
	defb 006h,000h,00ch,037h,006h,000h,00ch,032h,006h,000h,003h,035h,006h,000h,003h,030h	; 8ac9  ...7...2...5...0
	defb 006h,000h,003h,034h,006h,000h,003h,035h,006h,000h,00ch,032h,006h,000h,00ch,029h	; 8ad9  ...4...5...2...)
	defb 006h,000h,003h,02bh,006h,000h,003h,03bh,006h,000h,003h,039h,006h,000h,003h,037h	; 8ae9  ...+...;...9...7
	defb 006h,000h,006h,050h,006h,000h,003h,052h,006h,000h,003h,050h,006h,000h,003h,04bh	; 8af9  ...P...R...P...K
	defb 006h,000h,003h,04ah,006h,000h,003h,049h,006h,000h,003h,048h,006h,000h,003h,037h	; 8b09  ...J...I...H...7
	defb 006h,0ffh,0e6h,089h	; 8b19

; ----------------------------------------------------------------------
; DATOS musica_2: La musica 2 (las salas): solo cabecera; los tres canales
;   tocan la segunda lista de la musica 1
;   0x8b1d..0x8b24  (7 bytes)
DATA_musica_2:
	defb 0ffh,08bh,088h,08bh,088h,08bh,088h	; 8b1d

; ----------------------------------------------------------------------
; DATOS musica_3: La musica 3 (la zona 3): los tres canales con la tercera
;   lista de la musica 1
;   0x8b24..0x8b2b  (7 bytes)
DATA_musica_3:
	defb 0ffh,0e6h,089h,0e6h,089h,0e6h,089h	; 8b24

; ----------------------------------------------------------------------
; DATOS sonido_8b2b: Un efecto que no pide nadie (ninguna direccion 0x8B2B en
;   la ROM)
;   0x8b2b..0x8b4d  (34 bytes)
DATA_sonido_8b2b:
	defb 000h,032h,08bh,03fh,08bh,046h,08bh,0f8h,010h,0fbh,0d4h,0fch,006h,0fdh,000h,045h	; 8b2b  .2.?.F.........E
	defb 010h,0f8h,00fh,0ffh,0f9h,010h,046h,010h,0f9h,00fh,0ffh,0fah,010h,047h,010h,0fah	; 8b3b  ......F......G..
	defb 00fh,0ffh	; 8b4b

; ----------------------------------------------------------------------
; DATOS sonido_ready: La musica del READY
;   0x8b4d..0x8c15  (200 bytes)
DATA_sonido_ready:
	defb 000h,054h,08bh,095h,08bh,0d6h,08bh,050h,012h,04bh,012h,04ah,009h,04bh,009h,000h	; 8b4d  .T.....P.K.J.K..
	defb 009h,04bh,009h,049h,012h,047h,012h,046h,009h,047h,009h,000h,009h,047h,009h,049h	; 8b5d  .K.I.G.F.G...G.I
	defb 012h,046h,00ch,047h,006h,046h,00ch,047h,006h,046h,00ch,047h,006h,000h,006h,03bh	; 8b6d  .F.G.F.G.F.G...;
	defb 003h,042h,003h,042h,003h,045h,003h,044h,003h,047h,003h,045h,003h,049h,003h,047h	; 8b7d  .B.B.E.D.G.E.I.G
	defb 003h,04bh,003h,050h,012h,000h,012h,0ffh,047h,012h,047h,012h,046h,009h,047h,009h	; 8b8d  .K.P....G.G.F.G.
	defb 000h,009h,047h,009h,045h,012h,044h,012h,043h,009h,044h,009h,000h,009h,044h,009h	; 8b9d  ..G.E.D.C.D...D.
	defb 045h,012h,043h,00ch,044h,006h,043h,00ch,044h,006h,043h,00ch,044h,006h,000h,006h	; 8bad  E.C.D.C.D.C.D...
	defb 02bh,003h,032h,003h,032h,003h,035h,003h,034h,003h,037h,003h,035h,003h,039h,003h	; 8bbd  +.2.2.5.4.7.5.9.
	defb 037h,003h,03bh,003h,040h,012h,000h,012h,0ffh,030h,009h,037h,009h,030h,009h,03bh	; 8bcd  7.;.@....0.7.0.;
	defb 009h,03ah,009h,037h,009h,030h,009h,037h,009h,035h,009h,032h,009h,037h,009h,034h	; 8bdd  .:.7.0.7.5.2.7.4
	defb 009h,036h,009h,034h,009h,030h,009h,037h,009h,035h,012h,033h,00ch,034h,006h,033h	; 8bed  .6.4.0.7.5.3.4.3
	defb 00ch,034h,006h,033h,00ch,034h,006h,017h,006h,021h,006h,023h,006h,024h,006h,025h	; 8bfd  .4.3.4...!.#.$.%
	defb 006h,027h,006h,027h,012h,000h,012h,0ffh	; 8c0d  .'.'....

; ----------------------------------------------------------------------
; DATOS sonido_muerto: Efecto: enemigo muerto
;   0x8c15..0x8c49  (52 bytes)
DATA_sonido_muerto:
	defb 000h,01ch,08ch,02bh,08ch,03ah,08ch,035h,001h,039h,001h,042h,001h,045h,001h,049h	; 8c15  ...+.:.5.9.B.E.I
	defb 001h,052h,003h,000h,003h,0ffh,025h,001h,029h,001h,032h,001h,035h,001h,039h,001h	; 8c25  .R....%.).2.5.9.
	defb 042h,003h,000h,003h,0ffh,030h,001h,034h,001h,037h,001h,03bh,001h,040h,001h,044h	; 8c35  B....0.4.7.;.@.D
	defb 003h,000h,003h,0ffh	; 8c45

; ----------------------------------------------------------------------
; DATOS sonido_jefe: Efecto: el jefe lanza su bola, y sus pasos al morir
;   0x8c49..0x8cf5  (172 bytes)
DATA_sonido_jefe:
	defb 000h,050h,08ch,089h,08ch,0c2h,08ch,045h,001h,046h,001h,047h,001h,048h,001h,045h	; 8c49  .P.....E.F.G.H.E
	defb 001h,044h,001h,043h,001h,042h,001h,041h,001h,040h,001h,029h,001h,027h,001h,025h	; 8c59  .D.C.B.A.@.).'.%
	defb 001h,024h,001h,035h,001h,036h,001h,037h,001h,038h,001h,035h,001h,034h,001h,033h	; 8c69  .$.5.6.7.8.5.4.3
	defb 001h,032h,001h,031h,001h,030h,001h,019h,001h,017h,001h,015h,001h,014h,001h,0ffh	; 8c79  .2.1.0..........
	defb 042h,001h,043h,001h,044h,001h,045h,001h,042h,001h,040h,001h,03bh,001h,039h,001h	; 8c89  B.C.D.E.B.@.;.9.
	defb 038h,001h,037h,001h,025h,001h,024h,001h,022h,001h,020h,001h,032h,001h,033h,001h	; 8c99  8.7.%.$.". .2.3.
	defb 034h,001h,035h,001h,032h,001h,030h,001h,02bh,001h,029h,001h,028h,001h,027h,001h	; 8ca9  4.5.2.0.+.).(.'.
	defb 015h,001h,014h,001h,012h,001h,010h,001h,0ffh,000h,001h,03bh,001h,000h,001h,040h	; 8cb9  ...........;...@
	defb 001h,000h,001h,037h,001h,000h,001h,035h,001h,000h,001h,034h,001h,000h,001h,020h	; 8cc9  ...7...5...4... 
	defb 001h,000h,003h,02bh,001h,000h,001h,030h,001h,000h,001h,027h,001h,000h,001h,025h	; 8cd9  ...+...0...'...%
	defb 001h,000h,001h,024h,001h,000h,001h,010h,001h,000h,002h,0ffh	; 8ce9  ...$........

; ----------------------------------------------------------------------
; DATOS sonido_golpe: Efecto: golpe
;   0x8cf5..0x8d05  (16 bytes)
DATA_sonido_golpe:
	defb 000h,0fch,08ch,0fch,08ch,0fch,08ch,053h,002h,054h,002h,055h,002h,000h,002h,0ffh	; 8cf5  .......S.T.U....

; ----------------------------------------------------------------------
; DATOS sonido_salto: Efecto: salto
;   0x8d05..0x8d2b  (38 bytes)
DATA_sonido_salto:
	defb 000h,00ch,08dh,00ch,08dh,00ch,08dh,010h,002h,014h,002h,017h,002h,020h,002h,024h	; 8d05  ............. .$
	defb 002h,027h,002h,030h,002h,034h,002h,037h,002h,040h,002h,044h,002h,047h,002h,050h	; 8d15  .'.0.4.7.@.D.G.P
	defb 002h,054h,002h,057h,002h,0ffh	; 8d25

; ----------------------------------------------------------------------
; DATOS musica_final: La musica del final de la partida
;   0x8d2b..0x8e1f  (244 bytes)
DATA_musica_final:
	defb 0ffh,032h,08dh,0b5h,08dh,0c8h,08dh,020h,008h,024h,008h,027h,008h,029h,008h,030h	; 8d2b  .2..... .$.'.).0
	defb 008h,034h,008h,037h,008h,039h,008h,017h,008h,01bh,008h,012h,008h,014h,008h,027h	; 8d3b  .4.7.9.........'
	defb 008h,02bh,008h,032h,008h,034h,008h,015h,008h,019h,008h,020h,008h,024h,008h,025h	; 8d4b  .+.2.4..... .$.%
	defb 008h,029h,008h,030h,008h,034h,008h,017h,008h,01bh,008h,022h,008h,024h,008h,027h	; 8d5b  .).0.4.....".$.'
	defb 008h,02bh,008h,032h,008h,034h,008h,015h,008h,019h,008h,020h,008h,024h,008h,025h	; 8d6b  .+.2.4..... .$.%
	defb 008h,029h,008h,030h,008h,034h,008h,017h,008h,01bh,008h,022h,008h,024h,008h,027h	; 8d7b  .).0.4.....".$.'
	defb 008h,02bh,008h,032h,008h,034h,008h,015h,008h,019h,008h,020h,008h,024h,008h,025h	; 8d8b  .+.2.4..... .$.%
	defb 008h,029h,008h,030h,008h,034h,008h,030h,008h,024h,008h,027h,008h,029h,008h,030h	; 8d9b  .).0.4.0.$.'.).0
	defb 008h,034h,008h,037h,008h,039h,008h,0ffh,032h,08dh,010h,040h,017h,040h,010h,040h	; 8dab  .4.7.9..2..@.@.@
	defb 017h,040h,015h,040h,017h,040h,015h,040h,010h,040h,0ffh,0b5h,08dh,040h,020h,047h	; 8dbb  .@.@.@.@.@...@ G
	defb 018h,044h,008h,042h,008h,000h,008h,049h,008h,000h,008h,047h,020h,040h,008h,042h	; 8dcb  .D.B...I...G @.B
	defb 008h,044h,008h,045h,008h,047h,008h,000h,008h,040h,008h,000h,008h,042h,008h,000h	; 8ddb  .D.E.G...@...B..
	defb 008h,049h,008h,000h,008h,047h,020h,050h,020h,049h,018h,047h,008h,045h,008h,047h	; 8deb  .I...G P I.G.E.G
	defb 008h,049h,008h,04bh,008h,047h,020h,040h,008h,042h,008h,044h,008h,045h,008h,047h	; 8dfb  .I.K.G @.B.D.E.G
	defb 008h,045h,008h,044h,008h,042h,008h,040h,008h,000h,008h,042h,008h,000h,008h,040h	; 8e0b  .E.D.B.@...B...@
	defb 020h,0ffh,0c8h,08dh	; 8e1b

; ----------------------------------------------------------------------
; DATOS sonido_baja: Efecto: 8 notas que bajan, los tres canales a la vez (9
;   cuadros); la muerte y Wiz que sale volando al final
;   0x8e1f..0x8e37  (24 bytes)
DATA_sonido_baja:
	defb 000h,026h,08eh,026h,08eh,026h,08eh,03bh,001h,040h,001h,041h,001h,042h,001h,04bh	; 8e1f  .&.&.&.;.@.A.B.K
	defb 001h,050h,001h,051h,001h,052h,001h,0ffh	; 8e2f  .P.Q.R..

; ----------------------------------------------------------------------
; DATOS sonido_vida: Efecto: vida extra
;   0x8e37..0x8e59  (34 bytes)
DATA_sonido_vida:
	defb 000h,03eh,08eh,049h,08eh,050h,08eh,041h,007h,043h,007h,046h,007h,048h,007h,04ah	; 8e37  .>.I.P.A.C.F.H.J
	defb 007h,0ffh,000h,015h,033h,007h,036h,007h,0ffh,000h,00eh,041h,007h,043h,007h,046h	; 8e47  ....3.6....A.C.F
	defb 007h,0ffh	; 8e57

; ----------------------------------------------------------------------
; DATOS musica_game_over: La musica del GAME OVER
;   0x8e59..0x8eaf  (86 bytes)
DATA_musica_game_over:
	defb 0ffh,060h,08eh,07dh,08eh,09ah,08eh,047h,004h,049h,001h,04bh,001h,050h,001h,051h	; 8e59  .`.}...G.I.K.P.Q
	defb 001h,052h,004h,050h,004h,04bh,008h,049h,004h,047h,00ch,046h,00ch,047h,00ch,050h	; 8e69  .R.P.K.I.G.F.G.P
	defb 00ch,0ffh,054h,086h,037h,004h,039h,001h,03bh,001h,040h,001h,041h,001h,042h,004h	; 8e79  ..T.7.9.;.@.A.B.
	defb 041h,004h,03bh,008h,039h,004h,037h,00ch,036h,00ch,037h,00ch,040h,00ch,0ffh,054h	; 8e89  A.;.9.7.6.7.@..T
	defb 086h,032h,004h,027h,008h,029h,004h,02bh,008h,030h,004h,032h,00ch,026h,00ch,027h	; 8e99  .2.'.).+.0.2.&.'
	defb 00ch,020h,00ch,0ffh,054h,086h	; 8ea9

; ----------------------------------------------------------------------
; DATOS sonido_disparo: Efecto: disparo
;   0x8eaf..0x8ecd  (30 bytes)
DATA_sonido_disparo:
	defb 000h,0b6h,08eh,0b6h,08eh,0b6h,08eh,04ah,001h,04bh,001h,050h,001h,051h,001h,052h	; 8eaf  .......J.K.P.Q.R
	defb 001h,053h,001h,054h,001h,055h,001h,056h,001h,057h,003h,000h,003h,0ffh	; 8ebf  .S.T.U.V.W....

; ----------------------------------------------------------------------
; DATOS sonido_objeto: Efecto: objeto usado, puente, interruptor
;   0x8ecd..0x8f8d  (192 bytes)
DATA_sonido_objeto:
	defb 000h,0d4h,08eh,011h,08fh,050h,08fh,020h,001h,022h,001h,024h,001h,025h,001h,027h	; 8ecd  .....P. .".$.%.'
	defb 001h,029h,001h,02bh,001h,030h,001h,032h,001h,034h,001h,035h,001h,037h,001h,039h	; 8edd  .).+.0.2.4.5.7.9
	defb 001h,03bh,001h,040h,001h,042h,001h,044h,001h,045h,001h,047h,001h,049h,001h,04bh	; 8eed  .;.@.B.D.E.G.I.K
	defb 001h,050h,001h,052h,001h,054h,001h,055h,001h,057h,001h,059h,001h,05ah,001h,05bh	; 8efd  .P.R.T.U.W.Y.Z.[
	defb 001h,000h,010h,0ffh,000h,008h,020h,001h,022h,001h,024h,001h,025h,001h,027h,001h	; 8f0d  ...... .".$.%.'.
	defb 029h,001h,02bh,001h,030h,001h,032h,001h,034h,001h,035h,001h,037h,001h,039h,001h	; 8f1d  ).+.0.2.4.5.7.9.
	defb 03bh,001h,040h,001h,042h,001h,044h,001h,045h,001h,047h,001h,049h,001h,04bh,001h	; 8f2d  ;.@.B.D.E.G.I.K.
	defb 050h,001h,052h,001h,054h,001h,055h,001h,057h,001h,059h,001h,05ah,001h,05bh,001h	; 8f3d  P.R.T.U.W.Y.Z.[.
	defb 000h,008h,0ffh,000h,010h,020h,001h,022h,001h,024h,001h,025h,001h,027h,001h,029h	; 8f4d  ..... .".$.%.'.)
	defb 001h,02bh,001h,030h,001h,032h,001h,034h,001h,035h,001h,037h,001h,039h,001h,03bh	; 8f5d  .+.0.2.4.5.7.9.;
	defb 001h,040h,001h,042h,001h,044h,001h,045h,001h,047h,001h,049h,001h,04bh,001h,050h	; 8f6d  .@.B.D.E.G.I.K.P
	defb 001h,052h,001h,054h,001h,055h,001h,057h,001h,059h,001h,05ah,001h,05bh,001h,0ffh	; 8f7d  .R.T.U.W.Y.Z.[..

; ----------------------------------------------------------------------
; DATOS musica_4: La musica 4 (el enemigo grande)
;   0x8f8d..0x8fe7  (90 bytes)
DATA_musica_4:
	defb 0ffh,094h,08fh,0afh,08fh,0cah,08fh,05bh,007h,000h,007h,048h,007h,000h,007h,04bh	; 8f8d  .......[...H...K
	defb 007h,000h,007h,046h,007h,000h,007h,04ah,007h,000h,007h,047h,007h,000h,007h,0ffh	; 8f9d  ...F...J...G....
	defb 094h,08fh,040h,007h,041h,007h,038h,007h,039h,007h,03bh,007h,040h,007h,036h,007h	; 8fad  ..@.A.8.9.;.@.6.
	defb 037h,007h,03ah,007h,03bh,007h,037h,007h,038h,007h,0ffh,0afh,08fh,000h,007h,021h	; 8fbd  7.:.;.7.8......!
	defb 004h,000h,00ah,019h,004h,000h,00ah,020h,004h,000h,00ah,017h,004h,000h,00ah,01bh	; 8fcd  ....... ........
	defb 004h,000h,00ah,018h,004h,000h,003h,0ffh,0cah,08fh	; 8fdd  ..........

; ----------------------------------------------------------------------
; DATOS relleno_8fe7: Ceros hasta 0x9000
;   0x8fe7..0x9000  (25 bytes)
DATA_relleno_8fe7:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8fe7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8ff7  .........

; ----------------------------------------------------------------------
; DATOS sprites: 32 dibujos de sprites de 16x16 (32 bytes): se copian a 0x3800
;   y, al reves, a 0x3C00
;   0x9000..0x9400  (1024 bytes)

; ----------------------------------------------------------------------
; ===== GRAFICOS =====
; ----------------------------------------------------------------------
DATA_sprites:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,003h,003h,007h,007h,00fh,03fh,0ffh	; 9000  ..............?.
	defb 000h,000h,000h,000h,000h,000h,000h,0c0h,0e0h,0e0h,0e0h,0c0h,0c0h,0e0h,0fch,0feh	; 9010  ................
	defb 000h,000h,000h,01fh,003h,06dh,0f3h,0d7h,099h,0c4h,00eh,00dh,03ch,03eh,01fh,03fh	; 9020  .....m......<>.?
	defb 000h,000h,000h,0c0h,0bch,0e8h,0f4h,0f0h,0d8h,0e8h,074h,094h,066h,01ah,007h,0ffh	; 9030  ..........t.f...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,003h,003h,007h,00fh,03fh,0ffh,000h	; 9040  .............?..
	defb 000h,000h,000h,000h,000h,000h,000h,070h,0f8h,0f8h,0e0h,0c0h,0e0h,0fch,0feh,000h	; 9050  .......p........
	defb 000h,000h,01fh,003h,00dh,063h,0f7h,0d1h,098h,0c6h,00dh,00ch,00eh,007h,007h,000h	; 9060  .....c..........
	defb 000h,000h,0c0h,0b8h,0e8h,0f4h,0f0h,0d8h,0e8h,074h,094h,066h,01ah,004h,0ffh,000h	; 9070  .........t.f....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,003h,003h,007h,00fh,03fh,0ffh,000h	; 9080  .............?..
	defb 000h,000h,000h,000h,000h,000h,000h,060h,0f0h,0f8h,0f0h,0c0h,0e0h,0fch,0feh,000h	; 9090  .......`........
	defb 000h,01fh,003h,06dh,0f3h,0d7h,099h,0c4h,01eh,03dh,01ch,00eh,01fh,001h,000h,000h	; 90a0  ...m.....=......
	defb 000h,0c0h,0bch,0e8h,0f4h,0f0h,0d8h,0e8h,074h,094h,064h,01ah,006h,0feh,00fh,000h	; 90b0  ........t.d.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,003h,003h,007h,00fh,03fh,0ffh,000h	; 90c0  .............?..
	defb 000h,000h,000h,000h,000h,000h,000h,0c0h,0e0h,0e0h,0c0h,0c0h,0e0h,0fch,0feh,000h	; 90d0  ................
	defb 000h,01fh,003h,00dh,063h,0f7h,0d1h,098h,0c6h,01dh,01ch,01eh,00fh,007h,003h,000h	; 90e0  ....c...........
	defb 000h,0c0h,0b8h,0e8h,0f4h,0f0h,0d8h,0e8h,074h,094h,064h,01ch,008h,0f8h,0e0h,000h	; 90f0  ........t.d.....
	defb 000h,000h,000h,000h,000h,000h,001h,003h,007h,007h,007h,007h,00fh,03fh,0ffh,000h	; 9100  .............?..
	defb 000h,000h,000h,000h,000h,000h,080h,0c0h,0c0h,0c0h,0c0h,0c0h,0e0h,0f0h,0feh,000h	; 9110  ................
	defb 000h,01fh,003h,00dh,003h,06fh,0f7h,0d7h,099h,0c6h,011h,018h,00ch,00eh,01fh,03ch	; 9120  .....o.........<
	defb 000h,0c0h,0b8h,0e8h,0f4h,0f0h,0d8h,0e8h,0f4h,034h,084h,060h,018h,070h,080h,000h	; 9130  .........4.`.p..
	defb 000h,001h,007h,00fh,01fh,03fh,07fh,001h,015h,014h,07fh,03fh,03fh,07fh,07fh,083h	; 9140  .....?.....??...
	defb 000h,0e0h,080h,000h,000h,080h,080h,0c0h,0c0h,0e0h,0e0h,0f0h,0f8h,0fch,0feh,0ffh	; 9150  ................
	defb 000h,001h,007h,00fh,01fh,03fh,07fh,001h,015h,014h,07fh,03fh,03fh,03fh,03fh,07fh	; 9160  .....?.....????.
	defb 000h,0e0h,080h,000h,000h,080h,080h,0c0h,0c0h,0e0h,0f0h,0f8h,0fch,0fch,0feh,0ffh	; 9170  ................
	defb 000h,000h,000h,000h,00fh,001h,000h,000h,000h,000h,001h,007h,01fh,03fh,000h,000h	; 9180  .............?..
	defb 000h,000h,000h,000h,0c0h,0f0h,07ch,03eh,03fh,07eh,0fch,0f0h,0c0h,000h,000h,000h	; 9190  ......|>?~......
	defb 000h,000h,07ch,01fh,00fh,007h,000h,002h,002h,00fh,01fh,07fh,04fh,020h,018h,007h	; 91a0  ..|.........O ..
	defb 000h,000h,000h,080h,0e0h,0f8h,03ch,09ch,0beh,0feh,0feh,0feh,01eh,004h,008h,0f0h	; 91b0  ......<.........
	defb 006h,018h,027h,01fh,03fh,038h,076h,073h,063h,06eh,011h,07fh,03fh,01fh,007h,000h	; 91c0  ..'.?8vscn..?...
	defb 070h,070h,0ceh,0f0h,0fbh,07ch,0fch,07eh,03eh,0beh,0bch,0deh,0eeh,0e6h,0deh,03ch	; 91d0  pp...|.~>......<
	defb 000h,00fh,018h,034h,034h,0e0h,0fbh,07bh,01dh,002h,00fh,007h,007h,003h,001h,000h	; 91e0  ...44..{........
	defb 00ch,09ch,0f4h,064h,048h,0cah,073h,0a7h,0bfh,0d7h,0f2h,0fah,0fch,0ffh,07ch,0bch	; 91f0  ...dH.s.......|.
	defb 000h,000h,003h,00fh,01fh,020h,01fh,03fh,020h,03fh,03fh,01fh,020h,07fh,07fh,0ffh	; 9200  ..... .? ??. ...
	defb 000h,0f8h,0f0h,0e0h,0e0h,070h,0b0h,0d8h,058h,0d8h,0d8h,0bch,07ch,0feh,0feh,0ffh	; 9210  .....p..X...|...
	defb 000h,000h,007h,01fh,020h,01fh,03fh,020h,03fh,03fh,01fh,020h,03fh,03fh,03fh,0ffh	; 9220  .... .? ??. ???.
	defb 000h,0f0h,0fch,0f8h,078h,0b0h,0d0h,050h,0d0h,0d8h,0b8h,078h,0f8h,0fch,0fch,0ffh	; 9230  ....x..P...x....
	defb 000h,000h,000h,03eh,07fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,07fh,07fh,03fh,000h	; 9240  ...>..........?.
	defb 000h,000h,000h,000h,0fch,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f8h,000h	; 9250  ................
	defb 000h,003h,00fh,01fh,01fh,0ffh,0ffh,0ffh,0feh,0feh,0feh,0fdh,0ffh,0ffh,007h,000h	; 9260  ................
	defb 000h,0f4h,0fah,0fdh,0fdh,01ch,05dh,06dh,0c4h,0bah,0beh,0c0h,0beh,09ch,0e0h,000h	; 9270  ......]m........
	defb 001h,003h,007h,007h,00fh,00fh,001h,009h,00dh,00dh,00ch,00fh,007h,007h,003h,001h	; 9280  ................
	defb 0c0h,0e0h,0f0h,0f0h,0f8h,0f8h,008h,098h,0f8h,0f8h,0f8h,0f8h,0f0h,0f0h,0e0h,0c0h	; 9290  ................
	defb 001h,003h,00dh,01eh,01eh,000h,001h,00dh,00dh,006h,002h,002h,002h,002h,003h,001h	; 92a0  ................
	defb 0c0h,080h,070h,0f8h,0f8h,000h,008h,078h,078h,030h,020h,020h,020h,040h,0c0h,080h	; 92b0  ..p....xx0   @..
	defb 000h,000h,000h,003h,00fh,01fh,03fh,03fh,07fh,000h,01bh,000h,03fh,03fh,03fh,07fh	; 92c0  ......??....???.
	defb 000h,000h,078h,0e0h,0c0h,0e0h,0e0h,0f0h,0f0h,078h,038h,07ch,0fch,0feh,0feh,0ffh	; 92d0  ..x......x8|....
	defb 000h,001h,00fh,03fh,000h,00ah,00ah,000h,01fh,01fh,01fh,00fh,00fh,007h,003h,000h	; 92e0  ...?............
	defb 000h,0fch,0feh,0f8h,0f0h,0f0h,070h,0f8h,0f8h,0f8h,0fch,0fch,0feh,0feh,0feh,078h	; 92f0  ......p........x
	defb 0ffh,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,0ffh	; 9300  ................
	defb 0ffh,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,0ffh	; 9310  ................
	defb 000h,000h,000h,000h,000h,000h,001h,003h,003h,047h,067h,07fh,03fh,01fh,007h,000h	; 9320  .........Gg.?...
	defb 000h,000h,000h,000h,070h,0e0h,0e0h,0c0h,0c0h,0c2h,0e6h,0feh,0fch,0f8h,0e0h,000h	; 9330  ....p...........
	defb 000h,000h,000h,000h,000h,001h,003h,003h,003h,007h,007h,00fh,00fh,00fh,07fh,07fh	; 9340  ................
	defb 000h,000h,000h,000h,000h,000h,080h,080h,0c0h,0c0h,0e0h,0e0h,0f0h,0f0h,0feh,0feh	; 9350  ................
	defb 000h,07fh,0ffh,073h,0f3h,0e0h,0e0h,0e3h,087h,0ffh,0ffh,0ffh,0ffh,07fh,03eh,000h	; 9360  ...s..........>.
	defb 000h,0feh,0ffh,0ceh,0cfh,007h,007h,0c7h,0e1h,0ffh,0ffh,0ffh,0ffh,0feh,07ch,000h	; 9370  ..............|.
	defb 000h,000h,000h,000h,000h,001h,003h,003h,003h,007h,007h,00fh,00fh,00fh,07fh,07fh	; 9380  ................
	defb 000h,000h,000h,000h,000h,000h,080h,080h,080h,0c0h,0c0h,0e0h,0e0h,0e0h,0feh,0feh	; 9390  ................
	defb 002h,002h,0ffh,071h,0f0h,0e0h,0e1h,0e3h,087h,0ffh,0ffh,0ffh,0ffh,07fh,03eh,000h	; 93a0  ...q..........>.
	defb 040h,040h,0ffh,0ceh,00fh,007h,087h,0c7h,0e1h,0ffh,0ffh,0ffh,0ffh,0feh,07ch,000h	; 93b0  @@............|.
	defb 000h,000h,000h,00ch,01fh,00fh,007h,007h,047h,0ffh,07fh,03fh,00fh,000h,000h,000h	; 93c0  ........G..?....
	defb 000h,000h,000h,000h,000h,080h,0c0h,0e0h,0e0h,0feh,0ffh,0fch,0e0h,000h,000h,000h	; 93d0  ................
	defb 01fh,00eh,008h,018h,001h,001h,018h,008h,00eh,013h,000h,000h,000h,000h,000h,000h	; 93e0  ................
	defb 0c8h,070h,010h,018h,008h,008h,018h,010h,070h,0c8h,000h,000h,000h,000h,000h,000h	; 93f0  .p......p.......

; ----------------------------------------------------------------------
; DATOS sprites_2: 14 dibujos mas para la VRAM 0x3E40
;   0x9400..0x95c0  (448 bytes)
DATA_sprites_2:
	defb 000h,000h,003h,000h,00fh,000h,00fh,000h,006h,000h,047h,000h,07fh,000h,037h,000h	; 9400  ..........G...7.
	defb 001h,000h,0bah,000h,06eh,000h,0ceh,000h,078h,000h,0d8h,000h,0d0h,000h,000h,000h	; 9410  ....n...x.......
	defb 000h,000h,000h,003h,006h,007h,00fh,00fh,00fh,007h,047h,04fh,07fh,03fh,01fh,000h	; 9420  ..........GO.?..
	defb 000h,002h,0eeh,0b4h,068h,07ah,0b2h,0ceh,0fch,018h,0e8h,0f0h,0f2h,0f6h,0bch,018h	; 9430  ....hz..........
	defb 000h,000h,003h,006h,00fh,00fh,00fh,00fh,006h,007h,047h,04fh,07fh,07bh,037h,003h	; 9440  ..........GO.{7.
	defb 002h,0eeh,0b4h,078h,06ah,0b2h,0ceh,0fch,078h,0b8h,0d8h,0d8h,0d0h,0a0h,000h,0e0h	; 9450  ...xj...x.......
	defb 000h,000h,000h,003h,006h,007h,00fh,00fh,00fh,007h,04fh,0a0h,05fh,07eh,030h,018h	; 9460  ..........O._~0.
	defb 000h,002h,0eeh,0b4h,078h,05ah,0b2h,0ceh,0fch,0f8h,0f8h,078h,070h,0eah,01eh,00ch	; 9470  ....xZ.....xp...
	defb 000h,000h,000h,001h,006h,015h,003h,015h,00fh,015h,00ah,005h,002h,000h,000h,000h	; 9480  ................
	defb 000h,000h,000h,020h,0d0h,0a8h,050h,0e0h,0e8h,0f0h,0a8h,050h,000h,000h,000h,000h	; 9490  ... ..P....P....
	defb 000h,009h,02fh,01fh,03fh,0bfh,07fh,0ffh,07fh,07fh,03fh,03fh,07fh,00fh,013h,001h	; 94a0  ../.?.....??....
	defb 000h,048h,0f0h,0fch,0feh,0fch,0feh,0feh,0fch,0feh,0fdh,0feh,0f8h,0f4h,040h,000h	; 94b0  .H............@.
	defb 000h,000h,00fh,018h,034h,034h,0e0h,0ffh,07fh,01eh,001h,00bh,00dh,016h,01fh,00eh	; 94c0  ....44..........
	defb 000h,00ch,09ch,0f4h,064h,048h,0cah,0f3h,0e7h,0ffh,0f7h,0b2h,07ah,0fch,03bh,070h	; 94d0  ....dH......z.;p
	defb 000h,030h,039h,02fh,026h,012h,053h,0cfh,0e7h,0ffh,0efh,04dh,05eh,03fh,0dch,00eh	; 94e0  .09/&.S....M^?..
	defb 000h,000h,0f0h,018h,02ch,02ch,007h,0ffh,0feh,078h,080h,0d0h,0b0h,068h,0f8h,070h	; 94f0  ....,,...x...h.p
	defb 003h,037h,037h,02eh,028h,027h,01fh,03fh,039h,076h,063h,063h,04eh,011h,07eh,001h	; 9500  .77.('.?9vccN.~.
	defb 018h,0bch,07ch,0f8h,0e6h,01fh,0efh,0f6h,0fah,0e0h,05ch,07eh,0beh,01ch,0f8h,0fch	; 9510  ..|.......\~....
	defb 000h,001h,003h,007h,00eh,015h,01bh,01bh,01bh,01bh,015h,00eh,007h,003h,001h,000h	; 9520  ................
	defb 080h,040h,060h,070h,0b8h,0d4h,0ech,0ech,0ech,0ech,0d4h,0b8h,070h,060h,040h,080h	; 9530  .@`p........p`@.
	defb 003h,037h,037h,02eh,028h,027h,01fh,03fh,039h,076h,063h,063h,04eh,011h,07eh,001h	; 9540  .77.('.?9vccN.~.
	defb 018h,0bch,07ch,0f8h,0e6h,01fh,0efh,0f6h,0fah,0e0h,05ch,07eh,0beh,01ch,0f8h,0fch	; 9550  ..|.......\~....
	defb 000h,000h,000h,000h,000h,007h,01fh,03fh,03fh,01fh,007h,000h,000h,000h,000h,000h	; 9560  .......??.......
	defb 000h,000h,000h,000h,000h,0e0h,0f8h,0fch,0fch,0f8h,0e0h,000h,000h,000h,000h,000h	; 9570  ................
	defb 041h,000h,038h,047h,04fh,03fh,0bch,03bh,03bh,03ch,03fh,04fh,047h,038h,001h,040h	; 9580  A.8GO?.;;<?OG8.@
	defb 000h,001h,038h,0c4h,0ech,0f8h,078h,0b8h,0b9h,078h,0f8h,0e4h,0c4h,038h,000h,002h	; 9590  ..8...x..x...8..
	defb 000h,000h,000h,041h,033h,03bh,01dh,013h,07fh,013h,01dh,037h,032h,041h,000h,000h	; 95a0  ...A3;.....72A..
	defb 000h,080h,080h,0c1h,0a6h,0bch,0d8h,0e4h,0ffh,0e8h,0dch,0eeh,0a6h,0c1h,080h,080h	; 95b0  ................

; ----------------------------------------------------------------------
; DATOS psg_inicial: Los 14 registros del PSG al arrancar (0x74B0)
;   0x95c0..0x95ce  (14 bytes)
DATA_psg_inicial:
	defb 000h,000h,000h,000h,000h,000h,000h,0bfh,00fh,00fh,00fh,000h,000h,000h	; 95c0  ..............

; ----------------------------------------------------------------------
; DATOS periodos: Los periodos del PSG de cada nota: 56 palabras (12 por
;   octava)
;   0x95ce..0x963e  (112 bytes)
DATA_periodos:
	defb 0aeh,006h,04eh,006h,0f3h,005h,09eh,005h,04dh,005h,001h,005h,0b9h,004h,075h,004h	; 95ce  ..N.....M.....u.
	defb 035h,004h,0f8h,003h,0bfh,003h,089h,003h,057h,003h,027h,003h,0f9h,002h,0cfh,002h	; 95de  5.......W.'.....
	defb 0a6h,002h,080h,002h,05ch,002h,03ah,002h,01ah,002h,0fch,001h,0dfh,001h,0c4h,001h	; 95ee  ....\.:.........
	defb 0abh,001h,093h,001h,07ch,001h,067h,001h,053h,001h,040h,001h,02eh,001h,01dh,001h	; 95fe  ....|.g.S.@.....
	defb 00dh,001h,0feh,000h,0efh,000h,0e2h,000h,0d5h,000h,0c9h,000h,0beh,000h,0b3h,000h	; 960e  ................
	defb 0a9h,000h,0a0h,000h,097h,000h,08eh,000h,086h,000h,07fh,000h,077h,000h,071h,000h	; 961e  ............w.q.
	defb 06ah,000h,064h,000h,05fh,000h,059h,000h,054h,000h,050h,000h,04bh,000h,047h,000h	; 962e  j.d._.Y.T.P.K.G.

; ----------------------------------------------------------------------
; DATOS sin_leer_963e: 8 bytes detras de la tabla que no lee nadie
;   0x963e..0x9646  (8 bytes)
DATA_sin_leer_963e:
	defb 043h,000h,03fh,000h,03bh,000h,038h,000h	; 963e  C.?.;.8.

; ----------------------------------------------------------------------
; DATOS patrones: Los 256 patrones de 8x8 de cada tercio (la cara del jefe, de
;   0x9946)
;   0x9646..0x9e46  (2048 bytes)
DATA_patrones:
	defb 01ch,026h,063h,063h,063h,032h,01ch,000h,00ch,01ch,00ch,00ch,00ch,00ch,03fh,000h	; 9646  .&ccc2........?.
	defb 03eh,063h,007h,01eh,03ch,070h,07fh,000h,03fh,006h,00ch,01eh,003h,063h,03eh,000h	; 9656  >c..<p..?....c>.
	defb 00eh,01eh,036h,066h,07fh,006h,006h,000h,07eh,060h,07eh,003h,003h,063h,03eh,000h	; 9666  ..6f....~`~..c>.
	defb 01eh,030h,060h,07eh,063h,063h,03eh,000h,07fh,063h,006h,00ch,018h,018h,018h,000h	; 9676  .0`~cc>..c......
	defb 03ch,062h,072h,03ch,04fh,043h,03eh,000h,03eh,063h,063h,03fh,003h,006h,03ch,000h	; 9686  <br<OC>.>cc?..<.
	defb 000h,000h,000h,000h,000h,000h,000h,001h,003h,003h,003h,007h,007h,038h,062h,002h	; 9696  .............8b.
	defb 000h,000h,000h,000h,000h,000h,000h,080h,0c0h,0c0h,0c0h,0e0h,0e0h,01ch,046h,040h	; 96a6  ..............F@
	defb 000h,000h,000h,000h,000h,018h,018h,020h,000h,022h,077h,07fh,07fh,03eh,01ch,008h	; 96b6  ....... ."w..>..
	defb 0aah,055h,0aah,055h,0aah,055h,0aah,055h,0aah,011h,0aah,000h,0aah,000h,0aah,000h	; 96c6  .U.U.U.U........
	defb 088h,000h,011h,000h,088h,000h,000h,000h,000h,000h,000h,044h,088h,000h,000h,000h	; 96d6  ...........D....
	defb 02ah,075h,06ah,055h,06ah,075h,03ah,075h,0aah,011h,0aah,000h,0aah,000h,0aah,000h	; 96e6  *ujUju:u........
	defb 088h,000h,011h,000h,088h,000h,000h,000h,0a4h,05eh,0a6h,05ah,0a6h,05eh,0ach,05eh	; 96f6  .........^.Z.^.^
	defb 0aah,055h,0aah,055h,0aah,055h,0aah,055h,028h,07fh,0eah,055h,0aah,055h,02ah,055h	; 9706  .U.U.U.U(..U.U*U
	defb 02ah,055h,0aah,055h,02ah,055h,02ah,005h,082h,051h,0a8h,055h,02ah,055h,02ah,005h	; 9716  *U.U*U*..Q.U*U*.
	defb 028h,07dh,0aah,055h,0aah,055h,0aah,055h,0aah,055h,02ah,054h,02ah,015h,028h,010h	; 9726  (}.U.U.U.U*T*.(.
	defb 002h,085h,0aah,055h,0aah,055h,0aah,005h,014h,0feh,057h,0aah,055h,0aah,054h,0aah	; 9736  ...U.U....W.U.T.
	defb 055h,0aah,054h,02ah,054h,0a8h,014h,008h,040h,0a2h,055h,0aah,054h,0aah,054h,0a0h	; 9746  U.T*T...@.U.T.T.
	defb 08ch,08ch,087h,080h,080h,040h,020h,01fh,085h,083h,085h,083h,085h,083h,085h,083h	; 9756  .....@ .........
	defb 001h,02bh,01eh,01eh,01fh,000h,05dh,03dh,038h,037h,035h,015h,007h,001h,00fh,01bh	; 9766  .+....]=875.....
	defb 080h,0d4h,078h,078h,0f8h,000h,0bah,0bch,01ch,0ech,0ach,0a8h,0e0h,080h,0f0h,0d8h	; 9776  ..xx............
	defb 000h,005h,014h,021h,01ah,00ch,01fh,01fh,078h,0ffh,0feh,0e6h,0d2h,0f8h,0feh,00fh	; 9786  ...!....x.......
	defb 000h,0a0h,028h,084h,058h,0c0h,0f8h,0f8h,01eh,0ffh,07fh,067h,04bh,01fh,07fh,0f0h	; 9796  ..(.X......gK...
	defb 01bh,013h,023h,06eh,01fh,03fh,03fh,07fh,0d8h,0c8h,0c4h,076h,0f8h,0ech,0fch,0f6h	; 97a6  ..#n.??....v....
	defb 07fh,0bfh,0c0h,07fh,00fh,070h,00fh,01fh,0feh,0fdh,003h,0feh,0f0h,00eh,0f0h,0f8h	; 97b6  .....p..........
	defb 018h,024h,054h,054h,0b4h,0b4h,0b4h,0b4h,098h,024h,02ah,02ah,02dh,02dh,02dh,02dh	; 97c6  .$TT.....$**----
	defb 084h,0b4h,0b4h,0b4h,0a4h,0a4h,0b4h,0b4h,021h,02dh,02dh,02dh,025h,025h,02dh,02dh	; 97d6  ........!---%%--
	defb 084h,0b4h,0b4h,0b4h,0b4h,0b4h,0fch,01fh,021h,02dh,02dh,02dh,02dh,02dh,0bfh,0f8h	; 97e6  ........!-----..
	defb 022h,068h,060h,0a0h,0a0h,0a0h,0a0h,0a0h,0a4h,016h,006h,005h,005h,005h,005h,005h	; 97f6  "h`.............
	defb 0a0h,0a0h,0a0h,0e0h,0a0h,0a0h,0e0h,0a0h,005h,005h,005h,007h,005h,005h,007h,005h	; 9806  ................
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0e5h,01fh,005h,005h,005h,005h,005h,005h,057h,0f8h	; 9816  ..............W.
	defb 007h,003h,003h,00eh,01fh,03fh,03fh,07fh,0e0h,0c0h,0c0h,070h,0f8h,0ech,0fch,0f6h	; 9826  .....??....p....
	defb 07fh,0bfh,0c0h,07fh,00fh,070h,00fh,01fh,0feh,0fdh,003h,0feh,0f0h,00eh,0f0h,0f8h	; 9836  .....p..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,01ch,036h,063h,063h,07fh,063h,063h,000h	; 9846  .........6cc.cc.
	defb 07eh,063h,063h,07eh,063h,063h,07eh,000h,01eh,033h,060h,060h,060h,033h,01eh,000h	; 9856  ~cc~cc~..3```3..
	defb 07ch,066h,063h,063h,063h,066h,07ch,000h,03fh,030h,030h,03eh,030h,030h,03fh,000h	; 9866  |fcccf|.?00>00?.
	defb 07fh,060h,060h,07eh,060h,060h,060h,000h,01fh,030h,060h,067h,063h,033h,01fh,000h	; 9876  .``~```..0`gc3..
	defb 063h,063h,063h,07fh,063h,063h,063h,000h,03fh,00ch,00ch,00ch,00ch,00ch,03fh,000h	; 9886  ccc.ccc.?.....?.
	defb 003h,003h,003h,003h,003h,063h,03eh,000h,063h,066h,06ch,078h,07ch,06eh,067h,000h	; 9896  .....c>.cflx|ng.
	defb 030h,030h,030h,030h,030h,030h,03fh,000h,063h,077h,07fh,07fh,06bh,063h,063h,000h	; 98a6  000000?.cw..kcc.
	defb 063h,073h,07bh,07fh,06fh,067h,063h,000h,03eh,063h,063h,063h,063h,063h,03eh,000h	; 98b6  cs{.ogc.>ccccc>.
	defb 07eh,063h,063h,063h,07eh,060h,060h,000h,03eh,063h,063h,063h,06fh,066h,03dh,000h	; 98c6  ~ccc~``.>cccof=.
	defb 07eh,063h,063h,067h,07ch,06eh,067h,000h,03ch,066h,060h,03eh,003h,063h,03eh,000h	; 98d6  ~ccg|ng.<f`>.c>.
	defb 03fh,00ch,00ch,00ch,00ch,00ch,00ch,000h,063h,063h,063h,063h,063h,063h,03eh,000h	; 98e6  ?.......cccccc>.
	defb 063h,063h,063h,077h,03eh,01ch,008h,000h,063h,063h,06bh,07fh,07fh,036h,022h,000h	; 98f6  cccw>...cck..6".
	defb 063h,077h,03eh,01ch,03eh,077h,063h,000h,033h,033h,012h,01eh,00ch,00ch,00ch,000h	; 9906  cw>.>wc.33......
	defb 07fh,007h,00eh,01ch,038h,070h,07fh,000h,018h,018h,010h,020h,000h,000h,000h,000h	; 9916  ....8p..... ....
	defb 03ch,05ah,0a5h,0a1h,0a1h,0a5h,05ah,03ch,000h,000h,000h,0ffh,0ffh,000h,000h,000h	; 9926  <Z....Z<........
	defb 006h,00eh,00ch,018h,010h,000h,040h,040h,000h,000h,000h,000h,000h,060h,060h,000h	; 9936  ......@@.....``.
	defb 000h,000h,000h,000h,000h,000h,001h,001h,000h,020h,070h,078h,03eh,03fh,01eh,005h	; 9946  ......... px>?..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0a0h,070h,040h,03eh,0bdh,070h,0cfh	; 9956  ..........p@>.p.
	defb 000h,000h,000h,000h,000h,000h,001h,002h,004h,004h,008h,018h,038h,0f8h,030h,0d1h	; 9966  ............8.0.
	defb 000h,004h,004h,004h,004h,04ch,0ach,02ch,02ch,02ch,02ch,05ch,058h,0b8h,0bah,07ah	; 9976  .....L.,,,,\X..z
	defb 01bh,037h,036h,036h,01ah,008h,007h,003h,007h,06fh,077h,03bh,01ch,001h,00dh,012h	; 9986  .766.....ow;....
	defb 0bfh,071h,0e4h,0d6h,0b6h,0b6h,015h,0e3h,0fch,0f3h,00fh,03eh,079h,0f4h,0cbh,034h	; 9996  .q.........>y..4
	defb 0e1h,0e6h,05fh,03fh,0ffh,09fh,0bch,078h,0e1h,08ch,02bh,0d0h,02fh,0d9h,08eh,072h	; 99a6  .._?...x..+./..r
	defb 07bh,0fbh,07bh,07dh,0bdh,05dh,061h,0fch,08dh,076h,09ah,0ech,074h,0bdh,0bbh,087h	; 99b6  {.{}.]a..v..t...
	defb 000h,080h,0c0h,0e0h,0f0h,0fch,0ffh,0ffh,07fh,0feh,07ch,098h,0e0h,090h,0b8h,061h	; 99c6  ..........|....a
	defb 000h,000h,000h,000h,000h,000h,0c0h,0c0h,000h,000h,010h,038h,000h,038h,0d8h,0e0h	; 99d6  ...........8.8..
	defb 00dh,01bh,017h,017h,017h,007h,003h,001h,000h,000h,000h,000h,000h,000h,003h,006h	; 99e6  ................
	defb 08bh,0d7h,038h,0ddh,00bh,0d0h,02fh,091h,00eh,01fh,01eh,027h,0f9h,03eh,04fh,0b7h	; 99f6  ..8.../....'.>O.
	defb 0f7h,0fdh,0fdh,0f3h,0b7h,037h,0adh,053h,0f7h,0f4h,01bh,0e3h,0f1h,000h,0f9h,0fbh	; 9a06  .....7.S........
	defb 03fh,083h,0feh,0ffh,004h,0ffh,0ffh,0ffh,083h,0ffh,0ffh,0c3h,0bfh,07fh,081h,076h	; 9a16  ?..............v
	defb 0c1h,0efh,076h,0ebh,04bh,0ebh,0edh,05dh,08dh,0edh,0edh,02fh,0c3h,0eeh,0f0h,0f0h	; 9a26  ..v.K..].../....
	defb 038h,0d8h,0e8h,070h,070h,0b0h,0b0h,0a0h,0a0h,0c0h,080h,080h,000h,000h,000h,000h	; 9a36  8..pp...........
	defb 03fh,061h,05ch,0b0h,0beh,0b0h,03eh,030h,01ch,000h,000h,000h,000h,000h,000h,000h	; 9a46  ?a\...>0........
	defb 07bh,087h,0b8h,03dh,03fh,010h,01fh,009h,00eh,005h,001h,003h,003h,000h,006h,00dh	; 9a56  {..=?...........
	defb 0ffh,0fdh,0fbh,0f7h,0b6h,037h,0afh,01fh,0ffh,0f3h,00fh,0ffh,0c0h,0ffh,003h,0bbh	; 9a66  .....7..........
	defb 03fh,087h,0fch,0ffh,008h,0ffh,0ffh,0feh,006h,0feh,0fdh,033h,0efh,08fh,0c0h,0d0h	; 9a76  ?..........3....
	defb 000h,000h,000h,000h,000h,000h,001h,001h,000h,020h,070h,078h,03eh,03fh,01eh,005h	; 9a86  ......... px>?..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0a0h,070h,040h,03eh,0bdh,070h,0cfh	; 9a96  ..........p@>.p.
	defb 000h,000h,000h,000h,000h,000h,001h,002h,004h,004h,008h,018h,038h,0f8h,030h,0d1h	; 9aa6  ............8.0.
	defb 000h,004h,004h,004h,004h,04ch,0ach,02ch,02ch,02ch,02ch,05ch,058h,0b8h,0bah,07ah	; 9ab6  .....L.,,,,\X..z
	defb 01fh,037h,036h,036h,01ah,008h,003h,0dfh,0dfh,0efh,076h,031h,001h,002h,00ah,01ah	; 9ac6  .766......v1....
	defb 0bfh,078h,0f6h,0e6h,0d6h,0b5h,003h,0ffh,0fch,002h,03dh,07bh,077h,0eeh,0ddh,0b8h	; 9ad6  .x........={w...
	defb 0e3h,0e6h,05fh,03fh,0ffh,09fh,0bch,038h,071h,0ech,0cbh,0d0h,0afh,059h,08eh,072h	; 9ae6  .._?...8q....Y.r
	defb 07bh,0fbh,07bh,07dh,0bdh,05dh,061h,0fch,08dh,076h,09ah,0ech,074h,0bdh,0bbh,087h	; 9af6  {.{}.]a..v..t...
	defb 01ah,03bh,035h,036h,017h,007h,002h,003h,000h,000h,000h,000h,000h,000h,003h,006h	; 9b06  .;56............
	defb 073h,0e7h,080h,05bh,017h,0e0h,05fh,0bfh,00eh,01fh,01eh,027h,0f9h,03eh,04fh,0b7h	; 9b16  s..[.._....'.>O.
	defb 0e1h,065h,05fh,0ffh,0ffh,0ffh,0ffh,0ffh,0e3h,055h,0c1h,0bfh,0ffh,0ffh,0ffh,0ffh	; 9b26  .e_......U......
	defb 0ffh,0ffh,0dbh,0e7h,0e7h,0dbh,0ffh,0ffh,0ffh,0ffh,0dbh,0e7h,0e7h,0dbh,0ffh,0ffh	; 9b36  ................
	defb 07dh,0b6h,0bfh,0efh,07dh,0ffh,05fh,0ffh,03eh,0beh,0ffh,0ffh,0ffh,0ffh,07eh,038h	; 9b46  }...}._.>.....~8
	defb 07dh,0feh,0feh,0fch,0fch,0fch,0f0h,080h,0ddh,07fh,07fh,03fh,03fh,03fh,00fh,001h	; 9b56  }..........???..
	defb 001h,007h,03fh,07fh,07fh,07fh,0b7h,0f6h,080h,0e0h,0fch,0feh,0feh,0feh,0edh,06fh	; 9b66  ..?............o
	defb 0cdh,0cdh,0fdh,09ah,080h,0b5h,0e7h,0efh,084h,0c4h,084h,0c5h,084h,0c4h,087h,0c4h	; 9b76  ................
	defb 006h,000h,01ch,022h,041h,041h,041h,041h,010h,018h,070h,018h,010h,018h,010h,018h	; 9b86  ..."AAAA..p.....
	defb 000h,020h,070h,0f8h,0f8h,010h,084h,0c7h,080h,080h,080h,080h,080h,0ffh,000h,060h	; 9b96  . p............`
	defb 000h,004h,00eh,01fh,01fh,020h,010h,018h,008h,01ch,01ch,03eh,07fh,0ffh,080h,098h	; 9ba6  ..... .....>....
	defb 000h,000h,000h,000h,00ch,00fh,00ah,008h,07fh,0bfh,0dfh,0efh,0f7h,0fbh,0fdh,0ffh	; 9bb6  ................
	defb 007h,01ch,033h,06fh,0afh,0dfh,0bfh,0bfh,0e0h,038h,04ch,076h,07ah,07bh,07dh,07dh	; 9bc6  ..3o.....8Lvz{}}
	defb 0bfh,081h,0bfh,0bfh,0bfh,0bfh,0bfh,081h,0fdh,001h,07dh,07dh,07dh,07dh,07dh,001h	; 9bd6  ..........}}}}}.
	defb 0bfh,0bdh,0bfh,0bfh,0bfh,0ffh,0ffh,0ffh,07dh,03dh,07dh,07dh,07dh,0ffh,0ffh,0ffh	; 9be6  ........}=}}}...
	defb 000h,007h,003h,004h,00fh,01bh,016h,024h,021h,042h,047h,04fh,037h,00dh,03fh,000h	; 9bf6  .......$!BGO7.?.
	defb 000h,0f0h,0e0h,0d0h,038h,0fch,034h,09ah,09ah,039h,0fdh,0feh,0c4h,09ch,0fah,000h	; 9c06  ....8.4..9......
	defb 000h,004h,006h,003h,005h,007h,06eh,0abh,003h,001h,001h,000h,001h,001h,003h,003h	; 9c16  ......n.........
	defb 007h,01fh,03fh,07fh,07fh,03fh,01fh,007h,0c0h,080h,080h,000h,080h,080h,0c0h,040h	; 9c26  ..?..?.........@
	defb 0e0h,0b8h,0cch,0f6h,0f6h,0ech,0f8h,0e0h,0f7h,08ah,0f7h,0ffh,080h,084h,088h,0ffh	; 9c36  ................
	defb 0f7h,08ah,0f7h,0ffh,080h,084h,088h,0ffh,0f7h,08ah,0f7h,0ffh,080h,084h,088h,0ffh	; 9c46  ................
	defb 000h,0efh,0efh,0efh,000h,07fh,07fh,07fh,0f7h,08ah,0f7h,0ffh,080h,084h,088h,0ffh	; 9c56  ................
	defb 0f7h,08ah,0f7h,0ffh,080h,084h,088h,0ffh,0f2h,0c4h,090h,0a0h,0b5h,0fah,0a7h,0b0h	; 9c66  ................
	defb 0b0h,0dch,0f6h,0fah,0abh,0a0h,0e5h,0f2h,0aah,055h,080h,044h,045h,051h,0aah,0afh	; 9c76  .........U.DEQ..
	defb 000h,002h,0f6h,0fch,050h,070h,0f8h,0fch,0f0h,07fh,055h,000h,029h,026h,019h,003h	; 9c86  ....Pp....U.)&..
	defb 0cdh,0cdh,0fdh,09ah,080h,0b5h,0e7h,0efh,0f2h,0c4h,090h,0a0h,0b5h,0fah,0a7h,0b0h	; 9c96  ................
	defb 0b0h,0dch,0f6h,0fah,0abh,0a0h,0e5h,0f2h,0feh,0aeh,07eh,07ah,0feh,0fah,0feh,000h	; 9ca6  ..........~z....
	defb 07fh,0edh,0dfh,0fbh,0ffh,0f4h,0dfh,000h,03bh,09fh,01fh,07fh,027h,02fh,0dfh,02fh	; 9cb6  ........;...'/./
	defb 0f4h,0fah,0b4h,0ech,0f0h,0fah,0ech,0f8h,005h,08eh,0fah,0ebh,0c1h,01fh,0f0h,0ffh	; 9cc6  ................
	defb 0fdh,087h,0a9h,0adh,06bh,03bh,0e5h,0ffh,0dch,088h,030h,0f0h,0b0h,070h,0f8h,0d8h	; 9cd6  ....k;....0..p..
	defb 000h,000h,000h,000h,000h,000h,000h,001h,003h,037h,03eh,0dch,0f8h,070h,0e0h,0c0h	; 9ce6  .........7>..p..
	defb 01ch,076h,073h,079h,07fh,07eh,0feh,0c0h,080h,000h,000h,000h,000h,000h,000h,000h	; 9cf6  .vsy.~..........
	defb 000h,001h,003h,007h,00eh,015h,01bh,01bh,080h,040h,060h,070h,0b8h,0d4h,0ech,0ech	; 9d06  .........@`p....
	defb 01bh,01bh,015h,00eh,007h,003h,001h,000h,0ech,0ech,0d4h,0b8h,070h,060h,040h,080h	; 9d16  ............p`@.
	defb 000h,001h,003h,007h,00eh,015h,01bh,01bh,080h,040h,060h,070h,0b8h,0d4h,0ech,0ech	; 9d26  .........@`p....
	defb 01bh,01bh,015h,00eh,007h,003h,001h,000h,0ech,0ech,0d4h,0b8h,070h,060h,040h,080h	; 9d36  ............p`@.
	defb 0ffh,0ffh,0ffh,0f7h,007h,0ffh,0e3h,0c1h,0ffh,0ffh,0ffh,0fdh,003h,06fh,003h,001h	; 9d46  .............o..
	defb 07fh,07fh,0ffh,07fh,07fh,0c1h,0c1h,0c1h,07fh,07fh,0ffh,063h,077h,001h,001h,001h	; 9d56  ...........cw...
	defb 0ffh,0ffh,0ffh,03fh,003h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,01fh,007h,083h,0c1h,0e1h	; 9d66  ...?............
	defb 0ffh,0ffh,0ffh,007h,01fh,001h,0ffh,0ffh,0c3h,0c3h,007h,00fh,03fh,0ffh,0ffh,0ffh	; 9d76  ............?...
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,021h,013h,059h,07fh,07fh,0bfh,0bfh,03fh,03fh,07bh,037h	; 9d86  .....!.Y....??{7
	defb 04dh,0e7h,089h,0c3h,0c1h,0c7h,0e3h,0f1h,027h,0b3h,083h,001h,083h,0c3h,0c7h,08fh	; 9d96  M.......'.......
	defb 0ffh,0cfh,039h,02fh,0d9h,06dh,0d3h,0efh,0ffh,0ffh,00fh,0e7h,0d3h,0d3h,007h,0ffh	; 9da6  ..9/.m..........
	defb 0e7h,0fbh,0e7h,011h,055h,00bh,07fh,007h,001h,007h,03fh,03fh,03fh,03fh,07fh,01fh	; 9db6  ....U.....????..
	defb 0ffh,0e3h,0c1h,08dh,09fh,09fh,073h,03fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,07fh,03fh	; 9dc6  ......s?.......?
	defb 0e3h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,01fh,08fh,0c7h,0e3h,0f1h,007h,003h,0ffh	; 9dd6  ................
	defb 003h,007h,003h,0fdh,0fdh,0fdh,0fdh,0f3h,03fh,01fh,03fh,0bfh,0bfh,0bfh,0bfh,0cfh	; 9de6  ........?.?.....
	defb 0efh,0dfh,0dfh,0dfh,0dfh,0efh,0f7h,007h,0f7h,0dbh,0ebh,0ebh,0fbh,0f7h,0efh,01fh	; 9df6  ................
	defb 0ffh,01fh,01fh,0f7h,0f5h,0f5h,0fbh,0fdh,0ffh,007h,007h,08fh,0cfh,0cfh,09fh,03fh	; 9e06  ...............?
	defb 0fdh,0fbh,0f7h,0f5h,0f3h,01fh,01fh,0ffh,03fh,09fh,0cfh,0cfh,08fh,007h,007h,0ffh	; 9e16  ........?.......
	defb 001h,083h,0e3h,07bh,0c1h,0edh,0f7h,0c3h,0ffh,0f9h,061h,043h,013h,0a7h,0efh,0c1h	; 9e26  ...{......aC....
	defb 007h,0f7h,0e5h,0e9h,03fh,039h,061h,001h,00fh,0cfh,067h,037h,003h,071h,083h,0ffh	; 9e36  ....?9a...g7.q..

; ----------------------------------------------------------------------
; DATOS colores_0a: Los colores de los caracteres 0x0A-0x3F
;   0x9e46..0x9ff6  (432 bytes)
DATA_colores_0a:
	defb 000h,000h,000h,000h,000h,000h,000h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h	; 9e46  ................
	defb 000h,000h,000h,000h,000h,000h,000h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h	; 9e56  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,080h,080h,080h,080h,080h,080h,080h,080h	; 9e66  ................
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 9e76  PPPPPPPPPPPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 9e86  PPPPPPPP........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 9e96  ................
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 9ea6  ................
	defb 020h,020h,020h,020h,020h,020h,020h,020h,030h,030h,030h,030h,030h,030h,030h,030h	; 9eb6          00000000
	defb 030h,030h,030h,030h,030h,030h,030h,030h,050h,050h,050h,050h,050h,050h,050h,050h	; 9ec6  00000000PPPPPPPP
	defb 030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h	; 9ed6  0000000000000000
	defb 050h,050h,050h,050h,050h,050h,050h,050h,030h,030h,030h,030h,030h,030h,030h,030h	; 9ee6  PPPPPPPP00000000
	defb 030h,030h,030h,030h,030h,030h,030h,030h,020h,020h,020h,020h,020h,020h,020h,020h	; 9ef6  00000000        
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 9f06  ````````````````
	defb 0f0h,0f0h,0b0h,0b0h,0a0h,000h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,040h,0b0h,0b0h	; 9f16  .............@..
	defb 0f0h,0b0h,0a0h,0a0h,090h,000h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,040h,0b0h,0b0h	; 9f26  .............@..
	defb 000h,0b0h,0b0h,0b0h,0b0h,0b0h,0b0h,0a0h,040h,040h,04bh,04bh,04bh,04bh,049h,0b0h	; 9f36  ........@@KKKKI.
	defb 000h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,040h,040h,04bh,04bh,04bh,04bh,049h,0b0h	; 9f46  ........@@KKKKI.
	defb 090h,060h,0f0h,090h,060h,060h,060h,060h,090h,060h,0f0h,060h,060h,060h,060h,060h	; 9f56  .`..````.`.`````
	defb 060h,06fh,06fh,06fh,06fh,06fh,06fh,0f0h,060h,06fh,06fh,06fh,06fh,06fh,06fh,0f0h	; 9f66  `oooooo.`oooooo.
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 9f76  ````````````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 9f86  ````````````````
	defb 060h,060h,060h,060h,060h,060h,060h,047h,060h,060h,060h,060h,060h,060h,060h,047h	; 9f96  ```````G```````G
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 9fa6  ````````````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; 9fb6  ````````````````
	defb 060h,060h,060h,060h,060h,060h,060h,047h,060h,060h,060h,060h,060h,060h,060h,047h	; 9fc6  ```````G```````G
	defb 090h,060h,0f0h,090h,060h,060h,060h,060h,090h,060h,0f0h,060h,060h,060h,060h,060h	; 9fd6  .`..````.`.`````
	defb 060h,06fh,06fh,06fh,06fh,06fh,06fh,0f0h,060h,06fh,06fh,06fh,06fh,06fh,06fh,0f0h	; 9fe6  `oooooo.`oooooo.

; ----------------------------------------------------------------------
; DATOS colores_a0: Los colores de los caracteres 0xA0-0xFF
;   0x9ff6..0xa2f6  (768 bytes)
DATA_colores_a0:
	defb 060h,060h,069h,069h,06ah,060h,06ah,060h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 9ff6  ``iij`j`........
	defb 06ah,060h,060h,060h,060h,060h,060h,060h,06ah,060h,060h,060h,060h,060h,060h,060h	; a006  j```````j```````
	defb 060h,060h,060h,060h,060h,060h,064h,064h,060h,060h,060h,060h,060h,060h,064h,064h	; a016  ``````dd``````dd
	defb 030h,0a3h,03ch,02ah,00ch,0c0h,00ch,08ch,05ah,05ah,05ah,05ah,05ah,05ah,05ah,05ah	; a026  0.<*....ZZZZZZZZ
	defb 05ah,00ah,05ah,05ah,05ah,05ah,05ah,05ah,05ah,05ah,05ah,05ah,05ah,05ah,05ah,05ah	; a036  Z.ZZZZZZZZZZZZZZ
	defb 000h,060h,060h,060h,060h,0a5h,05ah,05ah,05ah,05ah,05ah,05ah,05ah,050h,00ah,05ah	; a046  .````.ZZZZZZZP.Z
	defb 000h,060h,060h,060h,060h,0a5h,05ah,05ah,0b0h,060h,060h,060h,060h,060h,05ah,05ah	; a056  .````.ZZ.`````ZZ
	defb 000h,000h,000h,000h,0b0h,0b0h,0b0h,0b0h,025h,025h,025h,025h,025h,0c2h,0c2h,0c2h	; a066  ........%%%%%...
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; a076  ````````````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; a086  ````````````````
	defb 060h,060h,060h,060h,060h,040h,050h,040h,060h,060h,060h,060h,060h,040h,050h,040h	; a096  `````@P@`````@P@
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; a0a6  ````````````````
	defb 060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h,060h	; a0b6  ````````````````
	defb 000h,020h,020h,0c0h,0f0h,0f0h,0c0h,0c0h,060h,060h,060h,000h,0a0h,0a0h,0a0h,0a0h	; a0c6  .  .....```.....
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,060h,060h,060h,000h,0a0h,0a0h,0a0h,0a0h	; a0d6  ........```.....
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0ech,0c3h,04ch,010h,0ceh,0c3h,0c4h,010h	; a0e6  ..........L.....
	defb 0ech,0c3h,04ch,010h,0ceh,0c3h,0c4h,010h,0ech,0c3h,04ch,010h,0ceh,0c3h,0c4h,010h	; a0f6  ..L.......L.....
	defb 0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0ech,0c3h,04ch,010h,0ceh,0c3h,0c4h,010h	; a106  ..........L.....
	defb 0ech,0c3h,04ch,010h,0ceh,0c3h,0c4h,010h,003h,003h,00bh,003h,03bh,030h,00ch,0c8h	; a116  ..L.........;0..
	defb 030h,030h,0b0h,030h,03bh,003h,00ch,08ch,0f0h,0f0h,045h,045h,047h,045h,047h,045h	; a126  00.0;.....EEGEGE
	defb 000h,0c0h,0c0h,0c0h,0f0h,0f0h,0c0h,0c0h,02ch,0c0h,0f0h,000h,0f0h,0c0h,0c0h,040h	; a136  ........,......@
	defb 030h,0a3h,03ch,02ah,00ch,0c0h,00ch,08ch,003h,003h,00bh,003h,03bh,030h,00ch,0c8h	; a146  0.<*........;0..
	defb 030h,030h,0b0h,030h,03bh,003h,00ch,08ch,070h,050h,050h,050h,050h,050h,040h,000h	; a156  00.0;...pPPPPP@.
	defb 070h,050h,050h,050h,050h,050h,040h,000h,069h,069h,069h,069h,069h,069h,069h,069h	; a166  pPPPPP@.iiiiiiii
	defb 060h,060h,060h,060h,060h,060h,060h,060h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,060h	; a176  ````````.......`
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,060h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,040h	; a186  .......`.......@
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; a196  ................
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; a1a6  ................
	defb 0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h	; a1b6  ................
	defb 0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h	; a1c6  ................
	defb 070h,070h,070h,070h,070h,070h,070h,070h,070h,070h,070h,070h,070h,070h,070h,070h	; a1d6  pppppppppppppppp
	defb 070h,070h,070h,070h,070h,070h,070h,070h,070h,070h,070h,070h,070h,070h,070h,070h	; a1e6  pppppppppppppppp
	defb 010h,010h,010h,017h,071h,010h,017h,017h,010h,010h,010h,017h,017h,017h,017h,017h	; a1f6  ....q...........
	defb 071h,071h,010h,071h,071h,017h,017h,017h,071h,071h,010h,071h,071h,017h,017h,017h	; a206  qq.qq...qq.qq...
	defb 010h,010h,010h,061h,061h,010h,010h,010h,010h,010h,010h,016h,016h,016h,016h,016h	; a216  ...aa...........
	defb 010h,010h,010h,061h,061h,016h,010h,010h,016h,016h,016h,016h,016h,010h,010h,010h	; a226  ...aa...........
	defb 010h,010h,010h,010h,010h,061h,061h,061h,016h,016h,016h,016h,016h,016h,016h,016h	; a236  .....aaa........
	defb 061h,061h,016h,016h,016h,016h,016h,016h,016h,016h,016h,016h,016h,016h,016h,016h	; a246  aa..............
	defb 017h,017h,071h,071h,017h,017h,071h,071h,010h,010h,017h,017h,017h,017h,071h,070h	; a256  ..qq..qq......qp
	defb 071h,071h,071h,017h,071h,071h,071h,071h,017h,017h,017h,017h,017h,017h,017h,017h	; a266  qqq.qqqq........
	defb 00ah,00ah,00ah,00ah,00ah,00ah,0a0h,0a0h,010h,010h,010h,010h,010h,010h,01ah,01ah	; a276  ................
	defb 01ah,010h,010h,010h,010h,010h,010h,010h,01ah,01ah,01ah,01ah,01ah,0a1h,0a1h,010h	; a286  ................
	defb 041h,041h,041h,01fh,01fh,01fh,01fh,01fh,014h,014h,01fh,01fh,01fh,01fh,01fh,01fh	; a296  AAA.............
	defb 01fh,01fh,01fh,01fh,01fh,01fh,01fh,0f1h,01fh,01fh,01fh,01fh,01fh,01fh,01fh,01fh	; a2a6  ................
	defb 010h,041h,041h,01fh,01fh,01fh,01fh,01fh,010h,014h,014h,01fh,01fh,01fh,01fh,01fh	; a2b6  .AA.............
	defb 01fh,01fh,01fh,01fh,01fh,041h,041h,010h,01fh,01fh,01fh,01fh,01fh,014h,014h,010h	; a2c6  .....AA.........
	defb 0a1h,0a1h,0a1h,0a1h,01ah,01ah,01ah,01ah,010h,01ah,01ah,01ah,01ah,01ah,01ah,01ah	; a2d6  ................
	defb 01ah,01ah,01ah,01ah,0a1h,0a1h,0a1h,0a1h,0a1h,01ah,01ah,01ah,01ah,01ah,0a1h,010h	; a2e6  ................

; ----------------------------------------------------------------------
; DATOS tramos: Los 9 tramos de la zona 0: 8 columnas de 19 casillas (0 =
;   transparente)
;   0xa2f6..0xa84e  (1368 bytes)
DATA_tramos:
	defb 010h,010h,010h,010h,011h,012h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h	; a2f6  ......@@@@@@@@@@
	defb 040h,013h,0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h,040h,040h,040h,040h	; a306  @........@@@@@@@
	defb 040h,040h,040h,040h,013h,0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h,040h	; a316  @@@@........@@@@
	defb 040h,040h,0cbh,014h,015h,016h,040h,013h,0cah,010h,010h,010h,010h,011h,012h,040h	; a326  @@....@........@
	defb 040h,040h,040h,040h,040h,0cah,018h,015h,016h,040h,013h,0cah,010h,010h,010h,010h	; a336  @@@@@....@......
	defb 011h,012h,040h,040h,040h,040h,040h,040h,0cah,018h,015h,016h,040h,013h,0cah,010h	; a346  ..@@@@@@....@...
	defb 010h,010h,010h,011h,012h,040h,040h,040h,040h,040h,040h,0cch,017h,015h,016h,040h	; a356  .....@@@@@@....@
	defb 013h,0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h,040h,040h,040h,040h,040h	; a366  ........@@@@@@@@
	defb 040h,040h,040h,013h,0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h,040h,040h	; a376  @@@........@@@@@
	defb 040h,040h,040h,040h,040h,040h,013h,0cah,010h,010h,010h,010h,011h,012h,040h,040h	; a386  @@@@@@........@@
	defb 040h,040h,040h,040h,040h,040h,040h,040h,040h,013h,0cah,010h,010h,010h,010h,011h	; a396  @@@@@@@@@.......
	defb 012h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,013h,0cah,010h,010h	; a3a6  .@@@@@@@@@@@....
	defb 010h,010h,011h,012h,040h,040h,040h,040h,040h,0cbh,014h,015h,016h,040h,040h,013h	; a3b6  ....@@@@@....@@.
	defb 0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h,040h,040h,0cah,018h,015h,016h	; a3c6  .......@@@@@....
	defb 040h,040h,013h,0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h,040h,040h,0cah	; a3d6  @@........@@@@@.
	defb 018h,015h,016h,040h,040h,013h,0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h	; a3e6  ...@@........@@@
	defb 040h,040h,0cch,017h,015h,016h,040h,040h,013h,0cah,010h,010h,010h,010h,011h,012h	; a3f6  @@....@@........
	defb 040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,013h,0cah,010h,010h,010h	; a406  @@@@@@@@@@@.....
	defb 010h,011h,012h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,013h,0cah	; a416  ...@@@@@@@@@@@..
	defb 010h,010h,010h,010h,011h,012h,040h,040h,040h,0cbh,014h,014h,014h,014h,015h,016h	; a426  ......@@@.......
	defb 040h,013h,0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h,0cah,018h,018h,018h	; a436  @........@@@....
	defb 018h,015h,016h,040h,013h,0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h,0cah	; a446  ...@........@@@.
	defb 018h,018h,018h,0cbh,014h,015h,016h,013h,0cah,010h,010h,010h,010h,011h,012h,040h	; a456  ...............@
	defb 040h,040h,0cah,018h,018h,018h,0cah,018h,015h,016h,013h,0cah,010h,010h,010h,010h	; a466  @@..............
	defb 011h,012h,040h,040h,040h,0cah,018h,018h,018h,0cah,018h,015h,016h,013h,0cah,010h	; a476  ..@@@...........
	defb 010h,010h,010h,011h,012h,040h,040h,040h,0cah,018h,018h,018h,0cch,017h,015h,016h	; a486  .....@@@........
	defb 013h,0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h,0cah,018h,018h,018h,018h	; a496  ........@@@.....
	defb 015h,016h,040h,013h,0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h,0cah,018h	; a4a6  ..@........@@@..
	defb 018h,018h,018h,015h,016h,040h,013h,0cah,010h,010h,010h,010h,011h,012h,040h,040h	; a4b6  .....@........@@
	defb 040h,0cah,018h,018h,018h,018h,015h,016h,040h,013h,0cah,010h,010h,010h,010h,011h	; a4c6  @.......@.......
	defb 012h,040h,040h,040h,0cah,018h,018h,018h,018h,015h,016h,040h,013h,0cah,010h,010h	; a4d6  .@@@.......@....
	defb 010h,010h,011h,012h,040h,040h,040h,0cah,018h,018h,0cbh,014h,014h,015h,016h,013h	; a4e6  ....@@@.........
	defb 0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h,0cah,018h,018h,0cah,018h,018h	; a4f6  .......@@@......
	defb 015h,016h,013h,0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h,0cah,018h,018h	; a506  ..........@@@...
	defb 0cah,018h,018h,015h,016h,013h,0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h	; a516  .............@@@
	defb 0cah,018h,018h,0cch,017h,017h,015h,016h,013h,0cah,010h,010h,010h,010h,011h,012h	; a526  ................
	defb 040h,040h,040h,0cah,018h,018h,018h,018h,015h,016h,040h,013h,0cah,010h,010h,010h	; a536  @@@.......@.....
	defb 010h,011h,012h,040h,040h,040h,0cch,017h,017h,017h,017h,015h,016h,040h,013h,0cah	; a546  ...@@@.......@..
	defb 010h,010h,010h,010h,011h,012h,040h,040h,040h,0cah,018h,018h,019h,01ah,01bh,016h	; a556  ......@@@.......
	defb 040h,013h,0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h,0cah,018h,018h,01ch	; a566  @........@@@....
	defb 01dh,01eh,016h,040h,013h,0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h,0cah	; a576  ...@........@@@.
	defb 018h,018h,01ch,01ah,01eh,022h,040h,013h,0cah,010h,010h,010h,010h,011h,012h,040h	; a586  ....."@........@
	defb 040h,040h,0cah,018h,018h,01ch,01dh,01eh,023h,023h,023h,0cah,010h,010h,010h,010h	; a596  @@......###.....
	defb 011h,012h,040h,040h,040h,0cah,018h,019h,01ch,01ah,01eh,016h,040h,013h,0cah,010h	; a5a6  ..@@@.......@...
	defb 010h,010h,010h,011h,012h,040h,040h,040h,0cah,018h,01ch,01ch,01dh,01eh,016h,040h	; a5b6  .....@@@.......@
	defb 013h,0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h,0cah,018h,01ch,019h,01ah	; a5c6  ........@@@.....
	defb 01bh,016h,040h,013h,0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h,0cah,018h	; a5d6  ..@........@@@..
	defb 01ch,01dh,01eh,023h,023h,023h,023h,0cah,010h,010h,010h,010h,011h,012h,040h,040h	; a5e6  ...####.......@@
	defb 040h,0cah,018h,01ch,01ah,01eh,01bh,016h,040h,013h,0cah,010h,010h,010h,010h,011h	; a5f6  @.......@.......
	defb 012h,040h,040h,040h,0cah,018h,01ch,01dh,01eh,01eh,016h,040h,013h,0cah,010h,010h	; a606  .@@@.......@....
	defb 010h,010h,011h,012h,040h,040h,040h,0cah,018h,019h,01ah,01bh,01eh,022h,040h,013h	; a616  ....@@@......"@.
	defb 0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h,0cah,018h,018h,01ch,01dh,01eh	; a626  .......@@@......
	defb 023h,023h,023h,0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h,0cah,018h,018h	; a636  ###.......@@@...
	defb 01ch,01ah,01eh,016h,040h,013h,0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h	; a646  ....@........@@@
	defb 0cah,018h,018h,01ch,01dh,01eh,016h,040h,013h,0cah,010h,010h,010h,010h,011h,012h	; a656  .......@........
	defb 040h,040h,040h,0cah,018h,018h,019h,01ah,01bh,016h,040h,013h,0cah,010h,010h,010h	; a666  @@@.......@.....
	defb 010h,011h,012h,040h,040h,040h,0cah,018h,018h,018h,018h,015h,016h,040h,013h,0cah	; a676  ...@@@.......@..
	defb 010h,010h,010h,010h,011h,012h,040h,040h,040h,0cah,018h,018h,019h,01ah,01bh,016h	; a686  ......@@@.......
	defb 040h,013h,0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h,0cah,018h,018h,01ch	; a696  @........@@@....
	defb 01dh,01eh,016h,040h,013h,0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h,0cah	; a6a6  ...@........@@@.
	defb 018h,018h,01ch,01ah,01eh,022h,040h,013h,0cah,010h,010h,010h,010h,011h,012h,040h	; a6b6  ....."@........@
	defb 040h,040h,0cah,018h,018h,01ch,01dh,01eh,0b0h,0b2h,0b4h,0cah,010h,010h,010h,010h	; a6c6  @@..............
	defb 011h,012h,040h,040h,040h,0cah,018h,019h,01ch,01ah,01eh,0b1h,0b3h,0b5h,0cah,010h	; a6d6  ..@@@...........
	defb 010h,010h,010h,011h,012h,040h,040h,040h,0cah,018h,01ch,01ch,01dh,01eh,016h,040h	; a6e6  .....@@@.......@
	defb 013h,0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h,0cah,018h,01ch,019h,01ah	; a6f6  ........@@@.....
	defb 01bh,016h,040h,013h,0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h,0cah,018h	; a706  ..@........@@@..
	defb 01ch,01dh,01eh,023h,023h,023h,023h,0cah,010h,010h,010h,010h,011h,012h,040h,040h	; a716  ...####.......@@
	defb 040h,0cah,018h,018h,019h,01ah,01bh,016h,040h,013h,0cah,010h,010h,010h,010h,011h	; a726  @.......@.......
	defb 012h,040h,040h,040h,0cah,018h,018h,01ch,01dh,01eh,016h,040h,013h,0cah,010h,010h	; a736  .@@@.......@....
	defb 010h,010h,011h,012h,040h,040h,040h,0cah,018h,018h,01ch,01ah,01eh,022h,040h,013h	; a746  ....@@@......"@.
	defb 0cah,010h,010h,010h,010h,011h,012h,0b0h,0b2h,0b4h,0cah,018h,018h,01ch,01dh,01eh	; a756  ................
	defb 023h,023h,023h,0cah,010h,010h,010h,010h,011h,012h,0b1h,0b3h,0b5h,0cah,018h,019h	; a766  ###.............
	defb 01ch,01ah,01eh,016h,040h,013h,0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h	; a776  ....@........@@@
	defb 0cah,018h,01ch,01ch,01dh,01eh,016h,040h,013h,0cah,010h,010h,010h,010h,011h,012h	; a786  .......@........
	defb 040h,040h,040h,0cah,018h,01ch,019h,01ah,01bh,016h,040h,013h,0cah,010h,010h,010h	; a796  @@@.......@.....
	defb 010h,011h,012h,040h,040h,040h,0cah,018h,01ch,01dh,01eh,023h,023h,023h,023h,0cah	; a7a6  ...@@@.....####.
	defb 010h,010h,010h,010h,011h,012h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h	; a7b6  ......@@@@@@@@@@
	defb 040h,013h,0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h,040h,040h,040h,040h	; a7c6  @........@@@@@@@
	defb 040h,040h,040h,040h,013h,0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h,040h	; a7d6  @@@@........@@@@
	defb 040h,040h,040h,040h,040h,040h,040h,013h,0cah,010h,010h,010h,010h,011h,012h,040h	; a7e6  @@@@@@@........@
	defb 040h,040h,040h,040h,040h,040h,0bfh,0bfh,0bfh,0bfh,0bfh,0cah,010h,010h,010h,010h	; a7f6  @@@@@@..........
	defb 011h,012h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,013h,0cah,010h	; a806  ..@@@@@@@@@@@...
	defb 010h,010h,010h,011h,012h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h	; a816  .....@@@@@@@@@@@
	defb 013h,0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h,040h,040h,040h,040h,040h	; a826  ........@@@@@@@@
	defb 040h,040h,040h,013h,0cah,010h,010h,010h,010h,011h,012h,040h,040h,040h,040h,040h	; a836  @@@........@@@@@
	defb 040h,040h,040h,040h,040h,040h,013h,0cah	; a846  @@@@@@..

; ----------------------------------------------------------------------
; DATOS sprites_invencible: 8 sprites de Wiz invencible (objeto 5)
;   0xa84e..0xa94e  (256 bytes)
DATA_sprites_invencible:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,008h	; a84e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h	; a85e  ................
	defb 004h,008h,004h,006h,002h,005h,003h,00bh,007h,00fh,007h,00fh,007h,003h,000h,000h	; a86e  ................
	defb 080h,080h,0c0h,040h,0e0h,0e0h,080h,048h,0d0h,0f0h,0c0h,0a0h,0c0h,080h,000h,000h	; a87e  ...@...H........
	defb 000h,000h,000h,000h,000h,002h,004h,002h,001h,001h,003h,00fh,09fh,0dfh,07fh,03fh	; a88e  ...............?
	defb 000h,000h,000h,000h,000h,000h,000h,010h,008h,098h,0b8h,0f0h,0f6h,0ech,0dch,0d8h	; a89e  ................
	defb 07fh,03fh,01fh,02fh,0bfh,0bfh,0dfh,0dfh,0ffh,0ffh,07fh,03fh,03fh,01fh,007h,000h	; a8ae  .?./.......??...
	defb 0f8h,0f8h,0f1h,0fah,0fah,0f6h,0feh,0feh,0feh,0feh,0fch,0f8h,0f8h,0f0h,0c0h,000h	; a8be  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,008h	; a8ce  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,000h,088h	; a8de  ................
	defb 004h,005h,007h,017h,00bh,007h,001h,007h,013h,00bh,00fh,007h,003h,001h,000h,000h	; a8ee  ................
	defb 088h,0b8h,0f0h,0e0h,0c0h,0e0h,0f0h,0e0h,0f8h,0e0h,0c0h,0f0h,0e0h,080h,000h,000h	; a8fe  ................
	defb 000h,000h,000h,000h,000h,001h,001h,001h,001h,083h,087h,0cfh,06fh,07fh,07fh,0ffh	; a90e  ............o...
	defb 000h,000h,000h,000h,000h,000h,080h,080h,0c0h,0e0h,0e0h,0e1h,0fah,0fch,0fch,0feh	; a91e  ................
	defb 0ffh,07fh,07fh,03fh,03fh,09fh,0ffh,07fh,0ffh,07fh,07fh,03fh,03fh,01fh,007h,000h	; a92e  ...??......??...
	defb 0ffh,0feh,0fch,0f8h,0fch,0f8h,0fdh,0feh,0feh,0fch,0fdh,0feh,0fch,0fch,0d8h,000h	; a93e  ................

; ----------------------------------------------------------------------
; DATOS sprites_grande: 4 sprites del enemigo grande
;   0xa94e..0xa9ce  (128 bytes)
DATA_sprites_grande:
	defb 011h,02eh,02bh,034h,03ah,01eh,017h,008h,03fh,078h,0ffh,0d8h,086h,081h,043h,03fh	; a94e  ..+4:...?x....C?
	defb 0c8h,034h,004h,084h,064h,088h,010h,0bch,072h,061h,0e1h,011h,009h,0c2h,0fch,0fch	; a95e  .4..d...ra......
	defb 03fh,01fh,01fh,031h,040h,088h,090h,090h,088h,047h,040h,020h,018h,007h,000h,000h	; a96e  ?..1@....G@ ....
	defb 0f8h,0f8h,0f0h,0f0h,07ch,032h,021h,026h,048h,088h,010h,020h,0c0h,000h,000h,000h	; a97e  ....|2!&H.. ....
	defb 000h,03fh,03bh,030h,034h,010h,01fh,00fh,03fh,07fh,0ffh,0ffh,0ffh,0ffh,07fh,03fh	; a98e  .?;04...?......?
	defb 000h,0fch,0fch,0fch,0fch,078h,0f0h,0fch,0feh,0ffh,0ffh,0ffh,0ffh,0feh,0fch,0fch	; a99e  .....x..........
	defb 03fh,01fh,01fh,03fh,07fh,0ffh,0ffh,0ffh,0ffh,07fh,07fh,03fh,01fh,000h,000h,000h	; a9ae  ?..?.......?....
	defb 0f8h,0f8h,0f0h,0f0h,0fch,0feh,0ffh,0feh,0f8h,0f8h,0f0h,0e0h,0c0h,000h,000h,000h	; a9be  ................

; ----------------------------------------------------------------------
; DATOS premios_sprites: El sprite de cada uno de los 8 premios (32 bytes)
;   0xa9ce..0xaace  (256 bytes)
DATA_premios_sprites:
	defb 000h,000h,000h,019h,03bh,01bh,01bh,01bh,01bh,036h,036h,036h,036h,036h,033h,000h	; a9ce  ....;....666663.
	defb 000h,000h,000h,04ah,0deh,05ah,05ah,05ah,05ah,0b4h,0b4h,0b4h,0b4h,0b4h,018h,000h	; a9de  ...J.ZZZZ.......
	defb 000h,000h,000h,038h,06dh,06dh,06dh,00dh,019h,033h,01bh,0dbh,0dbh,0dbh,071h,000h	; a9ee  ...8mmm..3....q.
	defb 000h,000h,000h,0a5h,0efh,0adh,0adh,0adh,0adh,05ah,05ah,05ah,05ah,05ah,08ch,000h	; a9fe  .........ZZZZZ..
	defb 000h,000h,000h,03ch,061h,061h,061h,061h,07dh,01bh,01bh,0dbh,0dbh,0dbh,071h,000h	; aa0e  ...<aaaa}.....q.
	defb 000h,000h,000h,0a5h,0efh,0adh,0adh,0adh,0adh,05ah,05ah,05ah,05ah,05ah,08ch,000h	; aa1e  .........ZZZZZ..
	defb 001h,007h,00bh,01fh,01eh,039h,031h,021h,021h,033h,01eh,00fh,015h,010h,00bh,007h	; aa2e  .....91!!3......
	defb 080h,0e0h,0d0h,0b8h,0f8h,09ch,08ch,084h,084h,0cch,078h,0f0h,068h,008h,050h,0e0h	; aa3e  ..........x.h.P.
	defb 000h,038h,07ch,073h,06ch,013h,02fh,02fh,05fh,058h,05fh,02fh,02fh,013h,00ch,003h	; aa4e  .8|sl.//_X_//...
	defb 000h,01ch,03eh,0ceh,036h,0c8h,0f4h,0d4h,0bah,07ah,0fah,0f4h,0f4h,0c8h,030h,0c0h	; aa5e  ..>.6....z....0.
	defb 001h,003h,006h,032h,0ceh,0beh,0beh,0beh,0beh,0beh,0beh,0beh,0beh,0bch,0b0h,0c0h	; aa6e  ...2............
	defb 080h,0c0h,030h,04ch,073h,07dh,07dh,07dh,07dh,07dh,07dh,07dh,07dh,03dh,00dh,003h	; aa7e  ..0Ls}}}}}}}}=..
	defb 001h,007h,00bh,01fh,01eh,039h,031h,021h,021h,033h,01eh,00fh,015h,010h,00bh,007h	; aa8e  .....91!!3......
	defb 080h,0e0h,0d0h,0b8h,0f8h,09ch,08ch,084h,084h,0cch,078h,0f0h,068h,008h,050h,0e0h	; aa9e  ..........x.h.P.
	defb 001h,007h,00bh,01fh,01eh,039h,031h,021h,021h,033h,01eh,00fh,015h,010h,00bh,007h	; aaae  .....91!!3......
	defb 080h,0e0h,0d0h,0b8h,0f8h,09ch,08ch,084h,084h,0cch,078h,0f0h,068h,008h,050h,0e0h	; aabe  ..........x.h.P.

; ----------------------------------------------------------------------
; DATOS salas: Las 10 salas: 19 filas de 14 bytes, 2 casillas por byte (+
;   0xC2)
;   0xaace..0xb532  (2660 bytes)
DATA_salas:
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,010h	; aace  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,011h,011h,011h,011h,000h,000h,000h	; aade  ................
	defb 000h,000h,000h,000h,000h,000h,000h,001h,011h,011h,010h,000h,000h,000h,000h,000h	; aaee  ................
	defb 000h,000h,000h,000h,000h,000h,001h,011h,010h,000h,000h,000h,000h,000h,000h,000h	; aafe  ................
	defb 000h,000h,000h,000h,000h,011h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ab0e  ................
	defb 000h,000h,000h,001h,011h,011h,011h,011h,000h,000h,000h,000h,011h,011h,011h,000h	; ab1e  ................
	defb 000h,001h,011h,011h,011h,010h,000h,000h,000h,000h,001h,011h,000h,000h,000h,001h	; ab2e  ................
	defb 011h,011h,010h,000h,000h,000h,000h,000h,001h,010h,000h,000h,000h,001h,011h,010h	; ab3e  ................
	defb 000h,000h,000h,000h,000h,000h,001h,010h,000h,000h,000h,001h,011h,000h,000h,000h	; ab4e  ................
	defb 000h,000h,000h,000h,001h,000h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h	; ab5e  ................
	defb 000h,000h,001h,000h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h,000h,000h	; ab6e  ................
	defb 001h,000h,000h,011h,011h,011h,010h,000h,000h,000h,000h,000h,000h,000h,001h,000h	; ab7e  ................
	defb 000h,000h,000h,011h,010h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h,000h	; ab8e  ................
	defb 000h,001h,010h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h,000h,000h,001h	; ab9e  ................
	defb 010h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h,000h,000h,001h,011h,011h	; abae  ................
	defb 011h,010h,000h,001h,010h,000h,001h,011h,011h,011h,011h,011h,011h,011h,011h,015h	; abbe  ................
	defb 055h,051h,015h,055h,051h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; abce  UQ.UQ...........
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,010h,000h,000h,000h,000h,000h	; abde  ................
	defb 000h,000h,000h,001h,011h,011h,011h,010h,000h,000h,000h,000h,000h,000h,000h,000h	; abee  ................
	defb 000h,000h,001h,011h,011h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; abfe  ................
	defb 000h,011h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h	; ac0e  ................
	defb 010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,000h	; ac1e  ................
	defb 001h,011h,011h,011h,011h,011h,011h,000h,000h,000h,000h,001h,010h,000h,000h,000h	; ac2e  ................
	defb 000h,000h,000h,000h,011h,010h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h	; ac3e  ................
	defb 000h,000h,001h,010h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h,000h,000h	; ac4e  ................
	defb 000h,010h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h,000h,000h,000h,010h	; ac5e  ................
	defb 000h,000h,000h,001h,010h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h	; ac6e  ................
	defb 000h,001h,011h,011h,011h,011h,011h,011h,011h,010h,000h,011h,011h,011h,011h,011h	; ac7e  ................
	defb 011h,010h,000h,000h,000h,011h,011h,000h,000h,022h,022h,021h,011h,011h,011h,000h	; ac8e  .........""!....
	defb 000h,000h,000h,000h,000h,000h,000h,022h,020h,000h,001h,011h,010h,000h,000h,000h	; ac9e  ......." .......
	defb 000h,000h,000h,000h,000h,022h,000h,000h,000h,011h,010h,000h,000h,000h,000h,000h	; acae  ....."..........
	defb 000h,000h,000h,022h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h,000h,000h	; acbe  ..."............
	defb 000h,022h,000h,000h,000h,001h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; acce  ."..............
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; acde  ................
	defb 011h,011h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h	; acee  ................
	defb 010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,000h	; acfe  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,000h,000h,000h	; ad0e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h	; ad1e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h,000h,000h	; ad2e  ................
	defb 000h,000h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad3e  ................
	defb 000h,000h,000h,001h,010h,000h,000h,000h,000h,000h,000h,000h,011h,011h,011h,011h	; ad4e  ................
	defb 011h,011h,010h,000h,000h,000h,000h,000h,000h,001h,010h,000h,011h,011h,011h,011h	; ad5e  ................
	defb 011h,011h,011h,011h,000h,000h,000h,000h,000h,000h,000h,001h,011h,011h,011h,011h	; ad6e  ................
	defb 010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,011h,011h,010h,000h,000h	; ad7e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,011h,011h,000h,000h,000h,000h,000h	; ad8e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h,000h,000h	; ad9e  ................
	defb 000h,000h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; adae  ................
	defb 000h,000h,000h,001h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; adbe  ................
	defb 000h,001h,011h,011h,011h,010h,000h,000h,000h,000h,000h,000h,001h,011h,011h,011h	; adce  ................
	defb 011h,011h,011h,015h,055h,055h,055h,055h,055h,055h,051h,011h,011h,011h,011h,011h	; adde  ....UUUUUUQ.....
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,010h,000h,000h,000h	; adee  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h	; adfe  ................
	defb 000h,000h,000h,000h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h,000h,000h	; ae0e  ................
	defb 000h,000h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae1e  ................
	defb 001h,011h,011h,011h,011h,011h,011h,010h,000h,000h,000h,000h,000h,000h,000h,001h	; ae2e  ................
	defb 011h,011h,011h,011h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,011h	; ae3e  ................
	defb 011h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,011h,010h,000h	; ae4e  ................
	defb 000h,000h,000h,000h,001h,011h,011h,011h,010h,000h,000h,001h,010h,000h,000h,000h	; ae5e  ................
	defb 000h,000h,000h,000h,000h,011h,010h,000h,000h,001h,010h,000h,000h,000h,000h,000h	; ae6e  ................
	defb 000h,000h,000h,001h,011h,010h,000h,001h,010h,000h,000h,000h,000h,000h,000h,000h	; ae7e  ................
	defb 000h,000h,010h,000h,000h,001h,010h,000h,001h,011h,011h,011h,011h,000h,000h,000h	; ae8e  ................
	defb 010h,000h,000h,001h,010h,000h,001h,011h,011h,011h,011h,000h,000h,000h,010h,000h	; ae9e  ................
	defb 000h,001h,010h,000h,001h,010h,000h,000h,011h,000h,000h,000h,010h,000h,001h,011h	; aeae  ................
	defb 010h,000h,001h,010h,000h,000h,022h,000h,000h,000h,010h,000h,000h,001h,010h,000h	; aebe  ......".........
	defb 001h,010h,000h,000h,022h,000h,000h,000h,010h,000h,000h,001h,010h,000h,001h,010h	; aece  ...."...........
	defb 000h,000h,022h,000h,000h,000h,010h,000h,000h,001h,011h,011h,011h,011h,011h,011h	; aede  ..".............
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; aeee  ................
	defb 011h,011h,011h,011h,011h,011h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aefe  ................
	defb 000h,000h,000h,001h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af0e  ................
	defb 000h,001h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h	; af1e  ................
	defb 010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,000h	; af2e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,000h,000h,000h	; af3e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,001h,011h,011h,010h,000h,000h,000h,000h,000h	; af4e  ................
	defb 000h,000h,000h,000h,000h,000h,011h,011h,010h,000h,000h,000h,000h,000h,000h,000h	; af5e  ................
	defb 000h,000h,000h,000h,001h,011h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af6e  ................
	defb 000h,000h,000h,001h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af7e  ................
	defb 000h,001h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h	; af8e  ................
	defb 011h,011h,010h,000h,000h,000h,011h,011h,011h,011h,000h,000h,000h,001h,011h,010h	; af9e  ................
	defb 000h,000h,000h,000h,000h,011h,011h,010h,000h,000h,000h,001h,010h,000h,000h,000h	; afae  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h	; afbe  ................
	defb 000h,000h,000h,000h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h,000h,000h	; afce  ................
	defb 000h,000h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; afde  ................
	defb 000h,000h,000h,001h,015h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,055h	; afee  .....UUUUUUUUUUU
	defb 055h,051h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; affe  UQ..............
	defb 010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,000h	; b00e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,000h,000h,000h	; b01e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h	; b02e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,001h,010h,000h,000h,000h,022h,000h,000h,000h	; b03e  ............"...
	defb 022h,000h,000h,000h,000h,001h,010h,000h,000h,000h,022h,000h,000h,000h,022h,000h	; b04e  "........."...".
	defb 000h,000h,000h,001h,010h,000h,000h,000h,011h,010h,000h,001h,011h,000h,000h,000h	; b05e  ................
	defb 000h,001h,010h,000h,000h,000h,000h,011h,011h,011h,000h,000h,000h,000h,000h,001h	; b06e  ................
	defb 010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,000h	; b07e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,000h,000h,000h	; b08e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,011h,011h,011h,011h,011h,011h	; b09e  ................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,010h,000h,000h,000h,000h,000h,000h,000h	; b0ae  ................
	defb 000h,000h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b0be  ................
	defb 000h,000h,000h,001h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b0ce  ................
	defb 000h,001h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h	; b0de  ................
	defb 010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,011h,011h	; b0ee  ................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b0fe  ................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,010h,000h,000h	; b10e  ................
	defb 011h,011h,011h,000h,000h,000h,000h,001h,011h,011h,000h,000h,000h,000h,000h,000h	; b11e  ................
	defb 000h,000h,000h,000h,000h,001h,011h,010h,000h,000h,000h,000h,000h,000h,000h,000h	; b12e  ................
	defb 000h,000h,000h,001h,011h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b13e  ................
	defb 000h,001h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h	; b14e  ................
	defb 010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,011h,011h,010h,000h	; b15e  ................
	defb 000h,001h,011h,000h,000h,000h,000h,000h,000h,000h,001h,011h,010h,000h,000h,001h	; b16e  ................
	defb 011h,000h,000h,000h,000h,011h,000h,000h,000h,011h,010h,000h,000h,011h,011h,000h	; b17e  ................
	defb 000h,000h,000h,001h,000h,000h,000h,001h,010h,000h,000h,011h,011h,010h,000h,000h	; b18e  ................
	defb 000h,001h,000h,000h,000h,001h,010h,000h,000h,011h,011h,010h,000h,000h,000h,001h	; b19e  ................
	defb 000h,000h,000h,001h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,000h,000h	; b1ae  ................
	defb 000h,001h,011h,011h,000h,000h,001h,011h,000h,000h,011h,010h,000h,000h,000h,001h	; b1be  ................
	defb 010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,000h	; b1ce  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,000h,000h,000h	; b1de  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h	; b1ee  ................
	defb 000h,000h,000h,000h,000h,000h,000h,001h,011h,011h,011h,011h,011h,011h,011h,011h	; b1fe  ................
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b20e  ................
	defb 011h,011h,011h,011h,011h,011h,011h,000h,000h,000h,000h,000h,000h,000h,000h,011h	; b21e  ................
	defb 011h,011h,011h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,011h	; b22e  ................
	defb 011h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,011h,010h,000h	; b23e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,000h,000h,000h	; b24e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h	; b25e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,001h,011h,011h,011h,000h,000h,000h,000h,000h	; b26e  ................
	defb 000h,000h,000h,000h,000h,001h,011h,011h,000h,000h,000h,000h,000h,000h,000h,000h	; b27e  ................
	defb 000h,000h,000h,001h,011h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b28e  ................
	defb 000h,001h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h	; b29e  ................
	defb 010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,011h,011h,010h,001h,010h,000h	; b2ae  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,001h,010h,000h,000h,000h	; b2be  ................
	defb 000h,000h,000h,000h,000h,000h,010h,000h,000h,001h,010h,000h,000h,000h,000h,000h	; b2ce  ................
	defb 001h,011h,011h,011h,010h,000h,000h,001h,010h,000h,000h,000h,000h,000h,001h,010h	; b2de  ................
	defb 000h,002h,020h,000h,000h,001h,010h,000h,000h,000h,000h,000h,001h,010h,000h,002h	; b2ee  .. .............
	defb 020h,000h,000h,001h,010h,000h,000h,000h,000h,000h,001h,010h,000h,002h,020h,000h	; b2fe   ............. .
	defb 000h,001h,011h,011h,011h,055h,055h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b30e  .....UU.........
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b31e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,011h,011h,011h,000h,000h,000h	; b32e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,011h,010h,000h,000h,000h,000h,000h	; b33e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h,000h,000h	; b34e  ................
	defb 000h,000h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b35e  ................
	defb 000h,000h,000h,001h,011h,011h,010h,000h,000h,000h,000h,000h,000h,000h,000h,001h	; b36e  ................
	defb 011h,011h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h	; b37e  ................
	defb 010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,000h	; b38e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,000h,000h,000h	; b39e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h	; b3ae  ................
	defb 000h,000h,000h,000h,000h,000h,000h,001h,011h,011h,011h,000h,000h,000h,000h,000h	; b3be  ................
	defb 000h,000h,000h,011h,011h,011h,011h,011h,010h,000h,000h,000h,000h,000h,000h,000h	; b3ce  ................
	defb 000h,001h,011h,011h,011h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b3de  ................
	defb 001h,011h,011h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,011h	; b3ee  ................
	defb 010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,000h	; b3fe  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,015h,055h,055h,055h	; b40e  .............UUU
	defb 055h,055h,055h,055h,055h,055h,055h,055h,055h,051h,011h,011h,011h,011h,011h,011h	; b41e  UUUUUUUUUQ......
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,000h,000h,000h,000h	; b42e  ................
	defb 000h,000h,011h,011h,011h,011h,011h,011h,011h,000h,000h,000h,000h,000h,000h,000h	; b43e  ................
	defb 000h,011h,011h,011h,011h,011h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b44e  ................
	defb 011h,011h,011h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,011h	; b45e  ................
	defb 010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,000h	; b46e  ................
	defb 000h,000h,000h,001h,011h,011h,000h,000h,000h,000h,000h,001h,010h,000h,000h,000h	; b47e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h	; b48e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h,000h,000h	; b49e  ................
	defb 000h,000h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b4ae  ................
	defb 000h,000h,000h,001h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b4be  ................
	defb 000h,001h,011h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,011h	; b4ce  ................
	defb 011h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,011h,010h,000h	; b4de  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,000h,000h,000h	; b4ee  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h	; b4fe  ................
	defb 000h,000h,000h,000h,000h,000h,000h,001h,010h,000h,000h,000h,000h,000h,000h,000h	; b50e  ................
	defb 000h,000h,000h,000h,000h,001h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h	; b51e  ................
	defb 011h,011h,011h,011h	; b52e

; ----------------------------------------------------------------------
; DATOS zona3_bloques: Los 6 bloques de la zona 3: 8 filas de 16 bytes, 2
;   casillas por byte (+ 0x9F)
;   0xb532..0xb832  (768 bytes)
DATA_zona3_bloques:
	defb 000h,011h,013h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,004h,011h,000h	; b532  ................
	defb 000h,011h,011h,011h,030h,000h,000h,022h,020h,000h,000h,041h,011h,011h,011h,000h	; b542  ....0.." ..A....
	defb 000h,011h,011h,011h,011h,030h,000h,000h,000h,000h,004h,011h,011h,011h,011h,000h	; b552  .....0..........
	defb 000h,077h,077h,077h,077h,070h,000h,000h,000h,000h,007h,077h,077h,077h,077h,000h	; b562  .wwwwp.....wwww.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b572  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b582  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b592  ................
	defb 000h,011h,030h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,041h,000h	; b5a2  ..0...........A.
	defb 000h,011h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,011h,000h	; b5b2  ................
	defb 000h,011h,060h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,011h,000h	; b5c2  ..`.............
	defb 000h,011h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,011h,000h	; b5d2  ................
	defb 000h,011h,000h,000h,000h,000h,000h,000h,000h,000h,000h,004h,011h,011h,011h,000h	; b5e2  ................
	defb 000h,011h,000h,000h,022h,022h,022h,020h,000h,000h,004h,011h,011h,011h,011h,000h	; b5f2  ....""" ........
	defb 000h,011h,000h,000h,000h,000h,000h,000h,000h,000h,007h,077h,077h,071h,011h,000h	; b602  ...........wwq..
	defb 000h,011h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,005h,011h,000h	; b612  ................
	defb 000h,011h,030h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,011h,000h	; b622  ..0.............
	defb 000h,011h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,011h,000h	; b632  ................
	defb 000h,011h,013h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,011h,000h	; b642  ................
	defb 000h,011h,011h,013h,000h,000h,000h,000h,000h,000h,000h,000h,000h,004h,011h,000h	; b652  ................
	defb 000h,011h,011h,011h,011h,011h,013h,000h,000h,002h,022h,000h,000h,041h,011h,000h	; b662  .........."..A..
	defb 000h,011h,017h,077h,077h,077h,077h,000h,000h,000h,000h,000h,000h,077h,011h,000h	; b672  ...wwww......w..
	defb 000h,011h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,011h,000h	; b682  ................
	defb 000h,011h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,011h,000h	; b692  ................
	defb 000h,011h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,011h,000h	; b6a2  ................
	defb 000h,011h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,011h,000h	; b6b2  ................
	defb 000h,011h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,011h,000h	; b6c2  ................
	defb 000h,011h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,011h,000h	; b6d2  ................
	defb 000h,011h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,011h,000h	; b6e2  ................
	defb 000h,011h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,011h,000h	; b6f2  ................
	defb 000h,011h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,011h,000h	; b702  ................
	defb 000h,011h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,011h,000h	; b712  ................
	defb 000h,011h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,011h,000h	; b722  ................
	defb 000h,011h,010h,000h,000h,000h,000h,000h,000h,000h,000h,004h,011h,011h,011h,000h	; b732  ................
	defb 000h,011h,060h,000h,000h,000h,000h,000h,000h,000h,000h,007h,077h,077h,071h,000h	; b742  ..`.........wwq.
	defb 000h,011h,000h,000h,000h,000h,004h,011h,030h,000h,000h,000h,000h,000h,005h,000h	; b752  ........0.......
	defb 000h,016h,000h,000h,000h,004h,011h,011h,011h,030h,000h,000h,000h,000h,000h,000h	; b762  .........0......
	defb 000h,010h,000h,000h,000h,000h,000h,089h,0a0h,000h,000h,000h,000h,000h,000h,000h	; b772  ................
	defb 000h,060h,000h,000h,000h,000h,000h,0bch,0d0h,000h,000h,000h,000h,000h,000h,000h	; b782  .`..............
	defb 000h,000h,000h,000h,000h,000h,000h,00eh,000h,000h,000h,000h,000h,000h,000h,000h	; b792  ................
	defb 000h,000h,000h,000h,000h,000h,000h,00fh,000h,000h,000h,000h,000h,000h,000h,000h	; b7a2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7b2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7c2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7d2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7e2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7f2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b802  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b812  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b822  ................

; ----------------------------------------------------------------------
; DATOS paredes_patrones: Los patrones de las 3 paredes de las salas
;   0xb832..0xb84a  (24 bytes)
DATA_paredes_patrones:
	defb 0f7h,08ah,0f7h,0ffh,080h,084h,088h,0ffh,0f7h,08ah,0f7h,0ffh,080h,084h,088h,0ffh	; b832  ................
	defb 07eh,0c3h,0bdh,090h,0bdh,0bdh,0c3h,07eh	; b842  ~......~

; ----------------------------------------------------------------------
; DATOS paredes_colores: Sus colores
;   0xb84a..0xb862  (24 bytes)
DATA_paredes_colores:
	defb 0ech,0c3h,04ch,010h,0ceh,0c3h,0c4h,010h,0e4h,048h,064h,010h,04eh,048h,046h,010h	; b84a  ..L......Hd.NHF.
	defb 0f1h,0feh,0feh,0feh,07eh,074h,0e4h,0e0h	; b85a  ....~t..

; ----------------------------------------------------------------------
; DATOS sprites_zona3: 2 sprites de la zona 3 (los 10 y 11)
;   0xb862..0xb8a2  (64 bytes)
DATA_sprites_zona3:
	defb 000h,000h,001h,001h,003h,001h,01eh,03fh,077h,07bh,022h,05fh,06dh,070h,0c0h,000h	; b862  .......?w{"_mp..
	defb 000h,008h,00ch,09eh,0deh,0dfh,0bfh,03fh,07fh,07eh,0fch,0f1h,0feh,0feh,0fch,078h	; b872  .......?.~.....x
	defb 000h,000h,000h,000h,000h,01eh,03fh,077h,07bh,022h,05fh,06dh,070h,0c0h,000h,000h	; b882  ......?w{"_mp...
	defb 000h,000h,000h,000h,000h,000h,000h,062h,01fh,0cfh,0eeh,0e4h,0fah,0fch,078h,000h	; b892  .......b......x.

; ----------------------------------------------------------------------
; DATOS zona4_dibujo: La zona 4: 19 filas de 14 bytes (+ 0xCC)
;   0xb8a2..0xb9ac  (266 bytes)
DATA_zona4_dibujo:
	defb 012h,012h,012h,012h,012h,012h,012h,012h,012h,012h,012h,012h,012h,012h,021h,021h	; b8a2  ..............!!
	defb 021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,021h,003h,045h,055h,055h	; b8b2  !!!!!!!!!!!!.EUU
	defb 055h,055h,055h,055h,055h,055h,055h,055h,053h,040h,003h,040h,000h,000h,000h,000h	; b8c2  UUUUUUUUS@.@....
	defb 000h,000h,000h,000h,000h,000h,003h,040h,003h,040h,000h,000h,000h,000h,000h,000h	; b8d2  .......@.@......
	defb 000h,000h,000h,000h,003h,040h,003h,040h,000h,000h,000h,000h,000h,000h,000h,000h	; b8e2  .....@.@........
	defb 000h,000h,003h,040h,003h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b8f2  ...@.@..........
	defb 003h,040h,003h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,040h	; b902  .@.@...........@
	defb 003h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,040h,003h,040h	; b912  .@...........@.@
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,040h,003h,040h,000h,000h	; b922  ...........@.@..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,003h,040h,003h,040h,000h,000h,000h,000h	; b932  .........@.@....
	defb 000h,000h,000h,000h,000h,000h,003h,040h,003h,040h,000h,000h,000h,000h,000h,000h	; b942  .......@.@......
	defb 000h,000h,000h,000h,003h,040h,003h,040h,000h,000h,000h,000h,000h,000h,000h,000h	; b952  .....@.@........
	defb 000h,000h,003h,040h,003h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b962  ...@.@..........
	defb 003h,040h,003h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,040h	; b972  .@.@...........@
	defb 003h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,040h,003h,040h	; b982  .@...........@.@
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,040h,012h,012h,012h,012h	; b992  ...........@....
	defb 012h,012h,012h,012h,012h,012h,012h,012h,012h,012h	; b9a2  ..........

; ----------------------------------------------------------------------
; DATOS sprite_zona3: El sprite 12 de la zona 3
;   0xb9ac..0xb9cc  (32 bytes)
DATA_sprite_zona3:
	defb 0e1h,0f3h,0fbh,0ffh,07fh,07fh,03bh,017h,005h,006h,006h,005h,000h,003h,003h,001h	; b9ac  ......;.........
	defb 087h,0cfh,0dfh,0ffh,0feh,0feh,0dch,0e8h,0a0h,060h,060h,0a0h,000h,0c0h,0c0h,080h	; b9bc  .........``.....

; ----------------------------------------------------------------------
; DATOS zona1_dibujo: La zona 1: 19 filas de 14 bytes (+ 0x9F)
;   0xb9cc..0xbad6  (266 bytes)
DATA_zona1_dibujo:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b9cc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,022h,022h	; b9dc  ..............""
	defb 020h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b9ec   ...............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b9fc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,002h,022h	; ba0c  ..............."
	defb 020h,000h,000h,000h,000h,000h,000h,000h,002h,022h,020h,000h,000h,000h,000h,000h	; ba1c   ........" .....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba2c  ................
	defb 060h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h	; ba3c  `...............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h	; ba4c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h	; ba5c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,051h,010h,000h,000h,000h,000h,000h,000h,000h	; ba6c  .......Q........
	defb 000h,000h,000h,000h,000h,011h,017h,070h,000h,000h,000h,000h,000h,000h,000h,000h	; ba7c  .......p........
	defb 000h,000h,005h,011h,011h,030h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba8c  .....0..........
	defb 001h,011h,011h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,011h	; ba9c  ................
	defb 011h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,011h,011h,000h	; baac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,011h,011h,077h,077h,077h	; babc  .............www
	defb 077h,077h,077h,077h,077h,077h,077h,077h,071h,011h	; bacc  wwwwwwwwq.

; ----------------------------------------------------------------------
; DATOS objeto8_dibujos: El dibujo del objeto 8: una, dos y tres llaves, 3 de
;   32 bytes (caracteres 0xD4-0xD7)
;   0xbad6..0xbb36  (96 bytes)
DATA_objeto8_dibujos:
	defb 050h,054h,07ch,07fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bad6  PT|.............
	defb 000h,01ch,036h,0e2h,036h,01ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bae6  ..6.6...........
	defb 050h,054h,07ch,07fh,000h,050h,054h,07ch,07fh,000h,000h,000h,000h,000h,000h,000h	; baf6  PT|..PT|........
	defb 000h,01ch,036h,0e2h,036h,01ch,01ch,036h,0e2h,036h,01ch,000h,000h,000h,000h,000h	; bb06  ..6.6..6.6......
	defb 050h,054h,07ch,07fh,000h,050h,054h,07ch,07fh,000h,050h,054h,07ch,07fh,000h,000h	; bb16  PT|..PT|..PT|...
	defb 000h,01ch,036h,0e2h,036h,01ch,01ch,036h,0e2h,036h,01ch,01ch,036h,0e2h,036h,01ch	; bb26  ..6.6..6.6..6.6.

; ----------------------------------------------------------------------
; DATOS salida_columnas: La salida (zona 5): 24 columnas de 19 casillas
;   0xbb36..0xbcfe  (456 bytes)
DATA_salida_columnas:
	defb 0cdh,0ceh,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h	; bb36  ..@@@@@@@@@@@@@@
	defb 040h,040h,0cdh,0ceh,0cdh,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h	; bb46  @@...@@@@@@@@@@@
	defb 040h,040h,040h,040h,040h,0ceh,0cdh,0ceh,040h,040h,040h,040h,040h,040h,040h,040h	; bb56  @@@@@...@@@@@@@@
	defb 040h,040h,040h,040h,040h,040h,040h,040h,0cdh,0ceh,0cdh,040h,040h,040h,040h,040h	; bb66  @@@@@@@@...@@@@@
	defb 040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0ceh,0cdh,0ceh,040h,040h	; bb76  @@@@@@@@@@@...@@
	defb 040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0cdh,0ceh	; bb86  @@@@@@@@@@@@@@..
	defb 0cdh,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h	; bb96  .@@@@@@@@@@@@@@@
	defb 040h,040h,0cdh,0ceh,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h	; bba6  @@..@@@@@@@@@@@@
	defb 040h,040h,040h,040h,040h,0ceh,0cdh,040h,040h,040h,040h,040h,040h,040h,040h,040h	; bbb6  @@@@@..@@@@@@@@@
	defb 040h,040h,040h,040h,040h,040h,040h,040h,0cdh,0ceh,040h,040h,040h,040h,040h,040h	; bbc6  @@@@@@@@..@@@@@@
	defb 040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0ceh,0cdh,040h,040h,040h	; bbd6  @@@@@@@@@@@..@@@
	defb 040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0cdh,0ceh	; bbe6  @@@@@@@@@@@@@@..
	defb 040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h	; bbf6  @@@@@@@@@@@@@@@@
	defb 040h,0ceh,0cdh,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h	; bc06  @..@@@@@@@@@@@@@
	defb 040h,040h,040h,040h,0cdh,0ceh,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h	; bc16  @@@@..@@@@@@@@@@
	defb 040h,040h,040h,040h,040h,040h,040h,0ceh,0cdh,040h,040h,040h,040h,040h,040h,040h	; bc26  @@@@@@@..@@@@@@@
	defb 040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0cdh,0ceh,040h,040h,040h,040h	; bc36  @@@@@@@@@@..@@@@
	defb 040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0ceh,0cdh,040h	; bc46  @@@@@@@@@@@@@..@
	defb 040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0ceh	; bc56  @@@@@@@@@@@@@@@.
	defb 0cdh,0ceh,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h	; bc66  ..@@@@@@@@@@@@@@
	defb 040h,040h,0cdh,0ceh,0cdh,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h	; bc76  @@...@@@@@@@@@@@
	defb 040h,040h,040h,040h,040h,0ceh,0cdh,0ceh,040h,040h,040h,040h,040h,040h,040h,040h	; bc86  @@@@@...@@@@@@@@
	defb 040h,040h,040h,040h,030h,031h,034h,036h,0cdh,0ceh,0cdh,040h,040h,040h,040h,040h	; bc96  @@@@0146...@@@@@
	defb 040h,040h,040h,040h,040h,040h,040h,032h,033h,035h,037h,0ceh,0cdh,0ceh,040h,040h	; bca6  @@@@@@@2357...@@
	defb 040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,0cdh,0ceh	; bcb6  @@@@@@@@@@@@@@..
	defb 0cdh,0cfh,0cfh,0cfh,0cfh,0cfh,0cfh,0cfh,0cfh,0cfh,0cfh,0cfh,0cfh,0cfh,0cfh,0cfh	; bcc6  ................
	defb 0cfh,0ceh,0cdh,0ceh,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h	; bcd6  ................
	defb 0d0h,0d0h,0d0h,0d0h,0cdh,0ceh,0cdh,040h,040h,040h,040h,040h,040h,040h,040h,040h	; bce6  .......@@@@@@@@@
	defb 040h,040h,040h,040h,040h,040h,040h,0ceh	; bcf6  @@@@@@@.

; ----------------------------------------------------------------------
; DATOS titulo_patrones: Los patrones del nombre del titulo
;   0xbcfe..0xbf2e  (560 bytes)
DATA_titulo_patrones:
	defb 030h,030h,070h,071h,071h,0e3h,0e3h,0e7h,070h,070h,0e0h,0e0h,0c0h,0c0h,083h,08fh	; bcfe  00pqq...pp......
	defb 000h,000h,000h,000h,00ch,00ch,000h,00ch,000h,000h,000h,000h,000h,000h,000h,070h	; bd0e  ...............p
	defb 000h,000h,000h,000h,000h,000h,060h,0e0h,030h,070h,060h,060h,0e0h,0c0h,0c0h,0c0h	; bd1e  ......`.0p``....
	defb 001h,003h,003h,006h,00eh,01ch,018h,000h,0edh,06dh,07bh,07bh,073h,063h,000h,000h	; bd2e  .........m{{sc..
	defb 09ch,011h,031h,033h,03fh,01dh,000h,000h,00fh,09fh,0b8h,071h,0f3h,0b7h,01fh,006h	; bd3e  ..13?......q....
	defb 00ch,01dh,019h,039h,07fh,0dch,000h,000h,0dbh,08bh,086h,08eh,0f7h,0e3h,000h,000h	; bd4e  ...9............
	defb 081h,031h,033h,077h,0efh,0beh,000h,000h,080h,080h,000h,020h,0f0h,0e0h,000h,000h	; bd5e  .13w....... ....
	defb 006h,00ch,01ch,018h,018h,000h,000h,000h,000h,000h,001h,001h,001h,001h,003h,003h	; bd6e  ................
	defb 000h,000h,08ch,09ch,098h,0b0h,0e0h,080h,000h,000h,000h,000h,000h,000h,0c0h,0c0h	; bd7e  ................
	defb 000h,000h,030h,050h,050h,0d0h,0b0h,0b0h,00fh,006h,007h,00fh,00dh,00ch,018h,018h	; bd8e  ..0PP...........
	defb 000h,000h,000h,081h,0c3h,0e7h,079h,030h,000h,0c7h,0cch,098h,098h,099h,0bfh,0efh	; bd9e  ......y0........
	defb 0a0h,0e0h,0e0h,0c0h,0c0h,088h,0d8h,070h,004h,00ah,00bh,009h,008h,00ch,004h,004h	; bdae  .......p........
	defb 000h,000h,087h,0d8h,0e0h,000h,000h,000h,002h,005h,085h,0c4h,044h,066h,062h,073h	; bdbe  ............Dfbs
	defb 000h,000h,08fh,0f8h,000h,000h,000h,01ch,000h,000h,081h,0c1h,071h,038h,038h,01ch	; bdce  ............q88.
	defb 000h,000h,0e7h,018h,000h,080h,041h,021h,000h,001h,0c2h,024h,038h,0f8h,0f0h,0f0h	; bdde  ......A!...$8...
	defb 07fh,080h,000h,000h,000h,000h,03eh,0ffh,080h,078h,007h,000h,000h,000h,000h,0e0h	; bdee  ......>..x......
	defb 000h,030h,0c8h,00ch,01eh,03eh,07ch,0f8h,002h,001h,000h,000h,000h,000h,000h,000h	; bdfe  .0...>|.........
	defb 000h,098h,078h,009h,009h,011h,011h,013h,0f1h,0f1h,0f0h,0f0h,0f0h,0f7h,0e8h,0e8h	; be0e  ..x.............
	defb 0ffh,0ffh,0ffh,07fh,038h,0e0h,018h,018h,09eh,09fh,09fh,09fh,09fh,09fh,09fh,09fh	; be1e  ....8...........
	defb 023h,023h,023h,0e3h,0e7h,0c7h,0c7h,0cfh,0e1h,0e3h,0a3h,0a7h,027h,027h,027h,023h	; be2e  ###.........'''#
	defb 0ffh,0ffh,0c6h,084h,088h,090h,0e0h,0e1h,0c3h,007h,00fh,01fh,03fh,07fh,0feh,0fch	; be3e  ............?...
	defb 0f8h,0f0h,0e0h,0c0h,080h,000h,000h,000h,013h,023h,023h,027h,027h,027h,047h,047h	; be4e  .........##'''GG
	defb 0e4h,0c4h,0cch,0c8h,0c8h,0d8h,0d0h,0f0h,07ch,07eh,07eh,0ffh,0ffh,0ffh,0feh,07eh	; be5e  ........|~~....~
	defb 09fh,09fh,09fh,01fh,01fh,01fh,03fh,03fh,0cfh,0cfh,0cfh,08eh,08eh,08eh,08eh,08eh	; be6e  ......??........
	defb 033h,011h,011h,008h,004h,004h,004h,008h,0c3h,087h,007h,00fh,01fh,01eh,000h,040h	; be7e  3..............@
	defb 0fbh,0f2h,0e1h,021h,010h,018h,038h,0f0h,080h,0e0h,020h,030h,0b0h,098h,098h,098h	; be8e  ...!..8... 0....
	defb 047h,043h,043h,040h,040h,020h,020h,020h,0f0h,0e0h,0c0h,000h,000h,00ch,00ch,01ch	; be9e  GCC@@   ........
	defb 07eh,07ch,038h,000h,000h,000h,000h,000h,03fh,03fh,03fh,07fh,07fh,07fh,0feh,0feh	; beae  ~|8.....???.....
	defb 09eh,01fh,01fh,01fh,01fh,01eh,00eh,00fh,010h,010h,021h,021h,043h,040h,040h,040h	; bebe  ..........!!C@@@
	defb 0ffh,0ffh,0feh,0feh,003h,000h,000h,000h,0e1h,0c1h,002h,00ch,0f8h,000h,000h,000h	; bece  ................
	defb 00ch,00ch,00ch,01ch,01ch,01ch,03ch,03ch,020h,010h,018h,00ch,007h,001h,000h,000h	; bede  ......<< .......
	defb 00fh,01fh,01fh,07fh,0ffh,0feh,03ch,000h,001h,003h,087h,0ffh,07fh,01fh,00fh,001h	; beee  ......<.........
	defb 0fch,0f0h,0f1h,0ffh,0ffh,0ffh,0efh,086h,003h,003h,0ffh,0ffh,0ffh,0ffh,0ffh,007h	; befe  ................
	defb 063h,0bfh,0bfh,0dfh,0efh,0e7h,0e0h,0c0h,0c0h,0f8h,0ffh,0ffh,0ffh,00fh,001h,000h	; bf0e  c...............
	defb 000h,000h,0c3h,0ffh,0ffh,0ffh,0ffh,00fh,078h,0f8h,0f8h,0f0h,0f0h,0e0h,0c0h,000h	; bf1e  ........x.......

; ----------------------------------------------------------------------
; DATOS salida_patrones: Los patrones de la salida
;   0xbf2e..0xbf8e  (96 bytes)
DATA_salida_patrones:
	defb 001h,02bh,01eh,01eh,01fh,038h,07fh,0f8h,0e6h,0e6h,0e2h,0d0h,0fch,0feh,00fh,01bh	; bf2e  .+...8..........
	defb 080h,0d4h,078h,078h,0f8h,01eh,0feh,07fh,067h,067h,047h,00bh,03fh,07fh,0f0h,0d8h	; bf3e  ..xx....ggG.?...
	defb 037h,077h,063h,0ceh,01fh,03fh,03fh,07fh,0ech,0eeh,0c6h,073h,0f8h,0ech,0fch,0f6h	; bf4e  7wc..??....s....
	defb 07fh,0bfh,0c0h,07fh,00fh,070h,00fh,01fh,0feh,0fdh,003h,0feh,0f0h,00eh,0f0h,0f8h	; bf5e  .....p..........
	defb 001h,02bh,01eh,01eh,01fh,038h,07fh,0f8h,0e6h,0e6h,0e2h,090h,0cch,0e6h,00fh,007h	; bf6e  .+...8..........
	defb 080h,0d4h,078h,078h,0f8h,01eh,0feh,07fh,067h,067h,047h,009h,033h,067h,0f0h,0e0h	; bf7e  ..xx....ggG.3g..

; ----------------------------------------------------------------------
; DATOS salida_colores: Sus colores
;   0xbf8e..0xbfee  (96 bytes)
DATA_salida_colores:
	defb 0b0h,0b0h,0b0h,0b0h,0a0h,050h,040h,04bh,04bh,04bh,049h,04bh,04bh,049h,0b0h,0f0h	; bf8e  .....P@KKKIKKI..
	defb 0a0h,0a0h,0a0h,0a0h,090h,040h,040h,04bh,04bh,04bh,049h,04bh,04bh,049h,0b0h,0f0h	; bf9e  .....@@KKKIKKI..
	defb 090h,060h,0f0h,090h,060h,060h,060h,060h,090h,060h,0f0h,060h,060h,060h,060h,060h	; bfae  .`..````.`.`````
	defb 060h,06fh,06fh,06fh,06fh,06fh,06fh,0f0h,060h,06fh,06fh,06fh,06fh,06fh,06fh,0f0h	; bfbe  `oooooo.`oooooo.
	defb 0b0h,0b0h,0b0h,0b0h,0a0h,050h,040h,04bh,04bh,04bh,049h,04bh,04bh,049h,0b0h,090h	; bfce  .....P@KKKIKKI..
	defb 0a0h,0a0h,0a0h,0a0h,090h,040h,040h,04bh,04bh,04bh,049h,04bh,04bh,049h,0b0h,090h	; bfde  .....@@KKKIKKI..

; ----------------------------------------------------------------------
; DATOS relleno_final: Ceros hasta el final del cartucho
;   0xbfee..0xc000  (18 bytes)
DATA_relleno_final:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfee  ................
	defb 000h,000h	; bffe
