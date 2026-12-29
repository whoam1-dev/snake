SYS_READ            	equ 0
SYS_WRITE           	equ 1
SYS_OPEN            	equ 2
SYS_CLOSE           	equ 3
SYS_POLL            	equ 7
SYS_SIGACTION       	equ 13
SYS_SIGRETURN       	equ 15
SYS_IOCTL           	equ 16
SYS_NANOSLEEP       	equ 35
SYS_GETPID         	 	equ 39
SYS_EXIT            	equ 60
SYS_GETDENTS        	equ 217
SYS_CLOCK_GETTIME   	equ 228

STDOUT              	equ 1
STDERR              	equ 2

TCGETS              	equ 0x5401
TCSETS              	equ 0x5402
TIOCGWINSZ          	equ 0x5413

TICK_NS            		equ 150000000
MAX_CELLS           	equ 8192        ; max snake length = board size

%macro print 2              ; address, length
    mov rax, SYS_WRITE
    mov rdi, STDOUT
    mov rsi, %1
    mov rdx, %2
    syscall
%endmacro

%macro print_times 3        ; address, length, count
    mov rsi, %1
    mov rdx, %2
    mov r14, %3
    call write_repeated
%endmacro

section .data
    proc_name db "snake", 0

    MIN_GRID_COLS       equ 7
    MIN_GRID_ROWS       equ 7
    MIN_NEEDED_W        equ MIN_GRID_COLS*4 + 5
    MIN_NEEDED_H        equ MIN_GRID_ROWS*2 + 2
    MIN_START_W         equ 60
    MIN_START_H         equ MIN_GRID_ROWS*2 + 3

    enter_alt           db 0x1b, '[?1049h'
    enter_alt_len       equ $ - enter_alt
    clear_scr           db 0x1b, '[2J'
    clear_scr_len       equ $ - clear_scr
    exit_alt            db 0x1b, '[?1049l'
    exit_alt_len        equ $ - exit_alt
    hide_cur            db 0x1b, '[?25l'
    hide_cur_len        equ $ - hide_cur
    show_cur            db 0x1b, '[?25h'
    show_cur_len        equ $ - show_cur
    home                db 0x1b, '[H'
    home_len            equ $ - home

    mouse_on            db 0x1b, '[?1000h', 0x1b, '[?1006h'
    mouse_on_len        equ $ - mouse_on
    mouse_off           db 0x1b, '[?1006l', 0x1b, '[?1000l'
    mouse_off_len       equ $ - mouse_off

    maximize_scr        db 0x1b, '[8;999;999t', 0x1b, '[9;0t', 0x1b, '[10;0t'
    maximize_scr_len    equ $ - maximize_scr

    fullscreen_msg     	db "only fullscreen supported", 10
    fullscreen_msg_len 	equ $ - fullscreen_msg

    too_big_msg         db "terminal too large, try a bigger font", 10
    too_big_msg_len     equ $ - too_big_msg

    path_drm            db "/sys/class/drm", 0
    prefix_drm          db "/sys/class/drm/", 0
    modes_suffix        db "/modes", 0

    logo0               db "      █████████                       █████                   "
    logo0_len           equ $ - logo0
    logo1               db "     ███▒▒▒▒▒███                     ▒▒███                    "
    logo1_len           equ $ - logo1
    logo2               db "    ▒███    ▒▒▒  ████████    ██████   ▒███ █████  ██████     "
    logo2_len           equ $ - logo2
    logo3               db "    ▒▒█████████ ▒▒███▒▒███  ▒▒▒▒▒███  ▒███▒▒███  ███▒▒███    "
    logo3_len           equ $ - logo3
    logo4               db "     ▒▒▒▒▒▒▒▒███ ▒███ ▒███   ███████  ▒██████▒  ▒███████     "
    logo4_len           equ $ - logo4
    logo5               db "     ███    ▒███ ▒███ ▒███  ███▒▒███  ▒███▒▒███ ▒███▒▒▒        "
    logo5_len           equ $ - logo5
    logo6               db "    ▒▒█████████  ████ █████▒▒████████ ████ █████▒▒██████     "
    logo6_len           equ $ - logo6
    logo7               db "     ▒▒▒▒▒▒▒▒▒  ▒▒▒▒ ▒▒▒▒▒  ▒▒▒▒▒▒▒▒ ▒▒▒▒ ▒▒▒▒▒  ▒▒▒▒▒▒       "
    logo7_len           equ $ - logo7

    LOGO_W              equ 60
    LOGO_H              equ 8

    logo_lines:
        dq logo0, logo0_len
        dq logo1, logo1_len
        dq logo2, logo2_len
        dq logo3, logo3_len
        dq logo4, logo4_len
        dq logo5, logo5_len
        dq logo6, logo6_len
        dq logo7, logo7_len

    BUTTON_W            equ 14
    BUTTON_H            equ 3

    button_top          db "╭────────────╮"
    button_top_len      equ $ - button_top
    button_label        db "│    PLAY    │"
    button_label_len    equ $ - button_label
    button_bottom       db "╰────────────╯"
    button_bottom_len   equ $ - button_bottom

    ; hint box shown before the first move
    HINT_W            	equ 26
    HINT_H            	equ 4

    hint_top          	db "╭────────────────────────╮"
    hint_top_len      	equ $ - hint_top
    hint_start          db "│  PRESS SPACE TO START  │"
    hint_start_len      equ $ - hint_start
    hint_move           db "│    USE ←↑↓→ TO MOVE    │"
    hint_move_len       equ $ - hint_move
    hint_bottom         db "╰────────────────────────╯"
    hint_bottom_len     equ $ - hint_bottom

    food_symbol         db 0xe2, 0x97, 0x86          ; ◆

    game_over_msg       db "GAME OVER"
    game_over_msg_len   equ $ - game_over_msg
    win_msg             db "YOU WIN!"
    win_msg_len         equ $ - win_msg

    ; board pieces
    corner_tl           db "╔"
    corner_tr           db "╗"
    corner_bl           db "╚"
    corner_br           db "╝"
    wall_h              db "═"
    wall_v              db "║"
    dot                 db "·"
    space               db " "          ; newline has to stay right after this
    newline             db 10

    ; every body segment is a 5x3 sprite. each cell says in which directions
    ; the line continues: 1=up 2=right 4=down 8=left
    segment_shape:
        db 6, 10, 10, 10, 12        ; ╭───╮
        db 5,  0,  0,  0,  5        ; │   │
        db 3, 10, 10, 10,  9        ; ╰───╯

    ; indexed by the bits above, 3 bytes each
    line_chars          db "   │─╰││╭├─╯─┴╮┤┬┼"

    ; same order as snake_dir: up, right, down, left
    head_chars          db "▲▶▼◀"

