; ==========================================================================
; Manes - ROM de 16 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x08000


; ----------------------------------------------------------------------
; DATOS cabecera: "AB" y la direccion de INIT, 0x8010
;   0x8000..0x8010  (16 bytes)
DATA_cabecera:
	defb 041h,042h,010h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8000  AB..............

; ======================================================================
; CODIGO 0x8010..0x8062  (82 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL JUEGO, DE PRINCIPIO A FIN =====
; ----------------------------------------------------------------------
inicio:
	ld hl,0f380h		;8010
	ld sp,hl			;8013
	call arranque		;8014
	jp partida_nueva		;8017
juega_el_piso:		; monta el mapa y va al que toca
	call monta_el_mapa		;801a   ; De 12 por 13 piezas, de 6 por 6 caracteres
	ld a,(0db90h)		;801d   ; cuantos pisos ha pasado; los dos bits de abajo dicen cual de los cuatro
	and 003h		;8020   ; cual de los cuatro
	ld (0dcebh),a		;8022   ; que dibujos lleva el hombre: segun el piso; 50, quieto en el hielo
	cp 000h		;8025   ; las escaleras
	jp z,piso_1_las_escaleras		;8027
	cp 001h		;802a   ; el agua
	jp z,piso_2_el_agua		;802c
	cp 002h		;802f   ; el hielo
	jp z,piso_3_el_hielo		;8031
	cp 003h		;8034   ; la lava
	jp z,piso_4_la_lava		;8036
	halt			;8039
espera:		; HL vueltas
	dec hl			;803a
	ld a,l			;803b
	or h			;803c
	jr nz,espera		;803d   ; HL vueltas
	ret			;803f
arranque:
	call pon_los_registros_del_video		;8040
	call apaga_la_pantalla		;8043   ; que no se vea pintar
	call prepara_el_sonido		;8046   ; Cuelga la interrupcion
	call enciende_la_pantalla		;8049   ; y ahora si, se ve
	ei			;804c
	ret			;804d
pon_los_registros_del_video:
	ld c,080h		;804e
	ld hl,08062h		;8050   ; registros del video
pon_los_registros_del_video_p1:
	ld a,(hl)			;8053
	ld b,a			;8054
	push bc			;8055
	call 00047h		;8056   ; BIOS WRTVDP - Writes data in the VDP-register
	pop bc			;8059
	inc c			;805a
	inc hl			;805b
	ld a,088h		;805c
	cp c			;805e   ; los ocho
	jr nz,pon_los_registros_del_video_p1		;805f
	ret			;8061

; ----------------------------------------------------------------------
; DATOS registros_del_video: Los ocho, para SCREEN 2 con sprites de 16 x 16
;   0x8062..0x806a  (8 bytes)
DATA_registros_del_video:
	defb 002h,0e0h,00eh,0ffh,003h,076h,003h,000h	; 8062  .....v..

; ======================================================================
; CODIGO 0x806a..0x82f0  (646 bytes)
; ======================================================================


partida_nueva:
	ld hl,0db80h		;806a   ; los puntos
	ld de,0db81h		;806d   ; los puntos
	xor a			;8070
	ld (hl),a			;8071   ; los puntos
	ld bc,00c7fh		;8072   ; toda la memoria del juego, a cero
	ldir		;8075   ; 3199 bytes
	call apaga_la_pantalla		;8077   ; que no se vea pintar
	call borra_la_pantalla		;807a
	call quita_los_sprites		;807d   ; ni hombre ni bichos
	call carga_los_caracteres		;8080   ; En los tres tercios, con sus colores
	ld hl,0a057h		;8083
	ld de,01800h		;8086
	ld bc,00800h		;8089   ; un tercio de la pantalla
	call 0005ch		;808c   ; BIOS LDIRVM - Block transfers to VRAM from memory
	call borra_la_partida		;808f
	call borra_lo_del_piso		;8092   ; bichos, balsas y salto, a cero
	ld a,0ffh		;8095   ; si
	ld (0db84h),a		;8097   ; FFh, se acabo la partida
	jp desde_la_portada		;809a
ha_muerto:
	ld a,(0db93h)		;809d   ; los hombres que le quedan
	and a			;80a0   ; ¿le quedan hombres?
	jr z,se_acabo_la_partida		;80a1
	dec a			;80a3   ; un hombre menos
	ld (0db93h),a		;80a4   ; los hombres que le quedan
	jp empieza_arriba		;80a7
se_acabo_la_partida:
	ld hl,09049h		;80aa   ; letrero GAME OVER
	call letrero_en_el_centro		;80ad   ; HL, nueve letras
	ld a,0ffh		;80b0   ; si
	ld (0db84h),a		;80b2   ; FFh, se acabo la partida
	ld hl,(0db80h)		;80b5   ; los puntos
	ld de,(0db82h)		;80b8   ; el record
	call 00020h		;80bc   ; BIOS DCOMPR - Compares HL with DE | es mas que el record?
	jr c,desde_la_portada		;80bf
	ld hl,(0db80h)		;80c1   ; los puntos
	ld (0db82h),hl		;80c4   ; el record
	jr desde_la_portada		;80c7
piso_hecho:
	ld a,(0db90h)		;80c9   ; cuantos pisos ha pasado; los dos bits de abajo dicen cual de los cuatro
	inc a			;80cc
	ld (0db90h),a		;80cd   ; cuantos pisos ha pasado; los dos bits de abajo dicen cual de los cuatro
	and 003h		;80d0
	cp 003h		;80d2   ; una vuelta entera?
	jr nz,suma_la_energia		;80d4   ; La que sobra se suma a los puntos
	ld a,(0db9ah)		;80d6   ; las vueltas completas a los cuatro pisos. Solo la mira el agua
	inc a			;80d9   ; mas dificil
	ld (0db9ah),a		;80da   ; las vueltas completas a los cuatro pisos. Solo la mira el agua
suma_la_energia:		; La que sobra se suma a los puntos
	ld hl,(0db96h)		;80dd   ; la energia que le queda en este piso
	call suma_puntos		;80e0   ; HL, y los pinta
	call musica_y_espera		;80e3   ; Hasta que acaba
	ld a,002h		;80e6   ; empieza en 2
	ld (0db99h),a		;80e8   ; la fila del hombre en el mapa, de 0 a 77
	call letrero_del_piso		;80eb   ; "FLOOR" y su numero
	jr prepara_el_piso		;80ee
desde_la_portada:
	call borra_lo_del_piso		;80f0   ; bichos, balsas y salto, a cero
	xor a			;80f3   ; a cero
	ld (0db90h),a		;80f4   ; cuantos pisos ha pasado; los dos bits de abajo dicen cual de los cuatro
	call apaga_la_pantalla		;80f7   ; que no se vea pintar
	ld a,004h		;80fa   ; cuatro hombres
	ld (0db93h),a		;80fc   ; los hombres que le quedan
	ld a,(0db84h)		;80ff   ; FFh, se acabo la partida
	inc a			;8102
	call z,portada		;8103
empieza_arriba:
	ld a,044h		;8106   ; arriba a la derecha
	ld (0db98h),a		;8108   ; la columna del hombre en el mapa, de 0 a 71
	ld a,002h		;810b   ; empieza en 2
	ld (0db99h),a		;810d   ; la fila del hombre en el mapa, de 0 a 77
	ld hl,09037h		;8110   ; letrero READY
	ld a,(0db84h)		;8113   ; FFh, se acabo la partida
	and a			;8116   ; ¿sin empezar?
	call z,letrero_en_el_centro		;8117   ; HL, nueve letras
prepara_el_piso:
	call borra_lo_del_piso		;811a   ; bichos, balsas y salto, a cero
	ld a,001h		;811d   ; empieza en 1
	ld (0dc2eh),a		;811f   ; lo que falta para mover al primer bicho, o los carambanos
	ld (0dc2fh),a		;8122   ; lo que falta para mover al segundo
	ld (0dc30h),a		;8125   ; lo que falta para mover al tercero
	ld (0dc3ch),a		;8128   ; lo que falta para mover al hombre
	ld a,0f0h		;812b   ; empieza en 240
	ld (0dc0eh),a		;812d   ; no lo lee nadie
	xor a			;8130   ; a cero
	ld (0dc54h),a		;8131   ; 1, que no suenen los pasos
	ld a,010h		;8134   ; empieza en 16
	ld (0dc09h),a		;8136   ; debajo: 0, paso; lo demas, no
	ld hl,08f77h		;8139   ; marcador
	ld b,018h		;813c   ; 24 renglones
	ld de,03818h		;813e
otro_renglon_del_marcador:
	push bc			;8141
	ld bc,00008h		;8142
	call copia_un_renglon		;8145   ; HL, de donde; DE, a donde en la pantalla; y pasa al siguiente
	pop bc			;8148
	djnz otro_renglon_del_marcador		;8149
	ld hl,00bb8h		;814b   ; 3.000 de energia, que se ven como 30.000
	ld (0db96h),hl		;814e   ; la energia que le queda en este piso
	call borra_el_mapa		;8151
	ld hl,00000h		;8154
	call suma_puntos		;8157   ; HL, y los pinta
	call enciende_la_pantalla		;815a   ; y ahora si, se ve
	call toca_la_musica_del_piso		;815d
	jp juega_el_piso		;8160   ; monta el mapa y va al que toca
borra_el_mapa:
	ld hl,0c000h		;8163   ; el mapa, 72 por 78
	ld de,0c001h		;8166
	ld bc,01b51h		;8169
	xor a			;816c
	ld (0c000h),a		;816d
	ldir		;8170   ; 6993 bytes
	ret			;8172
borra_la_partida:
	ld hl,0db80h		;8173   ; los puntos
	ld de,0db81h		;8176   ; los puntos
	ld bc,0007fh		;8179
	xor a			;817c   ; a cero
	ld (0db90h),a		;817d   ; cuantos pisos ha pasado; los dos bits de abajo dicen cual de los cuatro
	ldir		;8180   ; 127 bytes
	ret			;8182
borra_lo_del_piso:
	ld hl,0dc00h		;8183
	ld de,0dc01h		;8186
	ld bc,008ffh		;8189
	xor a			;818c   ; a cero
	ld (0dc00h),a		;818d
	ldir		;8190   ; 2303 bytes
	ret			;8192
letrero_en_el_centro:		; HL, nueve letras
	push hl			;8193
	ld a,007h		;8194   ; las tres voces
	call calla		;8196   ; A, que voces
	ld hl,03800h		;8199   ; el dibujo del sprite 0
	ld bc,00300h		;819c
	ld a,000h		;819f
	call 00056h		;81a1   ; BIOS FILVRM - Fills VRAM with value
	pop hl			;81a4
	ld de,0396bh		;81a5
	ld bc,00009h		;81a8
	call 0005ch		;81ab   ; BIOS LDIRVM - Block transfers to VRAM from memory
	call quita_los_sprites		;81ae   ; ni hombre ni bichos
	call enciende_la_pantalla		;81b1   ; y ahora si, se ve
	ld b,005h		;81b4
espera_larga:
	ld hl,00000h		;81b6
espera_un_poco:
	dec hl			;81b9   ; hasta cero
	ld a,l			;81ba
	or h			;81bb
	jr nz,espera_un_poco		;81bc
	djnz espera_larga		;81be
	ret			;81c0
letrero_del_piso:		; "FLOOR" y su numero
	ld a,(0db90h)		;81c1   ; cuantos pisos ha pasado; los dos bits de abajo dicen cual de los cuatro
	and 003h		;81c4   ; cual de los cuatro
	add a,09fh		;81c6   ; de numero a cifra
	ld hl,0dba5h		;81c8   ; la cifra del piso en ese letrero
	ld (hl),a			;81cb   ; la cifra del piso en ese letrero
	ld hl,0db9eh		;81cc   ; el letrero de listo
	call letrero_en_el_centro		;81cf   ; HL, nueve letras
	ret			;81d2
copia_un_renglon:		; HL, de donde; DE, a donde en la pantalla; y pasa al siguiente
	push de			;81d3
	push bc			;81d4
	push hl			;81d5
	call 0005ch		;81d6   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop hl			;81d9
	pop bc			;81da
	add hl,bc			;81db   ; los ocho siguientes
	pop de			;81dc
	push hl			;81dd
	ld hl,00020h		;81de   ; y un renglon mas abajo
	ex de,hl			;81e1
	add hl,de			;81e2
	ex de,hl			;81e3
	pop hl			;81e4
	ret			;81e5
portada:
	ld a,0ffh		;81e6   ; si
	ld (0db84h),a		;81e8   ; FFh, se acabo la partida
	ld hl,03800h		;81eb   ; el dibujo del sprite 0
	ld bc,00300h		;81ee
	xor a			;81f1
	call 00056h		;81f2   ; BIOS FILVRM - Fills VRAM with value
	ld de,08e57h		;81f5   ; rotulo MANES
	ld hl,03800h		;81f8   ; el dibujo del sprite 0
	ld b,040h		;81fb   ; 64 bytes: 8 renglones de 64 puntos
ocho_puntos_del_rotulo:
	push de			;81fd
	push bc			;81fe
	push hl			;81ff
	call pinta_ocho_ladrillos		;8200   ; A, los puntos
	ld bc,00008h		;8203
	pop hl			;8206
	add hl,bc			;8207
	pop bc			;8208
	pop de			;8209
	inc de			;820a
	djnz ocho_puntos_del_rotulo		;820b
	ld de,03a00h		;820d
	ld hl,08e97h		;8210   ; pantalla del titulo
	ld bc,000e0h		;8213
	call 0005ch		;8216   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,(0db80h)		;8219   ; los puntos
	ld de,03a53h		;821c
	call pinta_un_numero		;821f   ; Cinco cifras, sin ceros a la izquierda quitados
	ld hl,03a58h		;8222   ; el dibujo del sprite 18
	ld a,09eh		;8225
	call 0004dh		;8227   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,(0db82h)		;822a   ; el record
	ld de,03a93h		;822d
	call pinta_un_numero		;8230   ; Cinco cifras, sin ceros a la izquierda quitados
	ld hl,03a98h		;8233   ; el dibujo del sprite 20
	ld a,09eh		;8236
	call 0004dh		;8238   ; BIOS WRTVRM - Writes data in VRAM
	call enciende_la_pantalla		;823b   ; y ahora si, se ve
	ld hl,00000h		;823e
	ld (0db80h),hl		;8241   ; los puntos
	call toca_la_musica_del_titulo		;8244
espera_el_boton:
	call mira_el_boton		;8247   ; El espacio o el del mando: A, si esta apretado
	and a			;824a
	jr z,espera_el_boton		;824b
	xor a			;824d   ; a cero
	ld (0db84h),a		;824e   ; FFh, se acabo la partida
	ld a,007h		;8251   ; las tres voces
	call calla		;8253   ; A, que voces
	ld bc,0000dh		;8256
	ld de,0db9eh		;8259   ; el letrero de listo
	ld hl,09040h		;825c   ; letrero FLOOR
	ldir		;825f   ; 13 bytes
	ret			;8261
pinta_ocho_ladrillos:		; A, los puntos
	ld a,(de)			;8262
	ld b,008h		;8263
otro_ladrillo:
	push hl			;8265
	push bc			;8266
	call ladrillo_o_hueco		;8267
	pop bc			;826a
	pop hl			;826b
	inc hl			;826c
	djnz otro_ladrillo		;826d   ; ocho puntos
	ret			;826f
ladrillo_o_hueco:
	rlca			;8270   ; los bits altos, abajo
	jr c,ladrillo		;8271
	push af			;8273
	xor a			;8274
	call 0004dh		;8275   ; BIOS WRTVRM - Writes data in VRAM
	pop af			;8278
	ret			;8279
ladrillo:
	push af			;827a
	ld a,0c9h		;827b
	call 0004dh		;827d   ; BIOS WRTVRM - Writes data in VRAM
	pop af			;8280
	ret			;8281
toca_la_musica_del_titulo:
	ld hl,0be16h		;8282
	ld de,0be25h		;8285
	ld bc,0beaeh		;8288
	ld (0dc60h),hl		;828b   ; donde va la musica: voz A
	ld (0dc80h),de		;828e   ; donde va la musica: voz B
	ld (0dca0h),bc		;8292   ; donde va la musica: voz C
	ld hl,0dc60h		;8296   ; donde va la musica: voz A
	ld de,0dc80h		;8299   ; donde va la musica: voz B
	ld bc,0dca0h		;829c   ; donde va la musica: voz C
	ld a,007h		;829f   ; las tres voces
	call toca		;82a1   ; HL, DE y BC, las voces; A, cuales, un bit cada una
	ret			;82a4
toca_la_musica_del_piso:
	ld a,006h		;82a5   ; las voces B y C
	call calla		;82a7   ; A, que voces
	ld a,(0db90h)		;82aa   ; cuantos pisos ha pasado; los dos bits de abajo dicen cual de los cuatro
	and 003h		;82ad   ; cual de los cuatro
	and a			;82af
	jr z,musica_1		;82b0
	dec a			;82b2
	jr z,musica_2		;82b3
	dec a			;82b5
	jr z,musica_3		;82b6
	dec a			;82b8
	jr z,musica_4		;82b9
	ret			;82bb
musica_1:
	ld de,0bf05h		;82bc
	ld bc,0bf32h		;82bf
	jr dos_voces		;82c2
musica_2:
	ld de,0bce0h		;82c4
	ld bc,0bd2bh		;82c7
	jr dos_voces		;82ca
musica_3:
	ld de,0bd74h		;82cc
	ld bc,0bd9dh		;82cf
	jr dos_voces		;82d2
musica_4:
	ld de,0bda8h		;82d4
	ld bc,0bde4h		;82d7
	jr dos_voces		;82da
dos_voces:
	ld (0dc80h),de		;82dc   ; donde va la musica: voz B
	ld (0dca0h),bc		;82e0   ; donde va la musica: voz C
	ld de,0dc80h		;82e4   ; donde va la musica: voz B
	ld bc,0dca0h		;82e7   ; donde va la musica: voz C
	ld a,006h		;82ea   ; las voces B y C
	call toca		;82ec   ; HL, DE y BC, las voces; A, cuales, un bit cada una
	ret			;82ef

; ----------------------------------------------------------------------
; DATOS resto_suelto_1: LD A,4; LD D,A; RET. No se llega nunca
;   0x82f0..0x82f5  (5 bytes)
DATA_resto_suelto_1:
	defb 03eh,004h,082h,057h,0c9h	; 82f0

; ======================================================================
; CODIGO 0x82f5..0x8aa1  (1964 bytes)
; ======================================================================


musica_y_espera:		; Hasta que acaba
	ld a,007h		;82f5   ; las tres voces
	call calla		;82f7   ; A, que voces
	ld hl,0bf95h		;82fa
	ld de,0bfa4h		;82fd
	ld (0dc60h),hl		;8300   ; donde va la musica: voz A
	ld (0dc80h),de		;8303   ; donde va la musica: voz B
	ld hl,0dc60h		;8307   ; donde va la musica: voz A
	ld de,0dc80h		;830a   ; donde va la musica: voz B
	ld a,003h		;830d   ; las voces A y B
	call toca		;830f   ; HL, DE y BC, las voces; A, cuales, un bit cada una
espera_a_la_musica:
	call que_voces_suenan		;8312
	bit 1,a		;8315
	jr nz,espera_a_la_musica		;8317
	ret			;8319
carga_los_caracteres:		; En los tres tercios, con sus colores
	ld b,003h		;831a
	ld de,00000h		;831c
otro_tercio:
	push bc			;831f
	ld hl,0b1b3h		;8320
	ld bc,00800h		;8323   ; un tercio de la pantalla
	push de			;8326
	call 0005ch		;8327   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop hl			;832a
	ld de,00800h		;832b
	add hl,de			;832e   ; el tercio siguiente
	ex de,hl			;832f
	pop bc			;8330
	djnz otro_tercio		;8331
	ld b,003h		;8333
	ld de,02000h		;8335
otro_tercio_de_colores:
	push bc			;8338
	ld hl,0b803h		;8339
	ld bc,00640h		;833c
	push de			;833f
	push de			;8340
	call 0005ch		;8341   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop hl			;8344
	ld de,004a0h		;8345   ; a partir del caracter 94h: las letras
	add hl,de			;8348
	ld de,0bcaah		;8349
	ld b,038h		;834c
color_de_las_letras:
	push bc			;834e
	push de			;834f
	push hl			;8350
	ld a,(de)			;8351   ; un color para todo el caracter
	ld bc,00008h		;8352
	call 00056h		;8355   ; BIOS FILVRM - Fills VRAM with value
	ld de,00008h		;8358
	pop hl			;835b
	add hl,de			;835c   ; al siguiente
	pop de			;835d
	inc de			;835e
	pop bc			;835f
	djnz color_de_las_letras		;8360
	pop hl			;8362
	ld de,00800h		;8363
	add hl,de			;8366
	ex de,hl			;8367
	pop bc			;8368
	djnz otro_tercio_de_colores		;8369
	ret			;836b

; ----------------------------------------------------------------------
; ===== EL HOMBRE =====
; ----------------------------------------------------------------------
pinta_al_hombre:		; y centra la pantalla en el
	ld a,(0db98h)		;836c   ; la columna del hombre en el mapa, de 0 a 71
	sub 00bh		;836f   ; once columnas a su izquierda
	ld (0dc02h),a		;8371   ; la columna del mapa donde empieza la pantalla
	ld a,(0db98h)		;8374   ; la columna del hombre en el mapa, de 0 a 71
	cp 00bh		;8377
	jr nc,tope_de_la_derecha		;8379
	xor a			;837b   ; a cero
	ld (0dc02h),a		;837c   ; la columna del mapa donde empieza la pantalla
	jr y_la_fila		;837f
tope_de_la_derecha:
	cp 03ch		;8381
	jr c,y_la_fila		;8383
	ld a,030h		;8385   ; empieza en 48
	ld (0dc02h),a		;8387   ; la columna del mapa donde empieza la pantalla
y_la_fila:
	ld a,(0db99h)		;838a   ; la fila del hombre en el mapa, de 0 a 77
	sub 00bh		;838d   ; once filas por encima
	ld (0dc03h),a		;838f   ; la fila del mapa donde empieza la pantalla
	ld a,(0db99h)		;8392   ; la fila del hombre en el mapa, de 0 a 77
	cp 00bh		;8395
	jr nc,tope_de_abajo		;8397
	xor a			;8399   ; a cero
	ld (0dc03h),a		;839a   ; la fila del mapa donde empieza la pantalla
	jr pon_los_sprites		;839d   ; Dos de 16 x 16, uno encima del otro: el blanco y el rojo
tope_de_abajo:
	cp 042h		;839f
	jr c,pon_los_sprites		;83a1   ; Dos de 16 x 16, uno encima del otro: el blanco y el rojo
	ld a,036h		;83a3   ; empieza en 54
	ld (0dc03h),a		;83a5   ; la fila del mapa donde empieza la pantalla
pon_los_sprites:		; Dos de 16 x 16, uno encima del otro: el blanco y el rojo
	ld a,(0dc02h)		;83a8   ; la columna del mapa donde empieza la pantalla
	ld b,a			;83ab
	ld a,(0db98h)		;83ac   ; la columna del hombre en el mapa, de 0 a 71
	sub b			;83af
	sla a		;83b0   ; por ocho: de caracteres a puntos
	sla a		;83b2
	sla a		;83b4
	push af			;83b6
	ld hl,03b01h		;83b7   ; el dibujo del sprite 24
	push hl			;83ba
	call 0004dh		;83bb   ; BIOS WRTVRM - Writes data in VRAM
	pop hl			;83be
	pop af			;83bf
	ld de,00008h		;83c0
	add hl,de			;83c3
	call 0004dh		;83c4   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(0dc03h)		;83c7   ; la fila del mapa donde empieza la pantalla
	ld b,a			;83ca
	ld a,(0db99h)		;83cb   ; la fila del hombre en el mapa, de 0 a 77
	sub b			;83ce
	sla a		;83cf   ; por ocho: de caracteres a puntos
	sla a		;83d1
	sla a		;83d3
	push af			;83d5
	ld hl,03b00h		;83d6   ; el dibujo del sprite 24
	push hl			;83d9
	call 0004dh		;83da   ; BIOS WRTVRM - Writes data in VRAM
	pop hl			;83dd
	pop af			;83de
	ld de,00008h		;83df
	add hl,de			;83e2
	call 0004dh		;83e3   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(0dc0bh)		;83e6   ; su postura: 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4 y 5 golpea, 7 muere
	cp 007h		;83e9   ; ¿muriendo?
	jr z,dibujos_de_siempre		;83eb
	ld a,(0db90h)		;83ed   ; cuantos pisos ha pasado; los dos bits de abajo dicen cual de los cuatro
	bit 0,a		;83f0
	jr nz,dibujos_del_agua_y_la_lava		;83f2
	ld a,(0dcebh)		;83f4   ; que dibujos lleva el hombre: segun el piso; 50, quieto en el hielo
	cp 032h		;83f7   ; ¿quieto en el hielo?
	jr z,dibujo_resbalando		;83f9
dibujos_de_siempre:
	ld a,(0dc0bh)		;83fb   ; su postura: 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4 y 5 golpea, 7 muere
	and a			;83fe   ; ¿hacia arriba?
	jr z,dibujo_por_su_postura		;83ff
	dec a			;8401
dibujo_por_su_postura:
	sla a		;8402
	push af			;8404
	ld a,(0dc0ch)		;8405   ; cual de los dos pasos
	pop bc			;8408
	add a,b			;8409
	sla a		;840a   ; por ocho: de caracteres a puntos
	sla a		;840c
	sla a		;840e
	jr apunta_el_dibujo		;8410
dibujos_del_agua_y_la_lava:
	ld a,(0dce2h)		;8412   ; lo que le queda de salto
	and a			;8415   ; ¿esta saltando?
	jr nz,dibujo_del_salto		;8416
	ld a,(0dc0bh)		;8418   ; su postura: 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4 y 5 golpea, 7 muere
	ld b,a			;841b
	sla b		;841c
	ld a,(0dc0ch)		;841e   ; cual de los dos pasos
	add a,b			;8421
	sla a		;8422   ; por ocho: de caracteres a puntos
	sla a		;8424
	sla a		;8426
	ld b,070h		;8428
	add a,b			;842a
apunta_el_dibujo:
	ld hl,03b02h		;842b   ; el dibujo del sprite 24
	push af			;842e
	push hl			;842f
	call 0004dh		;8430   ; BIOS WRTVRM - Writes data in VRAM
	pop hl			;8433
	ld de,00008h		;8434
	add hl,de			;8437
	pop af			;8438
	add a,004h		;8439
	call 0004dh		;843b   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,03b03h		;843e   ; el dibujo del sprite 24
	ld a,008h		;8441
	push hl			;8443
	call 0004dh		;8444   ; BIOS WRTVRM - Writes data in VRAM
	pop hl			;8447
	ld a,00fh		;8448
	ld de,00008h		;844a
	add hl,de			;844d
	jp 0004dh		;844e   ; BIOS WRTVRM - Writes data in VRAM
dibujo_del_salto:
	ld a,(0dc0bh)		;8451   ; su postura: 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4 y 5 golpea, 7 muere
	ld b,0d8h		;8454
	sla a		;8456   ; por ocho: de caracteres a puntos
	sla a		;8458
	sla a		;845a
	add a,b			;845c
	jr apunta_el_dibujo		;845d
dibujo_resbalando:
	ld b,050h		;845f
	ld a,(0dc0bh)		;8461   ; su postura: 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4 y 5 golpea, 7 muere
	dec a			;8464
	dec a			;8465
	sla a		;8466   ; por ocho: de caracteres a puntos
	sla a		;8468
	sla a		;846a
	add a,b			;846c
	jr apunta_el_dibujo		;846d
pinta_a_un_perseguidor:		; A, cual
	cp 000h		;846f
	jr z,el_primero		;8471   ; el primero
	cp 001h		;8473
	jr z,el_segundo		;8475
	cp 002h		;8477
	jr z,el_tercero		;8479
el_tercero:
	ld ix,0dc20h		;847b   ; el tercer bicho: columna, fila, hacia donde, si esta, su paso
	ld hl,03b50h		;847f   ; el dibujo del sprite 26
	jr si_se_ve_en_la_pantalla		;8482
el_segundo:
	ld ix,0dc18h		;8484   ; el segundo bicho: columna, fila, hacia donde, si esta, su paso
	ld hl,03b60h		;8488   ; el dibujo del sprite 27
	jr si_se_ve_en_la_pantalla		;848b
el_primero:
	ld ix,0dc10h		;848d   ; el primer bicho: columna, fila, hacia donde, si esta, su paso
	ld hl,03b40h		;8491   ; el dibujo del sprite 26
si_se_ve_en_la_pantalla:
	ld d,0b8h		;8494
	ld a,(ix+004h)		;8496   ; el bicho: su paso
	inc a			;8499
	and 003h		;849a
	ld (ix+004h),a		;849c   ; el bicho: su paso
	ld a,(ix+000h)		;849f   ; el bicho: su columna
	inc a			;84a2
	ld b,a			;84a3
	ld a,(0dc02h)		;84a4   ; la columna del mapa donde empieza la pantalla
	cp b			;84a7
	jr nc,fuera_de_la_vista		;84a8
	add a,017h		;84aa   ; 23 columnas
	cp b			;84ac
	jp c,fuera_de_la_vista		;84ad
	ld a,(ix+001h)		;84b0   ; el bicho: su fila
	inc a			;84b3
	ld b,a			;84b4
	ld a,(0dc03h)		;84b5   ; la fila del mapa donde empieza la pantalla
	cp b			;84b8
	jp nc,fuera_de_la_vista		;84b9
	add a,017h		;84bc
	cp b			;84be
	jp c,fuera_de_la_vista		;84bf
	ld a,(0dc03h)		;84c2   ; la fila del mapa donde empieza la pantalla
	ld b,a			;84c5
	ld a,(ix+001h)		;84c6   ; el bicho: su fila
	sub b			;84c9
	sla a		;84ca   ; por ocho: de caracteres a puntos
	sla a		;84cc
	sla a		;84ce
	call 0004dh		;84d0   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;84d3
	ld a,(0dc02h)		;84d4   ; la columna del mapa donde empieza la pantalla
	ld b,a			;84d7
	ld a,(ix+000h)		;84d8   ; el bicho: su columna
	sub b			;84db
	sla a		;84dc   ; por ocho: de caracteres a puntos
	sla a		;84de
	sla a		;84e0
	call 0004dh		;84e2   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;84e5
	ld a,(ix+002h)		;84e6   ; el bicho: hacia donde va
	and a			;84e9
	ld b,a			;84ea
	sla b		;84eb
	ld a,(ix+004h)		;84ed   ; el bicho: su paso
	sra a		;84f0   ; entre 2
	add a,b			;84f2
	sla a		;84f3
	sla a		;84f5
	add a,d			;84f7
	call 0004dh		;84f8   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;84fb
	ld a,(ix+005h)		;84fc   ; el bicho:
	ld a,00eh		;84ff
	call 0004dh		;8501   ; BIOS WRTVRM - Writes data in VRAM
	ret			;8504
fuera_de_la_vista:
	ld a,0d1h		;8505   ; fuera de la pantalla
	call 0004dh		;8507   ; BIOS WRTVRM - Writes data in VRAM
	ret			;850a
mira_la_palanca:		; HL, donde esta en el mapa
	call energia_y_salida		;850b
	ld a,(0dc41h)		;850e   ; FFh, acaba de golpear una piedra
	inc a			;8511
	call z,energia_y_salida		;8512
	push hl			;8515
	ld a,(hl)			;8516
	ld a,(0dc06h)		;8517   ; 1, tiene donde pisar
	and a			;851a   ; ¿pisa algo?
	jr nz,anda_segun_la_palanca		;851b
	ld a,(0db90h)		;851d   ; cuantos pisos ha pasado; los dos bits de abajo dicen cual de los cuatro
	and 003h		;8520   ; cual de los cuatro
	cp 003h		;8522
	jr z,anda_segun_la_palanca		;8524
	cp 001h		;8526
	jr z,anda_segun_la_palanca		;8528
	pop hl			;852a
	jp cae		;852b   ; Sin nada debajo
anda_segun_la_palanca:
	call mira_las_palancas		;852e   ; Los cursores o el mando
	and a			;8531
	jr nz,cambia_de_paso		;8532
	pop hl			;8534
	ld a,003h		;8535   ; la fila 3 del teclado
	call 00141h		;8537   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | la fila 3 del teclado: con la E apretada, muere
	cpl			;853a   ; las que no estan apretadas, a cero
	cp 004h		;853b
	ret nz			;853d
	ld a,001h		;853e   ; muere
	ld (0dc2ah),a		;8540   ; como va el piso: 0, sigue; 1, muere; FFh, ha llegado
	ret			;8543
cambia_de_paso:
	push af			;8544
	ld a,(0dc0ch)		;8545   ; cual de los dos pasos
	inc a			;8548
	and 001h		;8549
	ld (0dc0ch),a		;854b   ; cual de los dos pasos
	pop af			;854e
	cp 001h		;854f   ; arriba
	pop hl			;8551
	jp z,mira_arriba		;8552
	cp 003h		;8555   ; derecha
	jp z,mira_a_la_derecha		;8557
	cp 005h		;855a   ; abajo
	jp z,mira_abajo		;855c
	cp 007h		;855f   ; izquierda
	ret nz			;8561
	call a_la_izquierda		;8562
	and a			;8565
	ret z			;8566
	jp si_no_puede		;8567   ; Prueba a seguir hacia donde miraba
a_la_izquierda:
	ld a,(0dc08h)		;856a   ; a la izquierda: 0, paso; 1, piedra que se rompe; FFh, muro
	and a			;856d   ; ¿libre a la izquierda?
	jr z,anda_a_la_izquierda		;856e
	dec a			;8570
	ret nz			;8571   ; un muro
	call mira_el_boton		;8572   ; y el boton?
	and a			;8575
	ret z			;8576
	ld a,(0db99h)		;8577   ; la fila del hombre en el mapa, de 0 a 77
	ld b,a			;857a
	ld a,(0db98h)		;857b   ; la columna del hombre en el mapa, de 0 a 71
	dec a			;857e
	ld c,a			;857f
	call rompe_la_piedra		;8580   ; B y C, la fila y la columna
	ld a,004h		;8583   ; golpeando a la izquierda
	ld (0dc0bh),a		;8585   ; su postura: 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4 y 5 golpea, 7 muere
	xor a			;8588
	ret			;8589
anda_a_la_izquierda:
	ld a,(0db98h)		;858a   ; la columna del hombre en el mapa, de 0 a 71
	cp 001h		;858d   ; ¿en el borde izquierdo?
	jr nc,una_columna_menos		;858f
	ret			;8591
una_columna_menos:
	dec a			;8592
	ld (0db98h),a		;8593   ; la columna del hombre en el mapa, de 0 a 71
	ld a,(0dc41h)		;8596   ; FFh, acaba de golpear una piedra
	inc a			;8599
	jr z,acaba_de_golpear_a_la_izquierda		;859a
	ld a,002h		;859c   ; a la izquierda
	ld (0dc0bh),a		;859e   ; su postura: 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4 y 5 golpea, 7 muere
	call suena_andar		;85a1   ; los pasos
	xor a			;85a4
	ret			;85a5
acaba_de_golpear_a_la_izquierda:
	ld a,004h		;85a6   ; golpeando a la izquierda
	ld (0dc0bh),a		;85a8   ; su postura: 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4 y 5 golpea, 7 muere
	call suena_andar		;85ab   ; los pasos
	xor a			;85ae   ; a cero
	ld (0dc41h),a		;85af   ; FFh, acaba de golpear una piedra
	ret			;85b2
mira_a_la_derecha:
	call a_la_derecha		;85b3
	and a			;85b6
	ret z			;85b7
	jp si_no_puede		;85b8   ; Prueba a seguir hacia donde miraba
a_la_derecha:
	ld a,(0dc07h)		;85bb   ; a la derecha: 0, paso; 1, piedra que se rompe; FFh, muro
	and a			;85be   ; ¿libre a la derecha?
	jr z,anda_a_la_derecha		;85bf
	dec a			;85c1
	ret nz			;85c2   ; un muro
	call mira_el_boton		;85c3   ; y el boton?
	and a			;85c6
	ret z			;85c7
	ld a,(0db99h)		;85c8   ; la fila del hombre en el mapa, de 0 a 77
	ld b,a			;85cb
	ld a,(0db98h)		;85cc   ; la columna del hombre en el mapa, de 0 a 71
	inc a			;85cf
	inc a			;85d0
	ld c,a			;85d1
	call rompe_la_piedra		;85d2   ; B y C, la fila y la columna
	ld a,005h		;85d5   ; golpeando a la derecha
	ld (0dc0bh),a		;85d7   ; su postura: 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4 y 5 golpea, 7 muere
	xor a			;85da
	ret			;85db
anda_a_la_derecha:
	ld a,(0db98h)		;85dc   ; la columna del hombre en el mapa, de 0 a 71
	cp 046h		;85df   ; ¿cerca del derecho?
	jr c,una_columna_mas		;85e1
	ld a,0ffh		;85e3
	ret			;85e5
una_columna_mas:
	inc a			;85e6
	ld (0db98h),a		;85e7   ; la columna del hombre en el mapa, de 0 a 71
	ld a,(0dc41h)		;85ea   ; FFh, acaba de golpear una piedra
	inc a			;85ed
	jr z,acaba_de_golpear_a_la_derecha		;85ee
	ld a,003h		;85f0   ; a la derecha
	ld (0dc0bh),a		;85f2   ; su postura: 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4 y 5 golpea, 7 muere
	call suena_andar		;85f5   ; los pasos
	xor a			;85f8
	ret			;85f9
acaba_de_golpear_a_la_derecha:
	ld a,005h		;85fa   ; golpeando a la derecha
	ld (0dc0bh),a		;85fc   ; su postura: 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4 y 5 golpea, 7 muere
	call suena_andar		;85ff   ; los pasos
	xor a			;8602   ; a cero
	ld (0dc41h),a		;8603   ; FFh, acaba de golpear una piedra
	ret			;8606
mira_arriba:
	call hacia_arriba		;8607
	and a			;860a
	ret z			;860b
	jp si_no_puede		;860c   ; Prueba a seguir hacia donde miraba
hacia_arriba:
	ld a,(0dc0ah)		;860f   ; encima: 0, paso; lo demas, no
	and a			;8612   ; ¿libre encima?
	jr z,una_fila_menos		;8613
	jp que_hay_ahi		;8615
una_fila_menos:
	ld a,(0db99h)		;8618   ; la fila del hombre en el mapa, de 0 a 77
	cp 001h		;861b   ; ¿arriba del todo?
	ret z			;861d
	dec a			;861e
	ld (0db99h),a		;861f   ; la fila del hombre en el mapa, de 0 a 77
	xor a			;8622   ; a cero
	ld (0dc0bh),a		;8623   ; su postura: 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4 y 5 golpea, 7 muere
	call suena_la_escalera		;8626   ; los pasos en la escalera
	xor a			;8629
	ret			;862a
mira_abajo:
	ld a,(0db99h)		;862b   ; la fila del hombre en el mapa, de 0 a 77
	cp 04bh		;862e   ; ¿cerca del fondo?
	jr nc,una_fila_menos		;8630
	call hacia_abajo		;8632
	and a			;8635
	ret z			;8636
	jp si_no_puede		;8637   ; Prueba a seguir hacia donde miraba
hacia_abajo:
	ld a,(0dc09h)		;863a   ; debajo: 0, paso; lo demas, no
	and a			;863d   ; ¿libre debajo?
	jr z,cae		;863e   ; Sin nada debajo
	ld de,00048h		;8640   ; 72 columnas: una fila del mapa
	add hl,de			;8643
	add hl,de			;8644
	jr que_hay_ahi		;8645
cae:		; Sin nada debajo
	ld a,(0db99h)		;8647   ; la fila del hombre en el mapa, de 0 a 77
	cp 04ch		;864a   ; ¿casi en el fondo?
	jr c,una_fila_mas		;864c
	ld a,0ffh		;864e
	ret			;8650
una_fila_mas:
	inc a			;8651
	ld (0db99h),a		;8652   ; la fila del hombre en el mapa, de 0 a 77
	ld a,001h		;8655   ; bajando
	ld (0dc0bh),a		;8657   ; su postura: 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4 y 5 golpea, 7 muere
	call suena_la_escalera		;865a   ; los pasos en la escalera
	xor a			;865d
	ret			;865e
si_no_puede:		; Prueba a seguir hacia donde miraba
	ld a,(0dc0bh)		;865f   ; su postura: 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4 y 5 golpea, 7 muere
	and a			;8662   ; ¿hacia arriba?
	jr nz,prueba_abajo		;8663
	call hacia_arriba		;8665
	and a			;8668
	ret z			;8669
	jr no_se_mueve		;866a
prueba_abajo:
	dec a			;866c   ; miraba hacia abajo?
	jr nz,prueba_a_la_izquierda		;866d
	call hacia_abajo		;866f
	and a			;8672
	ret z			;8673
	jr no_se_mueve		;8674
prueba_a_la_izquierda:
	dec a			;8676   ; a la izquierda?
	jr nz,prueba_a_la_derecha		;8677
	call a_la_izquierda		;8679
	and a			;867c
	ret z			;867d
	jr no_se_mueve		;867e
prueba_a_la_derecha:
	dec a			;8680   ; a la derecha?
	jr nz,no_se_mueve		;8681
	call a_la_derecha		;8683
	and a			;8686
	ret z			;8687
no_se_mueve:
	ret			;8688
mira_el_boton:		; El espacio o el del mando: A, si esta apretado
	xor a			;8689
	call 000d8h		;868a   ; BIOS GTTRIG - Returns current trigger status
	push af			;868d
	ld a,001h		;868e   ; el boton de la palanca 1
	call 000d8h		;8690   ; BIOS GTTRIG - Returns current trigger status
	pop bc			;8693
	or b			;8694
	ret			;8695
rompe_la_piedra:		; B y C, la fila y la columna
	ld a,0ffh		;8696   ; si
	ld (0dc41h),a		;8698   ; FFh, acaba de golpear una piedra
	ld hl,0c000h		;869b   ; el mapa, 72 por 78
	ld de,00048h		;869e   ; 72 columnas: una fila del mapa
otra_fila:
	add hl,de			;86a1
	djnz otra_fila		;86a2
	add hl,bc			;86a4
	call rompe_las_cuatro_esquinas		;86a5
	ret			;86a8
que_hay_ahi:
	ld a,(hl)			;86a9
	ret			;86aa
rompe_las_cuatro_esquinas:
	push bc			;86ab
	push hl			;86ac
	ld a,(0db99h)		;86ad   ; la fila del hombre en el mapa, de 0 a 77
	ld c,a			;86b0
	call rompe_un_caracter		;86b1   ; las dos de arriba
	ld de,00048h		;86b4   ; 72 columnas: una fila del mapa
	add hl,de			;86b7
	ld a,(0db99h)		;86b8   ; la fila del hombre en el mapa, de 0 a 77
	ld c,a			;86bb
	inc c			;86bc
	call rompe_un_caracter		;86bd   ; y las dos de abajo
	pop hl			;86c0
	pop bc			;86c1
	ret			;86c2
rompe_un_caracter:		; Le pone encima otro, de suelo
	ld a,(hl)			;86c3
	cp 043h		;86c4   ; no era piedra
	ret c			;86c6
	ld d,009h		;86c7   ; el primero de los cuatro de suelo
	ld a,(0db98h)		;86c9   ; la columna del hombre en el mapa, de 0 a 71
	ld e,000h		;86cc
	rra			;86ce   ; entre 2
	rl e		;86cf
	rr c		;86d1
	rl e		;86d3
	ld a,d			;86d5
	add a,e			;86d6
	ld (hl),a			;86d7
	ret			;86d8

; ----------------------------------------------------------------------
; ===== LOS SONIDOS =====
; ----------------------------------------------------------------------
suena_andar:
	ld a,(0dc54h)		;86d9   ; 1, que no suenen los pasos
	and a			;86dc   ; ¿sin pasos?
	ret nz			;86dd
	call guarda_la_envolvente		;86de   ; La de la musica
	ld a,001h		;86e1   ; la voz A
	call calla		;86e3   ; A, que voces
	ld a,001h		;86e6
	ld hl,0bf54h		;86e8
	ld (0dc60h),hl		;86eb   ; donde va la musica: voz A
	ld hl,0dc60h		;86ee   ; donde va la musica: voz A
	call toca		;86f1   ; HL, DE y BC, las voces; A, cuales, un bit cada una
	call recupera_la_envolvente		;86f4   ; la de la musica, como estaba
	ret			;86f7
suena_la_escalera:
	ld a,(0dc54h)		;86f8   ; 1, que no suenen los pasos
	and a			;86fb   ; ¿sin pasos?
	ret nz			;86fc
	call guarda_la_envolvente		;86fd   ; La de la musica
	ld a,001h		;8700   ; la voz A
	call calla		;8702   ; A, que voces
	ld a,(0dc06h)		;8705   ; 1, tiene donde pisar
	and a			;8708   ; ¿pisa algo?
	jr z,suena_caer		;8709
	ld a,001h		;870b
	ld hl,0bf59h		;870d
	ld (0dc60h),hl		;8710   ; donde va la musica: voz A
	ld hl,0dc60h		;8713   ; donde va la musica: voz A
	call toca		;8716   ; HL, DE y BC, las voces; A, cuales, un bit cada una
	call recupera_la_envolvente		;8719   ; la de la musica, como estaba
	ret			;871c
suena_el_resbalon:
	call guarda_la_envolvente		;871d   ; La de la musica
	ld a,001h		;8720   ; la voz A
	call calla		;8722   ; A, que voces
	ld a,(0dc06h)		;8725   ; 1, tiene donde pisar
	and a			;8728   ; ¿pisa algo?
	jr z,suena_caer		;8729
	ld a,001h		;872b
	ld hl,0bfedh		;872d
	ld (0dc60h),hl		;8730   ; donde va la musica: voz A
	ld hl,0dc60h		;8733   ; donde va la musica: voz A
	call toca		;8736   ; HL, DE y BC, las voces; A, cuales, un bit cada una
	call recupera_la_envolvente		;8739   ; la de la musica, como estaba
	ret			;873c
suena_el_salto:
	call guarda_la_envolvente		;873d   ; La de la musica
	ld a,001h		;8740   ; la voz A
	call calla		;8742   ; A, que voces
	ld a,001h		;8745
	ld hl,0bfc1h		;8747
	ld (0dc60h),hl		;874a   ; donde va la musica: voz A
	ld hl,0dc60h		;874d   ; donde va la musica: voz A
	call toca		;8750   ; HL, DE y BC, las voces; A, cuales, un bit cada una
	call recupera_la_envolvente		;8753   ; la de la musica, como estaba
	ret			;8756
suena_caer:
	ld a,001h		;8757
	ld hl,0bf63h		;8759
	ld (0dc60h),hl		;875c   ; donde va la musica: voz A
	ld hl,0dc60h		;875f   ; donde va la musica: voz A
	call toca		;8762   ; HL, DE y BC, las voces; A, cuales, un bit cada una
	call recupera_la_envolvente		;8765   ; la de la musica, como estaba
	ret			;8768
guarda_la_envolvente:		; La de la musica
	ld a,00bh		;8769
	call 00096h		;876b   ; BIOS RDPSG - Reads value from PSG-register
	ld (0dc51h),a		;876e   ; el periodo de la envolvente, guardado: parte fina
	ld a,00ch		;8771
	call 00096h		;8773   ; BIOS RDPSG - Reads value from PSG-register
	ld (0dc52h),a		;8776   ; el periodo de la envolvente, guardado: parte gruesa
	ld a,00dh		;8779
	call 00096h		;877b   ; BIOS RDPSG - Reads value from PSG-register
	ld (0dc53h),a		;877e   ; la forma de la envolvente, guardada
	ret			;8781
recupera_la_envolvente:
	ld a,(0dc53h)		;8782   ; la forma de la envolvente, guardada
	ld e,a			;8785
	ld a,00dh		;8786   ; forma de la envolvente
	call 00093h		;8788   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0dc52h)		;878b   ; el periodo de la envolvente, guardado: parte gruesa
	ld e,a			;878e
	ld a,00ch		;878f   ; periodo de la envolvente
	call 00093h		;8791   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0dc51h)		;8794   ; el periodo de la envolvente, guardado: parte fina
	ld e,a			;8797
	ld a,00bh		;8798
	call 00093h		;879a   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;879d
