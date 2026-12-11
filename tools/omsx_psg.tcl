# Cotejo de las musicas sin ventana. El cartucho se queda en el titulo (0xC001, la cuenta que lleva a la
# demostracion, se vuelve a poner a 0x80 en cada vuelta de 0x6F7A) con el sonido encendido (0xC09A = 0xFF).
# En vueltas fijas de la interrupcion, al llegar a "call toca_sonido" (0x4ADC), se llama de verdad a
# prepara_sonido (0x74B0) y despues a suena (0x6EC8) con HL = la pieza, como hace el juego.
# Despues de cada toca_sonido (0x4ADF) se apuntan los registros 0-13 del PSG.
# Lo mismo hace tools/coteja_psg.py con el motor de tools/musica.py, pieza a pieza.
# work/omsx/psg.txt: "vuelta r0 r1 ... r13" (vuelta 0 = la primera con el titulo en pantalla).
set renderer none
set throttle off
set mute on
set ::n -1
set ::pend -1
set ::hl -1
set ::out [open [file normalize work/omsx/psg.txt] w]
source [file normalize tools/omsx_psg_plan.tcl]
proc empuja {v} {
    set sp [expr {[reg sp] - 2}]
    debug write memory $sp [expr {$v & 0xFF}]
    debug write memory [expr {$sp + 1}] [expr {$v >> 8}]
    reg sp $sp
}
debug set_bp 0x6F7A {} {
    if {$::n < 0} { set ::n 0; debug write memory 0xC09A 0xFF }
    debug write memory 0xC001 0x80
}
debug set_bp 0x4ADC {} {
    if {$::pend >= 0} {
        empuja 0x4ADC
        empuja 0x6EC8
        reg pc 0x74B0
        set ::hl $::pend
        set ::pend -1
    }
}
debug set_bp 0x6EC8 {} {
    if {$::hl >= 0} { reg hl $::hl; set ::hl -1 }
}
debug set_bp 0x4ADF {} {
    if {$::n < 0} return
    set l $::n
    for {set r 0} {$r < 14} {incr r} { lappend l [debug read "PSG regs" $r] }
    puts $::out $l
    incr ::n
    if {[dict exists $::pide $::n]} { set ::pend [dict get $::pide $::n] }
    if {$::n >= $::total} { close $::out; exit }
}
after time 600 { close $::out; exit }