section .bss
    winsize_buf     resb  8
    new_action      resb 32
    old_sigint      resb 32
    old_sigterm     resb 32
    termios_old     resb 60
    termios_new     resb 60

    term_cols       resq  1
    term_rows       resq  1
    board_height    resq  1
    board_width  	resq  1
    resized     	resq  1
    layout_failed   resq  1

    button_col     	resq  1
    button_row      resq  1

    hint_row        resq  1
    hint_col        resq  1
    hint_visible    resq  1

    top_margin      resq  1
    bottom_margin   resq  1
    left_margin     resq  1
    right_margin    resq  1
    grid_rows       resq  1
    grid_cols       resq  1

    snake_rows      resq  MAX_CELLS
    snake_cols      resq  MAX_CELLS
    snake_dir       resq  1
    timespec        resq  2

    pollfd          resb  8
    input_buf       resb 32
    input_len       resq  1
    last_moved_dir  resq  1

    food_row        resq 1
    food_col        resq 1
    rng_seed        resq 1

    dir_entries     resb 2048
    modes_buf       resb 64
    path_buf        resb 128
    found_display   resq 1

    ; used while redrawing part of the board
    area_buf        resb 128
    area_row        resq 1
    area_col        resq 1
    area_width      resq 1
    area_height     resq 1

    old_head_row 	resq 1
    old_head_col 	resq 1
    old_tail_row 	resq 1
    old_tail_col 	resq 1
    new_head_row 	resq 1
    new_head_col 	resq 1
    new_tail_row 	resq 1
    new_tail_col 	resq 1

section .text
    global _start

_start:
    print maximize_scr, maximize_scr_len

    ; give the terminal time to resize
    mov rdi, 50000000
    call sleep_ns

    call get_term_size

    call is_fullscreen
    test rax, rax
    jz exit_not_fullscreen

    mov rax, [term_cols]
    cmp rax, MIN_START_W
    jb exit_not_fullscreen
    mov rax, [term_rows]
    cmp rax, MIN_START_H
    jb exit_not_fullscreen

    call setup_screen
    call enable_raw_mode
    call install_signal_handlers
    call draw_menu
    jmp menu_loop

setup_screen:
    print enter_alt, enter_alt_len

    print clear_scr, clear_scr_len

    print hide_cur, hide_cur_len

    print home, home_len

    print mouse_on, mouse_on_len
    ret

enable_raw_mode:
    mov rax, SYS_IOCTL
    mov rdi, 0
    mov rsi, TCGETS
    lea rdx, [termios_old]
    syscall

    lea rsi, [termios_old]
    lea rdi, [termios_new]
    mov rcx, 60
    rep movsb

    and dword [termios_new + 12], ~(0x8 | 0x2)
    or dword [termios_new + 12], 0x1

    mov rax, SYS_IOCTL
    mov rdi, 0
    mov rsi, TCSETS
    lea rdx, [termios_new]
    syscall
    ret

restore_termios:
    mov rax, SYS_IOCTL
    mov rdi, 0
    mov rsi, TCSETS
    lea rdx, [termios_old]
    syscall
    ret

install_signal_handlers:
    lea rax, [cleanup]
    mov [new_action], rax

    mov qword [new_action + 8], 0x04000000
    lea rax, [signal_return]
    mov [new_action + 16], rax
    mov qword [new_action + 24], 0

    mov rax, SYS_SIGACTION
    mov rdi, 2
    lea rsi, [new_action]
    lea rdx, [old_sigint]
    mov r10, 8
    syscall

    mov rax, SYS_SIGACTION
    mov rdi, 15
    lea rsi, [new_action]
    lea rdx, [old_sigterm]
    mov r10, 8
    syscall

    lea rax, [on_resize]
    mov [new_action], rax
    mov rax, SYS_SIGACTION
    mov rdi, 28
    lea rsi, [new_action]
    xor rdx, rdx
    mov r10, 8
    syscall
    ret

signal_return:
    mov rax, SYS_SIGRETURN
    syscall

on_resize:
    mov qword [resized], 1
    ret

cleanup:
    call restore_terminal
    mov rax, SYS_EXIT
    xor rdi, rdi
    syscall

abort_resize:
    call restore_terminal
    
exit_not_fullscreen:
    mov rax, SYS_WRITE
    mov rdi, STDERR
    lea rsi, [fullscreen_msg]
    mov rdx, fullscreen_msg_len
    syscall
    mov rax, SYS_EXIT
    mov rdi, 1
    syscall