energia_y_salida:
	ld hl,(0db96h)		;879e   ; la energia que le queda en este piso
	ld de,03959h		;87a1
	call pinta_un_numero		;87a4   ; Cinco cifras, sin ceros a la izquierda quitados
	call pinta_el_marcador		;87a7   ; Piso, vueltas y hombres
	ld a,(0db99h)		;87aa   ; la fila del hombre en el mapa, de 0 a 77
	cp 04bh		;87ad   ; abajo del todo
	jr c,gasta_energia		;87af
	ld a,(0db98h)		;87b1   ; la columna del hombre en el mapa, de 0 a 71
	cp 044h		;87b4   ; y a la derecha: ha llegado
	ret nz			;87b6
	ld a,0ffh		;87b7   ; ha llegado
	ld (0dc2ah),a		;87b9   ; como va el piso: 0, sigue; 1, muere; FFh, ha llegado
	ret			;87bc
gasta_energia:
	ld hl,(0db96h)		;87bd   ; la energia que le queda en este piso
	dec hl			;87c0
	ld (0db96h),hl		;87c1   ; la energia que le queda en este piso
	ld a,h			;87c4
	or l			;87c5
	and a			;87c6
	ret nz			;87c7
	ld a,001h		;87c8   ; muere
	ld (0dc2ah),a		;87ca   ; como va el piso: 0, sigue; 1, muere; FFh, ha llegado
	ret			;87cd
mira_las_palancas:		; Los cursores o el mando
	xor a			;87ce
	call 000d5h		;87cf   ; BIOS GTSTCK - Returns the joystick status
	push af			;87d2
	ld a,001h		;87d3
	call 000d5h		;87d5   ; BIOS GTSTCK - Returns the joystick status
	pop bc			;87d8
	or b			;87d9
	ret			;87da
prepara_el_sonido:		; Cuelga la interrupcion
	di			;87db
	call 00090h		;87dc   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement
	di			;87df
	xor a			;87e0
	ld hl,0e400h		;87e1   ; por donde va la voz A
	ld de,0e401h		;87e4   ; por donde va la voz A
	ld bc,00100h		;87e7
	ld (hl),a			;87ea   ; por donde va la voz A
	ldir		;87eb   ; 256 bytes
	ld ix,0fd9fh		;87ed   ; el gancho de la interrupcion
	ld de,interrupcion		;87f1
	ld (ix+000h),0c3h		;87f4   ; un JP
	ld (ix+001h),e		;87f8
	ld (ix+002h),d		;87fb
	ld a,007h		;87fe
	call 00096h		;8800   ; BIOS RDPSG - Reads value from PSG-register
	and 0c0h		;8803
	or 038h		;8805   ; sin ruido
	ld e,a			;8807
	ld a,007h		;8808
	call escribe_en_el_PSG		;880a   ; A, el registro; E, el valor. Guarda una copia
	ld e,000h		;880d
	ld a,008h		;880f
	call escribe_en_el_PSG		;8811   ; A, el registro; E, el valor. Guarda una copia
	inc a			;8814
	call escribe_en_el_PSG		;8815   ; A, el registro; E, el valor. Guarda una copia
	inc a			;8818
	call escribe_en_el_PSG		;8819   ; A, el registro; E, el valor. Guarda una copia
	ei			;881c
	ret			;881d
toca:		; HL, DE y BC, las voces; A, cuales, un bit cada una
	di			;881e
	push ix		;881f
	push bc			;8821
	push de			;8822
	push hl			;8823
	ld c,a			;8824
	ld a,(0e408h)		;8825   ; las voces que suenan, un bit cada una
	or c			;8828
	and 00fh		;8829
	ex af,af'			;882b   ; lo guarda en los de repuesto
	xor a			;882c
	ld (0e408h),a		;882d   ; las voces que suenan, un bit cada una
	ld a,c			;8830
	bit 3,a		;8831   ; ¿el ruido?
	jp nz,sin_ruido		;8833
	and 007h		;8836
	rla			;8838
	rla			;8839
	rla			;883a
abre_las_voces:
	ld e,a			;883b
	ld a,007h		;883c
	call 00096h		;883e   ; BIOS RDPSG - Reads value from PSG-register
	or e			;8841
	ld e,a			;8842
	ld a,007h		;8843   ; que voces suenan, y cual lleva ruido
	call 00093h		;8845   ; BIOS WRTPSG - Writes data to PSG-register
	ld b,004h		;8848
	ld iy,0e400h		;884a   ; por donde va la voz A
otra_voz:
	pop hl			;884e
	rr c		;884f
	call c,empieza_una_voz		;8851
	inc iy		;8854
	inc iy		;8856
	djnz otra_voz		;8858
	ex af,af'			;885a   ; y lo recupera
	ld (0e408h),a		;885b   ; las voces que suenan, un bit cada una
	ei			;885e
	ret			;885f
sin_ruido:
	ld a,038h		;8860
	jr abre_las_voces		;8862
empieza_una_voz:
	ld (iy+000h),l		;8864   ; por donde va
	ld (iy+001h),h		;8867
	ld a,004h		;886a
	sub b			;886c
	ld d,a			;886d
	cp 003h		;886e
	jp z,valores_de_principio		;8870
	sla a		;8873
	ld e,000h		;8875
	call 00093h		;8877   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;887a
	call 00093h		;887b   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,d			;887e
	add a,008h		;887f
	ld e,008h		;8881
	call 00093h		;8883   ; BIOS WRTPSG - Writes data to PSG-register
valores_de_principio:
	push hl			;8886
	pop ix		;8887
	ld de,00008h		;8889
	add hl,de			;888c
	ld (ix+002h),l		;888d   ; la pila de las repeticiones
	ld (ix+003h),h		;8890
	ld (ix+004h),001h		;8893   ; que suene ya
	ld (ix+007h),000h		;8897   ; sin subir ni bajar
	ld (ix+005h),03ch		;889b   ; lo que dura
	ld (ix+006h),000h		;889f   ; la forma de la envolvente
	ld a,c			;88a3
	bit 3,a		;88a4   ; ¿el ruido?
	ret nz			;88a6
	ld (ix+008h),001h		;88a7   ; en cuantas partes
	ret			;88ab
calla:		; A, que voces
	di			;88ac
	and 00fh		;88ad
	ld d,a			;88af
	cpl			;88b0   ; las que no estan apretadas, a cero
	ld hl,0e408h		;88b1   ; las voces que suenan, un bit cada una
	and (hl)			;88b4   ; las voces que suenan, un bit cada una
	ld (hl),a			;88b5   ; las voces que suenan, un bit cada una
	ld a,d			;88b6
	bit 3,a		;88b7   ; ¿el ruido?
	jr nz,calla_el_ruido		;88b9
	ld a,008h		;88bb
	ld e,000h		;88bd
	rr d		;88bf
	call c,escribe_en_el_PSG		;88c1   ; A, el registro; E, el valor. Guarda una copia
	inc a			;88c4
	rr d		;88c5
	call c,escribe_en_el_PSG		;88c7   ; A, el registro; E, el valor. Guarda una copia
	inc a			;88ca
	rr d		;88cb
	call c,escribe_en_el_PSG		;88cd   ; A, el registro; E, el valor. Guarda una copia
	ei			;88d0
	ret			;88d1
calla_el_ruido:
	ld a,007h		;88d2
	call lee_la_copia_del_PSG		;88d4
	or 038h		;88d7
	ld e,a			;88d9
	ld a,007h		;88da
	call escribe_en_el_PSG		;88dc   ; A, el registro; E, el valor. Guarda una copia
	ei			;88df
	ret			;88e0
que_voces_suenan:
	ld a,(0e408h)		;88e1   ; las voces que suenan, un bit cada una
	ret			;88e4
interrupcion:		; Las tres voces, una vez por cuadro
	di			;88e5
	push af			;88e6
	ld bc,00008h		;88e7
	ld d,001h		;88ea
	ld ix,(0e400h)		;88ec   ; por donde va la voz A
	call una_voz		;88f0
	ld bc,00209h		;88f3
	ld d,002h		;88f6
	ld ix,(0e402h)		;88f8   ; por donde va la voz B
	call una_voz		;88fc
	ld bc,0040ah		;88ff
	ld d,004h		;8902
	ld ix,(0e404h)		;8904   ; por donde va la voz C
	call una_voz		;8908
	pop af			;890b
	ei			;890c
	ret			;890d
una_voz:
	ld a,(0e408h)		;890e   ; las voces que suenan, un bit cada una
	and d			;8911
	ret z			;8912
	dec (ix+004h)		;8913   ; todavia dura
	ret nz			;8916
	inc (ix+004h)		;8917
siguiente_orden:
	ld l,(ix+000h)		;891a   ; por donde va
	ld h,(ix+001h)		;891d
	push hl			;8920
	pop iy		;8921
	ld a,(iy+000h)		;8923   ; el byte que toca de la musica
	cp 060h		;8926   ; una nota
	jp c,nota		;8928
	cp 070h		;892b   ; el volumen
	jp c,volumen		;892d
	cp 080h		;8930   ; la envolvente
	jp c,forma_de_la_envolvente		;8932
	jp z,silencio		;8935   ; 80h, silencio
	cp 082h		;8938   ; cuanto dura
	jp z,duracion		;893a
	cp 084h		;893d   ; 83h, sube o baja el tono
	jp c,transporte		;893f
	jp z,periodo_de_la_envolvente		;8942   ; 84h, el periodo de la envolvente
	cp 08ah		;8945   ; en cuantas partes
	jp z,en_cuantas_partes		;8947
	cp 08ch		;894a   ; 8Bh, empieza una repeticion
	jp c,empieza_repeticion		;894c
	jp z,acaba_repeticion		;894f   ; 8Ch, acaba
	jp se_acabo_la_voz		;8952
pasa_de_orden:
	inc iy		;8955
apunta_por_donde_va:
	push iy		;8957
	pop hl			;8959
	ld (ix+000h),l		;895a
	ld (ix+001h),h		;895d
	jp siguiente_orden		;8960
se_acabo_la_voz:
	ld a,c			;8963
	ld e,000h		;8964
	call escribe_en_el_PSG		;8966   ; A, el registro; E, el valor. Guarda una copia
	ld a,d			;8969
	bit 3,a		;896a   ; ¿el ruido?
	jr nz,quita_el_ruido		;896c
quita_su_bit:
	cpl			;896e   ; las que no estan apretadas, a cero
	ld hl,0e408h		;896f   ; las voces que suenan, un bit cada una
	and (hl)			;8972   ; las voces que suenan, un bit cada una
	ld (hl),a			;8973   ; las voces que suenan, un bit cada una
	ret			;8974
quita_el_ruido:
	ld a,007h		;8975
	call lee_la_copia_del_PSG		;8977
	or 038h		;897a
	ld e,a			;897c
	ld a,007h		;897d
	call escribe_en_el_PSG		;897f   ; A, el registro; E, el valor. Guarda una copia
	ld a,d			;8982
	jr quita_su_bit		;8983
nota:
	add a,(ix+007h)		;8985   ; lo que sube o baja el tono
	call tono_de_la_nota		;8988   ; A, de 0 a 95; HL, el tono
	ld e,l			;898b
	ld a,b			;898c
	call escribe_en_el_PSG		;898d   ; A, el registro; E, el valor. Guarda una copia
	ld e,h			;8990
	inc a			;8991
	call escribe_en_el_PSG		;8992   ; A, el registro; E, el valor. Guarda una copia
cuanto_dura:
	ld a,(ix+005h)		;8995
	ld e,(ix+008h)		;8998
la_mitad:
	dec e			;899b
	jr z,apunta_lo_que_dura		;899c
	srl a		;899e   ; entre 2
	jr la_mitad		;89a0
apunta_lo_que_dura:
	ld (ix+004h),a		;89a2   ; lo que le queda
	ld e,(ix+006h)		;89a5   ; la forma de la envolvente
	ld a,00dh		;89a8
	call escribe_en_el_PSG		;89aa   ; A, el registro; E, el valor. Guarda una copia
	inc iy		;89ad
	push iy		;89af
	pop hl			;89b1
	ld (ix+000h),l		;89b2
	ld (ix+001h),h		;89b5
	ret			;89b8
silencio:
	ld a,d			;89b9
	bit 3,a		;89ba   ; ¿el ruido?
	jp nz,cuanto_dura		;89bc
	ld e,000h		;89bf
	ld a,b			;89c1
	call escribe_en_el_PSG		;89c2   ; A, el registro; E, el valor. Guarda una copia
	inc a			;89c5
	call escribe_en_el_PSG		;89c6   ; A, el registro; E, el valor. Guarda una copia
	jp cuanto_dura		;89c9
volumen:
	sub 0c0h		;89cc
	ld e,a			;89ce
	ld a,c			;89cf
	call escribe_en_el_PSG		;89d0   ; A, el registro; E, el valor. Guarda una copia
	jp pasa_de_orden		;89d3   ; la orden siguiente
duracion:
	inc iy		;89d6
	ld a,(iy+000h)		;89d8   ; el byte que toca de la musica
	ld (ix+005h),a		;89db
	jp pasa_de_orden		;89de   ; la orden siguiente
transporte:
	inc iy		;89e1
	ld a,(iy+000h)		;89e3   ; el byte que toca de la musica
	ld (ix+007h),a		;89e6
	jp pasa_de_orden		;89e9   ; la orden siguiente
periodo_de_la_envolvente:
	inc iy		;89ec
	ld e,(iy+000h)		;89ee
	ld a,00bh		;89f1
	call escribe_en_el_PSG		;89f3   ; A, el registro; E, el valor. Guarda una copia
	inc iy		;89f6
	ld e,(iy+000h)		;89f8
	inc a			;89fb
	call escribe_en_el_PSG		;89fc   ; A, el registro; E, el valor. Guarda una copia
	jp pasa_de_orden		;89ff   ; la orden siguiente
forma_de_la_envolvente:
	sub 0d0h		;8a02
	ld (ix+006h),a		;8a04
	ld e,a			;8a07
	ld a,00dh		;8a08
	call escribe_en_el_PSG		;8a0a   ; A, el registro; E, el valor. Guarda una copia
	ld e,010h		;8a0d
	ld a,c			;8a0f
	call escribe_en_el_PSG		;8a10   ; A, el registro; E, el valor. Guarda una copia
	jp pasa_de_orden		;8a13   ; la orden siguiente
en_cuantas_partes:
	inc iy		;8a16
	ld a,(iy+000h)		;8a18   ; el byte que toca de la musica
	ld (ix+008h),a		;8a1b
	jp pasa_de_orden		;8a1e   ; la orden siguiente
empieza_repeticion:
	push de			;8a21
	inc iy		;8a22
	ld a,(iy+000h)		;8a24   ; el byte que toca de la musica
	or a			;8a27
	jp nz,apunta_la_repeticion		;8a28   ; Por donde va y cuantas quedan, en su pila
	dec a			;8a2b
apunta_la_repeticion:		; Por donde va y cuantas quedan, en su pila
	ld l,(ix+002h)		;8a2c
	ld h,(ix+003h)		;8a2f
	inc iy		;8a32
	push iy		;8a34
	pop de			;8a36
	inc hl			;8a37
	ld (hl),e			;8a38   ; el sitio
	inc hl			;8a39
	ld (hl),d			;8a3a
	inc hl			;8a3b
	ld (hl),a			;8a3c   ; las veces
	ld (ix+002h),l		;8a3d
	ld (ix+003h),h		;8a40
	pop de			;8a43
	jp apunta_por_donde_va		;8a44
acaba_repeticion:
	ld l,(ix+002h)		;8a47
	ld h,(ix+003h)		;8a4a
	ld a,(hl)			;8a4d   ; cuantas quedan
	or a			;8a4e
	jp z,ya_no_repite		;8a4f
	cp 0ffh		;8a52   ; sin fin
	jp z,una_vez_mas		;8a54
	dec a			;8a57
una_vez_mas:
	ld (hl),a			;8a58
	dec hl			;8a59
	ld a,(hl)			;8a5a   ; vuelve al principio de la repeticion
	dec hl			;8a5b
	ld l,(hl)			;8a5c
	ld h,a			;8a5d
	push hl			;8a5e
	pop iy		;8a5f
	jp apunta_por_donde_va		;8a61
ya_no_repite:
	dec hl			;8a64   ; tres bytes menos en la pila
	dec hl			;8a65
	dec hl			;8a66
	ld (ix+002h),l		;8a67
	ld (ix+003h),h		;8a6a
	jp pasa_de_orden		;8a6d   ; la orden siguiente
tono_de_la_nota:		; A, de 0 a 95; HL, el tono
	push bc			;8a70
	ld bc,0000ch		;8a71
quita_octavas:
	cp c			;8a74   ; doce notas
	jp c,mira_la_tabla		;8a75
	sub c			;8a78
	inc b			;8a79   ; otra octava
	jr quita_octavas		;8a7a
mira_la_tabla:
	ld hl,08ac1h		;8a7c   ; tonos
	sla a		;8a7f
	add a,l			;8a81
	ld l,a			;8a82
	ld a,000h		;8a83
	adc a,h			;8a85
	ld h,a			;8a86
	ld a,(hl)			;8a87   ; los dos bytes del tono
	inc hl			;8a88
	ld h,(hl)			;8a89
	ld l,a			;8a8a
	ld a,b			;8a8b
	ld c,000h		;8a8c
por_cada_octava:		; La mitad
	or a			;8a8e
	jr z,redondea		;8a8f
	rr h		;8a91
	rr l		;8a93
	rr c		;8a95
	dec a			;8a97
	jr por_cada_octava		;8a98   ; La mitad
redondea:
	bit 7,c		;8a9a   ; lo que se perdio al partir
	jr z,redondea_p1		;8a9c
	inc hl			;8a9e
redondea_p1:
	pop bc			;8a9f
	ret			;8aa0

; ----------------------------------------------------------------------
; DATOS resto_suelto_2
;   0x8aa1..0x8ac1  (32 bytes)
DATA_resto_suelto_2:
	defb 008h,03eh,007h,0cdh,0f1h,08ah,0b2h,05fh,03eh,007h,0cdh,0d9h,08ah,008h,008h,07ah	; 8aa1  .>....._>......z
	defb 02fh,05fh,03eh,007h,0cdh,0f1h,08ah,0a3h,05fh,03eh,007h,0cdh,0d9h,08ah,008h,0c9h	; 8ab1  /_>....._>......

; ----------------------------------------------------------------------
; DATOS tonos: Doce notas; las octavas, dividiendo por dos
;   0x8ac1..0x8ad9  (24 bytes)
DATA_tonos:
	defb 05dh,00dh,09ch,00ch,0e7h,00bh,03ch,00bh,09bh,00ah,002h,00ah,073h,009h,0ebh,008h	; 8ac1  ].....<.....s...
	defb 06bh,008h,0f2h,007h,080h,007h,014h,007h	; 8ad1  k.......

; ======================================================================
; CODIGO 0x8ad9..0x8c33  (346 bytes)
; ======================================================================


escribe_en_el_PSG:		; A, el registro; E, el valor. Guarda una copia
	push af			;8ad9
	push hl			;8ada
	push de			;8adb
	push bc			;8adc
	call 00093h		;8add   ; BIOS WRTPSG - Writes data to PSG-register
	pop bc			;8ae0
	pop de			;8ae1
	pop hl			;8ae2
	pop af			;8ae3
	push hl			;8ae4
	push bc			;8ae5
	ld c,a			;8ae6
	ld b,000h		;8ae7
	ld hl,0e430h		;8ae9   ; copia de los registros del sonido
	add hl,bc			;8aec
	ld (hl),e			;8aed   ; copia de los registros del sonido
	pop bc			;8aee
	pop hl			;8aef
	ret			;8af0
lee_la_copia_del_PSG:
	push hl			;8af1
	push bc			;8af2
	ld c,a			;8af3
	ld b,000h		;8af4
	ld hl,0e430h		;8af6   ; copia de los registros del sonido
	add hl,bc			;8af9
	ld a,(hl)			;8afa   ; copia de los registros del sonido
	pop bc			;8afb
	pop hl			;8afc
	ret			;8afd

; ----------------------------------------------------------------------
; ===== LOS PERSEGUIDORES DEL PISO 4 =====
; ----------------------------------------------------------------------
mueve_a_un_perseguidor:		; A, cual
	and a			;8afe
	jr nz,si_es_el_segundo		;8aff
	ld ix,0dc10h		;8b01   ; el primer bicho: columna, fila, hacia donde, si esta, su paso
	jr perseguidor		;8b05
si_es_el_segundo:
	cp 001h		;8b07
	jr nz,si_es_el_tercero		;8b09
	ld ix,0dc18h		;8b0b   ; el segundo bicho: columna, fila, hacia donde, si esta, su paso
	jr perseguidor		;8b0f
si_es_el_tercero:
	cp 002h		;8b11
	ld ix,0dc20h		;8b13   ; el tercer bicho: columna, fila, hacia donde, si esta, su paso
	ret nz			;8b17
perseguidor:
	ld (ix+003h),001h		;8b18   ; el bicho: 1, esta
	push af			;8b1c
	ld c,(ix+000h)		;8b1d   ; el bicho: su columna
	ld b,(ix+001h)		;8b20   ; el bicho: su fila
	call mira_alrededor_2		;8b23   ; Lo mismo que 8CAF, sin escaleras: para el agua y la lava
	pop af			;8b26
	ld a,(ix+002h)		;8b27   ; el bicho: hacia donde va
	cp 002h		;8b2a
	jr nc,iba_de_lado		;8b2c
	ld a,(0dc08h)		;8b2e   ; a la izquierda: 0, paso; 1, piedra que se rompe; FFh, muro
	ld b,a			;8b31
	ld a,(0dc07h)		;8b32   ; a la derecha: 0, paso; 1, piedra que se rompe; FFh, muro
	and b			;8b35
	jr z,hacia_donde_esta_el_hombre		;8b36   ; Compara las distancias de lado y de alto, y va por la mayor
	ld a,(ix+002h)		;8b38   ; el bicho: hacia donde va
	and a			;8b3b
	jp z,perseguidor_hacia_arriba		;8b3c
	jp perseguidor_hacia_abajo		;8b3f
iba_de_lado:
	ld a,(0dc09h)		;8b42   ; debajo: 0, paso; lo demas, no
	ld b,a			;8b45
	ld a,(0dc0ah)		;8b46   ; encima: 0, paso; lo demas, no
	and b			;8b49
	jr z,hacia_donde_esta_el_hombre		;8b4a   ; Compara las distancias de lado y de alto, y va por la mayor
	ld a,(ix+002h)		;8b4c   ; el bicho: hacia donde va
	cp 002h		;8b4f
	jp z,perseguidor_a_la_izquierda		;8b51
	jp perseguidor_a_la_derecha		;8b54