abort_too_big:
    call restore_terminal
    mov rax, SYS_WRITE
    mov rdi, STDERR
    lea rsi, [too_big_msg]
    mov rdx, too_big_msg_len
    syscall
    mov rax, SYS_EXIT
    mov rdi, 1
    syscall

restore_terminal:
    call restore_termios
    print mouse_off, mouse_off_len
    print show_cur, show_cur_len
    print exit_alt, exit_alt_len
    ret

get_term_size:
    mov rax, SYS_IOCTL
    mov rdi, 1
    mov rsi, TIOCGWINSZ
    lea rdx, [winsize_buf]
    syscall

    movzx rax, word [winsize_buf + 2]
    mov [term_cols], rax
    movzx rax, word [winsize_buf + 0]
    mov [term_rows], rax
    ret

is_fullscreen:
    movzx r12d, word [winsize_buf + 4]
    movzx r13d, word [winsize_buf + 6]
    test r12d, r12d
    jz .fallback
    test r13d, r13d
    jz .fallback

    mov qword [found_display], 0

    mov rax, SYS_OPEN
    lea rdi, [path_drm]
    mov rsi, 0x10000
    xor rdx, rdx
    syscall
    test rax, rax
    js .fallback
    mov r14, rax

.read_dir:
    mov rax, SYS_GETDENTS
    mov rdi, r14
    lea rsi, [dir_entries]
    mov rdx, 2048
    syscall
    test rax, rax
    jle .dir_done
    mov r15, rax
    xor rbx, rbx

.loop_entries:
    cmp rbx, r15
    jge .read_dir
    lea rbp, [dir_entries + rbx]
    movzx ecx, word [rbp + 16]
    test ecx, ecx
    jz .dir_done

    cmp byte [rbp + 19], '.'
    je .next_entry

    lea rdi, [path_buf]
    lea rdx, [prefix_drm]
    
.copy_prefix:
    mov al, [rdx]
    test al, al
    jz .name_start
    mov [rdi], al
    inc rdx
    inc rdi
    jmp .copy_prefix

.name_start:
    lea rsi, [rbp + 19]
    
.copy_name:
    mov al, [rsi]
    test al, al
    jz .suffix_start
    mov [rdi], al
    inc rsi
    inc rdi
    jmp .copy_name

.suffix_start:
    lea rdx, [modes_suffix]
    
.copy_suffix:
    mov al, [rdx]
    mov [rdi], al
    test al, al
    jz .open_modes
    inc rdx
    inc rdi
    jmp .copy_suffix

.open_modes:
    mov rax, SYS_OPEN
    lea rdi, [path_buf]
    xor rsi, rsi
    xor rdx, rdx
    syscall
    test rax, rax
    js .next_entry
    mov r10, rax

    mov rax, SYS_READ
    mov rdi, r10
    lea rsi, [modes_buf]
    mov rdx, 64
    syscall
    mov r8, rax
    mov rax, SYS_CLOSE
    mov rdi, r10
    syscall
    test r8, r8
    jle .next_entry

    mov qword [found_display], 1

    ; format is WIDTHxHEIGHT
    lea rsi, [modes_buf]
    call parse_number
    mov r8, rax
    inc rsi
    call parse_number
    mov r9, rax

    test r8, r8
    jz .next_entry
    test r9, r9
    jz .next_entry

    mov rax, r8
    imul rax, rax, 4
    xor rdx, rdx
    mov rcx, 5
    div rcx
    cmp r12, rax
    jb .next_entry

    mov rax, r9
    imul rax, rax, 4
    xor rdx, rdx
    mov rcx, 5
    div rcx
    cmp r13, rax
    jb .next_entry

    mov rax, SYS_CLOSE
    mov rdi, r14
    syscall
    mov rax, 1
    ret

.next_entry:
    movzx ecx, word [rbp + 16]
    add rbx, rcx
    jmp .loop_entries

.dir_done:
    mov rax, SYS_CLOSE
    mov rdi, r14
    syscall
    cmp qword [found_display], 0
    jne .not_full

.fallback:
    cmp qword [term_cols], 80
    jb .not_full
    cmp qword [term_rows], 24
    jb .not_full
    mov rax, 1
    ret

.not_full:
    xor rax, rax
    ret

; reads a decimal number at rsi into rax, rsi ends up behind it
parse_number:
    xor eax, eax
    
.next_digit:
    movzx ecx, byte [rsi]
    sub ecx, '0'
    cmp ecx, 9
    ja .done
    imul rax, rax, 10
    add rax, rcx
    inc rsi
    jmp .next_digit
    
.done:
    ret

calc_layout:
    call get_term_size

    mov qword [layout_failed], 0

    mov rax, [term_cols]
    cmp rax, 5
    jbe .col_error
    sub rax, 5
    mov rbx, 4
    xor rdx, rdx
    div rbx
    cmp rax, MIN_GRID_COLS
    jb .col_error
    mov [grid_cols], rax

    mov rax, rdx
    mov rbx, 2
    xor rdx, rdx
    div rbx
    mov [left_margin], rax
    mov [right_margin], rax
    test rdx, rdx
    jz .no_extra_back
    inc qword [right_margin]
    
.no_extra_back:
    mov rax, [grid_cols]
    imul rax, rax, 4
    add rax, 3
    mov [board_width], rax
    jmp .rows_calc

.col_error:
    mov qword [layout_failed], 1
    ret

.rows_calc:
    mov rax, [term_rows]
    cmp rax, 2
    jbe .row_error
    sub rax, 2
    test rax, 1
    jnz .have_inner
    dec rax
    
.have_inner:
    cmp rax, 1
    jge .inner_ok
    mov rax, 1
    
.inner_ok:
    mov [board_height], rax
    mov rcx, rax
    shr rcx, 1
    mov [grid_rows], rcx
    cmp rcx, MIN_GRID_ROWS
    jb .row_error

    mov rbx, [term_rows]
    sub rbx, [board_height]
    sub rbx, 2
    mov rax, rbx
    shr rax, 1
    mov [top_margin], rax
    mov rcx, rbx
    sub rcx, rax
    mov [bottom_margin], rcx

    mov rax, [grid_rows]
    imul rax, [grid_cols]
    cmp rax, MAX_CELLS
    ja abort_too_big
    ret

.row_error:
    mov qword [layout_failed], 1
    ret

draw_game:
    print clear_scr, clear_scr_len
    print home, home_len

    print_times space, 2, [top_margin]

    ; top wall
    call draw_left_margin
    print corner_tl, 3
    print_times wall_h, 3, [board_width]
    print corner_tr, 3
    call draw_right_margin

    mov r12, [board_height]
.side_walls:
    test r12, r12
    jz .bottom
    call draw_left_margin
    print wall_v, 3
    print_times space, 1, [board_width]
    print wall_v, 3
    call draw_right_margin
    dec r12
    jmp .side_walls

.bottom:
    call draw_left_margin
    print corner_bl, 3
    print_times wall_h, 3, [board_width]
    print corner_br, 3
    call draw_right_margin

    print_times newline, 1, [bottom_margin]

    xor r12, r12
    call draw_dots
    call init_snake
    ret

draw_left_margin:
    print_times space, 1, [left_margin]
    ret

draw_right_margin:
    print_times space, 1, [right_margin]
    ret

; writes the string at rsi (rdx bytes) r14 times
write_repeated:
    test r14, r14
    jz .done
    mov rax, SYS_WRITE
    mov rdi, STDOUT
    syscall
    dec r14
    jmp write_repeated
    
.done:
    ret

draw_dots:
    cmp r12, [grid_rows]
    jge .dots_done

    xor r13, r13
    
.dot_col:
    cmp r13, [grid_cols]
    jge .next_row

    mov rdi, r12
    mov rsi, r13
    call cell_to_screen
    call move_cursor

    print dot, 2

    inc r13
    jmp .dot_col

.next_row:
    inc r12
    jmp draw_dots

.dots_done:
    ret

cell_to_screen:
    mov rax, [top_margin]
    lea rax, [rax + 2*rdi + 3]

    mov rdx, [left_margin]
    lea rdx, [rdx + 4*rsi + 5]
    ret

move_cursor:
    push rbp
    mov rbp, rsp
    sub rsp, 32

    mov rdi, rsp

    mov byte [rdi], 0x1b
    mov byte [rdi+1], '['
    add rdi, 2

    push rdx
    call write_number
    pop rax

    mov byte [rdi], ';'
    inc rdi

    call write_number
    mov byte [rdi], 'H'
    inc rdi

    mov rsi, rsp
    mov rdx, rdi
    sub rdx, rsi
    mov rax, SYS_WRITE
    mov rdi, 1
    syscall

    mov rsp, rbp
    pop rbp
    ret

write_number:
    push rbx
    sub rsp, 16
    mov rsi, rsp
    add rsi, 16

    mov rcx, 10

    test rax, rax
    jnz .loop
    dec rsi
    mov byte [rsi], '0'
    jmp .copy

.loop:
    xor rdx, rdx
    div rcx
    add dl, '0'
    dec rsi
    mov [rsi], dl
    test rax, rax
    jnz .loop

.copy:
    mov rcx, rsp
    add rcx, 16
    sub rcx, rsi
    
.copy_loop:
    test rcx, rcx
    jz .done
    mov al, [rsi]
    mov [rdi], al
    inc rsi
    inc rdi
    dec rcx
    jmp .copy_loop

.done:
    add rsp, 16
    pop rbx
    ret

; rdi/rsi = old cell, rdx/rcx = new cell
redraw_move:
    push rbx
    push r12
    push r13
    push r14

    mov r12, rdx
    mov r13, rcx

    call cell_to_screen
    mov rbx, rax
    mov r14, rdx

    mov rdi, r12
    mov rsi, r13
    call cell_to_screen

    mov rcx, rbx
    cmp rax, rcx
    cmovl rcx, rax
    sub rcx, 1
    mov [area_row], rcx

    mov rcx, rbx
    cmp rax, rcx
    cmovg rcx, rax
    add rcx, 1
    mov rbx, rcx
    sub rbx, [area_row]
    inc rbx
    mov [area_height], rbx

    mov rcx, r14
    cmp rdx, rcx
    cmovl rcx, rdx
    sub rcx, 2
    mov [area_col], rcx

    mov rcx, r14
    cmp rdx, rcx
    cmovg rcx, rdx
    add rcx, 2
    mov rbx, rcx
    sub rbx, [area_col]
    inc rbx
    mov [area_width], rbx

    mov rdi, [area_row]
    mov rsi, [area_col]
    mov rdx, [area_width]
    mov rcx, [area_height]
    call redraw_area

    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; rdi = row, rsi = col, rdx = width, rcx = height
; r15 holds the snake length (also everywhere else)
redraw_area:
    push rbx
    push rbp
    push r12
    push r13
    push r14

    mov [area_row], rdi
    mov [area_col], rsi
    mov [area_width], rdx
    mov [area_height], rcx

    mov rax, [area_width]
    imul rax, [area_height]
    mov rcx, rax
    lea rdi, [area_buf]
    xor eax, eax
    rep stosb

    xor r14, r14
    