hacia_donde_esta_el_hombre:		; Compara las distancias de lado y de alto, y va por la mayor
	ld a,(0db98h)		;8b57   ; la columna del hombre en el mapa, de 0 a 71
	ld b,a			;8b5a
	ld a,(0db99h)		;8b5b   ; la fila del hombre en el mapa, de 0 a 77
	ld c,a			;8b5e
	ld a,(ix+000h)		;8b5f   ; el bicho: su columna
	cp b			;8b62
	jp c,esta_a_la_derecha		;8b63
	ld a,(ix+001h)		;8b66   ; el bicho: su fila
	cp c			;8b69
	jp c,a_la_izquierda_y_abajo		;8b6a
	jp a_la_izquierda_y_arriba		;8b6d
esta_a_la_derecha:
	ld a,(ix+001h)		;8b70   ; el bicho: su fila
	cp c			;8b73
	jr c,a_la_derecha_y_abajo		;8b74
	ld a,(ix+000h)		;8b76   ; el bicho: su columna
	ld d,a			;8b79
	ld a,b			;8b7a
	sub b			;8b7b
	ld d,a			;8b7c
	ld a,(ix+001h)		;8b7d   ; el bicho: su fila
	sub c			;8b80
	sub d			;8b81
	jp c,perseguidor_a_la_derecha		;8b82
	jp perseguidor_hacia_arriba		;8b85
a_la_derecha_y_abajo:
	ld a,(ix+000h)		;8b88   ; el bicho: su columna
	ld d,a			;8b8b
	ld a,b			;8b8c
	sub d			;8b8d
	ld d,a			;8b8e
	ld a,(ix+001h)		;8b8f   ; el bicho: su fila
	ld e,a			;8b92
	ld a,c			;8b93
	sub e			;8b94
	sub d			;8b95
	jp c,perseguidor_a_la_derecha		;8b96
	jp perseguidor_hacia_abajo		;8b99
a_la_izquierda_y_abajo:
	ld a,(ix+000h)		;8b9c   ; el bicho: su columna
	sub b			;8b9f
	ld d,a			;8ba0
	ld a,(ix+001h)		;8ba1   ; el bicho: su fila
	ld e,a			;8ba4
	ld a,c			;8ba5
	sub e			;8ba6
	sub d			;8ba7
	jp c,perseguidor_a_la_izquierda		;8ba8
	jp perseguidor_hacia_abajo		;8bab
a_la_izquierda_y_arriba:
	ld a,(ix+000h)		;8bae   ; el bicho: su columna
	sub b			;8bb1
	ld d,a			;8bb2
	ld a,(ix+001h)		;8bb3   ; el bicho: su fila
	sub c			;8bb6
	sub d			;8bb7
	jp c,perseguidor_a_la_izquierda		;8bb8
	jp perseguidor_hacia_arriba		;8bbb
perseguidor_a_la_izquierda:
	ld a,(0dc08h)		;8bbe   ; a la izquierda: 0, paso; 1, piedra que se rompe; FFh, muro
	and a			;8bc1   ; ¿libre a la izquierda?
	jp nz,perseguidor_hacia_abajo		;8bc2
	ld a,(ix+000h)		;8bc5   ; en el borde?
	and a			;8bc8
	jr z,perseguidor_hacia_abajo		;8bc9
	ld (ix+002h),002h		;8bcb   ; el bicho: hacia donde va
	dec (ix+000h)		;8bcf   ; el bicho: su columna
	ret			;8bd2
perseguidor_hacia_abajo:
	ld a,(0dc09h)		;8bd3   ; debajo: 0, paso; lo demas, no
	and a			;8bd6   ; ¿libre debajo?
	jr nz,perseguidor_a_la_derecha		;8bd7
	ld a,(ix+001h)		;8bd9   ; el bicho: su fila
	cp 04eh		;8bdc   ; el fondo
	jr z,perseguidor_a_la_derecha		;8bde
	ld (ix+002h),001h		;8be0   ; el bicho: hacia donde va
	inc (ix+001h)		;8be4   ; el bicho: su fila
	ret			;8be7
perseguidor_a_la_derecha:
	ld a,(0dc07h)		;8be8   ; a la derecha: 0, paso; 1, piedra que se rompe; FFh, muro
	and a			;8beb   ; ¿libre a la derecha?
	jr nz,perseguidor_hacia_arriba		;8bec
	ld a,(ix+000h)		;8bee   ; el bicho: su columna
	cp 048h		;8bf1   ; el borde
	jr z,perseguidor_hacia_arriba		;8bf3
	ld (ix+002h),003h		;8bf5   ; el bicho: hacia donde va
	inc (ix+000h)		;8bf9   ; el bicho: su columna
	ret			;8bfc
perseguidor_hacia_arriba:
	ld a,(0dc0ah)		;8bfd   ; encima: 0, paso; lo demas, no
	and a			;8c00   ; ¿libre encima?
	jr nz,perseguidor_a_la_izquierda		;8c01
	ld a,(ix+001h)		;8c03   ; el bicho: su fila
	and a			;8c06
	jr z,perseguidor_a_la_izquierda		;8c07
	ld (ix+002h),000h		;8c09   ; el bicho: hacia donde va
	dec (ix+001h)		;8c0d   ; el bicho: su fila
	ret			;8c10
coloca_a_los_perseguidores:
	ld hl,08c33h		;8c11   ; perseguidores al empezar
	ld de,0dc10h		;8c14   ; el primer bicho: columna, fila, hacia donde, si esta, su paso
	ld bc,00008h		;8c17
	ldir		;8c1a   ; 8 bytes
	ld hl,08c3bh		;8c1c
	ld de,0dc18h		;8c1f   ; el segundo bicho: columna, fila, hacia donde, si esta, su paso
	ld bc,00008h		;8c22
	ldir		;8c25   ; 8 bytes
	ld hl,08c43h		;8c27
	ld de,0dc20h		;8c2a   ; el tercer bicho: columna, fila, hacia donde, si esta, su paso
	ld bc,00008h		;8c2d
	ldir		;8c30   ; 8 bytes
	ret			;8c32

; ----------------------------------------------------------------------
; DATOS perseguidores_al_empezar: Los tres del piso 4: columna, fila y
;   direccion
;   0x8c33..0x8c4b  (24 bytes)
DATA_perseguidores_al_empezar:
	defb 00ch,002h,000h,002h,00fh,000h,000h,000h,018h,03eh,000h,002h,00fh,000h,000h,000h	; 8c33  .........>......
	defb 030h,00eh,000h,002h,00fh,000h,000h,000h	; 8c43  0.......