.seg_loop:
    cmp r14, r15
    jge .render_phase

    lea rbx, [snake_rows]
    mov rdi, [rbx + r14*8]
    lea rbx, [snake_cols]
    mov rsi, [rbx + r14*8]
    call cell_to_screen
    mov r12, rax
    mov r13, rdx

    lea rbp, [r12 - 1]
    lea rbx, [rbp + 2]
    cmp rbx, [area_row]
    jl .next_seg
    mov rbx, [area_row]
    add rbx, [area_height]
    cmp rbp, rbx
    jge .next_seg

    mov rcx, r13
    sub rcx, 2
    lea rbx, [rcx + 4]
    cmp rbx, [area_col]
    jl .next_seg
    mov rbx, [area_col]
    add rbx, [area_width]
    cmp rcx, rbx
    jge .next_seg

    xor r8, r8
    
.sprite_row:
    cmp r8, 3
    jge .next_seg

    mov r9, rbp
    add r9, r8
    cmp r9, [area_row]
    jl .next_sprite_row
    mov rbx, [area_row]
    add rbx, [area_height]
    cmp r9, rbx
    jge .next_sprite_row

    xor r10, r10
    
.sprite_col:
    cmp r10, 5
    jge .next_sprite_row

    mov r11, rcx
    add r11, r10
    cmp r11, [area_col]
    jl .next_sprite_col
    mov rbx, [area_col]
    add rbx, [area_width]
    cmp r11, rbx
    jge .next_sprite_col

    mov rdi, r9
    sub rdi, [area_row]
    imul rdi, [area_width]
    mov rbx, r11
    sub rbx, [area_col]
    add rdi, rbx

    mov rdx, r8
    imul rdx, 5
    add rdx, r10
    lea rbx, [segment_shape]
    movzx eax, byte [rbx + rdx]
    or al, 0x10
    cmp r8, 1
    jne .no_head
    cmp r10, 2
    jne .no_head
    test r14, r14
    jnz .no_head
    or al, 0x20
    
.no_head:
    lea rbx, [area_buf]
    or [rbx + rdi], al

.next_sprite_col:
    inc r10
    jmp .sprite_col
    
.next_sprite_row:
    inc r8
    jmp .sprite_row
    
.next_seg:
    inc r14
    jmp .seg_loop

.render_phase:
    mov r12, [area_row]
    mov r14, r12
    add r14, [area_height]
    mov rbp, [area_col]
    add rbp, [area_width]

.row_loop:
    cmp r12, r14
    jge .done_composite

    mov r13, [area_col]
    
.col_loop:
    cmp r13, rbp
    jge .next_row

    mov rax, r12
    sub rax, [area_row]
    imul rax, [area_width]
    mov rcx, r13
    sub rcx, [area_col]
    add rax, rcx
    lea rbx, [area_buf]
    movzx eax, byte [rbx + rax]

    test al, 0x20
    jnz .is_head
    test al, 0x0F
    jnz .is_mask
    test al, 0x10
    jnz .is_space

    call is_dot_position
    jc .is_space

    lea rsi, [dot]
    mov rdx, 2
    jmp .do_write

.is_head:
    mov rax, [snake_dir]
    imul rax, 3
    lea rsi, [head_chars]
    add rsi, rax
    mov rdx, 3
    jmp .do_write

.is_mask:
    and eax, 0x0F
    imul eax, 3
    lea rsi, [line_chars]
    add rsi, rax
    mov rdx, 3
    jmp .do_write

.is_space:
    lea rsi, [space]
    mov rdx, 1

.do_write:
    push rdx
    mov rbx, rsi
    mov rax, r12
    mov rdx, r13
    call move_cursor
    pop rdx
    mov rax, SYS_WRITE
    mov rdi, 1
    mov rsi, rbx
    syscall

    inc r13
    jmp .col_loop

.next_row:
    inc r12
    jmp .row_loop

.done_composite:
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret

; is there a dot at screen row r12, column r13? carry set = no
is_dot_position:
    mov rdx, r12
    sub rdx, [top_margin]
    sub rdx, 3
    js .no
    test rdx, 1
    jnz .no
    shr rdx, 1
    cmp rdx, [grid_rows]
    jge .no

    mov rdx, r13
    sub rdx, [left_margin]
    sub rdx, 5
    js .no
    test rdx, 3
    jnz .no
    shr rdx, 2
    cmp rdx, [grid_cols]
    jge .no
    clc
    ret
    
.no:
    stc
    ret

init_snake:
    ; seed from clock, tsc and pid
    mov rax, SYS_CLOCK_GETTIME
    mov rdi, 1                   ; CLOCK_MONOTONIC
    lea rsi, [timespec]
    syscall

    mov rax, [timespec + 8]
    mov rbx, [timespec]
    xor rax, rbx
    shl rax, 17
    mov [rng_seed], rax

    rdtsc
    shl rdx, 32
    or rax, rdx
    xor [rng_seed], rax

    mov rax, SYS_GETPID
    syscall
    shl rax, 32
    xor [rng_seed], rax

    mov rax, [rng_seed]
    test rax, rax
    jnz .seed_ok
    mov rax, 0x9e3779b97f4a7c15
    
.seed_ok:
    mov [rng_seed], rax

    ; start in the middle, along the longer side
    mov rax, [grid_rows]
    shr rax, 1
    mov [snake_rows], rax

    mov rax, [grid_cols]
    shr rax, 1
    mov [snake_cols], rax

    mov rax, [grid_cols]
    cmp rax, [grid_rows]
    jge .horizontal

.vertical:
    mov rax, [snake_rows]
    lea rbx, [rax + 1]
    mov [snake_rows + 8], rbx
    lea rbx, [rax + 2]
    mov [snake_rows + 16], rbx
    lea rbx, [rax + 3]
    mov [snake_rows + 24], rbx

    mov rax, [snake_cols]
    mov [snake_cols + 8], rax
    mov [snake_cols + 16], rax
    mov [snake_cols + 24], rax

    mov qword [snake_dir], 0
    jmp .snake_ready

.horizontal:
    mov rax, [snake_cols]
    lea rbx, [rax + 1]
    mov [snake_cols + 8], rbx
    lea rbx, [rax + 2]
    mov [snake_cols + 16], rbx
    lea rbx, [rax + 3]
    mov [snake_cols + 24], rbx

    mov rax, [snake_rows]
    mov [snake_rows + 8], rax
    mov [snake_rows + 16], rax
    mov [snake_rows + 24], rax

    mov qword [snake_dir], 3

.snake_ready:
    mov r15, 4
    mov rax, [snake_dir]
    mov [last_moved_dir], rax

    mov r8, 0x7fffffff
    xor r9, r9
    mov r10, 0x7fffffff
    xor r11, r11

    xor r14, r14
.init_loop:
    cmp r14, r15
    jge .init_draw
    lea rbx, [snake_rows]
    mov rdi, [rbx + r14*8]
    lea rbx, [snake_cols]
    mov rsi, [rbx + r14*8]
    call cell_to_screen

    cmp rax, r8
    cmovl r8, rax
    cmp rax, r9
    cmovg r9, rax
    cmp rdx, r10
    cmovl r10, rdx
    cmp rdx, r11
    cmovg r11, rdx

    inc r14
    jmp .init_loop

.init_draw:
    mov rdi, r8
    sub rdi, 1
    mov rsi, r10
    sub rsi, 2
    mov rdx, r11
    sub rdx, r10
    add rdx, 5
    mov rcx, r9
    sub rcx, r8
    add rcx, 3
    call redraw_area

    call spawn_food
    call draw_food
    ret

game_loop:
    cmp qword [resized], 0
    jne abort_resize

    xor rdx, rdx
    call poll_stdin
    cmp qword [resized], 0
    jne abort_resize

    test rax, rax
    jle .no_input
    call read_arrow_keys

.no_input:
    mov rdi, [snake_rows]
    mov rsi, [snake_cols]

    mov rax, [snake_dir]
    test rax, rax
    jz .go_up
    cmp rax, 1
    je .go_right
    cmp rax, 2
    je .go_down
    dec rsi
    jmp .bounds_check

.go_up:
    dec rdi
    jmp .bounds_check

.go_right:
    inc rsi
    jmp .bounds_check

.go_down:
    inc rdi

.bounds_check:
    cmp rdi, 0
    jl .game_over
    cmp rdi, [grid_rows]
    jge .game_over
    cmp rsi, 0
    jl .game_over
    cmp rsi, [grid_cols]
    jge .game_over

    mov rcx, r15
    sub rcx, 2

.self_check:
    cmp rcx, 0
    jl .no_self_collision
    mov rax, [snake_rows + rcx*8]
    cmp rax, rdi
    jne .next_self_check
    mov rax, [snake_cols + rcx*8]
    cmp rax, rsi
    je .game_over

.next_self_check:
    dec rcx
    jmp .self_check

.no_self_collision:
    mov [new_head_row], rdi
    mov [new_head_col], rsi

    mov rax, [snake_rows]
    mov [old_head_row], rax
    mov rax, [snake_cols]
    mov [old_head_col], rax

    mov rcx, r15
    dec rcx
    mov rax, [snake_rows + rcx*8]
    mov [old_tail_row], rax
    mov rax, [snake_cols + rcx*8]
    mov [old_tail_col], rax

    mov rcx, r15
    
.shift:
    test rcx, rcx
    jz .shift_done
    mov rax, [snake_rows + rcx*8 - 8]
    mov [snake_rows + rcx*8], rax
    mov rax, [snake_cols + rcx*8 - 8]
    mov [snake_cols + rcx*8], rax
    dec rcx
    jmp .shift

.shift_done:
    mov rax, [new_head_row]
    mov [snake_rows], rax
    mov rax, [new_head_col]
    mov [snake_cols], rax

    mov rcx, r15
    dec rcx
    mov rax, [snake_rows + rcx*8]
    mov [new_tail_row], rax
    mov rax, [snake_cols + rcx*8]
    mov [new_tail_col], rax

    mov rax, [food_row]
    cmp rax, [new_head_row]
    jne .no_grow
    mov rax, [food_col]
    cmp rax, [new_head_col]
    jne .no_grow

    inc r15
    mov rax, [grid_rows]
    imul rax, [grid_cols]
    cmp r15, rax
    jge .win

    mov rdi, [old_head_row]
    mov rsi, [old_head_col]
    mov rdx, [new_head_row]
    mov rcx, [new_head_col]
    call redraw_move

    call spawn_food
    call draw_food
    jmp .after_draw

.no_grow:
    mov rdi, [old_head_row]
    mov rsi, [old_head_col]
    mov rdx, [new_head_row]
    mov rcx, [new_head_col]
    call redraw_move

    mov rdi, [old_tail_row]
    mov rsi, [old_tail_col]
    mov rdx, [new_tail_row]
    mov rcx, [new_tail_col]
    call redraw_move

.after_draw:
    mov rax, [snake_dir]
    mov [last_moved_dir], rax

    mov rdi, TICK_NS
    call sleep_ns
    cmp qword [resized], 0
    jne abort_resize
    jmp game_loop

.game_over:
    mov r12, game_over_msg
    mov r13, game_over_msg_len
    jmp .show_result

.win:
    mov r12, win_msg
    mov r13, win_msg_len

.show_result:
    mov rax, 1
    mov rdx, 1
    call move_cursor
    print r12, r13
    mov rdi, 500000000
    call sleep_ns
    jmp cleanup