; ======================================================================
; CODIGO 0x8c4b..0x8c9e  (83 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA PANTALLA Y EL MAPA =====
; ----------------------------------------------------------------------
borra_la_pantalla:
	call borra_el_primer_tercio		;8c4b
	call borra_el_segundo		;8c4e
	jp borra_el_tercero		;8c51
borra_el_primer_tercio:
	xor a			;8c54
	ld hl,00000h		;8c55
	ld bc,00800h		;8c58   ; un tercio de la pantalla
	call 00056h		;8c5b   ; BIOS FILVRM - Fills VRAM with value
	xor a			;8c5e
	ld hl,02000h		;8c5f   ; los colores de los caracteres, tercio 1
	ld bc,00800h		;8c62   ; un tercio de la pantalla
	jp 00056h		;8c65   ; BIOS FILVRM - Fills VRAM with value
borra_el_segundo:
	xor a			;8c68
	ld hl,00800h		;8c69
	ld bc,00800h		;8c6c   ; un tercio de la pantalla
	call 00056h		;8c6f   ; BIOS FILVRM - Fills VRAM with value
	xor a			;8c72
	ld hl,02800h		;8c73   ; los colores de los caracteres, tercio 2
	ld bc,00800h		;8c76   ; un tercio de la pantalla
	jp 00056h		;8c79   ; BIOS FILVRM - Fills VRAM with value
borra_el_tercero:
	xor a			;8c7c
	ld hl,01000h		;8c7d   ; en los dibujos de los caracteres, tercio 3
	ld bc,00800h		;8c80   ; un tercio de la pantalla
	call 00056h		;8c83   ; BIOS FILVRM - Fills VRAM with value
	xor a			;8c86
	ld hl,03000h		;8c87   ; los colores de los caracteres, tercio 3
	ld bc,00800h		;8c8a   ; un tercio de la pantalla
	jp 00056h		;8c8d   ; BIOS FILVRM - Fills VRAM with value
quita_los_sprites:
	ld hl,03b00h		;8c90   ; el dibujo del sprite 24
	ld b,000h		;8c93
otro_atributo:
	ld a,0d1h		;8c95   ; fuera de la pantalla
	call 0004dh		;8c97   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;8c9a
	djnz otro_atributo		;8c9b
	ret			;8c9d

; ----------------------------------------------------------------------
; DATOS resto_suelto_3: Un RET
;   0x8c9e..0x8c9f  (1 bytes)
DATA_resto_suelto_3:
	defb 0c9h	; 8c9e

; ======================================================================
; CODIGO 0x8c9f..0x8d96  (247 bytes)
; ======================================================================


apaga_la_pantalla:
	ld c,081h		;8c9f
	ld a,082h		;8ca1
	ld b,a			;8ca3
	jp 00047h		;8ca4   ; BIOS WRTVDP - Writes data in the VDP-register
enciende_la_pantalla:
	ld c,081h		;8ca7
	ld a,0e2h		;8ca9
	ld b,a			;8cab
	jp 00047h		;8cac   ; BIOS WRTVDP - Writes data in the VDP-register
mira_alrededor:		; B y C, la fila y la columna: que hay en los cuatro lados y debajo
	ld hl,0c000h		;8caf   ; el mapa, 72 por 78
	ld de,00048h		;8cb2   ; 72 columnas
	and a			;8cb5   ; una fila antes, para empezar a contar
	sbc hl,de		;8cb6
	inc b			;8cb8
busca_la_fila:
	add hl,de			;8cb9   ; fila a fila
	djnz busca_la_fila		;8cba
	add hl,bc			;8cbc   ; y la columna
	push hl			;8cbd   ; donde esta: se vuelve aqui para cada lado
	call encima		;8cbe   ; debajo
	pop hl			;8cc1
	push hl			;8cc2
	call por_encima_de_la_cabeza		;8cc3   ; lo que tiene encima
	pop hl			;8cc6
	push hl			;8cc7
	call a_su_derecha		;8cc8   ; a su derecha
	pop hl			;8ccb
	push hl			;8ccc
	call debajo		;8ccd   ; los pies
	pop hl			;8cd0
	push hl			;8cd1
	call a_su_izquierda		;8cd2   ; a su izquierda
	pop hl			;8cd5
	ret			;8cd6
encima:
	ld de,00048h		;8cd7   ; 72 columnas: una fila del mapa
	add hl,de			;8cda
	call mira_dos_caracteres_arriba		;8cdb
	ret			;8cde
mira_dos_caracteres_arriba:
	ld d,(hl)			;8cdf   ; los dos caracteres
	inc hl			;8ce0
	ld e,(hl)			;8ce1
	call junta_dos_caracteres		;8ce2   ; de que clase
	dec a			;8ce5
	dec a			;8ce6
	jr z,apunta_encima		;8ce7
	ld a,0ffh		;8ce9   ; techo
apunta_encima:
	ld (0dc0ah),a		;8ceb   ; encima: 0, paso; lo demas, no
	ret			;8cee
por_encima_de_la_cabeza:
	ld de,00048h		;8cef   ; 72 columnas: una fila del mapa
	sbc hl,de		;8cf2
	ld d,(hl)			;8cf4
	inc hl			;8cf5
	ld e,(hl)			;8cf6
	call junta_dos_caracteres		;8cf7   ; D y E
	dec a			;8cfa
	jr z,nada_encima		;8cfb
	ld a,0ffh		;8cfd   ; algo
	ld (0dc2ch),a		;8cff   ; lo que tiene encima. No lo lee nadie
	ret			;8d02
nada_encima:
	ld a,000h		;8d03   ; nada
	ld (0dc2ch),a		;8d05   ; lo que tiene encima. No lo lee nadie
	ret			;8d08
a_su_derecha:
	inc hl			;8d09   ; el hombre ocupa dos columnas
	inc hl			;8d0a
	ld d,(hl)			;8d0b   ; los dos caracteres de al lado
	ld bc,00048h		;8d0c   ; 72 columnas: una fila del mapa
	add hl,bc			;8d0f
	ld e,(hl)			;8d10
	call junta_dos_caracteres		;8d11   ; D y E
	cp 008h		;8d14   ; aire o escalera
	jr c,paso_a_la_derecha		;8d16
	cp 010h		;8d18   ; piedra
	jr c,piedra_a_la_derecha		;8d1a
	ld a,0ffh		;8d1c   ; un muro
apunta_la_derecha:
	ld (0dc07h),a		;8d1e   ; a la derecha: 0, paso; 1, piedra que se rompe; FFh, muro
	ret			;8d21
paso_a_la_derecha:
	xor a			;8d22
	jr apunta_la_derecha		;8d23
piedra_a_la_derecha:
	ld a,001h		;8d25
	jr apunta_la_derecha		;8d27
debajo:
	ld bc,00048h		;8d29   ; 72 columnas: una fila del mapa
	add hl,bc			;8d2c   ; dos filas mas abajo
	add hl,bc			;8d2d
	ld d,(hl)			;8d2e
	inc hl			;8d2f
	ld e,(hl)			;8d30
	call junta_dos_caracteres		;8d31   ; D y E
	dec a			;8d34   ; 1, solo aire
	jr z,tiene_donde_pisar		;8d35
	dec a			;8d37   ; 2, escalera
	jr z,suelo_firme		;8d38
	ld a,0ffh		;8d3a   ; suelo
suelo_firme:
	ld (0dc09h),a		;8d3c   ; debajo: 0, paso; lo demas, no
	ld a,001h		;8d3f   ; si
tiene_donde_pisar:
	ld (0dc06h),a		;8d41   ; 1, tiene donde pisar
	ret			;8d44
a_su_izquierda:
	dec hl			;8d45
	ld d,(hl)			;8d46   ; los dos caracteres de al lado
	ld bc,00048h		;8d47   ; 72 columnas: una fila del mapa
	add hl,bc			;8d4a
	ld e,(hl)			;8d4b
	call junta_dos_caracteres		;8d4c   ; D y E
	cp 008h		;8d4f
	jr c,paso_a_la_izquierda		;8d51
	cp 010h		;8d53   ; piedra
	jr c,piedra_a_la_izquierda		;8d55
	ld a,0ffh		;8d57   ; un muro
apunta_la_izquierda:
	ld (0dc08h),a		;8d59   ; a la izquierda: 0, paso; 1, piedra que se rompe; FFh, muro
	ret			;8d5c
paso_a_la_izquierda:
	xor a			;8d5d
	jr apunta_la_izquierda		;8d5e
piedra_a_la_izquierda:
	ld a,001h		;8d60
	jr apunta_la_izquierda		;8d62
junta_dos_caracteres:		; D y E
	ld a,d			;8d64
	call que_clase_de_caracter		;8d65   ; la clase del primero
	push bc			;8d68
	ld a,e			;8d69
	call que_clase_de_caracter		;8d6a   ; la del segundo
	pop af			;8d6d
	or b			;8d6e   ; juntas
	ret			;8d6f
que_clase_de_caracter:		; Menos de 3Ah, aire; hasta 42h, escalera; hasta 52h, piedra que se rompe; de ahi en adelante, muro
	ld b,000h		;8d70
	cp 03ah		;8d72
	jr nc,si_es_piedra		;8d74
	set 0,b		;8d76
	ret			;8d78
si_es_piedra:
	cp 043h		;8d79   ; ¿piedra o muro?
	jr nc,si_es_muro		;8d7b
	set 1,b		;8d7d
	ret			;8d7f
si_es_muro:
	cp 053h		;8d80
	jr nc,es_muro		;8d82
	set 3,b		;8d84
	ret			;8d86
es_muro:
	ld b,0ffh		;8d87
	ret			;8d89
multiplica:		; H por E
	ld d,000h		;8d8a
	ld l,d			;8d8c
	ld b,008h		;8d8d   ; ocho bits
otro_bit:
	add hl,hl			;8d8f   ; por 2
	jr nc,otro_bit_p1		;8d90
	add hl,de			;8d92
otro_bit_p1:
	djnz otro_bit		;8d93
	ret			;8d95

; ----------------------------------------------------------------------
; DATOS division_sin_usar: Una rutina de dividir que no llama nadie
;   0x8d96..0x8dad  (23 bytes)
DATA_division_sin_usar:
	defb 006h,008h,0afh,0edh,06ah,07ch,038h,003h,0bbh,038h,003h,093h,067h,0afh,03fh,010h	; 8d96  ....j|8..8..g.?.
	defb 0f2h,0cbh,015h,07ch,065h,06fh,0c9h	; 8da6

; ======================================================================
; CODIGO 0x8dad..0x8e50  (163 bytes)
; ======================================================================


suma_puntos:		; HL, y los pinta
	ld d,h			;8dad
	ld e,l			;8dae
	ld hl,(0db80h)		;8daf   ; los puntos
	and a			;8db2
	add hl,de			;8db3
	ld (0db80h),hl		;8db4   ; los puntos
	ld de,038d9h		;8db7
	call pinta_un_numero		;8dba   ; Cinco cifras, sin ceros a la izquierda quitados
	ret			;8dbd
pinta_un_numero:		; Cinco cifras, sin ceros a la izquierda quitados
	push de			;8dbe
	ld bc,02710h		;8dbf
	call una_cifra		;8dc2   ; Restando
	ld bc,003e8h		;8dc5
	call una_cifra		;8dc8   ; Restando
	ld bc,00064h		;8dcb
	call una_cifra		;8dce   ; Restando
	ld bc,0000ah		;8dd1
	call una_cifra		;8dd4   ; Restando
	ld bc,00001h		;8dd7
	call una_cifra		;8dda   ; Restando
	xor a			;8ddd
	pop hl			;8dde
	ret			;8ddf
una_cifra:		; Restando
	xor a			;8de0
	and a			;8de1
otra_resta:
	inc a			;8de2   ; cuantas veces cabe
	sbc hl,bc		;8de3
	jp nc,otra_resta		;8de5
	add hl,bc			;8de8   ; la que sobra
	dec a			;8de9
	ex de,hl			;8dea
	ld b,09eh		;8deb   ; la letra cero
	add a,b			;8ded   ; de numero a letra
	call 0004dh		;8dee   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;8df1
	ex de,hl			;8df2
	ret			;8df3
pinta_el_marcador:		; Piso, vueltas y hombres
	ld a,(0db90h)		;8df4   ; cuantos pisos ha pasado; los dos bits de abajo dicen cual de los cuatro
	and 003h		;8df7   ; cual de los cuatro
	add a,09fh		;8df9   ; de numero a cifra
	ld hl,03a9eh		;8dfb   ; el dibujo del sprite 20
	call 0004dh		;8dfe   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(0db90h)		;8e01   ; cuantos pisos ha pasado; los dos bits de abajo dicen cual de los cuatro
	cp 009h		;8e04
	ld d,000h		;8e06
	call nc,decenas		;8e08
	add a,09fh		;8e0b   ; de numero a cifra
	ld hl,03a1eh		;8e0d   ; el dibujo del sprite 16
	push de			;8e10
	call 0004dh		;8e11   ; BIOS WRTVRM - Writes data in VRAM
	pop de			;8e14
	ld a,d			;8e15
	ld hl,03a1dh		;8e16   ; el dibujo del sprite 16
	add a,09eh		;8e19   ; de numero a cifra
	call 0004dh		;8e1b   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,039dah		;8e1e   ; el dibujo del sprite 14
	ld a,(0db93h)		;8e21   ; los hombres que le quedan
	ld d,a			;8e24
	ld b,004h		;8e25
otro_hombre:
	push bc			;8e27   ; cuatro sitios
	push hl			;8e28
	push de			;8e29
	call pinta_un_hombre		;8e2a
	pop de			;8e2d
	pop hl			;8e2e
	inc hl			;8e2f
	pop bc			;8e30
	djnz otro_hombre		;8e31
	ret			;8e33
decenas:
	cp 0ffh		;8e34
	ret z			;8e36
	sub 00ah		;8e37   ; diez menos
	cp 009h		;8e39
	push af			;8e3b
	inc d			;8e3c
	pop af			;8e3d
	jr nc,decenas		;8e3e
	ret			;8e40
pinta_un_hombre:
	ld a,d			;8e41
	cp b			;8e42
	jr c,hueco		;8e43
	ld a,095h		;8e45
	call 0004dh		;8e47   ; BIOS WRTVRM - Writes data in VRAM
	ret			;8e4a
hueco:
	xor a			;8e4b
	call 0004dh		;8e4c   ; BIOS WRTVRM - Writes data in VRAM
	ret			;8e4f

; ----------------------------------------------------------------------
; DATOS resto_suelto_4: Escribe un caracter y guarda A. No la llama nadie
;   0x8e50..0x8e57  (7 bytes)
DATA_resto_suelto_4:
	defb 0f5h,0afh,0cdh,04dh,000h,0f1h,0c9h	; 8e50

; ----------------------------------------------------------------------
; DATOS rotulo_MANES: De 64 x 8 puntos: cada punto, un ladrillo
;   0x8e57..0x8e97  (64 bytes)
DATA_rotulo_MANES:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,022h,022h,02fh,03ch,036h,053h,028h,040h	; 8e57  ........""/<6S(@
	defb 036h,053h,028h,040h,036h,052h,0a8h,040h,036h,052h,0aeh,038h,02ah,0fah,0a8h,004h	; 8e67  6S(@6R.@6R.8*...
	defb 02ah,08ah,068h,004h,02ah,08ah,068h,004h,02ah,08ah,02fh,078h,000h,000h,000h,000h	; 8e77  *.h.*.h.*./x....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8e87  ................

; ----------------------------------------------------------------------
; DATOS pantalla_del_titulo: Copyright, puntos, record y "PUSH SPACE KEY"
;   0x8e97..0x8f77  (224 bytes)
DATA_pantalla_del_titulo:
	defb 000h,000h,000h,000h,0b0h,0b1h,0bch,0b4h,0aah,0bbh,0b3h,0a8h,0b6h,000h,0bdh,0b0h	; 8e97  ................
	defb 0beh,000h,09fh,0a7h,0a6h,0a2h,000h,0bfh,0c0h,000h,0c1h,0c2h,0c3h,0c4h,000h,000h	; 8ea7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8eb7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c5h,0c6h,0c7h,0c8h,000h,000h	; 8ec7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,0afh,0b0h,0b1h,0aah,0b2h,000h,000h	; 8ed7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8ee7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8ef7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f07  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,0a8h,0bbh,000h,0afh,0b0h,0b1h,0aah	; 8f17  ................
	defb 0b2h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f27  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f37  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f47  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,0bch,0ach,0afh,0a8h,000h,0afh,0bch	; 8f57  ................
	defb 0a9h,0b0h,0b2h,000h,0b5h,0b2h,0b4h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f67  ................

; ----------------------------------------------------------------------
; DATOS marcador: Los 24 renglones de la derecha, de ocho caracteres
;   0x8f77..0x9037  (192 bytes)
DATA_marcador:
	defb 09bh,099h,099h,099h,099h,099h,099h,09ah,09bh,0aeh,0a9h,0adh,0b2h,0afh,000h,09bh	; 8f77  ................
	defb 09ch,09dh,09dh,09dh,09dh,09dh,09dh,096h,098h,099h,099h,099h,099h,099h,099h,09ah	; 8f87  ................
	defb 09bh,0afh,0b0h,0b1h,0aah,0b2h,000h,09bh,09bh,000h,000h,000h,000h,000h,000h,09bh	; 8f97  ................
	defb 09bh,09eh,09eh,09eh,09eh,09eh,09eh,09bh,09bh,000h,000h,000h,000h,000h,000h,09bh	; 8fa7  ................
	defb 09bh,0b2h,0adh,0b2h,0aah,0b3h,0b4h,09bh,09bh,000h,000h,000h,000h,000h,000h,09bh	; 8fb7  ................
	defb 09bh,09eh,09eh,09eh,09eh,09eh,09eh,09bh,09bh,000h,000h,000h,000h,000h,000h,09bh	; 8fc7  ................
	defb 09bh,000h,0aeh,0a9h,0adh,000h,000h,09bh,09bh,000h,000h,000h,000h,000h,000h,09bh	; 8fd7  ................
	defb 09bh,000h,000h,000h,000h,000h,000h,09bh,09bh,000h,000h,000h,000h,000h,000h,09bh	; 8fe7  ................
	defb 09bh,0b7h,0b1h,0b1h,0bch,000h,000h,09bh,09bh,000h,000h,000h,000h,000h,000h,09bh	; 8ff7  ................
	defb 09bh,000h,000h,000h,000h,000h,000h,09bh,09bh,000h,000h,000h,000h,000h,000h,09bh	; 9007  ................
	defb 09bh,0b8h,0b7h,0b1h,0b1h,0aah,000h,09bh,09bh,000h,000h,000h,000h,000h,000h,09bh	; 9017  ................
	defb 09bh,000h,000h,000h,000h,000h,000h,09bh,09ch,09dh,09dh,09dh,09dh,09dh,09dh,097h	; 9027  ................

; ----------------------------------------------------------------------
; DATOS letrero_READY
;   0x9037..0x9040  (9 bytes)
DATA_letrero_READY:
	defb 000h,0aah,0b2h,0a9h,0abh,0b4h,000h,000h,000h	; 9037  .........

; ----------------------------------------------------------------------
; DATOS letrero_FLOOR
;   0x9040..0x9049  (9 bytes)
DATA_letrero_FLOOR:
	defb 0b8h,0b7h,0b1h,0b1h,0aah,000h,000h,000h,000h	; 9040  .........

; ----------------------------------------------------------------------
; DATOS letrero_GAME_OVER
;   0x9049..0x9052  (9 bytes)
DATA_letrero_GAME_OVER:
	defb 0b3h,0a9h,0aeh,0b2h,000h,0b1h,0b9h,0b2h,0aah	; 9049  .........

; ======================================================================
; CODIGO 0x9052..0x91e3  (401 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL PISO DEL AGUA =====
; ----------------------------------------------------------------------
lo_lleva_una_balsa:
	ld a,(0dce2h)		;9052   ; lo que le queda de salto
	and a			;9055   ; ¿esta saltando?
	ret nz			;9056
	ld a,(0db99h)		;9057   ; la fila del hombre en el mapa, de 0 a 77
	ld b,a			;905a
	ld a,(0db98h)		;905b   ; la columna del hombre en el mapa, de 0 a 71
	ld c,a			;905e
	call mira_alrededor_2		;905f   ; Lo mismo que 8CAF, sin escaleras: para el agua y la lava
	xor a			;9062   ; a cero
	ld (0dce9h),a		;9063   ; 1, ya lo lleva una balsa
	ld b,00fh		;9066   ; quince balsas
	ld hl,0e100h		;9068   ; las quince balsas, 32 bytes cada una
mira_otra_balsa:
	push bc			;906b
	push hl			;906c
	push hl			;906d
	pop ix		;906e
	call esta_encima		;9070
	pop hl			;9073
	ld bc,00020h		;9074   ; un renglon de la pantalla
	add hl,bc			;9077   ; 32 bytes cada una
	pop bc			;9078
	djnz mira_otra_balsa		;9079
	ret			;907b
esta_encima:
	ld a,(0dce9h)		;907c   ; 1, ya lo lleva una balsa
	and a			;907f   ; ¿ya lo ha llevado otra?
	ret nz			;9080
	ld b,(ix+000h)		;9081   ; su columna
	ld a,(0db98h)		;9084   ; la columna del hombre en el mapa, de 0 a 71
	dec b			;9087
	sub b			;9088
	cp 005h		;9089   ; cuatro casillas de ancho
	ret nc			;908b
	ld b,(ix+001h)		;908c   ; su fila
	ld a,(0db99h)		;908f   ; la fila del hombre en el mapa, de 0 a 77
	dec b			;9092
	sub b			;9093
	cp 005h		;9094   ; y de alto
	ret nc			;9096
	ld a,001h		;9097   ; si
	ld (0dce9h),a		;9099   ; 1, ya lo lleva una balsa
	ld a,(ix+002h)		;909c   ; hacia donde va
	and a			;909f
	jr z,lo_lleva_arriba		;90a0
	cp 001h		;90a2
	jr z,lo_lleva_abajo		;90a4
	cp 002h		;90a6
	jr z,lo_lleva_a_la_izquierda		;90a8
	jr lo_lleva_a_la_derecha		;90aa
lo_lleva_arriba:
	ld a,(0db99h)		;90ac   ; la fila del hombre en el mapa, de 0 a 77
	cp 001h		;90af   ; ¿arriba del todo?
	ret z			;90b1
	dec a			;90b2
	ld (0db99h),a		;90b3   ; la fila del hombre en el mapa, de 0 a 77
	ret			;90b6
lo_lleva_abajo:
	ld a,(0db99h)		;90b7   ; la fila del hombre en el mapa, de 0 a 77
	cp 04dh		;90ba   ; ¿en el fondo?
	ret z			;90bc
	inc a			;90bd
	ld (0db99h),a		;90be   ; la fila del hombre en el mapa, de 0 a 77
	ret			;90c1
lo_lleva_a_la_izquierda:
	ld a,(0db98h)		;90c2   ; la columna del hombre en el mapa, de 0 a 71
	cp 001h		;90c5   ; ¿en el borde izquierdo?
	ret z			;90c7
	dec a			;90c8
	ld (0db98h),a		;90c9   ; la columna del hombre en el mapa, de 0 a 71
	ret			;90cc
lo_lleva_a_la_derecha:
	ld a,(0db98h)		;90cd   ; la columna del hombre en el mapa, de 0 a 71
	cp 047h		;90d0   ; ¿en el borde derecho?
	ret z			;90d2
	inc a			;90d3
	ld (0db98h),a		;90d4   ; la columna del hombre en el mapa, de 0 a 71
	ret			;90d7
se_ahoga:		; Si alguno de sus cuatro caracteres es agua
	call es_agua		;90d8   ; arriba a la izquierda
	inc hl			;90db
	call es_agua		;90dc   ; arriba a la derecha
	ld de,00047h		;90df   ; una fila mas abajo
	add hl,de			;90e2
	call es_agua		;90e3
	inc hl			;90e6
	call es_agua		;90e7
	ret			;90ea
es_agua:
	ld a,(hl)			;90eb
	cp 00dh		;90ec   ; los del agua, de 0Dh a 1Bh
	ret c			;90ee
	cp 01ch		;90ef
	ret nc			;90f1
	ld a,001h		;90f2   ; muere
	ld (0dc2ah),a		;90f4   ; como va el piso: 0, sigue; 1, muere; FFh, ha llegado
	ret			;90f7
salto:		; Una casilla por vez hacia donde mira, si no hay muro
	ld a,(0dce2h)		;90f8   ; lo que le queda de salto
	and a			;90fb   ; ¿esta saltando?
	ret z			;90fc
	ld a,(0dc0bh)		;90fd   ; su postura: 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4 y 5 golpea, 7 muere
	and a			;9100   ; ¿hacia arriba?
	jr z,salta_arriba		;9101
	cp 001h		;9103
	jr z,salta_abajo		;9105
	cp 002h		;9107
	jr z,salta_a_la_izquierda		;9109
	cp 003h		;910b
	jr z,salta_a_la_derecha		;910d
	ret			;910f
salta_arriba:
	ld a,(0dc0ah)		;9110   ; encima: 0, paso; lo demas, no
	and a			;9113   ; ¿libre encima?
	ret nz			;9114
	ld a,(0db99h)		;9115   ; la fila del hombre en el mapa, de 0 a 77
	cp 001h		;9118   ; ¿arriba del todo?
	jr z,no_puede_saltar		;911a
	dec a			;911c
	ld (0db99h),a		;911d   ; la fila del hombre en el mapa, de 0 a 77
	and a			;9120
	ret			;9121
salta_abajo:
	ld a,(0dc09h)		;9122   ; debajo: 0, paso; lo demas, no
	and a			;9125   ; ¿libre debajo?
	ret nz			;9126
	ld a,(0db99h)		;9127   ; la fila del hombre en el mapa, de 0 a 77
	cp 04dh		;912a   ; ¿en el fondo?
	jr z,no_puede_saltar		;912c
	inc a			;912e
	ld (0db99h),a		;912f   ; la fila del hombre en el mapa, de 0 a 77
	and a			;9132
	ret			;9133
salta_a_la_izquierda:
	ld a,(0dc08h)		;9134   ; a la izquierda: 0, paso; 1, piedra que se rompe; FFh, muro
	and a			;9137   ; ¿libre a la izquierda?
	ret nz			;9138
	ld a,(0db98h)		;9139   ; la columna del hombre en el mapa, de 0 a 71
	cp 001h		;913c   ; ¿en el borde izquierdo?
	jr z,no_puede_saltar		;913e
	dec a			;9140
	ld (0db98h),a		;9141   ; la columna del hombre en el mapa, de 0 a 71
	and a			;9144
	ret			;9145
salta_a_la_derecha:
	ld a,(0dc07h)		;9146   ; a la derecha: 0, paso; 1, piedra que se rompe; FFh, muro
	and a			;9149   ; ¿libre a la derecha?
	ret nz			;914a
	ld a,(0db98h)		;914b   ; la columna del hombre en el mapa, de 0 a 71
	cp 047h		;914e   ; ¿en el borde derecho?
	jr z,no_puede_saltar		;9150
	inc a			;9152
	ld (0db98h),a		;9153   ; la columna del hombre en el mapa, de 0 a 71
	and a			;9156
	ret			;9157
no_puede_saltar:
	ld a,0ffh		;9158
	and a			;915a
	ret			;915b
pinta_el_mapa:		; 24 por 24 caracteres, desde la esquina
	ld a,(0dc03h)		;915c   ; la fila del mapa donde empieza la pantalla
	ld e,a			;915f
	ld h,048h		;9160   ; 72 por fila
	call multiplica		;9162   ; H por E
	ld de,0c000h		;9165   ; el mapa, 72 por 78
	add hl,de			;9168   ; la fila
	ld a,(0dc02h)		;9169   ; la columna del mapa donde empieza la pantalla
	ld b,000h		;916c
	ld c,a			;916e
	add hl,bc			;916f   ; y la columna
	ld b,018h		;9170
	ld de,03800h		;9172
otra_fila_de_la_pantalla:
	push bc			;9175
	ld bc,00018h		;9176
	push de			;9179
	push hl			;917a
	call 0005ch		;917b   ; BIOS LDIRVM - Block transfers to VRAM from memory | 24 caracteres
	pop hl			;917e
	pop de			;917f
	ld bc,00048h		;9180   ; 72 columnas: una fila del mapa
	add hl,bc			;9183   ; la fila siguiente
	ld bc,00020h		;9184   ; un renglon de la pantalla
	ex de,hl			;9187
	add hl,bc			;9188
	ex de,hl			;9189
	pop bc			;918a
	djnz otra_fila_de_la_pantalla		;918b
	ret			;918d
monta_el_mapa:		; De 12 por 13 piezas, de 6 por 6 caracteres
	ld a,(0db90h)		;918e   ; cuantos pisos ha pasado; los dos bits de abajo dicen cual de los cuatro
	and 003h		;9191   ; cual de los cuatro
	ld h,a			;9193
	ld e,09ch		;9194   ; 156 piezas cada plano
	call multiplica		;9196   ; H por E
	ld de,0af43h		;9199
	add hl,de			;919c
	push hl			;919d
	pop ix		;919e
	ld de,0c000h		;91a0   ; el mapa, 72 por 78
	ld b,00dh		;91a3   ; trece filas de piezas
otra_fila_de_piezas:
	push bc			;91a5
	ld b,00ch		;91a6   ; doce piezas
otra_pieza:
	push bc			;91a8
	push de			;91a9
	ld a,(ix+000h)		;91aa   ; que pieza
	ld e,a			;91ad
	ld h,024h		;91ae   ; 36 caracteres
	call multiplica		;91b0   ; H por E
	pop de			;91b3
	ld bc,0a817h		;91b4
	add hl,bc			;91b7
	ld b,006h		;91b8
otra_fila_de_la_pieza:
	push bc			;91ba   ; seis filas
	ld bc,00006h		;91bb
	ldir		;91be   ; seis caracteres
	ld bc,00042h		;91c0   ; y a la fila de debajo
	ex de,hl			;91c3
	add hl,bc			;91c4
	ex de,hl			;91c5
	pop bc			;91c6
	djnz otra_fila_de_la_pieza		;91c7
	ex de,hl			;91c9
	ld de,001b0h		;91ca
	and a			;91cd
	sbc hl,de		;91ce
	ld de,00006h		;91d0
	add hl,de			;91d3
	ex de,hl			;91d4
	inc ix		;91d5
	pop bc			;91d7
	djnz otra_pieza		;91d8
	ld hl,00168h		;91da
	add hl,de			;91dd
	ex de,hl			;91de
	pop bc			;91df
	djnz otra_fila_de_piezas		;91e0
	ret			;91e2

; ----------------------------------------------------------------------
; DATOS resto_suelto_5: Lee los pisos pasados. No la llama nadie
;   0x91e3..0x91e7  (4 bytes)
DATA_resto_suelto_5:
	defb 03ah,090h,0dbh,0c9h	; 91e3

; ======================================================================
; CODIGO 0x91e7..0x96cc  (1253 bytes)
; ======================================================================


lo_tocan_los_bichos:
	ld ix,0dc10h		;91e7   ; el primer bicho: columna, fila, hacia donde, si esta, su paso
	ld d,000h		;91eb
	call lo_toca_este		;91ed   ; el primero
	ld ix,0dc18h		;91f0   ; el segundo bicho: columna, fila, hacia donde, si esta, su paso
	ld d,001h		;91f4
	call lo_toca_este		;91f6   ; el segundo
	ld ix,0dc20h		;91f9   ; el tercer bicho: columna, fila, hacia donde, si esta, su paso
	ld d,002h		;91fd
	call lo_toca_este		;91ff   ; y el tercero
	call muere		;9202   ; Da vueltas hasta que acaba la musica
	ret			;9205
lo_toca_este:
	ld b,(ix+000h)		;9206   ; su columna
	ld a,(0db98h)		;9209   ; la columna del hombre en el mapa, de 0 a 71
	inc a			;920c
	sub b			;920d
	cp 002h		;920e   ; a una casilla o encima
	ret nc			;9210
	ld b,(ix+001h)		;9211   ; su fila
	ld a,(0db99h)		;9214   ; la fila del hombre en el mapa, de 0 a 77
	inc a			;9217
	sub b			;9218
	cp 002h		;9219
	ret nc			;921b
	ld a,(ix+003h)		;921c   ; esta?
	and a			;921f
	ret z			;9220
	ld a,001h		;9221   ; muere
	ld (0dc2ah),a		;9223   ; como va el piso: 0, sigue; 1, muere; FFh, ha llegado
	ret			;9226
muere:		; Da vueltas hasta que acaba la musica
	ld a,(0dc2ah)		;9227   ; como va el piso: 0, sigue; 1, muere; FFh, ha llegado
	cp 001h		;922a   ; ¿ha muerto?
	ret nz			;922c
	ld hl,03b40h		;922d   ; el dibujo del sprite 26
	ld a,0d1h		;9230   ; fuera de la pantalla
	call 0004dh		;9232   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,03b50h		;9235   ; el dibujo del sprite 26
	ld a,0d1h		;9238   ; fuera de la pantalla
	call 0004dh		;923a   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,03b60h		;923d   ; el dibujo del sprite 27
	ld a,0d1h		;9240   ; fuera de la pantalla
	call 0004dh		;9242   ; BIOS WRTVRM - Writes data in VRAM
	xor a			;9245   ; a cero
	ld (0dce2h),a		;9246   ; lo que le queda de salto
	call toca_la_musica_de_morir		;9249
	ld a,007h		;924c   ; muriendo
	ld (0dc0bh),a		;924e   ; su postura: 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4 y 5 golpea, 7 muere
otra_vuelta:
	push bc			;9251
	ld a,(0dc0ch)		;9252   ; cual de los dos pasos
	inc a			;9255
	and 001h		;9256
	ld (0dc0ch),a		;9258   ; cual de los dos pasos
	ld hl,05000h		;925b
espera_otro_poco:
	dec hl			;925e
	ld a,h			;925f
	or l			;9260
	jr nz,espera_otro_poco		;9261
	call pinta_al_hombre		;9263   ; y centra la pantalla en el
	pop bc			;9266
	call que_voces_suenan		;9267
	bit 0,a		;926a
	jr nz,otra_vuelta		;926c
	ret			;926e
toca_la_musica_de_morir:
	ld a,007h		;926f   ; las tres voces
	call calla		;9271   ; A, que voces
	ld hl,0bf76h		;9274
	ld (0dc60h),hl		;9277   ; donde va la musica: voz A
	ld hl,0dc60h		;927a   ; donde va la musica: voz A
	ld a,001h		;927d
	jp toca		;927f   ; HL, DE y BC, las voces; A, cuales, un bit cada una

; ----------------------------------------------------------------------
; ===== EL PISO DEL HIELO =====
; ----------------------------------------------------------------------
mueve_en_el_hielo:
	ld hl,00000h		;9282
	call suma_puntos		;9285   ; HL, y los pinta
	ld a,032h		;9288   ; empieza en 50
	ld (0dcebh),a		;928a   ; que dibujos lleva el hombre: segun el piso; 50, quieto en el hielo
	call energia_y_salida		;928d
	call le_da_un_carambano		;9290   ; Si alguno de sus cuatro caracteres es la punta
	ld a,(0dc06h)		;9293   ; 1, tiene donde pisar
	and a			;9296   ; ¿pisa algo?
	jp z,cae_en_el_hielo		;9297
	call mira_las_palancas		;929a   ; Los cursores o el mando
	jr z,sigue_resbalando		;929d
	push af			;929f
	ld a,(0dc0ch)		;92a0   ; cual de los dos pasos
	inc a			;92a3
	and 001h		;92a4
	ld (0dc0ch),a		;92a6   ; cual de los dos pasos
	pop af			;92a9
	cp 001h		;92aa
	jr z,sube_por_la_cadena		;92ac
	cp 003h		;92ae
	jr z,va_a_la_derecha		;92b0
	cp 005h		;92b2
	jp z,baja_por_la_cadena		;92b4
	cp 007h		;92b7
	jr z,va_a_la_izquierda		;92b9
sigue_resbalando:
	call resbala		;92bb   ; sigue sin querer
	jp gasta_el_resbalon		;92be
va_a_la_izquierda:
	ld a,(0dc57h)		;92c1   ; lo que le queda de resbalar a la derecha
	and a			;92c4   ; ¿resbala a la derecha?
	jr z,echa_a_andar_a_la_izquierda		;92c5
	call resbala		;92c7   ; sigue sin querer
	jp gasta_el_resbalon		;92ca
echa_a_andar_a_la_izquierda:
	ld a,002h		;92cd   ; a la izquierda
	ld (0dc0bh),a		;92cf   ; su postura: 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4 y 5 golpea, 7 muere
	ld (0dcebh),a		;92d2   ; que dibujos lleva el hombre: segun el piso; 50, quieto en el hielo
	ld a,(0dc56h)		;92d5   ; lo que le queda de resbalar a la izquierda
	ld a,005h		;92d8   ; cinco casillas de resbalon
	ld (0dc56h),a		;92da   ; lo que le queda de resbalar a la izquierda
	jr resbala		;92dd
va_a_la_derecha:
	ld a,(0dc56h)		;92df   ; lo que le queda de resbalar a la izquierda
	and a			;92e2   ; ¿resbala a la izquierda?
	jr z,echa_a_andar_a_la_derecha		;92e3
	call resbala		;92e5   ; sigue sin querer
	jp gasta_el_resbalon		;92e8
echa_a_andar_a_la_derecha:
	ld a,003h		;92eb   ; a la derecha
	ld (0dc0bh),a		;92ed   ; su postura: 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4 y 5 golpea, 7 muere
	ld (0dcebh),a		;92f0   ; que dibujos lleva el hombre: segun el piso; 50, quieto en el hielo
	ld a,005h		;92f3   ; empieza en 5
	ld (0dc57h),a		;92f5   ; lo que le queda de resbalar a la derecha
	jr resbala		;92f8
sube_por_la_cadena:
	ld a,(0dc0ah)		;92fa   ; encima: 0, paso; lo demas, no
	and a			;92fd   ; ¿libre encima?
	jr z,una_fila_arriba		;92fe
	call resbala		;9300   ; sigue sin querer
	jr gasta_el_resbalon		;9303
una_fila_arriba:
	xor a			;9305   ; a cero
	ld (0dc0bh),a		;9306   ; su postura: 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4 y 5 golpea, 7 muere
	ld a,(0db99h)		;9309   ; la fila del hombre en el mapa, de 0 a 77
	cp 001h		;930c   ; ¿arriba del todo?
	ret z			;930e
	dec a			;930f
	ld (0db99h),a		;9310   ; la fila del hombre en el mapa, de 0 a 77
deja_de_resbalar:
	xor a			;9313   ; a cero
	ld (0dc56h),a		;9314   ; lo que le queda de resbalar a la izquierda
	ld (0dc57h),a		;9317   ; lo que le queda de resbalar a la derecha
	ld (0dc0bh),a		;931a   ; su postura: 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4 y 5 golpea, 7 muere
	ld (0dcebh),a		;931d   ; que dibujos lleva el hombre: segun el piso; 50, quieto en el hielo
	call suena_la_escalera		;9320   ; los pasos en la escalera
	ret			;9323
baja_por_la_cadena:
	ld a,(0dc09h)		;9324   ; debajo: 0, paso; lo demas, no
	and a			;9327   ; ¿libre debajo?
	jr z,cae_en_el_hielo		;9328
	call resbala		;932a   ; sigue sin querer
	jr gasta_el_resbalon		;932d
cae_en_el_hielo:
	ld a,001h		;932f   ; bajando
	ld (0dc0bh),a		;9331   ; su postura: 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4 y 5 golpea, 7 muere
	ld a,(0db99h)		;9334   ; la fila del hombre en el mapa, de 0 a 77
	inc a			;9337
	ld (0db99h),a		;9338   ; la fila del hombre en el mapa, de 0 a 77
	jr deja_de_resbalar		;933b
resbala:
	ld a,(0dc56h)		;933d   ; lo que le queda de resbalar a la izquierda
	and a			;9340   ; ¿resbala a la izquierda?
	jr z,resbala_a_la_derecha		;9341
	ld a,(0dc08h)		;9343   ; a la izquierda: 0, paso; 1, piedra que se rompe; FFh, muro
	and a			;9346   ; ¿libre a la izquierda?
	jr nz,resbala_a_la_derecha		;9347
	ld a,(0dc56h)		;9349   ; lo que le queda de resbalar a la izquierda
	ld b,a			;934c
	ld a,(0db98h)		;934d   ; la columna del hombre en el mapa, de 0 a 71
	dec a			;9350
	ld (0db98h),a		;9351   ; la columna del hombre en el mapa, de 0 a 71
	jr suena_segun_ande		;9354
resbala_a_la_derecha:
	ld a,(0dc57h)		;9356   ; lo que le queda de resbalar a la derecha
	and a			;9359   ; ¿resbala a la derecha?
	jr z,se_para		;935a
	ld a,(0dc07h)		;935c   ; a la derecha: 0, paso; 1, piedra que se rompe; FFh, muro
	and a			;935f   ; ¿libre a la derecha?
	jr nz,se_para		;9360
	ld a,(0dc57h)		;9362   ; lo que le queda de resbalar a la derecha
	ld a,(0db98h)		;9365   ; la columna del hombre en el mapa, de 0 a 71
	inc a			;9368
	ld (0db98h),a		;9369   ; la columna del hombre en el mapa, de 0 a 71
suena_segun_ande:
	ld a,(0dcebh)		;936c   ; que dibujos lleva el hombre: segun el piso; 50, quieto en el hielo
	cp 032h		;936f   ; ¿quieto en el hielo?
	jp nz,suena_andar		;9371
	jp suena_el_resbalon		;9374
se_para:
	xor a			;9377   ; a cero
	ld (0dcebh),a		;9378   ; que dibujos lleva el hombre: segun el piso; 50, quieto en el hielo
	ret			;937b
gasta_el_resbalon:
	ld a,(0dc56h)		;937c   ; lo que le queda de resbalar a la izquierda
	and a			;937f   ; ¿resbala a la izquierda?
	jr z,gasta_el_otro		;9380
	dec a			;9382
	ld (0dc56h),a		;9383   ; lo que le queda de resbalar a la izquierda
gasta_el_otro:
	ld a,(0dc57h)		;9386   ; lo que le queda de resbalar a la derecha
	and a			;9389   ; ¿resbala a la derecha?
	ret z			;938a
	dec a			;938b
	ld (0dc57h),a		;938c   ; lo que le queda de resbalar a la derecha
	ret			;938f
le_da_un_carambano:		; Si alguno de sus cuatro caracteres es la punta
	ld a,(0db98h)		;9390   ; la columna del hombre en el mapa, de 0 a 71
	ld c,a			;9393
	ld a,(0db99h)		;9394   ; la fila del hombre en el mapa, de 0 a 77
	ld b,a			;9397
	call mira_alrededor		;9398   ; B y C, la fila y la columna: que hay en los cuatro lados y debajo
	ld a,(hl)			;939b
	cp 035h		;939c   ; una punta
	jr z,muere_del_golpe		;939e
	inc hl			;93a0
	ld a,(hl)			;93a1
	cp 035h		;93a2
	jr z,muere_del_golpe		;93a4
	ld de,00047h		;93a6   ; una fila mas abajo, una columna menos
	add hl,de			;93a9
	ld a,(hl)			;93aa
	cp 035h		;93ab
	jr z,muere_del_golpe		;93ad
	inc hl			;93af
	ld a,(hl)			;93b0
	cp 035h		;93b1
	ret nz			;93b3
muere_del_golpe:
	ld a,001h		;93b4   ; muere
	ld (0dc2ah),a		;93b6   ; como va el piso: 0, sigue; 1, muere; FFh, ha llegado
	ret			;93b9
mira_alrededor_2:		; Lo mismo que 8CAF, sin escaleras: para el agua y la lava
	ld a,001h		;93ba   ; si
	ld (0dc06h),a		;93bc   ; 1, tiene donde pisar
	ld hl,0c000h		;93bf   ; el mapa, 72 por 78
	ld de,00048h		;93c2   ; 72 columnas: una fila del mapa
	and a			;93c5
	sbc hl,de		;93c6
	inc b			;93c8
busca_la_fila_2:
	add hl,de			;93c9
	djnz busca_la_fila_2		;93ca
	add hl,bc			;93cc
	push hl			;93cd
	call encima_2		;93ce   ; encima
	pop hl			;93d1
	push hl			;93d2
	call a_su_derecha_2		;93d3   ; a la derecha
	pop hl			;93d6
	push hl			;93d7
	call a_su_izquierda_2		;93d8   ; a la izquierda
	pop hl			;93db
	push hl			;93dc
	call debajo_2		;93dd   ; debajo
	pop hl			;93e0
	ret			;93e1
junta_dos_2:
	ld a,d			;93e2
	call que_clase_2		;93e3   ; la clase del primero
	push bc			;93e6
	ld a,e			;93e7
	call que_clase_2		;93e8   ; la del segundo
	pop af			;93eb
	or b			;93ec
	ret			;93ed
que_clase_2:		; Menos de 43h, paso; lo demas, no
	ld b,000h		;93ee
	cp 043h		;93f0   ; ¿piedra o muro?
	jr nc,no_hay_paso		;93f2
	set 0,b		;93f4
	ret			;93f6
no_hay_paso:
	ld b,030h		;93f7
	ret			;93f9
a_su_derecha_2:
	inc hl			;93fa   ; el hombre ocupa dos columnas
	inc hl			;93fb
	ld d,(hl)			;93fc   ; los dos caracteres de al lado
	ld bc,00048h		;93fd   ; 72 columnas: una fila del mapa
	add hl,bc			;9400
	ld e,(hl)			;9401
	call junta_dos_2		;9402   ; de que clase son
	cp 008h		;9405   ; hay paso
	jr c,paso_a_la_derecha_2		;9407
	ld a,0ffh		;9409   ; un muro
apunta_la_derecha_2:
	ld (0dc07h),a		;940b   ; a la derecha: 0, paso; 1, piedra que se rompe; FFh, muro
	ret			;940e
paso_a_la_derecha_2:
	xor a			;940f
	jr apunta_la_derecha_2		;9410
a_su_izquierda_2:
	dec hl			;9412
	ld d,(hl)			;9413   ; los dos caracteres de al lado
	ld bc,00048h		;9414   ; 72 columnas: una fila del mapa
	add hl,bc			;9417
	ld e,(hl)			;9418
	call junta_dos_2		;9419   ; de que clase son
	cp 008h		;941c
	jr c,paso_a_la_izquierda_2		;941e
	ld a,0ffh		;9420   ; un muro
apunta_la_izquierda_2:
	ld (0dc08h),a		;9422   ; a la izquierda: 0, paso; 1, piedra que se rompe; FFh, muro
	ret			;9425
paso_a_la_izquierda_2:
	xor a			;9426
	jr apunta_la_izquierda_2		;9427
debajo_2:
	ld bc,00048h		;9429   ; 72 columnas: una fila del mapa
	add hl,bc			;942c   ; dos filas mas abajo
	add hl,bc			;942d
	ld d,(hl)			;942e
	inc hl			;942f
	ld e,(hl)			;9430
	call junta_dos_2		;9431   ; de que clase son
	cp 008h		;9434
	jr c,paso_debajo_2		;9436
	cp 010h		;9438
	jr c,otra_cosa_debajo		;943a
	ld a,0ffh		;943c   ; suelo
apunta_debajo_2:
	ld (0dc09h),a		;943e   ; debajo: 0, paso; lo demas, no
	ret			;9441
paso_debajo_2:
	xor a			;9442
	jr apunta_debajo_2		;9443
otra_cosa_debajo:
	ld a,001h		;9445
	jr apunta_debajo_2		;9447
encima_2:
	ld bc,00048h		;9449   ; 72 columnas: una fila del mapa
	and a			;944c
	sbc hl,bc		;944d   ; una fila mas arriba
	ld d,(hl)			;944f
	inc hl			;9450
	ld e,(hl)			;9451
	call junta_dos_2		;9452   ; de que clase son
	cp 008h		;9455
	jr c,paso_encima_2		;9457
	cp 010h		;9459
	jr c,otra_cosa_encima		;945b
	ld a,0ffh		;945d   ; techo
apunta_encima_2:
	ld (0dc0ah),a		;945f   ; encima: 0, paso; lo demas, no
	ret			;9462
paso_encima_2:
	xor a			;9463
	jr apunta_encima_2		;9464
otra_cosa_encima:
	ld a,001h		;9466
	jr apunta_encima_2		;9468

; ----------------------------------------------------------------------
; ===== LAS BALSAS =====
; ----------------------------------------------------------------------
mueve_las_balsas:		; Las borra todas, las mueve y las vuelve a poner; y al hombre con la suya
	ld b,00fh		;946a   ; quince
	ld hl,0e100h		;946c   ; las quince balsas, 32 bytes cada una
borra_y_mueve_otra:
	push bc			;946f
	push hl			;9470
	pop ix		;9471
	push hl			;9473
	call devuelve_el_agua		;9474   ; quita la que se ve
	pop hl			;9477
	push hl			;9478
	call mueve_una_balsa		;9479   ; la mueve
	pop hl			;947c
	ld de,00020h		;947d   ; un renglon de la pantalla
	add hl,de			;9480   ; 32 bytes cada una
	pop bc			;9481
	djnz borra_y_mueve_otra		;9482
	ld b,00fh		;9484
	ld hl,0e100h		;9486   ; las quince balsas, 32 bytes cada una
guarda_el_agua_de_otra:
	push bc			;9489
	push hl			;948a
	push hl			;948b
	pop ix		;948c
	call guarda_lo_de_debajo		;948e
	pop hl			;9491
	ld de,00020h		;9492   ; un renglon de la pantalla
	add hl,de			;9495
	pop bc			;9496
	djnz guarda_el_agua_de_otra		;9497
	ld b,00fh		;9499
	ld hl,0e100h		;949b   ; las quince balsas, 32 bytes cada una
pinta_otra:
	push bc			;949e
	push hl			;949f
	push hl			;94a0
	pop ix		;94a1
	call pinta_la_balsa		;94a3   ; De 4 por 4
	pop hl			;94a6
	ld de,00020h		;94a7   ; un renglon de la pantalla
	add hl,de			;94aa
	pop bc			;94ab
	djnz pinta_otra		;94ac
	call lo_lleva_una_balsa		;94ae
	ret			;94b1
mueve_una_balsa:
	call llega_a_un_cruce		;94b2   ; En los cruces y en los bordes, la balsa desaparece
	ld a,(ix+006h)		;94b5   ; esta?
	and a			;94b8
	call z,sale_otra_balsa		;94b9   ; En un cruce cercano al hombre pero fuera de la vista
	ld a,(ix+006h)		;94bc   ; la balsa: 1, esta
	and a			;94bf
	ret z			;94c0
	ld b,(ix+001h)		;94c1   ; la balsa: su fila
	ld c,(ix+000h)		;94c4   ; la balsa: su columna
	call mira_alrededor_de_la_balsa		;94c7
	ld a,(ix+002h)		;94ca   ; hacia donde va
	and a			;94cd
	jr z,balsa_arriba		;94ce
	dec a			;94d0
	jr z,balsa_abajo		;94d1
	dec a			;94d3
	jr z,balsa_a_la_izquierda		;94d4
	jr balsa_a_la_derecha		;94d6
balsa_arriba:
	ld a,(0dc0ah)		;94d8   ; encima: 0, paso; lo demas, no
	and a			;94db   ; ¿libre encima?
	jr nz,quita_la_balsa		;94dc
	dec (ix+001h)		;94de   ; la balsa: su fila
	ret			;94e1
balsa_a_la_derecha:
	ld a,(0dc07h)		;94e2   ; a la derecha: 0, paso; 1, piedra que se rompe; FFh, muro
	and a			;94e5   ; ¿libre a la derecha?
	jr nz,quita_la_balsa		;94e6
	inc (ix+000h)		;94e8   ; la balsa: su columna
	ret			;94eb
balsa_abajo:
	ld a,(0dc09h)		;94ec   ; debajo: 0, paso; lo demas, no
	and a			;94ef   ; ¿libre debajo?
	jr nz,quita_la_balsa		;94f0
	inc (ix+001h)		;94f2   ; la balsa: su fila
	ret			;94f5
balsa_a_la_izquierda:
	ld a,(0dc08h)		;94f6   ; a la izquierda: 0, paso; 1, piedra que se rompe; FFh, muro
	and a			;94f9   ; ¿libre a la izquierda?
	jr nz,quita_la_balsa		;94fa
	dec (ix+000h)		;94fc   ; la balsa: su columna
	ret			;94ff
llega_a_un_cruce:		; En los cruces y en los bordes, la balsa desaparece
	ld b,016h		;9500   ; 22
	ld hl,096cch		;9502   ; cruces del agua
otro_cruce:
	push bc			;9505
	push hl			;9506
	call esta_en_ese_cruce		;9507
	pop hl			;950a
	ld de,00004h		;950b
	add hl,de			;950e   ; cuatro bytes cada cruce
	pop bc			;950f
	djnz otro_cruce		;9510
	ret			;9512
esta_en_ese_cruce:
	ld a,046h		;9513
	cp (ix+000h)		;9515   ; la balsa: su columna
	jr z,quita_la_balsa		;9518
	ld a,(ix+000h)		;951a   ; la balsa: su columna
	and a			;951d
	jr z,quita_la_balsa		;951e
	ld a,04ch		;9520
	cp (ix+001h)		;9522   ; la balsa: su fila
	jr z,quita_la_balsa		;9525
	ld a,(ix+001h)		;9527   ; la balsa: su fila
	and a			;952a
	jr z,quita_la_balsa		;952b
	ld a,(hl)			;952d
	cp (ix+001h)		;952e   ; la balsa: su fila
	ret nz			;9531
	inc hl			;9532
	ld a,(hl)			;9533
	cp (ix+000h)		;9534   ; la balsa: su columna
	ret nz			;9537
quita_la_balsa:
	ld (ix+006h),000h		;9538   ; la balsa: 1, esta
	ret			;953c
sale_otra_balsa:		; En un cruce cercano al hombre pero fuera de la vista
	ld a,(0dce6h)		;953d   ; las balsas que toca cambiar
	cp 00ah		;9540   ; a ratos no sale ninguna
	ret c			;9542
	ld a,(0dceah)		;9543   ; por que cruce del agua va
	inc a			;9546
	cp 016h		;9547   ; los 22
	jr nz,cruce_siguiente		;9549
	xor a			;954b   ; a cero
cruce_siguiente:
	ld (0dceah),a		;954c   ; por que cruce del agua va
	sla a		;954f   ; por cuatro
	sla a		;9551
	ld hl,096cch		;9553   ; cruces del agua
	ld c,a			;9556
	ld b,000h		;9557
	add hl,bc			;9559
	ld b,(hl)			;955a
	ld (ix+001h),b		;955b   ; la balsa: su fila
	ld a,(0db99h)		;955e   ; la fila del hombre en el mapa, de 0 a 77
	add a,00fh		;9561
	cp b			;9563
	jr c,sale_otra_balsa		;9564   ; En un cruce cercano al hombre pero fuera de la vista
	cp 01fh		;9566
	jr c,y_la_columna		;9568
	sub 01eh		;956a
	cp b			;956c
	jr nc,sale_otra_balsa		;956d   ; En un cruce cercano al hombre pero fuera de la vista
y_la_columna:
	inc hl			;956f
	ld b,(hl)			;9570
	ld (ix+000h),b		;9571   ; la balsa: su columna
	ld a,(0db98h)		;9574   ; la columna del hombre en el mapa, de 0 a 71
	add a,00fh		;9577
	cp b			;9579
	jp c,sale_otra_balsa		;957a   ; En un cruce cercano al hombre pero fuera de la vista
	cp 01fh		;957d
	jp c,por_donde_sale		;957f
	sub 01eh		;9582
	cp b			;9584
	jr nc,sale_otra_balsa		;9585   ; En un cruce cercano al hombre pero fuera de la vista
por_donde_sale:
	ld (ix+006h),001h		;9587   ; la balsa: 1, esta
	inc hl			;958b
	ld a,(0dce5h)		;958c   ; cual de las dos listas de direcciones usan las balsas
	and a			;958f   ; ¿que lista?
	jr z,caminos_cerrados		;9590   ; Un bit por cada direccion
	inc hl			;9592
caminos_cerrados:		; Un bit por cada direccion
	xor a			;9593   ; paso
	ld (0dc0ah),a		;9594   ; encima: 0, paso; lo demas, no
	ld (0dc08h),a		;9597   ; a la izquierda: 0, paso; 1, piedra que se rompe; FFh, muro
	ld (0dc07h),a		;959a   ; a la derecha: 0, paso; 1, piedra que se rompe; FFh, muro
	ld (0dc09h),a		;959d   ; debajo: 0, paso; lo demas, no
	ld a,(hl)			;95a0
	bit 0,a		;95a1   ; hacia arriba
	jr nz,abajo_cerrado		;95a3
	push af			;95a5
	ld a,0ffh		;95a6   ; techo
	ld (0dc0ah),a		;95a8   ; encima: 0, paso; lo demas, no
	pop af			;95ab
abajo_cerrado:
	bit 1,a		;95ac   ; hacia abajo
	jr nz,izquierda_cerrada		;95ae
	push af			;95b0
	ld a,0ffh		;95b1   ; suelo
	ld (0dc09h),a		;95b3   ; debajo: 0, paso; lo demas, no
	pop af			;95b6
izquierda_cerrada:
	bit 2,a		;95b7   ; a la izquierda
	jr nz,derecha_cerrada		;95b9
	push af			;95bb
	ld a,0ffh		;95bc   ; un muro
	ld (0dc08h),a		;95be   ; a la izquierda: 0, paso; 1, piedra que se rompe; FFh, muro
	pop af			;95c1
derecha_cerrada:
	bit 3,a		;95c2   ; a la derecha
	jr nz,elige_al_azar		;95c4
	push af			;95c6
	ld a,0ffh		;95c7   ; un muro
	ld (0dc07h),a		;95c9   ; a la derecha: 0, paso; 1, piedra que se rompe; FFh, muro
	pop af			;95cc
elige_al_azar:
	call azar		;95cd   ; Con el registro R, dos veces
	cp 040h		;95d0   ; una posibilidad de cuatro para cada lado
	jr c,sale_hacia_arriba		;95d2
	cp 080h		;95d4
	jr c,sale_hacia_abajo		;95d6
	cp 0c0h		;95d8
	jr c,sale_a_la_izquierda		;95da
	jr nc,sale_a_la_derecha		;95dc
	jr elige_al_azar		;95de
sale_hacia_arriba:
	ld a,(0dc0ah)		;95e0   ; encima: 0, paso; lo demas, no
	and a			;95e3   ; ¿libre encima?
	jr nz,sale_hacia_abajo		;95e4
	ld (ix+002h),000h		;95e6   ; la balsa: hacia donde va: 0 arriba, 1 abajo, 2 izquierda, 3 derecha
	ret			;95ea
sale_hacia_abajo:
	ld a,(0dc09h)		;95eb   ; debajo: 0, paso; lo demas, no
	and a			;95ee   ; ¿libre debajo?
	jr nz,sale_a_la_izquierda		;95ef
	ld (ix+002h),001h		;95f1   ; la balsa: hacia donde va: 0 arriba, 1 abajo, 2 izquierda, 3 derecha
	ret			;95f5
sale_a_la_izquierda:
	ld a,(0dc08h)		;95f6   ; a la izquierda: 0, paso; 1, piedra que se rompe; FFh, muro
	and a			;95f9   ; ¿libre a la izquierda?
	jr nz,sale_a_la_derecha		;95fa
	ld (ix+002h),002h		;95fc   ; la balsa: hacia donde va: 0 arriba, 1 abajo, 2 izquierda, 3 derecha
	ret			;9600
sale_a_la_derecha:
	ld a,(0dc07h)		;9601   ; a la derecha: 0, paso; 1, piedra que se rompe; FFh, muro
	and a			;9604   ; ¿libre a la derecha?
	jr nz,sale_hacia_arriba		;9605
	ld (ix+002h),003h		;9607   ; la balsa: hacia donde va: 0 arriba, 1 abajo, 2 izquierda, 3 derecha
	ret			;960b
devuelve_el_agua:		; Lo que habia debajo de la balsa
	ld a,(ix+006h)		;960c   ; la balsa: 1, esta
	and a			;960f
	ret z			;9610
	ld b,(ix+001h)		;9611   ; la balsa: su fila
	ld c,(ix+000h)		;9614   ; la balsa: su columna
	call mira_alrededor_2		;9617   ; donde esta en el mapa
	ld d,h			;961a
	ld e,l			;961b
	push ix		;961c
	pop hl			;961e
	ld bc,00008h		;961f   ; lo que tapa se guarda a partir de su noveno byte
	add hl,bc			;9622
	ex de,hl			;9623
	call cuatro_caracteres		;9624   ; una fila de la balsa
	call cuatro_caracteres		;9627   ; una fila de la balsa
	call cuatro_caracteres		;962a   ; una fila de la balsa
	call cuatro_caracteres		;962d   ; una fila de la balsa
	ret			;9630
cuatro_caracteres:
	ld b,004h		;9631
uno_mas:
	ld a,(de)			;9633
	ld (hl),a			;9634
	inc hl			;9635
	inc de			;9636
	djnz uno_mas		;9637
	ld bc,00044h		;9639   ; la fila siguiente
	add hl,bc			;963c
	ret			;963d
guarda_lo_de_debajo:
	ld a,(ix+006h)		;963e   ; la balsa: 1, esta
	and a			;9641
	ret z			;9642
	ld b,(ix+001h)		;9643   ; la balsa: su fila
	ld c,(ix+000h)		;9646   ; la balsa: su columna
	call mira_alrededor_2		;9649   ; Lo mismo que 8CAF, sin escaleras: para el agua y la lava
	ld d,h			;964c
	ld e,l			;964d
	push ix		;964e
	pop hl			;9650
	ld bc,00008h		;9651
	add hl,bc			;9654
	ex de,hl			;9655
	call cuatro_de_ida		;9656   ; una fila de la balsa
	call cuatro_de_ida		;9659   ; una fila de la balsa
	call cuatro_de_ida		;965c   ; una fila de la balsa
	call cuatro_de_ida		;965f   ; una fila de la balsa
	ret			;9662
cuatro_de_ida:
	ld b,004h		;9663
otro_de_ida:
	ld a,(hl)			;9665
	ld (de),a			;9666
	inc hl			;9667   ; uno a uno
	inc de			;9668
	djnz otro_de_ida		;9669
	ld bc,00044h		;966b
	add hl,bc			;966e
	ret			;966f
pinta_la_balsa:		; De 4 por 4
	ld a,(ix+006h)		;9670   ; la balsa: 1, esta
	and a			;9673
	ret z			;9674
	ld b,(ix+001h)		;9675   ; la balsa: su fila
	ld c,(ix+000h)		;9678   ; la balsa: su columna
	call mira_alrededor_2		;967b   ; Lo mismo que 8CAF, sin escaleras: para el agua y la lava
	ld a,(ix+002h)		;967e   ; la balsa: hacia donde va: 0 arriba, 1 abajo, 2 izquierda, 3 derecha
	cp 002h		;9681   ; de lado o de arriba abajo
	jr c,la_otra_balsa		;9683
	ld d,029h		;9685   ; la tumbada
	call fila_de_la_balsa		;9687   ; sus cuatro caracteres
	ld bc,00045h		;968a
	add hl,bc			;968d
	ld d,02bh		;968e
	call fila_de_la_balsa		;9690   ; sus cuatro caracteres
	add hl,bc			;9693
	ld d,02dh		;9694
	call fila_de_la_balsa		;9696   ; sus cuatro caracteres
	add hl,bc			;9699
	ld d,02fh		;969a
	call fila_de_la_balsa		;969c   ; sus cuatro caracteres
	ret			;969f
fila_de_la_balsa:
	ld (hl),d			;96a0   ; el mismo par de caracteres, dos veces
	inc hl			;96a1
	inc d			;96a2   ; la otra mitad
	ld (hl),d			;96a3
	dec d			;96a4   ; y otra vez la primera
	inc hl			;96a5
	ld (hl),d			;96a6
	inc d			;96a7
	inc hl			;96a8
	ld (hl),d			;96a9
	ret			;96aa
la_otra_balsa:
	ld d,021h		;96ab
	call fila_de_la_otra		;96ad   ; sus cuatro caracteres
	ld bc,00044h		;96b0   ; la fila siguiente
	add hl,bc			;96b3
	call fila_de_la_otra		;96b4   ; sus cuatro caracteres
	add hl,bc			;96b7
	ld d,021h		;96b8
	call fila_de_la_otra		;96ba   ; sus cuatro caracteres
	add hl,bc			;96bd
	call fila_de_la_otra		;96be   ; sus cuatro caracteres
	ret			;96c1
fila_de_la_otra:
	push bc			;96c2
	ld b,004h		;96c3
otro_caracter_de_la_otra:
	ld (hl),d			;96c5
	inc hl			;96c6
	inc d			;96c7   ; cuatro caracteres seguidos
	djnz otro_caracter_de_la_otra		;96c8
	pop bc			;96ca
	ret			;96cb

; ----------------------------------------------------------------------
; DATOS cruces_del_agua: 22 sitios: fila, columna y por donde se puede ir, en
;   dos juegos
;   0x96cc..0x9724  (88 bytes)
DATA_cruces_del_agua:
	defb 001h,001h,008h,002h,001h,01fh,002h,00ch,001h,031h,004h,002h,00dh,00dh,002h,008h	; 96cc  .........1......
	defb 00dh,01fh,004h,004h,00dh,031h,001h,00ah,00dh,043h,004h,002h,01fh,001h,001h,00ah	; 96dc  .....1...C......
	defb 01fh,00dh,004h,009h,01fh,01fh,005h,00ah,01fh,031h,00dh,002h,01fh,043h,001h,006h	; 96ec  .........1...C..
	defb 02bh,001h,001h,008h,02bh,01fh,005h,002h,037h,001h,008h,002h,037h,01fh,001h,00ch	; 96fc  +...+...7...7...
	defb 037h,031h,009h,006h,037h,043h,003h,004h,043h,001h,001h,008h,043h,031h,005h,008h	; 970c  71..7C..C...C1..
	defb 043h,043h,004h,001h,043h,019h,004h,008h	; 971c  CC..C...

; ======================================================================
; CODIGO 0x9724..0x9962  (574 bytes)
; ======================================================================


mira_alrededor_de_la_balsa:
	ld hl,0c000h		;9724   ; el mapa, 72 por 78
	ld de,00048h		;9727   ; 72 columnas: una fila del mapa
	and a			;972a
	sbc hl,de		;972b
	inc b			;972d
busca_la_fila_3:
	add hl,de			;972e
	djnz busca_la_fila_3		;972f
	add hl,bc			;9731
	push hl			;9732
	call encima_de_la_balsa		;9733   ; encima
	pop hl			;9736
	push hl			;9737
	call derecha_de_la_balsa		;9738   ; a la derecha
	pop hl			;973b
	push hl			;973c
	call izquierda_de_la_balsa		;973d   ; a la izquierda
	pop hl			;9740
	push hl			;9741
	call debajo_de_la_balsa		;9742   ; debajo
	pop hl			;9745
	ret			;9746
clase_de_uno:
	ld a,d			;9747
	call clase_3		;9748
	ld a,b			;974b
	ret			;974c
clase_3:
	ld b,000h		;974d
	cp 043h		;974f   ; ¿piedra o muro?
	jr nc,no_hay_paso_3		;9751
	set 0,b		;9753
	ret			;9755
no_hay_paso_3:
	ld b,030h		;9756
	ret			;9758
derecha_de_la_balsa:
	ld b,004h		;9759   ; la balsa mide cuatro
cuatro_mas_alla:
	inc hl			;975b
	djnz cuatro_mas_alla		;975c   ; cuatro columnas
	ld d,(hl)			;975e
	call clase_de_uno		;975f   ; de que clase es
	cp 008h		;9762
	jr c,paso_a_la_derecha_3		;9764
	ld a,0ffh		;9766   ; un muro
apunta_la_derecha_3:
	ld (0dc07h),a		;9768   ; a la derecha: 0, paso; 1, piedra que se rompe; FFh, muro
	ret			;976b
paso_a_la_derecha_3:
	xor a			;976c
	jr apunta_la_derecha_3		;976d
izquierda_de_la_balsa:
	dec hl			;976f
	ld d,(hl)			;9770   ; lo que hay a un lado
	call clase_de_uno		;9771   ; de que clase es
	cp 008h		;9774
	jr c,paso_a_la_izquierda_3		;9776
	ld a,0ffh		;9778   ; un muro
apunta_la_izquierda_3:
	ld (0dc08h),a		;977a   ; a la izquierda: 0, paso; 1, piedra que se rompe; FFh, muro
	ret			;977d
paso_a_la_izquierda_3:
	xor a			;977e
	jr apunta_la_izquierda_3		;977f
debajo_de_la_balsa:
	ld bc,00120h		;9781   ; cuatro filas mas abajo
	add hl,bc			;9784
	ld d,(hl)			;9785
	call clase_de_uno		;9786   ; de que clase es
	cp 008h		;9789
	jr c,paso_debajo_3		;978b
	cp 010h		;978d
	jr c,otra_cosa_debajo_3		;978f
	ld a,0ffh		;9791   ; suelo
apunta_debajo_3:
	ld (0dc09h),a		;9793   ; debajo: 0, paso; lo demas, no
	ret			;9796
paso_debajo_3:
	xor a			;9797
	jr apunta_debajo_3		;9798
otra_cosa_debajo_3:
	ld a,001h		;979a
	jr apunta_debajo_3		;979c
encima_de_la_balsa:
	ld bc,00090h		;979e   ; dos filas
	and a			;97a1
	sbc hl,bc		;97a2
	ld d,(hl)			;97a4
	call clase_de_uno		;97a5   ; de que clase es
	cp 008h		;97a8
	jr c,paso_encima_3		;97aa
	cp 010h		;97ac
	jr c,otra_cosa_encima_3		;97ae
	ld a,0ffh		;97b0   ; techo
apunta_encima_3:
	ld (0dc0ah),a		;97b2   ; encima: 0, paso; lo demas, no
	ret			;97b5
paso_encima_3:
	xor a			;97b6
	jr apunta_encima_3		;97b7
otra_cosa_encima_3:
	ld a,001h		;97b9
	jr apunta_encima_3		;97bb
busca_los_carambanos:		; Apunta donde esta cada punta del mapa
	ld iy,0e000h		;97bd   ; los carambanos: fila, columna y paso
	ld hl,0c000h		;97c1   ; el mapa, 72 por 78
	ld b,04eh		;97c4   ; 78 filas
	ld e,000h		;97c6
otra_fila_del_mapa:
	push bc			;97c8
	call mira_la_fila		;97c9
	inc e			;97cc   ; la fila siguiente
	pop bc			;97cd
	djnz otra_fila_del_mapa		;97ce
	ret			;97d0
mira_la_fila:
	ld b,048h		;97d1
	ld d,000h		;97d3
mira_la_fila_p1:
	ld a,(hl)			;97d5
	cp 035h		;97d6   ; una punta
	jr z,apunta_el_carambano		;97d8
	cp 037h		;97da   ; o la otra
	jr z,apunta_el_carambano		;97dc
siguiente_caracter:
	inc d			;97de
	inc hl			;97df
	djnz mira_la_fila_p1		;97e0
	ret			;97e2
apunta_el_carambano:
	ld (iy+000h),e		;97e3   ; su fila
	ld (iy+001h),d		;97e6   ; su columna
	ld (iy+002h),000h		;97e9   ; quieto
	inc iy		;97ed
	inc iy		;97ef
	inc iy		;97f1
	jr siguiente_caracter		;97f3
azar:		; Con el registro R, dos veces
	push bc			;97f5
	ld a,r		;97f6   ; el refresco de la memoria, que no para de correr
	add a,a			;97f8   ; por 2
	ld b,a			;97f9
	ld a,r		;97fa
	add a,b			;97fc
	pop bc			;97fd
	ret			;97fe

; ----------------------------------------------------------------------
; ===== LOS CUATRO PISOS =====
; ----------------------------------------------------------------------
piso_1_las_escaleras:
	ld a,(0dce4h)		;97ff   ; la dificultad: lo que corren los bichos y lo que caen los carambanos. No la sube nadie: siempre es cero
	ld h,a			;9802
	ld e,0ffh		;9803
	call multiplica		;9805   ; cuanto mas dificil, menos espera
	ex de,hl			;9808
	ld hl,00f00h		;9809
	sbc hl,de		;980c
	call espera		;980e   ; HL vueltas
	call pinta_al_hombre		;9811   ; y centra la pantalla en el
	call pinta_el_mapa		;9814   ; 24 por 24 caracteres, desde la esquina
	ld a,000h		;9817
	call pinta_a_un_bicho		;9819   ; A, cual. Si se sale de la vista, deja de estar
	ld a,001h		;981c
	call pinta_a_un_bicho		;981e   ; A, cual. Si se sale de la vista, deja de estar
	ld a,002h		;9821
	call pinta_a_un_bicho		;9823   ; A, cual. Si se sale de la vista, deja de estar
	ld a,(0dc2eh)		;9826   ; lo que falta para mover al primer bicho, o los carambanos
	dec a			;9829
	ld (0dc2eh),a		;982a   ; lo que falta para mover al primer bicho, o los carambanos
	jr nz,el_segundo_bicho		;982d
	ld a,(0dc12h)		;982f   ; el primer bicho: hacia donde va
	cp 002h		;9832   ; ¿va a la izquierda?
	jr c,bicho_rapido		;9834
	ld a,002h		;9836
	jr mueve_al_primer_bicho		;9838
bicho_rapido:
	ld a,001h		;983a   ; empieza en 1
mueve_al_primer_bicho:
	ld (0dc2eh),a		;983c   ; lo que falta para mover al primer bicho, o los carambanos
	ld ix,0dc10h		;983f   ; el primer bicho: columna, fila, hacia donde, si esta, su paso
	call mueve_a_un_bicho		;9843   ; Cae si no tiene suelo; si lo tiene, anda hasta que choca
el_segundo_bicho:
	ld a,(0dc2fh)		;9846   ; lo que falta para mover al segundo
	dec a			;9849
	ld (0dc2fh),a		;984a   ; lo que falta para mover al segundo
	jr nz,el_tercer_bicho		;984d
	ld a,(0dc1ah)		;984f   ; el segundo bicho: hacia donde va
	cp 002h		;9852   ; ¿va a la izquierda?
	jr c,segundo_rapido		;9854
	ld a,002h		;9856
	jr mueve_al_segundo_bicho		;9858
segundo_rapido:
	ld a,001h		;985a   ; empieza en 1
mueve_al_segundo_bicho:
	ld (0dc2fh),a		;985c   ; lo que falta para mover al segundo
	ld ix,0dc18h		;985f   ; el segundo bicho: columna, fila, hacia donde, si esta, su paso
	call mueve_a_un_bicho		;9863   ; Cae si no tiene suelo; si lo tiene, anda hasta que choca
el_tercer_bicho:
	ld a,(0dc30h)		;9866   ; lo que falta para mover al tercero
	dec a			;9869
	ld (0dc30h),a		;986a   ; lo que falta para mover al tercero
	jr nz,mueve_al_hombre_1		;986d
	ld a,(0dc22h)		;986f   ; el tercer bicho: hacia donde va
	cp 002h		;9872   ; ¿va a la izquierda?
	jr c,tercero_rapido		;9874
	ld a,002h		;9876
	jr mueve_al_tercer_bicho		;9878
tercero_rapido:
	ld a,001h		;987a   ; empieza en 1
mueve_al_tercer_bicho:
	ld (0dc30h),a		;987c   ; lo que falta para mover al tercero
	ld ix,0dc20h		;987f   ; el tercer bicho: columna, fila, hacia donde, si esta, su paso
	call mueve_a_un_bicho		;9883   ; Cae si no tiene suelo; si lo tiene, anda hasta que choca
mueve_al_hombre_1:
	ld a,(0dc3ch)		;9886   ; lo que falta para mover al hombre
	dec a			;9889
	ld (0dc3ch),a		;988a   ; lo que falta para mover al hombre
	jr nz,acaba_la_vuelta_1		;988d
	ld a,002h		;988f   ; empieza en 2
	ld (0dc3ch),a		;9891   ; lo que falta para mover al hombre
	ld a,(0db99h)		;9894   ; la fila del hombre en el mapa, de 0 a 77
	ld b,a			;9897
	ld a,(0db98h)		;9898   ; la columna del hombre en el mapa, de 0 a 71
	ld c,a			;989b
	call mira_alrededor		;989c   ; B y C, la fila y la columna: que hay en los cuatro lados y debajo
	call mira_la_palanca		;989f   ; HL, donde esta en el mapa
acaba_la_vuelta_1:
	call lo_tocan_los_bichos		;98a2   ; ¿alguno de los tres?
	ld a,(0dc2ah)		;98a5   ; como va el piso: 0, sigue; 1, muere; FFh, ha llegado
	cp 001h		;98a8   ; ¿ha muerto?
	jp z,ha_muerto		;98aa   ; un hombre menos
	inc a			;98ad
	jp z,piso_hecho		;98ae   ; al siguiente
	jp piso_1_las_escaleras		;98b1
piso_2_el_agua:
	ld a,002h		;98b4   ; empieza en 2
	ld (0dc58h),a		;98b6   ; lo que falta para mover las balsas, o la lava
	ld (0dce0h),a		;98b9   ; cual de las cuatro posturas del agua
	call azar		;98bc   ; Con el registro R, dos veces
	cp 055h		;98bf   ; un tercio de las veces cada pareja
	jr c,pareja_3		;98c1
	cp 0aah		;98c3
	jr c,pareja_2		;98c5
	ld hl,09962h		;98c7   ; tapones
	jr pon_los_tapones		;98ca   ; Dos, al azar entre tres parejas de sitios de la segunda isla
pareja_2:
	ld hl,09966h		;98cc
	jr pon_los_tapones		;98cf   ; Dos, al azar entre tres parejas de sitios de la segunda isla
pareja_3:
	ld hl,0996ah		;98d1
pon_los_tapones:		; Dos, al azar entre tres parejas de sitios de la segunda isla
	push hl			;98d4
	call pon_un_tapon		;98d5   ; Cuatro caracteres de ladrillo, del 53h al 56h: por ahi no se pasa
	pop hl			;98d8
	inc hl			;98d9
	inc hl			;98da
	call pon_un_tapon		;98db   ; Cuatro caracteres de ladrillo, del 53h al 56h: por ahi no se pasa
vuelta_del_piso_2:
	ld a,(0dce2h)		;98de   ; lo que le queda de salto
	and a			;98e1   ; ¿esta saltando?
	jr nz,sigue_el_salto		;98e2
	call mira_el_boton		;98e4   ; El espacio o el del mando: A, si esta apretado
	and a			;98e7
	jr z,mueve_al_hombre_2		;98e8
	call suena_el_salto		;98ea
	ld a,009h		;98ed   ; nueve vueltas de salto: cuatro o cinco casillas
sigue_el_salto:
	dec a			;98ef
	ld (0dce2h),a		;98f0   ; lo que le queda de salto
mueve_al_hombre_2:
	ld a,(0dc3ch)		;98f3   ; lo que falta para mover al hombre
	dec a			;98f6
	ld (0dc3ch),a		;98f7   ; lo que falta para mover al hombre
	jr nz,acaba_la_vuelta_2		;98fa
	ld a,002h		;98fc   ; empieza en 2
	ld (0dc3ch),a		;98fe   ; lo que falta para mover al hombre
	ld a,(0dce2h)		;9901   ; lo que le queda de salto
	and a			;9904   ; ¿esta saltando?
	jr z,andando_en_el_agua		;9905
	call mira_donde_esta		;9907   ; los cuatro lados
	call salto		;990a   ; Una casilla por vez hacia donde mira, si no hay muro
	jr acaba_la_vuelta_2		;990d
andando_en_el_agua:
	call mira_donde_esta		;990f   ; los cuatro lados
	call mira_la_palanca		;9912   ; HL, donde esta en el mapa
acaba_la_vuelta_2:
	call mira_donde_esta		;9915   ; los cuatro lados
	ld a,(0dce2h)		;9918   ; lo que le queda de salto
	and a			;991b   ; ¿esta saltando?
	call z,se_ahoga		;991c   ; Si alguno de sus cuatro caracteres es agua
	call mueve_el_agua		;991f   ; Y cada cinco veces, las balsas
	call pinta_al_hombre		;9922   ; y centra la pantalla en el
	call pinta_el_mapa		;9925   ; 24 por 24 caracteres, desde la esquina
	call lo_tocan_los_bichos		;9928   ; ¿alguno de los tres?
	ld a,(0dc2ah)		;992b   ; como va el piso: 0, sigue; 1, muere; FFh, ha llegado
	cp 001h		;992e   ; ¿ha muerto?
	jp z,ha_muerto		;9930   ; un hombre menos
	cp 0ffh		;9933   ; ¿ha llegado a la salida?
	jp z,piso_hecho		;9935   ; al siguiente
	jp vuelta_del_piso_2		;9938
pon_un_tapon:		; Cuatro caracteres de ladrillo, del 53h al 56h: por ahi no se pasa
	ld b,(hl)			;993b   ; la fila
	inc hl			;993c
	ld c,(hl)			;993d   ; la columna
	ld hl,0c000h		;993e   ; el mapa, 72 por 78
	ld de,00048h		;9941   ; 72 columnas: una fila del mapa
busca_la_fila_4:
	add hl,de			;9944
	djnz busca_la_fila_4		;9945
	add hl,bc			;9947
	ld (hl),053h		;9948   ; un ladrillo
	inc hl			;994a
	ld (hl),054h		;994b
	ld de,00047h		;994d   ; una fila mas abajo, una columna menos
	add hl,de			;9950
	ld (hl),055h		;9951
	inc hl			;9953
	ld (hl),056h		;9954
	ret			;9956
mira_donde_esta:
	ld a,(0db99h)		;9957   ; la fila del hombre en el mapa, de 0 a 77
	ld b,a			;995a
	ld a,(0db98h)		;995b   ; la columna del hombre en el mapa, de 0 a 71
	ld c,a			;995e
	jp mira_alrededor_2		;995f   ; Lo mismo que 8CAF, sin escaleras: para el agua y la lava

; ----------------------------------------------------------------------
; DATOS tapones: Tres parejas de sitios del piso 2, fila y columna: se usa una
;   0x9962..0x996e  (12 bytes)
DATA_tapones:
	defb 018h,026h,01ch,026h,018h,026h,01ah,024h,01ah,024h,01ch,026h	; 9962  .&.&.&.$.$.&

; ======================================================================
; CODIGO 0x996e..0x9c62  (756 bytes)
; ======================================================================


piso_3_el_hielo:
	call busca_los_carambanos		;996e   ; Apunta donde esta cada punta del mapa
vuelta_del_piso_3:
	ld hl,00100h		;9971
	call espera		;9974   ; HL vueltas
	call pinta_al_hombre		;9977   ; y centra la pantalla en el
	call pinta_el_mapa		;997a   ; 24 por 24 caracteres, desde la esquina
	ld a,(0dc2eh)		;997d   ; lo que falta para mover al primer bicho, o los carambanos
	dec a			;9980
	ld (0dc2eh),a		;9981   ; lo que falta para mover al primer bicho, o los carambanos
	jr nz,mueve_al_hombre_3		;9984
	ld a,001h		;9986   ; empieza en 1
	ld (0dc2eh),a		;9988   ; lo que falta para mover al primer bicho, o los carambanos
	xor a			;998b
	call mueve_los_carambanos		;998c
mueve_al_hombre_3:
	ld a,(0dc3ch)		;998f   ; lo que falta para mover al hombre
	dec a			;9992
	ld (0dc3ch),a		;9993   ; lo que falta para mover al hombre
	jr nz,acaba_la_vuelta_3		;9996
	ld a,002h		;9998   ; empieza en 2
	ld (0dc3ch),a		;999a   ; lo que falta para mover al hombre
	call mueve_en_el_hielo		;999d
acaba_la_vuelta_3:
	call le_da_un_carambano		;99a0   ; Si alguno de sus cuatro caracteres es la punta
	call lo_tocan_los_bichos		;99a3   ; ¿alguno de los tres?
	ld a,(0dc2ah)		;99a6   ; como va el piso: 0, sigue; 1, muere; FFh, ha llegado
	cp 001h		;99a9   ; ¿ha muerto?
	jp z,ha_muerto		;99ab   ; un hombre menos
	inc a			;99ae
	jp z,piso_hecho		;99af   ; al siguiente
	jr vuelta_del_piso_3		;99b2
piso_4_la_lava:
	call coloca_a_los_perseguidores		;99b4
	xor a			;99b7   ; a cero
	ld (0dce2h),a		;99b8   ; lo que le queda de salto
	ld (0dc5ah),a		;99bb   ; por donde va la lava
	inc a			;99be
	ld (0dc5bh),a		;99bf   ; lo que espera la lava arriba del todo
	ld (0dc58h),a		;99c2   ; lo que falta para mover las balsas, o la lava
vuelta_del_piso_4:
	ld hl,00f10h		;99c5
	call espera		;99c8   ; HL vueltas
	call pinta_al_hombre		;99cb   ; y centra la pantalla en el
	call pinta_el_mapa		;99ce   ; 24 por 24 caracteres, desde la esquina
	ld a,001h		;99d1
	call pinta_a_un_perseguidor		;99d3   ; A, cual
	xor a			;99d6
	call pinta_a_un_perseguidor		;99d7   ; A, cual
	ld a,002h		;99da
	call pinta_a_un_perseguidor		;99dc   ; A, cual
	ld a,(0dce2h)		;99df   ; lo que le queda de salto
	and a			;99e2   ; ¿esta saltando?
	jr nz,sigue_el_salto_4		;99e3
	call mira_el_boton		;99e5   ; El espacio o el del mando: A, si esta apretado
	and a			;99e8
	jr z,perseguidor_1		;99e9
	call suena_el_salto		;99eb
	ld a,00ah		;99ee   ; diez vueltas de salto: cinco casillas
sigue_el_salto_4:
	dec a			;99f0
	ld (0dce2h),a		;99f1   ; lo que le queda de salto
perseguidor_1:
	ld a,(0dc2eh)		;99f4   ; lo que falta para mover al primer bicho, o los carambanos
	dec a			;99f7
	ld (0dc2eh),a		;99f8   ; lo que falta para mover al primer bicho, o los carambanos
	jr nz,perseguidor_2		;99fb
	ld a,003h		;99fd   ; empieza en 3
	ld (0dc2eh),a		;99ff   ; lo que falta para mover al primer bicho, o los carambanos
	ld a,000h		;9a02
	call mueve_a_un_perseguidor		;9a04   ; A, cual
perseguidor_2:
	ld a,(0dc2fh)		;9a07   ; lo que falta para mover al segundo
	dec a			;9a0a
	ld (0dc2fh),a		;9a0b   ; lo que falta para mover al segundo
	jr nz,perseguidor_3		;9a0e
	ld a,004h		;9a10   ; empieza en 4
	ld (0dc2fh),a		;9a12   ; lo que falta para mover al segundo
	ld a,002h		;9a15
	call mueve_a_un_perseguidor		;9a17   ; A, cual
perseguidor_3:
	ld a,(0dc30h)		;9a1a   ; lo que falta para mover al tercero
	dec a			;9a1d
	ld (0dc30h),a		;9a1e   ; lo que falta para mover al tercero
	jr nz,mueve_al_hombre_4		;9a21
	ld a,002h		;9a23   ; empieza en 2
	ld (0dc30h),a		;9a25   ; lo que falta para mover al tercero
	ld a,001h		;9a28
	call mueve_a_un_perseguidor		;9a2a   ; A, cual
mueve_al_hombre_4:
	ld a,(0dc3ch)		;9a2d   ; lo que falta para mover al hombre
	dec a			;9a30
	ld (0dc3ch),a		;9a31   ; lo que falta para mover al hombre
	jr nz,acaba_la_vuelta_4		;9a34
	ld a,002h		;9a36   ; empieza en 2
	ld (0dc3ch),a		;9a38   ; lo que falta para mover al hombre
	ld a,(0db99h)		;9a3b   ; la fila del hombre en el mapa, de 0 a 77
	ld b,a			;9a3e
	ld a,(0db98h)		;9a3f   ; la columna del hombre en el mapa, de 0 a 71
	ld c,a			;9a42
	call mira_alrededor_2		;9a43   ; Lo mismo que 8CAF, sin escaleras: para el agua y la lava
	ld a,(0dce2h)		;9a46   ; lo que le queda de salto
	and a			;9a49   ; ¿esta saltando?
	jr nz,saltando_en_la_lava		;9a4a
	call mira_la_palanca		;9a4c   ; HL, donde esta en el mapa
	jr acaba_la_vuelta_4		;9a4f
saltando_en_la_lava:
	call salto		;9a51   ; Una casilla por vez hacia donde mira, si no hay muro
acaba_la_vuelta_4:
	call mueve_la_lava		;9a54
	ld a,(0db98h)		;9a57   ; la columna del hombre en el mapa, de 0 a 71
	ld c,a			;9a5a
	ld a,(0db99h)		;9a5b   ; la fila del hombre en el mapa, de 0 a 77
	ld b,a			;9a5e
	call mira_alrededor_2		;9a5f   ; Lo mismo que 8CAF, sin escaleras: para el agua y la lava
	ld a,(0dce2h)		;9a62   ; lo que le queda de salto
	and a			;9a65   ; ¿esta saltando?
	push af			;9a66
	call z,se_quema		;9a67   ; Si toca lava y no esta saltando
	pop af			;9a6a
	call z,lo_tocan_los_bichos		;9a6b
	ld a,(0dc2ah)		;9a6e   ; como va el piso: 0, sigue; 1, muere; FFh, ha llegado
	cp 001h		;9a71   ; ¿ha muerto?
	jp z,ha_muerto		;9a73   ; un hombre menos
	inc a			;9a76
	jp z,piso_hecho		;9a77   ; al siguiente
	jp vuelta_del_piso_4		;9a7a
se_quema:		; Si toca lava y no esta saltando
	call es_lava		;9a7d   ; los cuatro caracteres que ocupa
	inc hl			;9a80
	call es_lava		;9a81
	ld de,00047h		;9a84   ; una fila mas abajo, una columna menos
	add hl,de			;9a87
	call es_lava		;9a88
	inc hl			;9a8b
es_lava:
	ld a,(hl)			;9a8c
	cp 01dh		;9a8d   ; los de la lava, de 1Dh a 20h
	jr c,no_es_lava		;9a8f
	cp 021h		;9a91
	jr nc,no_es_lava		;9a93
	ld a,001h		;9a95   ; muere
	ld (0dc2ah),a		;9a97   ; como va el piso: 0, sigue; 1, muere; FFh, ha llegado
	ret			;9a9a
no_es_lava:
	ret			;9a9b
pinta_a_un_bicho:		; A, cual. Si se sale de la vista, deja de estar
	cp 001h		;9a9c
	jr z,pinta_al_segundo		;9a9e
	cp 002h		;9aa0
	jr z,pinta_al_tercero		;9aa2
	ld hl,03b40h		;9aa4   ; el dibujo del sprite 26
	ld ix,0dc20h		;9aa7   ; el tercer bicho: columna, fila, hacia donde, si esta, su paso
	jr si_se_ve		;9aab
pinta_al_segundo:
	ld hl,03b50h		;9aad   ; el dibujo del sprite 26
	ld ix,0dc18h		;9ab0   ; el segundo bicho: columna, fila, hacia donde, si esta, su paso
	jr si_se_ve		;9ab4
pinta_al_tercero:
	ld hl,03b60h		;9ab6   ; el dibujo del sprite 27
	ld ix,0dc10h		;9ab9   ; el primer bicho: columna, fila, hacia donde, si esta, su paso
si_se_ve:
	ld a,(ix+003h)		;9abd   ; el bicho: 1, esta
	and a			;9ac0
	ret z			;9ac1
	ld d,02ch		;9ac2
	ld a,(ix+000h)		;9ac4   ; el bicho: su columna
	inc a			;9ac7
	ld b,a			;9ac8
	ld a,(0dc02h)		;9ac9   ; la columna del mapa donde empieza la pantalla
	cp b			;9acc
	jr nc,se_ha_salido		;9acd
	add a,017h		;9acf
	cp b			;9ad1
	jp c,se_ha_salido		;9ad2
	ld a,(ix+001h)		;9ad5   ; el bicho: su fila
	inc a			;9ad8
	ld b,a			;9ad9
	ld a,(0dc03h)		;9ada   ; la fila del mapa donde empieza la pantalla
	cp b			;9add
	jp nc,se_ha_salido		;9ade
	add a,017h		;9ae1
	cp b			;9ae3
	jp c,se_ha_salido		;9ae4
	ld a,(0dc03h)		;9ae7   ; la fila del mapa donde empieza la pantalla
	ld b,a			;9aea
	ld a,(ix+001h)		;9aeb   ; el bicho: su fila
	sub b			;9aee
	sla a		;9aef   ; por ocho: de caracteres a puntos
	sla a		;9af1
	sla a		;9af3
	call 0004dh		;9af5   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;9af8
	ld a,(0dc02h)		;9af9   ; la columna del mapa donde empieza la pantalla
	ld b,a			;9afc
	ld a,(ix+000h)		;9afd   ; el bicho: su columna
	sub b			;9b00
	sla a		;9b01   ; por ocho: de caracteres a puntos
	sla a		;9b03
	sla a		;9b05
	call 0004dh		;9b07   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;9b0a
	ld a,(ix+004h)		;9b0b   ; el bicho: su paso
	add a,d			;9b0e
	sla a		;9b0f
	sla a		;9b11
	call 0004dh		;9b13   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;9b16
	ld a,008h		;9b17
	call 0004dh		;9b19   ; BIOS WRTVRM - Writes data in VRAM
	ret			;9b1c
se_ha_salido:
	ld a,0d1h		;9b1d   ; fuera de la pantalla
	call 0004dh		;9b1f   ; BIOS WRTVRM - Writes data in VRAM
	ld (ix+003h),000h		;9b22   ; el bicho: 1, esta
	ret			;9b26
mueve_a_un_bicho:		; Cae si no tiene suelo; si lo tiene, anda hasta que choca
	ld a,(ix+004h)		;9b27   ; el bicho: su paso
	inc a			;9b2a
	and 001h		;9b2b
	ld (ix+004h),a		;9b2d   ; el bicho: su paso
	ld a,(ix+003h)		;9b30   ; el bicho: 1, esta
	and a			;9b33
	jr z,sale_un_bicho		;9b34   ; Por arriba de la pantalla, en una columna al azar donde quepa
	ld b,(ix+001h)		;9b36   ; el bicho: su fila
	ld c,(ix+000h)		;9b39   ; el bicho: su columna
	call mira_alrededor		;9b3c   ; B y C, la fila y la columna: que hay en los cuatro lados y debajo
	ld a,(0dc09h)		;9b3f   ; debajo: 0, paso; lo demas, no
	and a			;9b42   ; ¿libre debajo?
	jr z,bicho_cae		;9b43
	ld a,(0dc06h)		;9b45   ; 1, tiene donde pisar
	and a			;9b48   ; ¿pisa algo?
	jr nz,bicho_con_suelo		;9b49
bicho_cae:
	inc (ix+001h)		;9b4b   ; el bicho: su fila
	ld (ix+002h),001h		;9b4e   ; el bicho: hacia donde va
	ret			;9b52
bicho_con_suelo:
	ld a,(ix+002h)		;9b53   ; el bicho: hacia donde va
	cp 002h		;9b56
	jr z,bicho_a_la_izquierda		;9b58
	jr bicho_a_la_derecha		;9b5a
bicho_a_la_derecha:
	ld a,(0dc07h)		;9b5c   ; a la derecha: 0, paso; 1, piedra que se rompe; FFh, muro
	and a			;9b5f   ; ¿libre a la derecha?
	jr nz,bicho_cambia		;9b60
	inc (ix+000h)		;9b62   ; el bicho: su columna
	ld (ix+002h),003h		;9b65   ; el bicho: hacia donde va
	xor a			;9b69
	ret			;9b6a
bicho_cambia:
	ld a,(0dc08h)		;9b6b   ; a la izquierda: 0, paso; 1, piedra que se rompe; FFh, muro
	and a			;9b6e   ; ¿libre a la izquierda?
	jr z,bicho_a_la_izquierda		;9b6f
	ret			;9b71
bicho_a_la_izquierda:
	ld a,(0dc08h)		;9b72   ; a la izquierda: 0, paso; 1, piedra que se rompe; FFh, muro
	and a			;9b75   ; ¿libre a la izquierda?
	jr nz,bicho_cambia_2		;9b76
	dec (ix+000h)		;9b78   ; el bicho: su columna
	ld (ix+002h),002h		;9b7b   ; el bicho: hacia donde va
	xor a			;9b7f
	ret			;9b80
bicho_cambia_2:
	ld a,(0dc07h)		;9b81   ; a la derecha: 0, paso; 1, piedra que se rompe; FFh, muro
	and a			;9b84   ; ¿libre a la derecha?
	jr z,bicho_a_la_derecha		;9b85
	ret			;9b87
sale_un_bicho:		; Por arriba de la pantalla, en una columna al azar donde quepa
	ld a,(0dc02h)		;9b88   ; la columna del mapa donde empieza la pantalla
	ld d,a			;9b8b
	ld a,(0dc03h)		;9b8c   ; la fila del mapa donde empieza la pantalla
	and a			;9b8f   ; ¿esta arriba del todo?
	ret z			;9b90
	ld e,a			;9b91
	ld b,00ch		;9b92   ; doce intentos
prueba_otra_columna:
	push bc			;9b94
	push de			;9b95
	ld a,d			;9b96
	cp 048h		;9b97   ; ¿72?
	jr nc,otra_al_azar		;9b99
	call cabe_ahi		;9b9b
otra_al_azar:
	pop de			;9b9e
	call azar		;9b9f   ; Con el registro R, dos veces
	srl a		;9ba2   ; entre 2
	ld d,a			;9ba4
	pop bc			;9ba5
	djnz prueba_otra_columna		;9ba6
	ret			;9ba8
cabe_ahi:
	ld hl,0bfb8h		;9ba9
	ld b,e			;9bac
	inc b			;9bad
	push de			;9bae
	ld de,00048h		;9baf   ; 72 columnas: una fila del mapa
busca_la_fila_5:
	add hl,de			;9bb2   ; fila a fila
	djnz busca_la_fila_5		;9bb3
	pop de			;9bb5
	push de			;9bb6
	ld e,d			;9bb7
	ld d,000h		;9bb8
	add hl,de			;9bba
	ld a,(hl)			;9bbb
	pop de			;9bbc
	cp 043h		;9bbd   ; algo solido
	ret nc			;9bbf
	inc hl			;9bc0
	ld a,(hl)			;9bc1
	cp 043h		;9bc2   ; ¿piedra o muro?
	ret nc			;9bc4
	ld bc,00047h		;9bc5   ; una fila mas abajo, una columna menos
	add hl,bc			;9bc8
	ld a,(hl)			;9bc9
	cp 043h		;9bca   ; ¿piedra o muro?
	ret nc			;9bcc
	inc hl			;9bcd
	ld a,(hl)			;9bce
	cp 043h		;9bcf   ; ¿piedra o muro?
	ret nc			;9bd1
	call azar		;9bd2   ; Con el registro R, dos veces
	cp 07fh		;9bd5
	jr nc,hacia_abajo_o_izquierda		;9bd7
	ld a,002h		;9bd9
nace:
	ld (ix+000h),d		;9bdb   ; el bicho: su columna
	ld (ix+001h),e		;9bde   ; el bicho: su fila
	ld (ix+006h),a		;9be1   ; el bicho: si esta
	ld (ix+003h),001h		;9be4   ; el bicho: 1, esta
	ret			;9be8
hacia_abajo_o_izquierda:
	ld a,001h		;9be9
	jr nace		;9beb
mueve_el_agua:		; Y cada cinco veces, las balsas
	ld a,(0dc58h)		;9bed   ; lo que falta para mover las balsas, o la lava
	dec a			;9bf0
	jr z,toca_mover_las_balsas		;9bf1
	ld (0dc58h),a		;9bf3   ; lo que falta para mover las balsas, o la lava
	ld a,(0db9ah)		;9bf6   ; las vueltas completas a los cuatro pisos. Solo la mira el agua
	ld e,080h		;9bf9
	ld h,a			;9bfb
	call multiplica		;9bfc   ; H por E
	ex de,hl			;9bff
	ld hl,00a00h		;9c00
	sbc hl,de		;9c03
	call espera		;9c05   ; HL vueltas
	ret			;9c08
toca_mover_las_balsas:
	call mueve_las_balsas		;9c09   ; Las borra todas, las mueve y las vuelve a poner; y al hombre con la suya
	ld a,005h		;9c0c   ; empieza en 5
	ld (0dc58h),a		;9c0e   ; lo que falta para mover las balsas, o la lava
	ld a,(0dce0h)		;9c11   ; cual de las cuatro posturas del agua
	inc a			;9c14
	cp 004h		;9c15
	jr nz,otra_postura_del_agua		;9c17
	xor a			;9c19   ; a cero
otra_postura_del_agua:
	ld (0dce0h),a		;9c1a   ; cual de las cuatro posturas del agua
	ld a,(0dce6h)		;9c1d   ; las balsas que toca cambiar
	inc a			;9c20
	ld (0dce6h),a		;9c21   ; las balsas que toca cambiar
	cp 014h		;9c24
	jr nz,cambia_los_dibujos_del_agua		;9c26   ; En los tres tercios
	xor a			;9c28   ; a cero
	ld (0dce6h),a		;9c29   ; las balsas que toca cambiar
	ld a,(0dce5h)		;9c2c   ; cual de las dos listas de direcciones usan las balsas
	inc a			;9c2f
	and 001h		;9c30
	ld (0dce5h),a		;9c32   ; cual de las dos listas de direcciones usan las balsas
cambia_los_dibujos_del_agua:		; En los tres tercios
	ld a,(0dce0h)		;9c35   ; cual de las cuatro posturas del agua
	ld h,a			;9c38
	ld e,080h		;9c39
	call multiplica		;9c3b   ; H por E
	ld de,09c62h		;9c3e   ; agua en movimiento
	add hl,de			;9c41
	ld de,00068h		;9c42
	ld bc,00080h		;9c45
	push hl			;9c48
	push hl			;9c49
	call 0005ch		;9c4a   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld de,00868h		;9c4d
	pop hl			;9c50
	ld bc,00080h		;9c51
	call 0005ch		;9c54   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld de,01068h		;9c57
	pop hl			;9c5a
	ld bc,00080h		;9c5b
	call 0005ch		;9c5e   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ret			;9c61

; ----------------------------------------------------------------------
; DATOS agua_en_movimiento: Cuatro posturas de 128 bytes
;   0x9c62..0x9e62  (512 bytes)
DATA_agua_en_movimiento:
	defb 000h,000h,000h,080h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h	; 9c62  ................
	defb 000h,000h,000h,004h,000h,000h,000h,000h,000h,000h,002h,000h,000h,000h,000h,000h	; 9c72  ................
	defb 000h,000h,000h,001h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h	; 9c82  ................
	defb 000h,000h,000h,000h,010h,000h,000h,000h,010h,000h,000h,000h,000h,000h,000h,000h	; 9c92  ................
	defb 000h,020h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h	; 9ca2  . ..............
	defb 000h,000h,000h,000h,008h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h	; 9cb2  ................
	defb 000h,023h,04ch,010h,023h,024h,049h,04ah,002h,0e1h,018h,004h,0e2h,010h,0c8h,024h	; 9cc2  .#L.#$IJ.......$
	defb 04ah,049h,024h,023h,010h,00ch,083h,040h,024h,0a4h,024h,0c4h,008h,032h,0c4h,000h	; 9cd2  JI$#...@$.$..2..
	defb 000h,000h,000h,010h,000h,000h,000h,000h,000h,000h,000h,080h,000h,000h,000h,000h	; 9ce2  ................
	defb 000h,000h,000h,000h,010h,000h,000h,000h,000h,000h,000h,004h,000h,000h,000h,000h	; 9cf2  ................
	defb 000h,000h,002h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h,000h,000h	; 9d02  ................
	defb 000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,010h,000h,000h,000h	; 9d12  ................
	defb 010h,000h,000h,000h,000h,000h,000h,000h,000h,020h,000h,000h,000h,000h,000h,000h	; 9d22  ......... ......
	defb 000h,000h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,008h,000h,000h,000h	; 9d32  ................
	defb 040h,088h,011h,022h,024h,049h,04ah,04ah,000h,004h,0f2h,008h,004h,0e4h,012h,052h	; 9d42  @.."$IJJ.......R
	defb 04ah,049h,024h,023h,010h,04ch,023h,000h,052h,092h,024h,0c4h,008h,030h,0c1h,002h	; 9d52  JI$#.L#.R.$..0..
	defb 000h,000h,000h,001h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h	; 9d62  ................
	defb 000h,000h,000h,080h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h	; 9d72  ................
	defb 000h,000h,000h,004h,000h,000h,000h,000h,000h,000h,002h,000h,000h,000h,000h,000h	; 9d82  ................
	defb 000h,000h,000h,000h,008h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h	; 9d92  ................
	defb 000h,000h,000h,000h,010h,000h,000h,000h,010h,000h,000h,000h,000h,000h,000h,000h	; 9da2  ................
	defb 000h,020h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h	; 9db2  . ..............
	defb 000h,023h,04ch,010h,023h,024h,025h,024h,002h,0c1h,030h,008h,0c4h,024h,092h,052h	; 9dc2  .#L.#$%$..0..$.R
	defb 024h,013h,008h,047h,020h,018h,087h,040h,052h,092h,024h,0c4h,008h,032h,0c4h,000h	; 9dd2  $..G ..@R.$..2..
	defb 000h,000h,002h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h,000h,000h	; 9de2  ................
	defb 000h,000h,000h,010h,000h,000h,000h,000h,000h,000h,000h,080h,000h,000h,000h,000h	; 9df2  ................
	defb 000h,000h,000h,000h,010h,000h,000h,000h,000h,000h,000h,004h,000h,000h,000h,000h	; 9e02  ................
	defb 000h,020h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h	; 9e12  . ..............
	defb 000h,000h,000h,000h,008h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h	; 9e22  ................
	defb 010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h	; 9e32  ................
	defb 040h,083h,00ch,010h,023h,024h,049h,04ah,000h,0c4h,032h,008h,0c4h,024h,092h,052h	; 9e42  @...#$IJ..2..$.R
	defb 04ah,048h,027h,020h,010h,04fh,020h,000h,052h,052h,092h,024h,044h,088h,011h,002h	; 9e52  JH' .O .RR.$D...

; ======================================================================
; CODIGO 0x9e62..0xa057  (501 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LOS CARAMBANOS =====
; ----------------------------------------------------------------------
mueve_los_carambanos:
	ld iy,0e000h		;9e62   ; los carambanos: fila, columna y paso
	ld b,09eh		;9e66   ; 158
otro_carambano:
	push bc			;9e68
	call un_carambano		;9e69
	inc iy		;9e6c   ; tres bytes cada uno
	inc iy		;9e6e
	inc iy		;9e70
	pop bc			;9e72
	djnz otro_carambano		;9e73
	ret			;9e75
un_carambano:
	ld h,(iy+000h)		;9e76   ; su fila
	ld e,048h		;9e79
	call multiplica		;9e7b   ; H por E
	ld c,(iy+001h)		;9e7e   ; su columna
	ld b,000h		;9e81
	add hl,bc			;9e83
	ld de,0c000h		;9e84   ; el mapa, 72 por 78
	add hl,de			;9e87
	ld a,(iy+002h)		;9e88   ; su paso
	and a			;9e8b
	jr z,empieza_a_temblar		;9e8c   ; Al azar, mas a menudo cuanto mayor es la dificultad
	cp 00ah		;9e8e   ; ya se ha soltado
	jr nc,cae_el_carambano		;9e90
	inc a			;9e92
	ld (iy+002h),a		;9e93
	rra			;9e96   ; entre 4
	rra			;9e97
	jr c,punta_larga		;9e98
	ld a,037h		;9e9a
cambia_la_punta:
	ld (hl),a			;9e9c
	ret			;9e9d
punta_larga:
	ld a,035h		;9e9e
	jr cambia_la_punta		;9ea0
empieza_a_temblar:		; Al azar, mas a menudo cuanto mayor es la dificultad
	ld a,(0dce4h)		;9ea2   ; la dificultad: lo que corren los bichos y lo que caen los carambanos. No la sube nadie: siempre es cero
	inc a			;9ea5
	ld h,a			;9ea6
	ld e,001h		;9ea7
	call multiplica		;9ea9   ; H por E
	push hl			;9eac
	call azar		;9ead   ; Con el registro R, dos veces
	pop hl			;9eb0
	cp l			;9eb1
	ret nc			;9eb2
	ld (iy+002h),001h		;9eb3
	ret			;9eb7
cae_el_carambano:
	ld a,(iy+002h)		;9eb8
	sub 009h		;9ebb   ; lo que ha caido
	ld b,a			;9ebd
	ld de,00048h		;9ebe   ; 72 columnas: una fila del mapa
	and a			;9ec1
	sbc hl,de		;9ec2
busca_la_fila_6:
	add hl,de			;9ec4   ; fila a fila
	djnz busca_la_fila_6		;9ec5
	ld a,(iy+002h)		;9ec7
	inc a			;9eca
	ld (iy+002h),a		;9ecb
	cp 010h		;9ece   ; siete filas
	jr z,vuelve_a_empezar		;9ed0
	cp 00fh		;9ed2
	jr z,se_rompe_en_el_suelo		;9ed4
	ld (hl),035h		;9ed6   ; la punta, una fila mas abajo
	and a			;9ed8
	sbc hl,de		;9ed9
borra_lo_de_antes:
	ld a,(iy+002h)		;9edb
	cp 00bh		;9ede
	ret z			;9ee0
	ld (hl),000h		;9ee1
	ret			;9ee3
se_rompe_en_el_suelo:
	ld (hl),094h		;9ee4   ; los trozos
	and a			;9ee6
	sbc hl,de		;9ee7
	jr borra_lo_de_antes		;9ee9
vuelve_a_empezar:
	and a			;9eeb
	sbc hl,de		;9eec   ; y la de encima
	ld (hl),000h		;9eee
	sbc hl,de		;9ef0
	ld (hl),000h		;9ef2
	ld (iy+002h),000h		;9ef4
	ret			;9ef8

; ----------------------------------------------------------------------
; ===== LA LAVA =====
; ----------------------------------------------------------------------
mueve_la_lava:
	ld a,(0dc58h)		;9ef9   ; lo que falta para mover las balsas, o la lava
	dec a			;9efc
	ld (0dc58h),a		;9efd   ; lo que falta para mover las balsas, o la lava
	jr z,sube_o_baja		;9f00
	ret			;9f02
sube_o_baja:
	ld a,002h		;9f03   ; empieza en 2
	ld (0dc58h),a		;9f05   ; lo que falta para mover las balsas, o la lava
	ld hl,0ca1fh		;9f08
	ld a,(0dc5ah)		;9f0b   ; por donde va la lava
	cp 01ch		;9f0e   ; veintiocho pasos hacia dentro
	jp nc,espera_arriba		;9f10
	inc a			;9f13
	ld (0dc5ah),a		;9f14   ; por donde va la lava
	push hl			;9f17
	call lava_por_la_izquierda		;9f18
	pop hl			;9f1b
	ld a,(0dc5ah)		;9f1c   ; por donde va la lava
	call lava_por_la_derecha		;9f1f
	ld a,(0dc5ah)		;9f22   ; por donde va la lava
	call lava_por_abajo		;9f25
	ld a,(0dc5ah)		;9f28   ; por donde va la lava
	call lava_por_arriba		;9f2b
	ret			;9f2e
lava_por_la_izquierda:
	inc hl			;9f2f
	inc hl			;9f30
	ld c,a			;9f31
	ld b,000h		;9f32
	ld a,024h		;9f34   ; cada paso, una columna mas adentro
	sub c			;9f36
	dec a			;9f37
	ld e,a			;9f38
	ld d,000h		;9f39
	add hl,de			;9f3b
columna_de_lava:
	ld de,00048h		;9f3c   ; 72 columnas: una fila del mapa
	ld a,(0dc5ah)		;9f3f   ; por donde va la lava
	rra			;9f42   ; entre 2
	jr c,columna_par		;9f43
	ld b,003h		;9f45
lava_impar:
	ld (hl),01dh		;9f47   ; la lava, dos caracteres por fila
	add hl,de			;9f49
	ld (hl),01fh		;9f4a
	add hl,de			;9f4c
	djnz lava_impar		;9f4d
	ret			;9f4f
columna_par:
	ld b,003h		;9f50
lava_par:
	ld (hl),01eh		;9f52   ; la otra mitad del dibujo
	add hl,de			;9f54
	ld (hl),020h		;9f55
	add hl,de			;9f57
	djnz lava_par		;9f58
	ret			;9f5a
lava_por_la_derecha:
	ld bc,00024h		;9f5b
	add hl,bc			;9f5e   ; por el otro lado
	ld bc,00006h		;9f5f
	add hl,bc			;9f62
	ld c,a			;9f63
	ld b,000h		;9f64
	add hl,bc			;9f66
	jr columna_de_lava		;9f67
lava_por_abajo:
	ld hl,0cb64h		;9f69
	ld b,a			;9f6c
	inc b			;9f6d
busca_la_fila_7:
	ld de,00048h		;9f6e   ; 72 columnas: una fila del mapa
	add hl,de			;9f71
	djnz busca_la_fila_7		;9f72
	push bc			;9f74
	ld b,003h		;9f75
otra_pareja:
	ld a,(0dc5ah)		;9f77   ; por donde va la lava
	rra			;9f7a   ; entre 2
	jr c,pareja_impar		;9f7b
	ld d,01dh		;9f7d
	jr pon_la_pareja		;9f7f
pareja_impar:
	ld d,01fh		;9f81
pon_la_pareja:
	ld (hl),d			;9f83
	inc hl			;9f84
	inc d			;9f85   ; la otra mitad
	ld (hl),d			;9f86
	inc hl			;9f87
	djnz otra_pareja		;9f88
	pop bc			;9f8a
	ret			;9f8b
lava_por_arriba:
	ld hl,0ca8ch		;9f8c
	ld b,a			;9f8f
	inc b			;9f90
busca_la_fila_8:
	ld de,00048h		;9f91   ; 72 columnas: una fila del mapa
	and a			;9f94
	sbc hl,de		;9f95
	djnz busca_la_fila_8		;9f97
	push bc			;9f99
	ld b,003h		;9f9a
otra_pareja_2:
	ld a,(0dc5ah)		;9f9c   ; por donde va la lava
	rra			;9f9f   ; entre 2
	jr c,pareja_impar_2		;9fa0
	ld d,01dh		;9fa2
	jr pon_la_pareja_2		;9fa4
pareja_impar_2:
	ld d,01fh		;9fa6
pon_la_pareja_2:
	ld (hl),d			;9fa8
	inc hl			;9fa9
	inc d			;9faa   ; la otra mitad
	ld (hl),d			;9fab
	inc hl			;9fac
	djnz otra_pareja_2		;9fad
	pop bc			;9faf
	ret			;9fb0
espera_arriba:
	ld a,(0dc5bh)		;9fb1   ; lo que espera la lava arriba del todo
	cp 003h		;9fb4   ; ¿ya ha esperado?
	jr z,se_retira		;9fb6
	inc a			;9fb8
	ld (0dc5bh),a		;9fb9   ; lo que espera la lava arriba del todo
	ret			;9fbc
se_retira:
	ld a,(0dc5ah)		;9fbd   ; por donde va la lava
	inc a			;9fc0
	ld (0dc5ah),a		;9fc1   ; por donde va la lava
	ld a,000h		;9fc4
	ld (0dc5bh),a		;9fc6   ; lo que espera la lava arriba del todo
	ld a,(0dc5ah)		;9fc9   ; por donde va la lava
	cp 039h		;9fcc   ; ¿se ha retirado?
	jr z,otra_vez_desde_el_principio		;9fce
	cp 015h		;9fd0
	jr c,borra_la_lava		;9fd2   ; Por los cuatro lados
	push af			;9fd4
	call azar		;9fd5   ; Con el registro R, dos veces
	cp 005h		;9fd8   ; una vez de cada cincuenta, vuelve enseguida
	jr nc,recupera_el_paso		;9fda
	pop af			;9fdc
	xor a			;9fdd   ; a cero
	ld (0dc5ah),a		;9fde   ; por donde va la lava
	ret			;9fe1
recupera_el_paso:
	pop af			;9fe2
borra_la_lava:		; Por los cuatro lados
	sub 01ch		;9fe3   ; por donde iba
	inc a			;9fe5
	push af			;9fe6
	call borra_por_la_izquierda		;9fe7
	pop af			;9fea   ; por donde iba, para cada lado
	push af			;9feb
	call borra_por_la_derecha		;9fec
	pop af			;9fef
	push af			;9ff0
	call borra_por_abajo		;9ff1
	pop af			;9ff4
	call borra_por_arriba		;9ff5
	ret			;9ff8
otra_vez_desde_el_principio:
	xor a			;9ff9   ; a cero
	ld (0dc5ah),a		;9ffa   ; por donde va la lava
	ret			;9ffd
borra_por_la_izquierda:
	ld hl,0ca26h		;9ffe
	ld d,h			;a001
	ld e,l			;a002
	inc de			;a003
	ld c,a			;a004
	ld b,000h		;a005
	add hl,bc			;a007
	ld de,00048h		;a008   ; 72 columnas: una fila del mapa
seis_filas:
	push bc			;a00b
	ld b,003h		;a00c
fila_de_suelo:
	ld (hl),001h		;a00e
	add hl,de			;a010
	ld (hl),001h		;a011
	add hl,de			;a013
	djnz fila_de_suelo		;a014   ; seis filas
	pop bc			;a016
	ret			;a017
borra_por_la_derecha:
	ld hl,0ca66h		;a018
	ld c,a			;a01b
	ld b,000h		;a01c
	and a			;a01e
	sbc hl,bc		;a01f
	ld d,h			;a021
	ld e,l			;a022
	inc hl			;a023
	ld de,00048h		;a024   ; 72 columnas: una fila del mapa
	jr seis_filas		;a027
borra_por_abajo:
	ld hl,0d3d4h		;a029
	ld b,a			;a02c
	inc b			;a02d
otra_fila_7:
	push bc			;a02e
	call seis_de_suelo		;a02f
	pop bc			;a032
	ld de,0004eh		;a033
	and a			;a036
	sbc hl,de		;a037   ; una fila mas arriba y seis columnas atras
	djnz otra_fila_7		;a039
	ret			;a03b
seis_de_suelo:
	push bc			;a03c
	ld b,006h		;a03d
otro_de_suelo:
	ld (hl),001h		;a03f
	inc hl			;a041
	djnz otro_de_suelo		;a042
	pop bc			;a044
	ret			;a045
borra_por_arriba:
	ld hl,0c21ch		;a046
	ld b,a			;a049
	inc b			;a04a
otra_fila_8:
	push bc			;a04b
	call seis_de_suelo		;a04c
	pop bc			;a04f
	ld de,00042h		;a050
	add hl,de			;a053
	djnz otra_fila_8		;a054   ; una vez por columna retirada
	ret			;a056

; ----------------------------------------------------------------------
; DATOS dibujos_de_los_sprites: El hombre y los bichos
;   0xa057..0xa817  (1984 bytes)
DATA_dibujos_de_los_sprites:
	defb 000h,001h,000h,007h,007h,007h,003h,003h,007h,007h,007h,000h,000h,000h,000h,000h	; a057  ................
	defb 000h,0c0h,0c0h,0e0h,0e0h,0e0h,0c0h,0c0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,000h	; a067  ................
	defb 004h,00ch,00dh,018h,018h,000h,000h,000h,000h,000h,000h,003h,003h,000h,000h,000h	; a077  ................
	defb 000h,000h,000h,000h,018h,018h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h	; a087  ................
	defb 000h,003h,003h,007h,007h,007h,003h,003h,000h,000h,000h,003h,003h,000h,000h,000h	; a097  ................
	defb 000h,080h,000h,0e0h,0e0h,0e0h,0c0h,0c0h,0e0h,0e0h,0e0h,000h,000h,000h,000h,000h	; a0a7  ................
	defb 000h,000h,000h,000h,018h,018h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h	; a0b7  ................
	defb 020h,030h,0b0h,018h,018h,000h,000h,000h,000h,000h,000h,0c0h,0c0h,000h,000h,000h	; a0c7   0..............
	defb 003h,001h,000h,007h,006h,006h,006h,006h,006h,003h,007h,007h,007h,003h,003h,000h	; a0d7  ................
	defb 080h,080h,010h,0f8h,078h,078h,070h,060h,060h,0c0h,0c0h,0c0h,0c0h,0e0h,0e0h,000h	; a0e7  ....xxp``.......
	defb 000h,006h,003h,000h,001h,001h,001h,001h,001h,000h,000h,000h,000h,000h,000h,007h	; a0f7  ................
	defb 000h,000h,080h,000h,080h,080h,080h,080h,080h,000h,000h,000h,000h,000h,000h,0c0h	; a107  ................
	defb 000h,001h,000h,000h,007h,003h,003h,007h,007h,00fh,01eh,03ch,03ch,038h,038h,000h	; a117  ...........<<88.
	defb 000h,0c0h,0d0h,018h,088h,000h,0e0h,0e0h,0e0h,0c0h,0c0h,0fch,0fch,078h,000h,000h	; a127  .............x..
	defb 000h,000h,003h,001h,040h,06ch,03ch,000h,000h,000h,000h,000h,000h,000h,000h,0f8h	; a137  ....@l<.........
	defb 000h,000h,000h,0c0h,070h,0f8h,018h,008h,004h,000h,000h,002h,003h,003h,003h,000h	; a147  ....p...........
	defb 001h,001h,008h,01fh,01eh,01eh,00eh,006h,006h,003h,003h,003h,003h,007h,007h,000h	; a157  ................
	defb 0c0h,080h,000h,0e0h,060h,060h,060h,060h,060h,0c0h,0e0h,0e0h,0e0h,0c0h,0c0h,000h	; a167  ....`````.......
	defb 000h,000h,001h,000h,001h,001h,001h,001h,001h,000h,000h,000h,000h,000h,000h,000h	; a177  ................
	defb 000h,060h,0c0h,000h,080h,080h,080h,080h,080h,000h,000h,000h,000h,000h,000h,0e0h	; a187  .`..............
	defb 000h,003h,00bh,018h,011h,000h,007h,007h,007h,003h,003h,03fh,03fh,01eh,000h,000h	; a197  ...........??...
	defb 000h,080h,000h,000h,0e0h,0c0h,0c0h,0e0h,0e0h,0f0h,078h,03ch,03ch,01ch,01ch,000h	; a1a7  ..........x<<...
	defb 000h,000h,000h,003h,00eh,01fh,018h,010h,020h,000h,000h,040h,0c0h,0c0h,0c0h,000h	; a1b7  ........ ..@....
	defb 000h,000h,0c0h,080h,002h,036h,03ch,000h,000h,000h,000h,000h,000h,000h,000h,01fh	; a1c7  .....6<.........
	defb 000h,000h,001h,040h,003h,003h,003h,001h,001h,007h,00fh,01ch,038h,038h,038h,000h	; a1d7  ...@........888.
	defb 000h,000h,0c0h,0c0h,0e0h,0e0h,0e0h,0e0h,0e0h,0f0h,0f8h,07ch,01ch,01ch,01ch,000h	; a1e7  ...........|....
	defb 000h,000h,000h,001h,08ch,07ch,01ch,000h,000h,000h,000h,000h,000h,000h,000h,078h	; a1f7  .....|.........x
	defb 001h,003h,006h,006h,01ch,01ch,010h,000h,000h,000h,000h,000h,000h,000h,000h,01eh	; a207  ................
	defb 000h,000h,001h,000h,043h,000h,000h,003h,001h,007h,00fh,01eh,01eh,01eh,01eh,000h	; a217  ....C...........
	defb 000h,000h,0c0h,0c0h,0a0h,020h,060h,0e0h,0e0h,0f0h,0f8h,03ch,01ch,01ch,01ch,000h	; a227  ..... `....<....
	defb 000h,000h,000h,021h,018h,09fh,067h,018h,000h,000h,000h,000h,000h,000h,000h,03ch	; a237  ...!..g........<
	defb 000h,000h,000h,000h,040h,0c0h,080h,000h,000h,000h,000h,000h,000h,000h,000h,01eh	; a247  ....@...........
	defb 000h,000h,003h,003h,007h,007h,007h,007h,007h,00fh,01fh,03eh,038h,038h,038h,000h	; a257  ...........>888.
	defb 000h,000h,080h,002h,0c0h,0c0h,0c0h,080h,080h,0e0h,0f0h,038h,01ch,01ch,01ch,000h	; a267  ...........8....
	defb 080h,0c0h,060h,060h,038h,038h,008h,000h,000h,000h,000h,000h,000h,000h,000h,078h	; a277  ..``88.........x
	defb 000h,000h,000h,080h,032h,03eh,038h,000h,000h,000h,000h,000h,000h,000h,000h,01eh	; a287  ....2>8.........
	defb 000h,000h,003h,003h,005h,004h,006h,007h,007h,00fh,01fh,03ch,038h,038h,038h,078h	; a297  ...........<888x
	defb 000h,000h,080h,000h,0c2h,000h,000h,0c0h,080h,0e0h,0f0h,078h,078h,078h,078h,000h	; a2a7  ...........xxxx.
	defb 000h,000h,000h,000h,002h,003h,001h,000h,000h,000h,000h,000h,000h,000h,000h,078h	; a2b7  ...............x
	defb 000h,000h,000h,084h,018h,0f9h,0e6h,018h,000h,000h,000h,000h,000h,000h,000h,03ch	; a2c7  ...............<
	defb 000h,001h,000h,000h,003h,003h,033h,07bh,07bh,067h,00fh,01fh,01eh,03ch,038h,000h	; a2d7  ......3{{g...<8.
	defb 000h,0c0h,0d0h,018h,088h,000h,0e0h,0e0h,0c0h,0c0h,080h,000h,000h,000h,000h,000h	; a2e7  ................
	defb 000h,000h,003h,001h,000h,000h,000h,000h,000h,000h,0e0h,000h,000h,000h,000h,0f0h	; a2f7  ................
	defb 000h,000h,000h,0c0h,070h,0f8h,018h,010h,030h,030h,000h,000h,000h,000h,000h,000h	; a307  ....p...00......
	defb 000h,003h,00bh,018h,011h,000h,007h,007h,003h,003h,001h,000h,000h,000h,000h,000h	; a317  ................
	defb 000h,080h,000h,000h,0c0h,0c0h,0cch,0deh,0deh,0e6h,0f0h,0f8h,078h,03ch,01ch,000h	; a327  ............x<..
	defb 000h,000h,000h,003h,00eh,01fh,018h,008h,00ch,00ch,000h,000h,000h,000h,000h,000h	; a337  ................
	defb 000h,000h,0c0h,080h,000h,000h,000h,000h,000h,000h,007h,000h,000h,000h,000h,00fh	; a347  ................
	defb 003h,001h,000h,007h,007h,007h,007h,007h,003h,007h,007h,007h,007h,007h,007h,000h	; a357  ................
	defb 080h,080h,000h,0c0h,0c0h,0c0h,0c0h,0c0h,080h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,000h	; a367  ................
	defb 000h,006h,003h,008h,018h,038h,070h,0e0h,0c0h,000h,000h,000h,000h,000h,000h,00eh	; a377  .....8p.........
	defb 000h,000h,080h,020h,030h,038h,01ch,00eh,006h,000h,000h,000h,000h,000h,000h,0e0h	; a387  ... 08..........
	defb 001h,001h,000h,003h,003h,003h,003h,003h,001h,003h,007h,00fh,01eh,03ch,030h,000h	; a397  .............<0.
	defb 0c0h,080h,000h,0e0h,0e0h,0e0h,0e0h,0e0h,0c0h,0e0h,0f0h,078h,03ch,01eh,006h,000h	; a3a7  ...........x<...
	defb 000h,000h,041h,07ch,07ch,004h,000h,000h,000h,000h,000h,000h,040h,040h,040h,000h	; a3b7  ..A||.......@@@.
	defb 000h,060h,0c1h,01fh,01fh,010h,000h,000h,000h,000h,000h,000h,001h,001h,001h,000h	; a3c7  .`..............
	defb 000h,000h,006h,006h,000h,003h,00bh,00bh,00ch,007h,003h,000h,000h,000h,000h,000h	; a3d7  ................
	defb 000h,000h,000h,000h,000h,080h,0a0h,0a0h,060h,0c0h,080h,0c0h,0c0h,0c0h,000h,000h	; a3e7  ........`.......
	defb 000h,006h,000h,000h,001h,000h,010h,030h,030h,070h,070h,030h,000h,000h,000h,000h	; a3f7  .......00pp0....
	defb 000h,018h,018h,008h,018h,018h,018h,018h,010h,000h,000h,000h,000h,000h,0c0h,0c0h	; a407  ................
	defb 000h,000h,000h,000h,000h,001h,005h,005h,006h,003h,001h,003h,003h,003h,000h,000h	; a417  ................
	defb 000h,000h,060h,060h,000h,0c0h,0d0h,0d0h,030h,0e0h,0c0h,000h,000h,000h,000h,000h	; a427  ..``....0.......
	defb 000h,018h,018h,000h,018h,018h,018h,018h,001h,001h,001h,001h,001h,001h,003h,003h	; a437  ................
	defb 000h,060h,000h,000h,080h,000h,008h,00ch,00ch,00eh,00eh,00ch,000h,000h,000h,000h	; a447  .`..............
	defb 000h,000h,003h,003h,003h,011h,003h,006h,005h,005h,001h,000h,000h,000h,000h,000h	; a457  ................
	defb 000h,000h,000h,000h,000h,0c0h,0e0h,030h,0d0h,0d0h,0c0h,000h,060h,060h,000h,000h	; a467  .......0....``..
	defb 003h,003h,000h,000h,000h,000h,000h,008h,018h,018h,018h,018h,010h,018h,018h,000h	; a477  ................
	defb 000h,000h,000h,000h,00ch,00eh,00eh,00ch,00ch,008h,000h,080h,000h,000h,060h,000h	; a487  ..............`.
	defb 000h,000h,000h,000h,000h,003h,007h,00ch,00bh,00bh,003h,000h,006h,006h,000h,000h	; a497  ................
	defb 000h,000h,0c0h,0c0h,0c0h,080h,0c0h,060h,0a0h,0a0h,080h,000h,000h,000h,000h,000h	; a4a7  .......`........
	defb 000h,000h,000h,000h,030h,070h,070h,030h,030h,010h,000h,001h,000h,000h,006h,000h	; a4b7  ....0pp00.......
	defb 0c0h,0c0h,000h,000h,000h,000h,000h,000h,018h,018h,018h,018h,008h,018h,048h,000h	; a4c7  ..............H.
	defb 000h,000h,000h,000h,000h,003h,000h,007h,007h,037h,030h,003h,000h,000h,000h,000h	; a4d7  .........70.....
	defb 000h,000h,000h,000h,000h,000h,0dch,07ch,060h,060h,0c0h,080h,000h,000h,000h,000h	; a4e7  .......|``......
	defb 000h,000h,000h,07fh,06fh,000h,000h,000h,008h,040h,040h,000h,003h,001h,000h,000h	; a4f7  ....o....@@.....
	defb 000h,000h,000h,000h,000h,000h,003h,003h,000h,000h,000h,000h,0f0h,0f0h,060h,000h	; a507  ..............`.
	defb 000h,000h,000h,000h,003h,030h,037h,007h,007h,000h,003h,000h,000h,000h,000h,000h	; a517  .....07.........
	defb 000h,000h,000h,000h,080h,0c0h,060h,060h,07ch,0dch,080h,000h,000h,000h,000h,000h	; a527  ......``|.......
	defb 000h,000h,001h,003h,000h,040h,040h,008h,000h,000h,000h,06fh,07fh,000h,000h,000h	; a537  .....@@....o....
	defb 000h,060h,0f0h,0f0h,000h,000h,000h,000h,003h,003h,000h,080h,000h,000h,000h,000h	; a547  .`..............
	defb 000h,000h,000h,000h,001h,003h,006h,006h,03eh,03bh,001h,000h,000h,000h,000h,000h	; a557  ........>;......
	defb 000h,000h,000h,000h,0c0h,00ch,0ech,0e0h,0e0h,000h,0c0h,000h,000h,000h,000h,000h	; a567  ................
	defb 000h,006h,00fh,00fh,000h,000h,000h,000h,0c0h,0c0h,000h,001h,000h,000h,000h,000h	; a577  ................
	defb 000h,000h,080h,0c0h,000h,002h,002h,010h,000h,000h,000h,0f6h,0feh,000h,000h,000h	; a587  ................
	defb 000h,000h,000h,000h,000h,001h,03bh,03eh,006h,006h,003h,001h,000h,000h,000h,000h	; a597  ......;>........
	defb 000h,000h,000h,000h,000h,0c0h,000h,0e0h,0e0h,0ech,00ch,0c0h,000h,000h,000h,000h	; a5a7  ................
	defb 000h,000h,000h,000h,001h,000h,0c0h,0c0h,000h,000h,000h,000h,00fh,00fh,006h,000h	; a5b7  ................
	defb 000h,000h,000h,0feh,0f6h,000h,000h,000h,010h,002h,002h,000h,0c0h,080h,000h,000h	; a5c7  ................
	defb 007h,01bh,02dh,054h,06bh,0b5h,0d9h,0fah,0eeh,0d9h,0bah,06bh,057h,02dh,01bh,007h	; a5d7  ..-Tk......kW-..
	defb 0e0h,0d8h,0b4h,0cah,0f6h,013h,0cdh,0bdh,05fh,09bh,0adh,0d6h,02ah,0b4h,0d8h,0e0h	; a5e7  ........_...*...
	defb 007h,01bh,02dh,054h,06bh,0b5h,0adh,0e4h,0bdh,0b3h,0c8h,06fh,053h,02dh,01bh,007h	; a5f7  ..-Tk......oS-..
	defb 0e0h,0d8h,0b4h,0eah,0d6h,05dh,09bh,077h,05fh,09bh,0adh,0d6h,02ah,0b4h,0d8h,0e0h	; a607  .....].w_...*...
	defb 020h,040h,050h,037h,027h,036h,031h,03bh,01fh,00fh,00bh,007h,001h,000h,000h,000h	; a617   @P7'61;........
	defb 000h,030h,048h,018h,008h,00ch,08ch,0dch,0f1h,0f0h,0d0h,0e0h,0e0h,060h,0e0h,0e0h	; a627  .0H..........`..
	defb 000h,00ch,012h,018h,010h,030h,031h,03bh,03fh,01fh,00bh,007h,007h,006h,007h,007h	; a637  .....01;?.......
	defb 004h,002h,00ah,0ech,0e4h,06ch,08ch,0dch,0fch,0f8h,0d0h,0e0h,000h,000h,000h,000h	; a647  .....l..........
	defb 007h,007h,006h,007h,007h,00bh,00fh,01fh,03bh,031h,030h,010h,018h,012h,00ch,000h	; a657  ........;10.....
	defb 000h,000h,000h,080h,0e0h,0d0h,0f0h,0f8h,0dch,08ch,06ch,0e4h,0ech,00ah,002h,004h	; a667  ..........l.....
	defb 000h,000h,000h,000h,007h,00bh,01fh,03fh,03bh,031h,036h,027h,037h,050h,040h,020h	; a677  .......?;16'7P@ 
	defb 0e0h,0e0h,060h,0e0h,0e0h,0d0h,0f8h,0fch,0dch,08ch,00ch,008h,018h,048h,030h,000h	; a687  ..`..........H0.
	defb 000h,000h,007h,03fh,051h,040h,021h,003h,01bh,01dh,01ch,018h,037h,09fh,060h,000h	; a697  ...?Q@!.....7.`.
	defb 000h,000h,000h,080h,0e0h,0dfh,0ffh,0fbh,0f8h,0f0h,0d0h,0e0h,080h,000h,000h,000h	; a6a7  ................
	defb 000h,060h,09fh,037h,001h,01ch,01dh,01bh,003h,021h,040h,051h,03fh,007h,000h,000h	; a6b7  .`.7.....!@Q?...
	defb 000h,000h,080h,0c0h,0e0h,0d0h,0f0h,0f0h,0fbh,0ffh,0dfh,0e0h,0c0h,080h,000h,000h	; a6c7  ................
	defb 000h,000h,000h,001h,007h,00bh,00fh,01fh,0dfh,0ffh,0fdh,007h,001h,000h,000h,000h	; a6d7  ................
	defb 000h,006h,0f9h,0ech,080h,038h,0b8h,0d8h,0c0h,084h,002h,08ah,0fch,0e0h,000h,000h	; a6e7  .....8..........
	defb 000h,000h,001h,003h,007h,0fbh,0ffh,0dfh,00fh,00fh,00bh,007h,003h,001h,000h,000h	; a6f7  ................
	defb 000h,000h,0e0h,0fch,08ah,002h,084h,0c0h,0d8h,0b8h,038h,080h,0ech,0f9h,006h,000h	; a707  ..........8.....
	defb 000h,003h,002h,001h,005h,005h,006h,007h,003h,003h,001h,000h,000h,000h,000h,000h	; a717  ................
	defb 000h,000h,000h,0c0h,0d0h,0d0h,030h,0f0h,0f0h,0e0h,0e0h,060h,060h,060h,000h,000h	; a727  ......0....```..
	defb 003h,000h,000h,000h,008h,0d8h,0d8h,078h,038h,010h,000h,000h,000h,000h,000h,000h	; a737  .......x8.......
	defb 030h,018h,08ch,006h,00eh,00ch,008h,000h,000h,000h,000h,000h,000h,000h,060h,060h	; a747  0.............``
	defb 000h,000h,006h,006h,006h,007h,007h,00fh,00fh,00ch,00bh,00bh,003h,000h,000h,000h	; a757  ................
	defb 000h,000h,000h,000h,000h,080h,0c0h,0c0h,0e0h,060h,0a0h,0a0h,080h,040h,0c0h,000h	; a767  .........`...@..
	defb 006h,006h,000h,000h,000h,000h,000h,000h,000h,010h,030h,070h,060h,031h,018h,00ch	; a777  ..........0p`1..
	defb 000h,000h,000h,000h,000h,000h,008h,01ch,01eh,01bh,01bh,010h,000h,000h,000h,0c0h	; a787  ................
	defb 000h,001h,000h,000h,000h,00fh,003h,01dh,01dh,05dh,063h,00fh,000h,000h,000h,000h	; a797  .........]c.....
	defb 000h,000h,000h,000h,000h,080h,0fch,0fch,0e0h,0e0h,0c0h,000h,000h,000h,000h,000h	; a7a7  ................
	defb 000h,000h,018h,03ch,06eh,0c0h,080h,000h,080h,080h,000h,00fh,003h,001h,003h,006h	; a7b7  ...<n...........
	defb 000h,000h,000h,000h,000h,000h,003h,003h,000h,000h,000h,080h,0c0h,080h,000h,000h	; a7c7  ................
	defb 000h,000h,000h,000h,000h,000h,003h,007h,007h,03fh,03fh,001h,000h,000h,000h,000h	; a7d7  .........??.....
	defb 000h,000h,000h,000h,000h,0f0h,0c6h,0bah,0b8h,0b8h,0c0h,0f0h,000h,000h,000h,000h	; a7e7  ................
	defb 000h,000h,001h,003h,001h,000h,000h,000h,000h,0c0h,0c0h,000h,000h,000h,000h,000h	; a7f7  ................
	defb 060h,0e0h,080h,0e0h,0f0h,000h,001h,001h,000h,001h,003h,076h,03ch,018h,000h,000h	; a807  `..........v<...

; ----------------------------------------------------------------------
; DATOS piezas: 51 de 6 x 6 caracteres
;   0xa817..0xaf43  (1836 bytes)
DATA_piezas:
	defb 06fh,070h,03fh,040h,06fh,070h,071h,072h,041h,042h,071h,072h,06fh,070h,03fh,040h	; a817  op?@opqrABqrop?@
	defb 06fh,070h,071h,072h,041h,042h,071h,072h,06fh,070h,03fh,040h,06fh,070h,071h,072h	; a827  opqrABqrop?@opqr
	defb 041h,042h,071h,072h,031h,032h,033h,032h,033h,034h,035h,036h,037h,036h,037h,038h	; a837  ABqr123234567678
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,002h,003h,002h	; a847  ................
	defb 003h,004h,004h,003h,002h,003h,002h,004h,031h,032h,03fh,040h,033h,034h,035h,036h	; a857  ........12?@3456
	defb 041h,042h,037h,038h,000h,000h,03fh,040h,000h,000h,000h,000h,041h,042h,000h,000h	; a867  AB78..?@....AB..
	defb 001h,002h,03fh,040h,001h,002h,003h,004h,041h,042h,003h,004h,06fh,070h,03fh,040h	; a877  ..?@....AB..op?@
	defb 033h,034h,071h,072h,041h,042h,037h,038h,06fh,070h,03fh,040h,000h,000h,071h,072h	; a887  34qrAB78op?@..qr
	defb 041h,042h,000h,000h,06fh,070h,03fh,040h,001h,002h,071h,072h,041h,042h,003h,004h	; a897  AB..op?@..qrAB..
	defb 06fh,070h,06fh,070h,06fh,070h,071h,072h,071h,072h,071h,072h,06fh,070h,06fh,070h	; a8a7  opopopqrqrqropop
	defb 06fh,070h,071h,072h,071h,072h,071h,072h,06fh,070h,06fh,070h,06fh,070h,071h,072h	; a8b7  opqrqrqropopopqr
	defb 071h,072h,071h,072h,031h,032h,03fh,040h,06fh,070h,035h,036h,041h,042h,071h,072h	; a8c7  qrqr12?@op56ABqr
	defb 000h,000h,03fh,040h,06fh,070h,000h,000h,041h,042h,071h,072h,001h,002h,03fh,040h	; a8d7  ..?@op..ABqr..?@
	defb 06fh,070h,003h,004h,041h,042h,071h,072h,053h,054h,005h,006h,053h,054h,055h,056h	; a8e7  op..ABqrST..STUV
	defb 007h,008h,055h,056h,005h,006h,005h,006h,005h,006h,007h,008h,007h,008h,007h,008h	; a8f7  ..UV............
	defb 053h,054h,005h,006h,053h,054h,055h,056h,007h,008h,055h,056h,053h,054h,005h,006h	; a907  ST..STUV..UVST..
	defb 053h,054h,055h,056h,007h,008h,055h,056h,053h,054h,005h,006h,005h,006h,055h,056h	; a917  STUV..UVST....UV
	defb 007h,008h,007h,008h,053h,054h,005h,006h,053h,054h,055h,056h,007h,008h,055h,056h	; a927  ....ST..STUV..UV
	defb 053h,054h,005h,006h,053h,054h,055h,056h,007h,008h,055h,056h,005h,006h,005h,006h	; a937  ST..STUV..UV....
	defb 053h,054h,007h,008h,007h,008h,055h,056h,053h,054h,005h,006h,053h,054h,055h,056h	; a947  ST....UVST..STUV
	defb 007h,008h,055h,056h,053h,054h,053h,054h,053h,054h,055h,056h,055h,056h,055h,056h	; a957  ..UVSTSTSTUVUVUV
	defb 053h,054h,005h,006h,005h,006h,055h,056h,007h,008h,007h,008h,053h,054h,005h,006h	; a967  ST....UV....ST..
	defb 053h,054h,055h,056h,007h,008h,055h,056h,053h,054h,053h,054h,053h,054h,055h,056h	; a977  STUV..UVSTSTSTUV
	defb 055h,056h,055h,056h,005h,006h,005h,006h,053h,054h,007h,008h,007h,008h,055h,056h	; a987  UVUV....ST....UV
	defb 053h,054h,005h,006h,053h,054h,055h,056h,007h,008h,055h,056h,053h,054h,053h,054h	; a997  ST..STUV..UVSTST
	defb 053h,054h,055h,056h,055h,056h,055h,056h,005h,006h,005h,006h,005h,006h,007h,008h	; a9a7  STUVUVUV........
	defb 007h,008h,007h,008h,053h,054h,005h,006h,053h,054h,055h,056h,007h,008h,055h,056h	; a9b7  ....ST..STUV..UV
	defb 053h,054h,005h,006h,053h,054h,055h,056h,007h,008h,055h,056h,053h,054h,005h,006h	; a9c7  ST..STUV..UVST..
	defb 005h,006h,055h,056h,007h,008h,007h,008h,053h,054h,053h,054h,053h,054h,055h,056h	; a9d7  ..UV....STSTSTUV
	defb 055h,056h,055h,056h,053h,054h,005h,006h,053h,054h,055h,056h,007h,008h,055h,056h	; a9e7  UVUVST..STUV..UV
	defb 005h,006h,005h,006h,053h,054h,007h,008h,007h,008h,055h,056h,053h,054h,053h,054h	; a9f7  ....ST....UVSTST
	defb 053h,054h,055h,056h,055h,056h,055h,056h,053h,054h,005h,006h,053h,054h,055h,056h	; aa07  STUVUVUVST..STUV
	defb 007h,008h,055h,056h,005h,006h,005h,006h,005h,006h,007h,008h,007h,008h,007h,008h	; aa17  ..UV............
	defb 053h,054h,053h,054h,053h,054h,055h,056h,055h,056h,055h,056h,053h,054h,053h,054h	; aa27  STSTSTUVUVUVSTST
	defb 053h,054h,055h,056h,055h,056h,055h,056h,053h,054h,053h,054h,053h,054h,055h,056h	; aa37  STUVUVUVSTSTSTUV
	defb 055h,056h,055h,056h,053h,054h,053h,054h,053h,054h,055h,056h,055h,056h,055h,056h	; aa47  UVUVSTSTSTUVUVUV
	defb 00dh,00eh,00fh,010h,00dh,00eh,00fh,010h,00dh,00eh,00fh,010h,00dh,00eh,00fh,010h	; aa57  ................
	defb 00dh,00eh,00dh,00eh,00fh,010h,00dh,00eh,00fh,010h,00dh,00eh,00fh,010h,00dh,00eh	; aa67  ................
	defb 00fh,010h,00dh,00eh,014h,016h,014h,014h,016h,014h,015h,017h,015h,015h,017h,015h	; aa77  ................
	defb 016h,014h,016h,016h,014h,016h,017h,015h,017h,017h,015h,017h,014h,016h,014h,014h	; aa87  ................
	defb 016h,014h,015h,017h,015h,015h,017h,015h,019h,01ah,00dh,010h,019h,01ah,01bh,01ch	; aa97  ................
	defb 00fh,00eh,01bh,01ch,00eh,00fh,019h,01ah,015h,016h,010h,00dh,01bh,01ch,017h,014h	; aaa7  ................
	defb 019h,01ah,014h,017h,019h,01ah,01bh,01ch,016h,015h,01bh,01ch,053h,054h,005h,006h	; aab7  ............ST..
	defb 053h,054h,055h,056h,007h,008h,055h,056h,053h,054h,005h,006h,053h,054h,055h,056h	; aac7  STUV..UVST..STUV
	defb 007h,008h,055h,056h,053h,054h,005h,006h,053h,054h,055h,056h,007h,008h,055h,056h	; aad7  ..UVST..STUV..UV
	defb 053h,054h,053h,054h,053h,054h,055h,056h,055h,056h,055h,056h,005h,006h,005h,006h	; aae7  STSTSTUVUVUV....
	defb 005h,006h,007h,008h,007h,008h,007h,008h,053h,054h,053h,054h,053h,054h,055h,056h	; aaf7  ........STSTSTUV
	defb 055h,056h,055h,056h,07dh,075h,074h,075h,074h,075h,07bh,082h,080h,081h,080h,081h	; ab07  UVUV}ututu{.....
	defb 077h,07ah,004h,003h,001h,002h,07bh,07eh,039h,03ah,003h,004h,077h,07ah,03bh,03ch	; ab17  wz....{~9:..wz;<
	defb 073h,074h,07bh,07eh,03bh,03ch,077h,078h,079h,07ah,03bh,03ch,077h,078h,07dh,07eh	; ab27  st{~;<wxyz;<wx}~
	defb 03bh,03ch,07bh,07ch,079h,07ah,03bh,03ch,077h,078h,07dh,07eh,03bh,03ch,07bh,07ch	; ab37  ;<{|yz;<wx}~;<{|
	defb 079h,07ah,03bh,03ch,077h,078h,07dh,07eh,03bh,03ch,07bh,07ch,07dh,07eh,03bh,03ch	; ab47  yz;<wx}~;<{|}~;<
	defb 079h,07ah,081h,082h,03bh,03ch,07dh,07eh,001h,002h,03bh,03ch,079h,07ah,003h,004h	; ab57  yz..;<}~..;<yz..
	defb 03dh,03eh,07dh,07eh,074h,075h,074h,075h,073h,07ah,078h,079h,078h,079h,078h,078h	; ab67  =>}~tutuszxyxyxx
	defb 079h,07ah,03bh,03ch,07bh,07ch,07dh,07eh,03bh,03ch,07fh,080h,079h,07ah,03bh,03ch	; ab77  yz;<{|}~;<..yz;<
	defb 001h,002h,07dh,07eh,03bh,03ch,003h,004h,079h,07ah,03bh,03ch,073h,074h,07dh,07eh	; ab87  ..}~;<..yz;<st}~
	defb 03bh,03ch,077h,078h,079h,07ah,03bh,03ch,07bh,07ch,07dh,07eh,03bh,03ch,07fh,080h	; ab97  ;<wxyz;<{|}~;<..
	defb 079h,07ah,03bh,03ch,001h,002h,07dh,07eh,03dh,03eh,003h,004h,079h,076h,074h,075h	; aba7  yz;<..}~=>..yvtu
	defb 074h,075h,079h,081h,080h,081h,080h,081h,078h,079h,078h,079h,078h,079h,07ch,07dh	; abb7  tuy.....xyxyxy|}
	defb 07ch,07dh,07ch,07dh,078h,079h,078h,079h,078h,079h,07ch,07dh,07ch,07dh,07ch,07dh	; abc7  |}|}xyxyxy|}|}|}
	defb 078h,079h,078h,079h,078h,079h,07ch,07dh,07ch,07dh,07ch,07dh,04dh,04eh,03bh,03ch	; abd7  xyxyxy|}|}|}MN;<
	defb 04bh,04ch,051h,052h,03bh,03ch,04fh,050h,001h,002h,03bh,03ch,001h,002h,003h,004h	; abe7  KLQR;<OP..;<....
	defb 03bh,03ch,003h,004h,045h,046h,03bh,03ch,043h,044h,049h,04ah,03bh,03ch,047h,048h	; abf7  ;<..EF;<CDIJ;<GH
	defb 04dh,04eh,03bh,03ch,04bh,04ch,047h,048h,03bh,03ch,04fh,050h,001h,002h,03bh,03ch	; ac07  MN;<KLGH;<OP..;<
	defb 001h,002h,003h,004h,03dh,03eh,003h,004h,044h,045h,044h,045h,044h,045h,048h,049h	; ac17  ....=>..DEDEDEHI
	defb 048h,049h,048h,049h,04ch,04dh,04ch,04dh,04ch,04dh,04fh,050h,051h,050h,051h,052h	; ac27  HIHILMLMLMOPQPQR
	defb 001h,002h,004h,003h,001h,002h,003h,004h,039h,03ah,003h,004h,045h,046h,03bh,03ch	; ac37  ........9:..EF;<
	defb 043h,044h,049h,04ah,03bh,03ch,047h,048h,049h,04ah,03bh,03ch,04bh,04ch,04dh,04eh	; ac47  CDIJ;<GHIJ;<KLMN
	defb 03bh,03ch,04fh,050h,049h,04ah,03bh,03ch,001h,002h,04dh,04eh,03bh,03ch,003h,004h	; ac57  ;<OPIJ;<..MN;<..
	defb 049h,04ah,03bh,03ch,043h,044h,04dh,04eh,03bh,03ch,047h,048h,04dh,04eh,03bh,03ch	; ac67  IJ;<CDMN;<GHMN;<
	defb 047h,048h,051h,052h,03bh,03ch,04bh,04ch,001h,002h,03bh,03ch,047h,048h,003h,004h	; ac77  GHQR;<KL..;<GH..
	defb 03bh,03ch,04bh,04ch,045h,046h,03bh,03ch,047h,048h,049h,04ah,03bh,03ch,04bh,04ch	; ac87  ;<KLEF;<GHIJ;<KL
	defb 049h,04ah,03bh,03ch,047h,048h,04dh,04eh,03bh,03ch,04bh,04ch,049h,04ah,03bh,03ch	; ac97  IJ;<GHMN;<KLIJ;<
	defb 047h,048h,04dh,04eh,03bh,03ch,04bh,04ch,049h,04ah,03bh,03ch,047h,048h,04dh,04eh	; aca7  GHMN;<KLIJ;<GHMN
	defb 03bh,03ch,04bh,04ch,04ch,04dh,04ch,04dh,04ch,04dh,050h,051h,050h,051h,050h,051h	; acb7  ;<KLLMLMLMPQPQPQ
	defb 001h,002h,004h,003h,001h,002h,003h,004h,002h,001h,003h,004h,044h,045h,044h,045h	; acc7  ............DEDE
	defb 044h,045h,048h,049h,048h,049h,048h,049h,04dh,04eh,03bh,03ch,047h,048h,051h,052h	; acd7  DEHIHIHIMN;<GHQR
	defb 03bh,03ch,04bh,04ch,001h,002h,03bh,03ch,047h,048h,003h,004h,03dh,03eh,04bh,04ch	; ace7  ;<KL..;<GH..=>KL
	defb 044h,045h,044h,045h,043h,048h,048h,049h,048h,049h,048h,048h,049h,04ah,03bh,03ch	; acf7  DEDECHHIHIHHIJ;<
	defb 04bh,04ch,04dh,04eh,03bh,03ch,04fh,050h,049h,04ah,03bh,03ch,001h,002h,04dh,04eh	; ad07  KLMN;<OPIJ;<..MN
	defb 03dh,03eh,003h,004h,049h,046h,044h,045h,044h,045h,049h,049h,048h,049h,048h,049h	; ad17  =>..IFDEDEIIHIHI
	defb 04ch,04dh,04ch,04dh,04ch,04ch,050h,051h,050h,051h,04fh,04ch,001h,002h,004h,003h	; ad27  LMLMLLPQPQOL....
	defb 047h,048h,003h,004h,039h,03ah,04bh,04ch,045h,046h,03bh,03ch,047h,048h,049h,04ah	; ad37  GH..9:KLEF;<GHIJ
	defb 03bh,03ch,04bh,04ch,04dh,04dh,04ch,04dh,04ch,04dh,04dh,052h,050h,051h,050h,051h	; ad47  ;<KLMMLMLMMRPQPQ
	defb 049h,04ah,004h,003h,001h,002h,04dh,04eh,039h,03ah,003h,004h,049h,04ah,03bh,03ch	; ad57  IJ....MN9:..IJ;<
	defb 043h,044h,04dh,04eh,03bh,03ch,047h,048h,069h,068h,069h,068h,069h,068h,065h,05fh	; ad67  CDMN;<GHihihihe_
	defb 06ch,06dh,06ch,06dh,069h,066h,004h,003h,001h,002h,065h,06ah,002h,001h,003h,004h	; ad77  lmlmif....ej....
	defb 069h,066h,001h,002h,05fh,060h,065h,06ah,003h,004h,063h,064h,069h,068h,069h,068h	; ad87  if.._`ej..cdihih
	defb 069h,068h,06ch,06dh,06ch,06dh,06ch,06dh,001h,002h,004h,003h,001h,002h,003h,004h	; ad97  ihlmlmlm........
	defb 002h,001h,003h,004h,060h,061h,060h,061h,060h,061h,065h,064h,065h,064h,065h,064h	; ada7  ....`a`a`aededed
	defb 069h,068h,069h,068h,069h,068h,06ch,06dh,06ch,06dh,062h,064h,001h,002h,004h,003h	; adb7  ihihihlmlmbd....
	defb 063h,068h,003h,004h,002h,001h,067h,064h,061h,062h,001h,002h,063h,068h,065h,066h	; adc7  ch....gdab..chef
	defb 003h,004h,067h,064h,001h,002h,003h,002h,003h,004h,003h,004h,004h,001h,002h,001h	; add7  ..gd............
	defb 004h,003h,001h,002h,004h,002h,002h,001h,003h,004h,003h,001h,003h,004h,004h,001h	; ade7  ................
	defb 002h,001h,001h,002h,003h,002h,003h,004h,069h,066h,001h,002h,063h,068h,065h,06ah	; adf7  ........if..chej
	defb 003h,004h,067h,064h,069h,066h,004h,003h,063h,068h,065h,06ah,002h,001h,067h,064h	; ae07  ..gdif..chej..gd
	defb 069h,066h,001h,002h,063h,068h,065h,06ah,003h,004h,067h,064h,069h,066h,001h,002h	; ae17  if..chej..gdif..
	defb 067h,068h,065h,06ah,003h,004h,06bh,06ch,069h,066h,004h,003h,001h,002h,065h,06ah	; ae27  ghej..klif....ej
	defb 002h,001h,003h,004h,069h,06bh,060h,061h,060h,061h,065h,064h,065h,064h,065h,064h	; ae37  ....ik`a`aededed
	defb 069h,06ah,001h,002h,063h,068h,06dh,06eh,003h,004h,067h,064h,001h,002h,004h,003h	; ae47  ij..chmn..gd....
	defb 063h,068h,003h,004h,002h,001h,067h,064h,060h,061h,060h,061h,05fh,068h,065h,064h	; ae57  ch....gd`a`a_hed
	defb 065h,064h,065h,064h,069h,068h,069h,068h,069h,068h,065h,064h,065h,064h,065h,064h	; ae67  ededihihihededed
	defb 069h,068h,069h,068h,069h,068h,065h,064h,065h,064h,065h,064h,069h,068h,069h,068h	; ae77  ihihihedededihih
	defb 069h,068h,065h,064h,065h,064h,065h,064h,093h,093h,093h,093h,093h,093h,093h,083h	; ae87  ihededed........
	defb 084h,085h,086h,093h,093h,087h,088h,089h,08ah,093h,093h,08bh,08ch,08dh,08eh,093h	; ae97  ................
	defb 093h,08fh,090h,091h,092h,093h,093h,093h,093h,093h,093h,093h,069h,06ah,001h,002h	; aea7  ............ij..
	defb 067h,068h,06dh,06eh,003h,004h,06bh,06ch,001h,002h,004h,003h,001h,002h,003h,004h	; aeb7  ghmn..kl........
	defb 002h,001h,003h,004h,060h,061h,060h,061h,060h,061h,065h,064h,065h,064h,065h,064h	; aec7  ....`a`a`aededed
	defb 06fh,070h,033h,032h,033h,034h,071h,072h,037h,036h,037h,038h,06fh,070h,000h,000h	; aed7  op3234qr7678op..
	defb 000h,000h,071h,072h,000h,000h,000h,000h,06fh,070h,001h,002h,001h,002h,071h,072h	; aee7  ..qr....op....qr
	defb 003h,004h,003h,004h,014h,016h,014h,014h,016h,014h,015h,017h,015h,015h,017h,015h	; aef7  ................
	defb 016h,014h,016h,016h,014h,016h,017h,015h,017h,017h,015h,017h,014h,016h,014h,014h	; af07  ................
	defb 016h,014h,015h,017h,015h,015h,017h,015h,00eh,00dh,010h,00fh,00eh,00dh,010h,00fh	; af17  ................
	defb 00eh,00dh,010h,00fh,00eh,00dh,010h,00fh,00eh,00dh,00eh,00dh,010h,00fh,00eh,00dh	; af27  ................
	defb 010h,00fh,00eh,00dh,010h,00fh,00eh,00dh,010h,00fh,00eh,00dh	; af37  ............

; ----------------------------------------------------------------------
; DATOS planos: Cuatro, de 12 x 13 piezas
;   0xaf43..0xb1b3  (624 bytes)
DATA_planos:
	defb 025h,01dh,021h,021h,021h,021h,021h,021h,021h,021h,024h,020h,020h,016h,01dh,01dh	; af43  %.!!!!!!!!$  ...
	defb 021h,024h,025h,021h,021h,021h,01ch,01fh,020h,023h,01ch,021h,015h,01ch,01fh,025h	; af53  !$%!!!.. #.!...%
	defb 021h,024h,015h,017h,020h,025h,01dh,024h,020h,021h,01fh,01eh,01dh,016h,023h,024h	; af63  !$.. %.$ !....#$
	defb 01eh,022h,01ah,018h,016h,025h,021h,017h,01ah,01ch,021h,022h,025h,021h,021h,017h	; af73  ."...%!...!"%!!.
	defb 01fh,01eh,015h,021h,021h,021h,021h,024h,020h,025h,021h,024h,016h,020h,016h,025h	; af83  ...!!!!$ %!$. .%
	defb 021h,021h,021h,022h,023h,017h,01ah,01bh,018h,022h,016h,020h,015h,021h,01dh,024h	; af93  !!!"#....". .!.$
	defb 025h,021h,021h,022h,018h,021h,016h,020h,016h,025h,024h,020h,016h,021h,024h,015h	; afa3  %!!".!. .%$ .!$.
	defb 01ch,021h,022h,020h,016h,020h,016h,020h,01eh,021h,01ch,01bh,021h,01dh,021h,022h	; afb3  .!" . . .!..!.!"
	defb 016h,020h,016h,020h,020h,025h,024h,019h,024h,020h,015h,021h,017h,020h,023h,022h	; afc3  . .  %$.$ .!. #"
	defb 023h,022h,023h,021h,022h,019h,01ch,021h,021h,01ch,021h,024h,012h,032h,032h,032h	; afd3  #"#!"..!!.!$.222
	defb 032h,012h,010h,010h,012h,00fh,009h,00dh,011h,009h,014h,014h,014h,031h,00ah,009h	; afe3  2............1..
	defb 011h,014h,00dh,00fh,011h,013h,012h,010h,010h,012h,013h,013h,012h,010h,010h,012h	; aff3  ................
	defb 011h,00ch,031h,014h,00ah,011h,013h,00ch,011h,014h,00ah,011h,011h,009h,031h,014h	; b003  ..1...........1.
	defb 00eh,011h,006h,014h,011h,014h,00dh,011h,012h,010h,012h,010h,010h,012h,010h,010h	; b013  ................
	defb 012h,032h,032h,012h,011h,007h,00bh,014h,00ah,011h,007h,014h,011h,014h,00ah,011h	; b023  .22.............
	defb 012h,010h,010h,010h,010h,012h,013h,009h,011h,014h,00dh,011h,00fh,013h,013h,00fh	; b033  ................
	defb 013h,011h,013h,013h,011h,00fh,00fh,011h,012h,032h,032h,032h,032h,012h,010h,010h	; b043  .........2222...
	defb 012h,032h,032h,012h,011h,013h,00ch,00ah,00ch,014h,00dh,00ch,011h,00bh,00ah,031h	; b053  .22............1
	defb 012h,010h,010h,010h,012h,010h,010h,010h,012h,010h,010h,012h,00fh,00ch,014h,00eh	; b063  ................
	defb 014h,014h,014h,014h,014h,00dh,00ch,00ah,004h,004h,004h,004h,004h,004h,004h,004h	; b073  ................
	defb 004h,004h,004h,000h,030h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,002h	; b083  ....0...........
	defb 000h,004h,004h,004h,000h,004h,000h,004h,004h,004h,004h,004h,003h,001h,001h,001h	; b093  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,004h,000h,000h,004h,000h,004h,004h,004h	; b0a3  ................
	defb 000h,000h,004h,000h,004h,000h,001h,001h,002h,001h,001h,004h,000h,001h,001h,002h	; b0b3  ................
	defb 030h,001h,004h,000h,004h,000h,000h,001h,001h,000h,000h,000h,000h,000h,004h,002h	; b0c3  0...............
	defb 001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,004h,000h,000h,000h,000h,000h	; b0d3  ................
	defb 002h,002h,002h,002h,000h,003h,001h,001h,002h,004h,002h,002h,004h,000h,004h,004h	; b0e3  ................
	defb 000h,004h,004h,000h,004h,000h,004h,004h,004h,000h,004h,004h,003h,001h,001h,001h	; b0f3  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,004h,004h,004h,004h,004h,004h,004h,004h	; b103  ................
	defb 004h,004h,004h,000h,026h,027h,027h,027h,027h,028h,029h,027h,027h,027h,027h,02ch	; b113  ....&''''()'''',
	defb 02ah,02dh,02dh,02dh,02dh,02bh,029h,02dh,02dh,02dh,02dh,02dh,02ah,02dh,026h,027h	; b123  *----+)-----*-&'
	defb 027h,028h,029h,026h,028h,026h,027h,028h,02ah,02dh,02ah,02dh,02dh,02ah,029h,02ah	; b133  '()&(&'(*-*--*)*
	defb 02ah,02ah,02dh,02ah,02ah,02dh,02ah,02dh,02dh,02bh,029h,02ah,02ah,02ah,026h,02ch	; b143  **-**-*--+)***&,
	defb 02ah,02dh,02bh,027h,027h,028h,029h,02ch,02bh,02ch,02bh,028h,029h,029h,029h,029h	; b153  *-+''(),+,+())))
	defb 029h,029h,02eh,029h,029h,029h,029h,029h,026h,02ch,02dh,026h,02ch,026h,029h,02bh	; b163  )).)))))&,-&,&)+
	defb 028h,02dh,026h,02dh,02ah,02dh,026h,02ch,02dh,02ah,029h,028h,02bh,028h,02bh,028h	; b173  (-&-*-&,-*)(+(+(
	defb 02ah,02dh,02ah,02dh,02dh,02ah,029h,02ah,02dh,02bh,028h,02ah,02ah,02dh,02bh,027h	; b183  *-*--*)*-+(**-+'
	defb 027h,02ch,029h,02bh,028h,026h,02fh,02ch,02ah,02dh,02dh,02dh,02dh,02dh,029h,028h	; b193  ',)+(&/,*-----)(
	defb 02ah,02ah,02dh,02dh,02bh,027h,027h,027h,027h,027h,029h,02bh,02ch,02bh,027h,028h	; b1a3  **--+''''')+,+'(

; ----------------------------------------------------------------------
; DATOS dibujos_de_los_caracteres: Para toda la pantalla
;   0xb1b3..0xb803  (1616 bytes)
DATA_dibujos_de_los_caracteres:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h	; b1b3  ................
	defb 000h,000h,000h,008h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h	; b1c3  ................
	defb 000h,000h,000h,000h,008h,000h,000h,000h,055h,0bfh,07fh,0feh,07fh,0dfh,07fh,0fdh	; b1d3  ........U.......
	defb 055h,0feh,000h,0feh,000h,0eeh,000h,0feh,07fh,000h,077h,000h,07fh,000h,07fh,0aah	; b1e3  U.........w.....
	defb 000h,0feh,0efh,0feh,000h,07eh,0fdh,0aah,008h,010h,020h,040h,040h,080h,080h,080h	; b1f3  .....~.... @@...
	defb 008h,010h,020h,020h,040h,040h,080h,080h,080h,080h,040h,040h,020h,020h,010h,008h	; b203  ..  @@....@@  ..
	defb 080h,080h,080h,040h,040h,020h,010h,008h,000h,000h,000h,002h,000h,000h,000h,000h	; b213  ...@@ ..........
	defb 000h,000h,000h,000h,002h,000h,000h,000h,000h,000h,000h,002h,000h,000h,000h,000h	; b223  ................
	defb 000h,000h,002h,000h,000h,000h,000h,000h,000h,000h,000h,002h,000h,000h,000h,000h	; b233  ................
	defb 000h,000h,000h,000h,002h,000h,000h,000h,000h,008h,000h,000h,000h,000h,000h,000h	; b243  ................
	defb 000h,010h,000h,000h,000h,000h,000h,000h,000h,020h,000h,000h,000h,000h,000h,000h	; b253  ......... ......
	defb 000h,010h,000h,000h,000h,000h,000h,000h,000h,008h,000h,000h,000h,000h,000h,000h	; b263  ................
	defb 000h,010h,000h,000h,000h,000h,000h,000h,000h,023h,04ch,010h,023h,024h,049h,04ah	; b273  .........#L.#$IJ
	defb 002h,0e1h,018h,004h,0e2h,010h,0c8h,024h,04ah,049h,024h,023h,010h,00ch,083h,040h	; b283  .......$JI$#...@
	defb 024h,0a4h,024h,0c4h,008h,032h,0c4h,000h,03fh,07fh,0bbh,0ffh,0dfh,0f6h,05ch,031h	; b293  $.$..2..?.....\1
	defb 080h,0cah,040h,086h,03ah,05eh,0fah,0beh,001h,033h,05ah,079h,068h,072h,024h,000h	; b2a3  ..@.:^...3Zyhr$.
	defb 0f4h,0f9h,0f2h,0d0h,0e6h,0c5h,01fh,03eh,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; b2b3  .......>........
	defb 070h,070h,070h,070h,0f0h,0f0h,0f0h,0f0h,070h,070h,071h,0f1h,0f1h,0f1h,0f0h,0f0h	; b2c3  pppp....ppq.....
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0e0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; b2d3  ................
	defb 0f0h,0f0h,0f0h,0f1h,071h,071h,071h,070h,0f0h,0f0h,0f0h,0f0h,0f1h,071h,071h,071h	; b2e3  ....qqqp.....qqq
	defb 0f0h,0f8h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0c3h	; b2f3  ................
	defb 0ffh,0ffh,0ffh,040h,0c0h,0c0h,0c0h,0c0h,00fh,0ffh,0ffh,0ffh,0fch,0fch,0fch,0fch	; b303  ...@............
	defb 0c0h,0c0h,0c0h,0c0h,0ffh,0ffh,0ffh,0e0h,0fch,003h,003h,003h,0ffh,0ffh,0ffh,0f0h	; b313  ................
	defb 0f0h,0ffh,0ffh,0ffh,0c0h,0c0h,0c0h,0c0h,0f8h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b323  ................
	defb 0c0h,0c0h,0c0h,0c0h,040h,000h,000h,000h,0e0h,07fh,03eh,03eh,03ch,01ch,01ch,01ch	; b333  ....@.....>><...
	defb 0f0h,0e7h,07ch,038h,038h,038h,038h,038h,0e0h,0c7h,07eh,03ch,03ch,01ch,01ch,01ch	; b343  ..|88888..~<<...
	defb 0f0h,0feh,03ch,01ch,01ch,01ch,01ch,01ch,038h,038h,038h,038h,038h,038h,030h,030h	; b353  ..<.....88888800
	defb 038h,038h,038h,038h,018h,018h,000h,000h,01ch,01ch,01ch,01ch,01ch,018h,018h,018h	; b363  8888............
	defb 01ch,01ch,01ch,018h,018h,000h,000h,000h,060h,090h,090h,050h,01fh,010h,010h,010h	; b373  ........`..P....
	defb 006h,009h,009h,00ah,0f8h,008h,008h,008h,01fh,010h,010h,010h,01fh,010h,010h,010h	; b383  ................
	defb 0f8h,008h,008h,008h,0f8h,008h,008h,008h,01fh,010h,010h,010h,01fh,010h,010h,020h	; b393  ............... 
	defb 0f8h,008h,008h,008h,0f8h,008h,008h,004h,001h,003h,006h,006h,006h,006h,003h,001h	; b3a3  ................
	defb 080h,0c0h,060h,060h,060h,060h,0c0h,080h,001h,003h,006h,006h,006h,006h,003h,001h	; b3b3  ..````..........
	defb 080h,0c0h,060h,060h,060h,060h,0c0h,080h,07eh,0feh,0eeh,07eh,07ah,05eh,07ch,000h	; b3c3  ..````..~..~z^|.
	defb 0fch,0deh,0feh,0fah,0deh,0fch,0f8h,080h,07ch,0fch,0deh,0feh,0feh,0f6h,0fch,080h	; b3d3  ........|.......
	defb 07ch,0eeh,0ffh,0ffh,0dfh,0fbh,0feh,000h,03eh,07eh,0deh,0feh,0f6h,0fch,0f8h,000h	; b3e3  |.......>~......
	defb 03fh,07eh,0f6h,0feh,0deh,0feh,0fch,081h,07eh,0fah,0eeh,0feh,0dah,07ch,0f8h,000h	; b3f3  ?~......~....|..
	defb 03ch,074h,0feh,0feh,0deh,0feh,0fch,000h,07fh,0f6h,0feh,0feh,0deh,0feh,03ch,000h	; b403  <t............<.
	defb 07fh,0ffh,0deh,0feh,0f6h,0fch,0f8h,080h,03fh,06eh,0feh,0b6h,0feh,0dah,0fch,080h	; b413  ........?n......
	defb 07fh,0ffh,0f6h,0feh,0deh,0fch,0f8h,000h,07eh,0feh,0deh,0feh,0f6h,0feh,07ch,038h	; b423  ........~.....|8
	defb 03fh,07ah,0feh,0feh,0deh,0feh,0feh,0fch,07eh,0feh,0f6h,0beh,0feh,0eeh,0fch,0f8h	; b433  ?z......~.......
	defb 03eh,07fh,0dfh,0fbh,0ffh,0ffh,0beh,0fch,000h,0feh,0feh,0feh,0feh,0feh,0feh,000h	; b443  >...............
	defb 0ffh,07fh,07fh,07fh,07fh,07fh,07fh,000h,000h,07fh,07fh,07fh,07fh,07fh,07fh,000h	; b453  ................
	defb 000h,0feh,0feh,0feh,0feh,0feh,0feh,000h,000h,0feh,0feh,0feh,0feh,0feh,0feh,000h	; b463  ................
	defb 0ffh,07fh,07fh,07fh,07fh,07fh,07fh,000h,000h,07fh,07fh,07fh,07fh,07fh,07fh,000h	; b473  ................
	defb 000h,0feh,0feh,0feh,0feh,0feh,0feh,000h,000h,0feh,0feh,0feh,0feh,0feh,0feh,000h	; b483  ................
	defb 0ffh,07fh,07fh,07fh,07fh,07fh,07fh,000h,000h,07fh,07fh,07fh,07fh,07fh,07fh,000h	; b493  ................
	defb 000h,0feh,0feh,0feh,0feh,0feh,0feh,000h,00eh,035h,05fh,07eh,0bbh,0f7h,0bfh,0ffh	; b4a3  .........5_~....
	defb 00fh,0dah,0ffh,0edh,0dfh,0ffh,03bh,0deh,0e1h,0dah,0ffh,0f3h,03fh,0ffh,0f9h,0deh	; b4b3  ......;.....?...
	defb 0f0h,0ech,0fah,07eh,0edh,0f7h,0fdh,0f7h,06fh,03fh,07dh,03fh,06fh,0ffh,0beh,0f7h	; b4c3  ...~....o?}?o...
	defb 0b8h,0e2h,0c9h,080h,0a0h,002h,004h,0feh,0ffh,03bh,05fh,00dh,02fh,087h,017h,0afh	; b4d3  .........;_./...
	defb 0feh,0bch,0b6h,0f7h,06dh,0efh,0bdh,0b6h,0f7h,0bfh,06eh,03fh,07dh,06fh,02dh,07dh	; b4e3  ....m.....n?}o-}
	defb 0a5h,080h,0c9h,0e2h,079h,0fch,0dfh,0ffh,053h,0abh,041h,091h,040h,000h,000h,0e1h	; b4f3  ....y...S.A.@...
	defb 0f6h,07ch,0aeh,0afh,0edh,0d6h,054h,0deh,0afh,0bfh,0f7h,0bbh,07eh,05fh,035h,00fh	; b503  .|....T.....~_5.
	defb 0dfh,0f5h,01fh,0fbh,0ceh,0efh,05bh,0e0h,07bh,0cfh,0feh,0c7h,079h,0ffh,05bh,070h	; b513  ......[.{...y.[p
	defb 0b6h,07dh,0efh,09dh,07eh,0fah,0ach,070h,043h,043h,04ah,046h,056h,026h,024h,024h	; b523  .}..~..pCCJFV&$$
	defb 06ah,066h,067h,055h,045h,045h,045h,0c5h,024h,0a4h,0a4h,0e4h,0e4h,065h,055h,045h	; b533  jfgUEEE.$....eUE
	defb 0d4h,0a4h,0a4h,024h,024h,02ah,022h,022h,07fh,0ffh,0ffh,060h,007h,0cfh,0efh,0efh	; b543  ...$$*""...`....
	defb 0c7h,0efh,0efh,007h,0c0h,0e7h,0efh,0efh,0e3h,0f7h,0e3h,0c0h,003h,0e7h,0f7h,0f7h	; b553  ................
	defb 0feh,0ffh,0ffh,000h,0e3h,0f7h,0f7h,0f7h,0efh,04fh,00fh,007h,060h,0f3h,0f7h,0f7h	; b563  .........O..`...
	defb 0f7h,0e7h,0c3h,000h,0c7h,0efh,0efh,0efh,0efh,0cfh,08fh,007h,0e0h,0f3h,0f7h,0f7h	; b573  ................
	defb 0f7h,0e7h,0c2h,000h,0c6h,0efh,0efh,0efh,0f7h,0f7h,0e3h,040h,003h,067h,0f7h,0f7h	; b583  ...........@.g..
	defb 0efh,0cfh,08fh,007h,0c0h,0e7h,0efh,0efh,0f7h,0f7h,0e3h,0c0h,003h,0e7h,0f7h,0f7h	; b593  ................
	defb 0efh,0cfh,08fh,006h,0c0h,0e6h,0efh,0efh,0f7h,0e7h,003h,070h,0ffh,0ffh,0ffh,07fh	; b5a3  ...........p....
	defb 0f7h,0e7h,0c3h,000h,0e7h,0efh,0efh,0c7h,0efh,0cfh,08fh,007h,0e0h,0f3h,0f7h,0e3h	; b5b3  ................
	defb 0efh,0efh,0c7h,080h,00eh,0ffh,0ffh,0feh,002h,020h,00bh,087h,02fh,01bh,0bdh,03eh	; b5c3  ......... ../..>
	defb 01eh,0feh,0dah,0dfh,0cfh,0f7h,0b6h,0f6h,0fch,0feh,0fdh,07fh,07bh,07fh,0b7h,0dbh	; b5d3  ............{...
	defb 048h,001h,0d0h,0e4h,0f0h,0dah,0bch,07dh,04fh,077h,077h,0d9h,0feh,0bfh,0fch,0e3h	; b5e3  H......}Oww.....
	defb 018h,0a0h,083h,00fh,09eh,01fh,03fh,03fh,00ah,003h,0f1h,0fch,0fdh,0f6h,0feh,0beh	; b5f3  ......??........
	defb 0feh,0fah,0eeh,03fh,07fh,0f7h,000h,0fch,01dh,0feh,09fh,0e1h,0fbh,077h,06fh,05fh	; b603  ...?.........wo_
	defb 037h,03fh,03fh,0bfh,0bbh,01fh,067h,018h,0feh,0feh,0f6h,07dh,0fdh,0fah,0e0h,006h	; b613  7??...g....}....
	defb 023h,000h,0ffh,03bh,0dfh,0eeh,0eeh,0f6h,03eh,03dh,05bh,00fh,007h,00bh,040h,004h	; b623  #..;....>=[...@.
	defb 07fh,0f7h,0efh,0efh,0ceh,0beh,0f7h,01fh,057h,037h,07bh,07bh,0fch,0dfh,000h,0f8h	; b633  ........W7{{....
	defb 078h,0bch,0dah,0f0h,068h,042h,010h,080h,020h,002h,080h,000h,010h,001h,040h,008h	; b643  x...hB.. .....@.
	defb 000h,000h,0c0h,030h,003h,026h,010h,004h,038h,038h,010h,0feh,038h,038h,028h,06ch	; b653  ...0.&..88..88(l
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,07fh,03fh,01fh,00fh,007h,003h,001h	; b663  ..........?.....
	defb 0ffh,07fh,03fh,01fh,00fh,007h,003h,001h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b673  ..?.............
	defb 001h,003h,007h,00fh,01fh,03fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b683  .....?..........
	defb 001h,003h,007h,00fh,01fh,03fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b693  .....?..........
	defb 03ch,042h,042h,046h,04ah,052h,062h,03ch,008h,008h,008h,008h,008h,008h,008h,01ch	; b6a3  <BBFJRb<........
	defb 03ch,042h,042h,002h,002h,01ch,040h,07eh,03ch,042h,042h,002h,002h,03eh,002h,07ch	; b6b3  <BB...@~<BB..>.|
	defb 004h,044h,044h,044h,044h,07eh,004h,004h,07eh,040h,040h,040h,040h,07ch,002h,07ch	; b6c3  .DDDD~..~@@@@|.|
	defb 07eh,042h,042h,040h,040h,07ch,042h,07ch,07eh,042h,042h,022h,004h,008h,010h,010h	; b6d3  ~BB@@|B|~BB"....
	defb 03ch,042h,042h,042h,042h,03ch,042h,03ch,03ch,042h,042h,042h,042h,03eh,002h,07ch	; b6e3  <BBBB<B<<BBBB>.|
	defb 066h,042h,042h,042h,042h,07eh,042h,066h,018h,024h,042h,042h,042h,07eh,042h,042h	; b6f3  fBBBB~Bf.$BBB~BB
	defb 07ch,042h,042h,042h,042h,07ch,044h,042h,07ch,042h,042h,042h,042h,042h,042h,0fch	; b703  |BBBB|DB|BBBBBB.
	defb 042h,042h,042h,042h,042h,042h,042h,03ch,042h,042h,042h,042h,062h,052h,04ah,046h	; b713  BBBBBBB<BBBBbRJF
	defb 042h,042h,042h,042h,066h,05ah,042h,042h,07ch,082h,082h,080h,040h,03ch,082h,07ch	; b723  BBBBfZBB|...@<.|
	defb 03ch,042h,042h,040h,040h,042h,042h,03ch,03ch,042h,042h,042h,042h,042h,042h,03ch	; b733  <BB@@BB<<BBBBBB<
	defb 07eh,040h,040h,040h,040h,07ch,040h,07eh,03ch,042h,082h,080h,080h,08eh,046h,03ah	; b743  ~@@@@|@~<B....F:
	defb 082h,082h,082h,044h,028h,010h,010h,038h,042h,042h,042h,046h,048h,050h,078h,046h	; b753  ...D(..8BBBFHPxF
	defb 07fh,048h,008h,008h,008h,008h,008h,01ch,040h,040h,040h,040h,040h,040h,040h,07eh	; b763  .H......@@@@@@@~
	defb 07eh,040h,040h,040h,040h,07ch,040h,040h,042h,042h,042h,042h,042h,042h,024h,018h	; b773  ~@@@@|@@BBBBBB$.
	defb 0ffh,0ffh,0c3h,0c3h,0c3h,0c3h,0ffh,0ffh,01ch,008h,008h,008h,008h,008h,008h,01ch	; b783  ................
	defb 07ch,042h,042h,042h,042h,07ch,040h,040h,00ch,010h,020h,020h,020h,020h,010h,00ch	; b793  |BBBB|@@..    ..
	defb 030h,008h,004h,004h,004h,004h,008h,030h,040h,040h,040h,040h,05dh,062h,062h,03ch	; b7a3  0......0@@@@]bb<
	defb 042h,042h,042h,043h,03ah,002h,042h,03ch,07fh,080h,0a0h,080h,09fh,090h,080h,081h	; b7b3  BBBC:.B<........
	defb 0ffh,000h,000h,000h,0e0h,047h,088h,001h,0ffh,000h,000h,000h,000h,0c6h,023h,0e2h	; b7c3  .....G........#.
	defb 0feh,001h,005h,001h,001h,0e1h,011h,011h,082h,084h,088h,09fh,080h,0a0h,080h,07fh	; b7d3  ................
	defb 006h,008h,028h,0e7h,000h,000h,000h,0ffh,022h,06ah,0abh,012h,002h,007h,000h,0ffh	; b7e3  ..(....."j......
	defb 011h,011h,011h,0e1h,001h,005h,001h,0feh,0ffh,008h,008h,008h,0ffh,080h,080h,080h	; b7f3  ................

; ----------------------------------------------------------------------
; DATOS colores_de_los_caracteres
;   0xb803..0xbcaa  (1191 bytes)
DATA_colores_de_los_caracteres:
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,041h,001h,001h,001h,001h	; b803  ...........A....
	defb 001h,001h,001h,041h,001h,001h,001h,001h,001h,001h,001h,001h,041h,001h,001h,001h	; b813  ...A........A...
	defb 001h,001h,001h,001h,041h,001h,001h,001h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h	; b823  ....A...........
	defb 0b1h,0b1h,00bh,0b1h,00bh,0b1h,00bh,0b1h,0b1h,00bh,0b1h,00bh,0b1h,00bh,0b1h,0b1h	; b833  ................
	defb 00bh,0b1h,0b1h,0b1h,00bh,0b1h,0b1h,0b1h,081h,081h,081h,081h,081h,081h,081h,081h	; b843  ................
	defb 081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h	; b853  ................
	defb 081h,081h,081h,081h,081h,081h,081h,081h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h	; b863  ................
	defb 0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h	; b873  ................
	defb 0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h	; b883  ................
	defb 0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h	; b893  ................
	defb 0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h	; b8a3  ................
	defb 0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h	; b8b3  ................
	defb 0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h	; b8c3  ................
	defb 0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h	; b8d3  ................
	defb 0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,081h,081h,081h,080h,081h,081h,081h,081h	; b8e3  ................
	defb 081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,001h	; b8f3  ................
	defb 081h,081h,081h,081h,081h,081h,081h,081h,046h,046h,046h,046h,046h,046h,046h,046h	; b903  ........FFFFFFFF
	defb 068h,068h,068h,068h,068h,068h,06bh,06ah,068h,068h,068h,068h,068h,068h,0a8h,0a8h	; b913  hhhhhhkjhhhhhh..
	defb 064h,064h,064h,064h,064h,064h,064h,064h,04bh,04ah,048h,048h,048h,048h,048h,048h	; b923  ddddddddKJHHHHHH
	defb 0a8h,0a8h,068h,068h,068h,068h,068h,068h,06bh,06ah,068h,068h,068h,068h,068h,068h	; b933  ..hhhhhhkjhhhhhh
	defb 0a4h,0a4h,064h,064h,064h,064h,064h,064h,040h,040h,040h,040h,080h,080h,080h,086h	; b943  ..dddddd@@@@....
	defb 040h,040h,040h,045h,0a8h,0a8h,0a8h,0a8h,086h,060h,060h,060h,08ah,08ah,08ah,08ah	; b953  @@@E.....```....
	defb 0a6h,0a6h,0a6h,0a6h,080h,080h,080h,086h,08ah,0a6h,0a6h,0a6h,080h,080h,080h,086h	; b963  ................
	defb 068h,060h,060h,060h,0a8h,0a8h,0a8h,0a8h,068h,060h,060h,060h,040h,040h,040h,040h	; b973  h```....h```@@@@
	defb 0a6h,0a6h,0a6h,0a6h,0a4h,004h,004h,004h,047h,071h,071h,0f1h,071h,0f1h,071h,071h	; b983  ........Gqq.q.qq
	defb 047h,047h,071h,071h,0f1h,071h,071h,0f1h,047h,047h,071h,071h,0f1h,071h,0f1h,071h	; b993  GGqq.qq.GGqq.q.q
	defb 047h,071h,071h,0f1h,071h,0f1h,071h,071h,071h,0f1h,071h,071h,071h,0f1h,071h,0f1h	; b9a3  Gqq.q.qqq.qqq.q.
	defb 071h,071h,071h,0f1h,071h,0f1h,001h,001h,071h,0f1h,071h,071h,071h,0f1h,071h,0f1h	; b9b3  qqq.q...q.qqq.q.
	defb 071h,071h,0f1h,071h,0f1h,001h,001h,001h,0a1h,0a1h,0a1h,0a1h,0f1h,0a1h,0a1h,0a1h	; b9c3  qq.q............
	defb 0a1h,0a1h,0a1h,0a1h,0f1h,0a1h,0a1h,0a1h,0f1h,0a1h,0a1h,0a1h,0f1h,0a1h,0a1h,0a1h	; b9d3  ................
	defb 0f1h,0a1h,0a1h,0a1h,0f1h,0a1h,0a1h,0a1h,0f1h,0a1h,0a1h,0a1h,0f1h,0a1h,0a1h,0a1h	; b9e3  ................
	defb 0f1h,0a1h,0a1h,0a1h,0f1h,0a1h,0a1h,0a1h,081h,081h,091h,081h,081h,081h,081h,081h	; b9f3  ................
	defb 061h,061h,081h,061h,061h,061h,061h,061h,061h,061h,081h,061h,061h,061h,061h,061h	; ba03  aa.aaaaaaa.aaaaa
	defb 081h,081h,091h,081h,081h,081h,081h,081h,061h,061h,061h,061h,061h,061h,061h,001h	; ba13  ........aaaaaaa.
	defb 061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h	; ba23  aaaaaaaaaaaaaaaa
	defb 061h,061h,060h,060h,061h,061h,061h,001h,061h,061h,061h,061h,061h,061h,061h,001h	; ba33  aa``aaa.aaaaaaa.
	defb 061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,001h	; ba43  aaaaaaaaaaaaaaa.
	defb 061h,061h,061h,061h,061h,061h,061h,001h,061h,061h,061h,061h,061h,061h,061h,001h	; ba53  aaaaaaa.aaaaaaa.
	defb 061h,060h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h	; ba63  a`aaaaaaaaaaaaaa
	defb 061h,060h,061h,061h,061h,061h,061h,001h,061h,061h,061h,061h,061h,061h,061h,061h	; ba73  a`aaaaa.aaaaaaaa
	defb 061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h	; ba83  aaaaaaaaaaaaaaaa
	defb 061h,061h,061h,061h,060h,060h,061h,061h,009h,081h,081h,081h,081h,081h,081h,001h	; ba93  aaaa``aa........
	defb 090h,089h,089h,089h,089h,089h,089h,001h,009h,069h,069h,069h,069h,069h,069h,001h	; baa3  .........iiiiii.
	defb 009h,061h,061h,061h,061h,061h,061h,001h,009h,081h,081h,081h,081h,081h,081h,001h	; bab3  .aaaaaa.........
	defb 090h,089h,089h,089h,089h,089h,089h,001h,009h,069h,069h,069h,069h,069h,069h,001h	; bac3  .........iiiiii.
	defb 009h,061h,061h,061h,061h,061h,061h,001h,009h,081h,081h,081h,081h,081h,081h,001h	; bad3  .aaaaaa.........
	defb 090h,089h,089h,089h,089h,089h,089h,001h,009h,069h,069h,069h,069h,069h,069h,001h	; bae3  .........iiiiii.
	defb 009h,061h,061h,061h,061h,061h,061h,001h,041h,041h,041h,041h,047h,041h,04fh,040h	; baf3  .aaaaaa.AAAAGAO@
	defb 041h,04fh,040h,047h,041h,040h,041h,04fh,041h,041h,040h,041h,047h,040h,04fh,041h	; bb03  AO@GA@AOAA@AG@OA
	defb 041h,041h,041h,041h,047h,04fh,047h,04fh,041h,041h,041h,041h,041h,040h,047h,04fh	; bb13  AAAAGOGOAAAAA@GO
	defb 045h,045h,045h,045h,045h,075h,075h,051h,040h,045h,045h,045h,045h,045h,045h,045h	; bb23  EEEEEuuQ@EEEEEEE
	defb 041h,041h,041h,047h,047h,047h,04fh,041h,04fh,047h,041h,041h,041h,041h,041h,041h	; bb33  AAAGGGOAOGAAAAAA
	defb 045h,045h,045h,045h,045h,041h,045h,040h,041h,041h,041h,041h,041h,001h,001h,041h	; bb43  EEEEEAE@AAAAA..A
	defb 041h,041h,041h,04fh,047h,041h,041h,041h,041h,041h,04fh,047h,041h,041h,041h,041h	; bb53  AAAOGAAAAAOGAAAA
	defb 041h,047h,041h,04fh,041h,047h,041h,041h,047h,041h,04fh,041h,04fh,040h,047h,041h	; bb63  AGAOAGAAGAOAO@GA
	defb 041h,047h,04fh,047h,041h,041h,041h,041h,04fh,047h,04fh,047h,047h,04fh,047h,047h	; bb73  AGOGAAAAOGOGGOGG
	defb 04fh,04fh,047h,04fh,047h,047h,04fh,047h,047h,047h,04fh,047h,047h,04fh,047h,04fh	; bb83  OOGOGGOGGGOGGOGO
	defb 047h,047h,047h,04fh,047h,047h,04fh,047h,0b1h,0b0h,0b0h,0b1h,0b1h,0b1h,0b1h,0b1h	; bb93  GGGOGGOG........
	defb 0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h	; bba3  ................
	defb 0b1h,0b0h,0b0h,001h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h	; bbb3  ................
	defb 0b1h,0b1h,0b1h,001h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h	; bbc3  ................
	defb 0b1h,0b1h,0b1h,001h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h	; bbd3  ................
	defb 0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h	; bbe3  ................
	defb 0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b0h,0b0h,0b0h,0b1h	; bbf3  ................
	defb 0b1h,0b1h,0b1h,001h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h	; bc03  ................
	defb 0b1h,0b1h,0b1h,0b1h,0b1h,0b0h,0b0h,0b1h,081h,081h,061h,061h,061h,061h,061h,061h	; bc13  ..........aaaaaa
	defb 061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h	; bc23  aaaaaaaaaaaaaaaa
	defb 081h,081h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,061h,081h	; bc33  ..aaaaaaaaaaaaa.
	defb 081h,081h,081h,061h,081h,061h,081h,061h,081h,081h,061h,081h,061h,081h,061h,081h	; bc43  ...a.a.a..a.a.a.
	defb 061h,061h,061h,061h,061h,061h,006h,061h,081h,061h,081h,081h,081h,081h,081h,081h	; bc53  aaaaaa.a.a......
	defb 081h,091h,081h,091h,081h,091h,081h,091h,091h,081h,091h,081h,091h,081h,091h,091h	; bc63  ................
	defb 061h,008h,060h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h	; bc73  a.`.............
	defb 081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,008h,081h	; bc83  ................
	defb 081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,001h,081h,081h,081h,081h	; bc93  ................
	defb 001h,001h,071h,071h,071h,071h,071h	; bca3

; ----------------------------------------------------------------------
; DATOS colores_de_las_letras
;   0xbcaa..0xbce0  (54 bytes)
DATA_colores_de_las_letras:
	defb 071h,071h,0f0h,075h,045h,040h,045h,050h,075h,070h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; bcaa  qq.uE@EPup......
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; bcba  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,01eh,01eh,01eh	; bcca  ................
	defb 01eh,01eh,01eh,01eh,01eh,016h	; bcda

; ----------------------------------------------------------------------
; DATOS musica_del_piso_2
;   0xbce0..0xbd74  (148 bytes)
DATA_musica_del_piso_2:
	defb 08bh,000h,08ah,001h,068h,082h,008h,033h,034h,033h,02fh,02eh,080h,02ch,080h,02bh	; bce0  ....h..343/..,.+
	defb 02ch,02bh,028h,027h,080h,025h,080h,023h,080h,027h,080h,02ch,080h,02bh,080h,02ch	; bcf0  ,+('.%.#.'.,.+.,
	defb 080h,02eh,080h,082h,010h,02fh,080h,082h,008h,033h,034h,033h,02fh,02eh,080h,02ch	; bd00  ...../...343/..,
	defb 080h,02bh,02ch,02bh,028h,027h,080h,025h,080h,023h,080h,027h,080h,02ch,080h,02bh	; bd10  .+,+('.%.#.'.,.+
	defb 080h,02ch,080h,02eh,080h,082h,010h,02ch,080h,08ch,08fh,08bh,000h,08ah,001h,068h	; bd20  .,.....,.......h
	defb 082h,008h,014h,080h,01bh,080h,014h,080h,01bh,080h,014h,080h,01bh,080h,014h,080h	; bd30  ................
	defb 01bh,080h,00fh,080h,01bh,080h,00fh,080h,01bh,080h,00fh,080h,01bh,080h,00fh,080h	; bd40  ................
	defb 01bh,080h,014h,080h,01bh,080h,014h,080h,01bh,080h,014h,080h,01bh,080h,014h,080h	; bd50  ................
	defb 01bh,080h,014h,080h,01bh,080h,014h,080h,01bh,080h,014h,080h,01bh,080h,014h,080h	; bd60  ................
	defb 01bh,080h,08ch,08fh	; bd70

; ----------------------------------------------------------------------
; DATOS musica_del_piso_3
;   0xbd74..0xbda8  (52 bytes)
DATA_musica_del_piso_3:
	defb 08bh,000h,08ah,001h,068h,082h,020h,031h,02eh,033h,031h,02eh,033h,031h,02eh,033h	; bd74  ....h. 1.31.31.3
	defb 031h,02eh,033h,082h,008h,02eh,02fh,02eh,02ch,082h,020h,02bh,080h,082h,008h,02eh	; bd84  1.3.../.,. +....
	defb 02fh,02eh,02ch,082h,020h,02bh,080h,08ch,08fh,08bh,000h,08ah,001h,068h,082h,030h	; bd94  /.,. +.......h.0
	defb 00fh,080h,08ch,08fh	; bda4

; ----------------------------------------------------------------------
; DATOS musica_del_piso_4
;   0xbda8..0xbe16  (110 bytes)
DATA_musica_del_piso_4:
	defb 08bh,000h,08ah,001h,068h,082h,008h,02bh,02ch,02bh,02ch,082h,030h,02fh,082h,008h	; bda8  ....h..+,+,.0/..
	defb 02eh,02ch,02bh,02ch,02bh,02ch,082h,030h,02fh,082h,008h,02eh,02ch,02bh,02ch,02bh	; bdb8  .,+,+,.0/...,+,+
	defb 02ch,082h,030h,02fh,082h,008h,02eh,02ch,02bh,02ch,02bh,028h,082h,020h,027h,080h	; bdc8  ,.0/...,+,+(. '.
	defb 082h,008h,02bh,02ch,02bh,028h,082h,020h,027h,080h,08ch,08fh,08bh,000h,08ah,001h	; bdd8  ..+,+(. '.......
	defb 068h,082h,020h,01bh,01ch,016h,082h,020h,01bh,01ch,016h,082h,020h,01bh,01ch,016h	; bde8  h. .... .... ...
	defb 082h,008h,00fh,080h,00fh,080h,00fh,080h,00fh,080h,00fh,080h,00fh,080h,082h,008h	; bdf8  ................
	defb 00fh,080h,00fh,080h,00fh,080h,00fh,080h,00fh,080h,00fh,080h,08ch,08fh	; be08  ..............

; ----------------------------------------------------------------------
; DATOS musica_del_titulo: Tres voces
;   0xbe16..0xbf05  (239 bytes)
DATA_musica_del_titulo:
	defb 08bh,000h,08ah,001h,067h,082h,008h,01bh,01ch,01fh,020h,01fh,01ch,08ch,08fh,08bh	; be16  ....g..... .....
	defb 000h,08ah,001h,067h,082h,006h,015h,080h,01ch,080h,015h,080h,01ch,080h,015h,080h	; be26  ...g............
	defb 01ch,080h,015h,080h,01ch,080h,014h,080h,01ch,080h,014h,080h,01ch,080h,014h,080h	; be36  ................
	defb 01ch,080h,014h,080h,01ch,080h,015h,080h,01ch,080h,015h,080h,01ch,080h,015h,080h	; be46  ................
	defb 01ch,080h,015h,080h,01ch,080h,014h,080h,01ch,080h,014h,080h,01ch,080h,014h,080h	; be56  ................
	defb 01ch,080h,014h,080h,01ch,080h,015h,080h,01ch,080h,015h,080h,01ch,080h,015h,080h	; be66  ................
	defb 01ch,080h,015h,080h,01ch,080h,014h,080h,01ch,080h,014h,080h,01ch,080h,014h,080h	; be76  ................
	defb 01ch,080h,014h,080h,01ch,080h,015h,080h,01ch,080h,015h,080h,01ch,080h,015h,080h	; be86  ................
	defb 01ch,080h,015h,080h,01ch,080h,014h,080h,01ch,080h,014h,080h,01ch,080h,015h,080h	; be96  ................
	defb 01ch,080h,015h,080h,080h,080h,08ch,08fh,08bh,000h,08ah,001h,068h,082h,00ch,021h	; bea6  ............h..!
	defb 082h,018h,024h,028h,02dh,082h,00ch,030h,032h,030h,02fh,02dh,082h,018h,02fh,080h	; beb6  ..$(-..020/-../.
	defb 082h,00ch,033h,034h,02fh,032h,030h,02fh,02dh,02dh,02ch,02dh,02fh,02ch,082h,018h	; bec6  ..34/20/--,-/,..
	defb 028h,080h,082h,00ch,021h,082h,018h,024h,028h,02dh,082h,00ch,030h,032h,030h,02fh	; bed6  (...!..$(-..020/
	defb 02dh,082h,018h,02fh,080h,082h,00ch,033h,034h,02fh,032h,030h,02fh,082h,016h,02dh	; bee6  -../...34/20/..-
	defb 082h,002h,080h,082h,00ch,02dh,02ch,028h,02ch,082h,018h,02dh,080h,08ch,08fh	; bef6  .....-,(,..-...

; ----------------------------------------------------------------------
; DATOS musica_del_piso_1
;   0xbf05..0xbf54  (79 bytes)
DATA_musica_del_piso_1:
	defb 08bh,000h,08ah,001h,068h,082h,020h,027h,028h,022h,027h,027h,080h,027h,028h,022h	; bf05  ....h. '("''.'("
	defb 027h,027h,080h,01fh,020h,022h,01bh,01bh,080h,01fh,020h,022h,01bh,01bh,080h,01fh	; bf15  ''.. ".... "....
	defb 020h,022h,023h,022h,020h,01fh,020h,022h,027h,027h,080h,08ch,08fh,08bh,000h,08ah	; bf25   "#" . "''......
	defb 001h,068h,082h,030h,00fh,080h,08ch,08fh,08ah,001h,068h,082h,004h,049h,080h,03dh	; bf35  .h.0......h..I.=
	defb 080h,08fh,08ah,001h,06ah,082h,010h,021h,022h,024h,022h,021h,022h,024h,08fh	; bf45  ....j..!"$"!"$.

; ----------------------------------------------------------------------
; DATOS ruido_de_andar: De lado
;   0xbf54..0xbf59  (5 bytes)
DATA_ruido_de_andar:
	defb 082h,002h,034h,028h,08fh	; bf54

; ----------------------------------------------------------------------
; DATOS ruido_de_la_escalera
;   0xbf59..0xbf63  (10 bytes)
DATA_ruido_de_la_escalera:
	defb 08ah,001h,068h,082h,002h,03eh,043h,037h,03eh,08fh	; bf59  ..h..>C7>.

; ----------------------------------------------------------------------
; DATOS ruido_de_caer
;   0xbf63..0xbf76  (19 bytes)
DATA_ruido_de_caer:
	defb 08ah,001h,066h,082h,001h,03bh,03ah,039h,038h,037h,036h,035h,034h,033h,032h,031h	; bf63  ..f..;:987654321
	defb 030h,02fh,08fh	; bf73

; ----------------------------------------------------------------------
; DATOS musica_de_morir
;   0xbf76..0xbf95  (31 bytes)
DATA_musica_de_morir:
	defb 08ah,001h,068h,082h,006h,027h,028h,02ah,02bh,02ah,028h,027h,028h,02ah,02bh,02ah	; bf76  ..h..'(*+*('(*+*
	defb 028h,082h,002h,027h,028h,027h,028h,027h,028h,027h,028h,082h,00ch,027h,08fh	; bf86  (..'('('('(..'.

; ----------------------------------------------------------------------
; DATOS musica_de_piso_hecho: Dos voces
;   0xbf95..0xbfc1  (44 bytes)
DATA_musica_de_piso_hecho:
	defb 08ah,001h,068h,082h,00ah,021h,024h,021h,027h,026h,024h,082h,014h,02dh,08fh,08ah	; bf95  ..h..!$!'&$..-..
	defb 001h,067h,082h,00ah,028h,02dh,030h,02fh,02dh,02ch,082h,014h,039h,08fh,08ah,001h	; bfa5  .g..(-0/-,..9...
	defb 06ah,082h,001h,03bh,039h,028h,02bh,023h,01fh,01ch,010h,08fh	; bfb5  j..;9(+#....

; ----------------------------------------------------------------------
; DATOS ruido_del_salto
;   0xbfc1..0xbfed  (44 bytes)
DATA_ruido_del_salto:
	defb 08ah,001h,068h,082h,001h,02bh,02ch,02dh,02eh,02fh,030h,031h,032h,033h,034h,035h	; bfc1  ..h..+,-./012345
	defb 036h,037h,036h,035h,034h,033h,032h,031h,030h,02fh,02eh,02dh,02ch,02bh,02ah,029h	; bfd1  676543210/.-,+*)
	defb 028h,027h,026h,024h,023h,022h,021h,020h,082h,008h,01fh,08fh	; bfe1  ('&$#"! ....

; ----------------------------------------------------------------------
; DATOS ruido_del_hielo
;   0xbfed..0xc000  (19 bytes)
DATA_ruido_del_hielo:
	defb 08ah,001h,06ah,082h,001h,048h,049h,04ah,04bh,04ch,04dh,04eh,04fh,08fh,0ffh,0ffh	; bfed  ..j..HIJKLMNO...
	defb 0ffh,0ffh,0ffh	; bffd