; rdi = nanoseconds (below one second)
sleep_ns:
    mov qword [timespec], 0
    mov [timespec + 8], rdi
    mov rax, SYS_NANOSLEEP
    lea rdi, [timespec]
    xor rsi, rsi
    syscall
    ret

; rdx = timeout in ms
poll_stdin:
    mov dword [pollfd], 0           ; fd 0
    mov word [pollfd + 4], 1        ; POLLIN
    mov word [pollfd + 6], 0
    mov rax, SYS_POLL
    lea rdi, [pollfd]
    mov rsi, 1
    syscall
    ret

read_stdin:
    mov rax, SYS_READ
    mov rdi, 0
    lea rsi, [input_buf]
    mov rdx, 32
    syscall
    ret

read_arrow_keys:
    call read_stdin
    test rax, rax
    jle .done
    mov [input_len], rax

    xor r12, r12
    
.scan:
    mov rcx, [input_len]
    sub rcx, 2
    cmp r12, rcx
    jge .done
    cmp byte [input_buf + r12], 0x1b
    jne .next
    mov al, [input_buf + r12 + 1]
    cmp al, '['
    je .parse_arrow
    cmp al, 'O'
    je .parse_arrow
    jmp .next

.parse_arrow:
    mov al, [input_buf + r12 + 2]
    call set_direction
    
.next:
    inc r12
    jmp .scan

.done:
    ret

set_direction:
    cmp al, 'A'
    je .up
    cmp al, 'B'
    je .down
    cmp al, 'C'
    je .right
    cmp al, 'D'
    je .left
    ret

.up:
    mov rcx, 0
    jmp .check

.down:
    mov rcx, 2
    jmp .check

.right:
    mov rcx, 1
    jmp .check

.left:
    mov rcx, 3

.check:
    mov rax, [last_moved_dir]
    xor rax, 2
    cmp rcx, rax
    je .ignore
    mov [snake_dir], rcx
.ignore:
    ret

spawn_food:
    push rbx
    push r12
    
.retry:
    mov rax, [rng_seed]
    mov rbx, 1103515245
    imul rax, rbx
    add rax, 12345
    mov [rng_seed], rax

    xor rdx, rdx
    div qword [grid_rows]
    mov [food_row], rdx

    mov rax, [rng_seed]
    shr rax, 16
    xor rdx, rdx
    div qword [grid_cols]
    mov [food_col], rdx

    xor r12, r12
    
.check_snake:
    cmp r12, r15
    jge .done_spawn
    lea rbx, [snake_rows]
    mov rax, [rbx + r12*8]
    cmp rax, [food_row]
    jne .check_next
    lea rbx, [snake_cols]
    mov rax, [rbx + r12*8]
    cmp rax, [food_col]
    je .retry
    
.check_next:
    inc r12
    jmp .check_snake
    
.done_spawn:
    pop r12
    pop rbx
    ret

draw_food:
    mov rdi, [food_row]
    mov rsi, [food_col]
    call cell_to_screen
    call move_cursor
    print food_symbol, 3
    ret

draw_at:
    push rbx
    push r12
    mov rbx, rdx
    mov r12, rcx
    mov rax, rdi
    mov rdx, rsi
    call move_cursor
    print rbx, r12
    pop r12
    pop rbx
    ret

draw_menu:
    push rbx
    push rbp
    push r12
    push r13
    push r14
    push r15

    mov qword [hint_visible], 0

    print clear_scr, clear_scr_len
    print home, home_len

    mov rax, [term_rows]
    cmp rax, 13
    jbe .logo_at_top
    sub rax, 13
    shr rax, 1
    inc rax
    jmp .logo_row_done
    
.logo_at_top:
    mov rax, 1
    
.logo_row_done:
    mov r14, rax

    mov rax, [term_cols]
    cmp rax, LOGO_W
    jbe .logo_at_left
    sub rax, LOGO_W
    shr rax, 1
    inc rax
    jmp .logo_col_done
    
.logo_at_left:
    mov rax, 1
    
.logo_col_done:
    mov r15, rax

    xor r12, r12
    lea r13, [logo_lines]
    
.logo_loop:
    cmp r12, LOGO_H
    jge .logo_done
    mov rdx, [r13]
    mov rcx, [r13 + 8]
    mov rdi, r14
    add rdi, r12
    mov rsi, r15
    call draw_at
    add r13, 16
    inc r12
    jmp .logo_loop
    
.logo_done:
    mov rbx, r14
    add rbx, LOGO_H + 2

    mov rax, [term_cols]
    cmp rax, BUTTON_W
    jbe .button_at_left
    sub rax, BUTTON_W
    shr rax, 1
    inc rax
    jmp .button_col_done
    
.button_at_left:
    mov rax, 1
    
.button_col_done:
    mov rbp, rax

    mov [button_col], rbp
    mov [button_row], rbx

    mov rdi, rbx
    mov rsi, rbp
    lea rdx, [button_top]
    mov rcx, button_top_len
    call draw_at

    mov rdi, rbx
    inc rdi
    mov rsi, rbp
    lea rdx, [button_label]
    mov rcx, button_label_len
    call draw_at

    mov rdi, rbx
    add rdi, 2
    mov rsi, rbp
    lea rdx, [button_bottom]
    mov rcx, button_bottom_len
    call draw_at

    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret

draw_hint_box:
    push rbx
    push r12
    push r13
    push r14
    push r15

    mov rdi, [snake_rows]
    mov rsi, [snake_cols]
    call cell_to_screen

    sub rax, 6
    mov rbx, 3
    cmp rax, rbx
    jge .row_ok
    mov rax, rbx
    
.row_ok:
    mov [hint_row], rax
    mov r14, rax

    mov rax, [term_cols]
    sub rax, HINT_W
    shr rax, 1
    inc rax
    mov [hint_col], rax
    mov r15, rax

    mov qword [hint_visible], 1

    mov rdi, r14
    mov rsi, r15
    lea rdx, [hint_top]
    mov rcx, hint_top_len
    call draw_at

    mov rdi, r14
    inc rdi
    mov rsi, r15
    lea rdx, [hint_start]
    mov rcx, hint_start_len
    call draw_at

    mov rdi, r14
    add rdi, 2
    mov rsi, r15
    lea rdx, [hint_move]
    mov rcx, hint_move_len
    call draw_at

    mov rdi, r14
    add rdi, 3
    mov rsi, r15
    lea rdx, [hint_bottom]
    mov rcx, hint_bottom_len
    call draw_at

    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

clear_hint_box:
    cmp qword [hint_visible], 0
    je .return
    mov qword [hint_visible], 0

    push rbx
    push r12
    push r13
    push r14
    push r15

    mov r12, [hint_row]
    mov r14, r12
    add r14, HINT_H

.row_loop:
    cmp r12, r14
    jge .done_clear

    mov r13, [hint_col]
    mov r15, r13
    add r15, HINT_W

.col_loop:
    cmp r13, r15
    jge .next_row

    call is_dot_position
    jc .write_space

    lea rbx, [dot]
    mov r10, 2
    jmp .do_write

.write_space:
    lea rbx, [space]
    mov r10, 1

.do_write:
    push r10
    mov rax, r12
    mov rdx, r13
    call move_cursor
    pop r10
    print rbx, r10

    inc r13
    jmp .col_loop

.next_row:
    inc r12
    jmp .row_loop

.done_clear:
    call draw_food
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
.return:
    ret

menu_loop:
    cmp qword [resized], 0
    jne abort_resize

    mov rdx, 100
    call poll_stdin

    cmp qword [resized], 0
    jne abort_resize

    test rax, rax
    jle menu_loop

    call read_stdin
    test rax, rax
    jle menu_loop
    mov [input_len], rax

    call parse_menu_input
    cmp rax, 2
    je start_game
    cmp rax, 3
    je cleanup
    jmp menu_loop

parse_menu_input:
    push rbx
    push r12
    mov rbx, [input_len]
    xor r12, r12

.loop:
    cmp r12, rbx
    jge .nothing
    mov al, [input_buf + r12]
    cmp al, ' '
    je .do_play
    cmp al, 0x0d
    je .do_play
    cmp al, 0x0a
    je .do_play
    cmp al, 'q'
    je .do_quit
    cmp al, 'Q'
    je .do_quit
    cmp al, 0x1b
    je .esc
    inc r12
    jmp .loop

.do_play:
    mov rax, 2
    jmp .finish

.do_quit:
    mov rax, 3
    jmp .finish

.esc:
    lea rcx, [r12 + 1]
    cmp rcx, rbx
    jge .do_quit
    cmp byte [input_buf + r12 + 1], '['
    jne .do_quit
    lea rcx, [r12 + 2]
    cmp rcx, rbx
    jge .do_quit
    mov al, [input_buf + r12 + 2]
    cmp al, '<'
    je .mouse
    add r12, 3
    jmp .loop

.mouse:
    lea rsi, [input_buf + r12 + 3]
    call handle_sgr_mouse
    test rax, rax
    jnz .finish
    add r12, 3
    jmp .loop

.nothing:
    xor rax, rax
    
.finish:
    pop r12
    pop rbx
    ret

handle_sgr_mouse:
    call parse_number
    mov r8, rax                     ; mouse button
    cmp byte [rsi], ';'
    jne .fail
    inc rsi

    call parse_number
    mov r9, rax                     ; column
    cmp byte [rsi], ';'
    jne .fail
    inc rsi

    call parse_number
    mov r10, rax                    ; row
    cmp byte [rsi], 'M'
    jne .fail
    test r8, r8
    jnz .fail

    mov rax, [button_row]
    cmp r10, rax
    jb .fail
    lea rcx, [rax + BUTTON_H]
    cmp r10, rcx
    jae .fail

    mov rax, [button_col]
    cmp r9, rax
    jb .fail
    lea rcx, [rax + BUTTON_W]
    cmp r9, rcx
    jae .fail

    mov rax, 2
    ret
.fail:
    xor rax, rax
    ret

start_game:
    cmp qword [resized], 0
    jne abort_resize

    call calc_layout
    cmp qword [layout_failed], 0
    jne abort_resize

    call draw_game
    call draw_hint_box
    jmp wait_for_start

wait_for_start:
    cmp qword [resized], 0
    jne abort_resize

    mov rdx, 50
    call poll_stdin

    cmp qword [resized], 0
    jne abort_resize

    test rax, rax
    jle wait_for_start

    call read_stdin
    test rax, rax
    jle wait_for_start
    mov rcx, rax
    xor r12, r12

.scan:
    cmp r12, rcx
    jge wait_for_start
    mov al, [input_buf + r12]
    cmp al, ' '
    je .begin
    cmp al, 'q'
    je .back_to_menu
    cmp al, 'Q'
    je .back_to_menu
    cmp al, 0x1b
    je .escape
    inc r12
    jmp .scan

.begin:
    call clear_hint_box
    jmp game_loop

.escape:
    lea rax, [r12 + 1]
    cmp rax, rcx
    jge .back_to_menu
    cmp byte [input_buf + r12 + 1], '['
    jne .back_to_menu
    add r12, 3
    jmp .scan

.back_to_menu:
    call draw_menu
    jmp menu_loop
