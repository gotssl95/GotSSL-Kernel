use16
org 0x0000

buff_size equ 32

main:
 mov ax, 0x07e0
 mov ds, ax
 mov es, ax
 call cls
 call beep
 mov si, welcome
 call print

shell_loop:
 call prompt
 mov cx, buff_size
 call read_input
 mov si, input_buffer
 call check_command
 jmp shell_loop

print:
 mov al, [si]
 cmp al, 0
 je done
 inc si
 mov ah, 0x0E
 int 0x10
 jmp print
done:
 ret

cls:
 mov ah, 0x00
 mov al, 0x03
 int 0x10
 ret

prompt:
mov si, prompt_msg
call print
ret

read_input:
 mov di, input_buffer
 xor bx, bx
 dec cx
.read_char:
;edited!, if buffer is full (except the last byte, reserved for \0) then we immediately enter
 cmp cx, bx
 je .done
 mov ah, 0
 int 0x16
 cmp al, 0x0D
 je .done
 cmp al, 0x08
 je .backspace
 mov [di], al
 inc di
 ;increment the character count
 inc bx
 mov ah, 0x0E
 int 0x10
 jmp .read_char
.backspace:
 cmp bx, 0
 je .read_char
 dec di
 dec bx
 mov ah, 0x0E
 mov al, 0x08
 int 0x10
 mov al, ' '
 int 0x10
 mov al, 0x08
 int 0x10
 jmp .read_char
.done:
 mov [di], 0
 mov ah, 0x0E
 mov al, 0x0A
 int 0x10
 mov al, 0x0D
 int 0x10
 ret

check_command:
 ;modified check_command
 mov si, input_buffer
 mov di, info_cmd
 call str_eq
 cmp al, 1
 je do_info

 mov si, input_buffer
 mov di, cls_cmd
 call str_eq
 cmp al, 1
 je cls

 mov si, unknown_msg
 call print
 ret

do_info:
 mov si, info_msg
 call print
 ret

str_eq:
 ; remade!, not original str_wq
 mov ah, [si]
 mov al, [di]
 cmp ah, 0
 je .end
 cmp al, 0
 je .neq ; the reason i can jump to neq, is because i compared ah to 0 already which means if it falls through here, ah isnt 0 and the strings arent equal.

 cmp al, ah
 jne .neq
 inc si
 inc di
 jmp str_eq

.end:
 cmp al, 0
 je .equ
 jmp .neq

.neq:
 mov al, 0
 ret

.equ:
 mov al, 1
 ret

beep:
 mov al, 0b10110110
 out 0x43, al
 mov ax, 1193
 out 0x42, al
 mov al, ah
 out 0x42, al
 in al, 0x61
 mov bl, al
 or al, 11b
 out 0x61, al
 mov cx, 0FFFFh
 .b1:
 nop
 loop .b1
 mov al, bl
 out 0x61, al
 ret

cls_cmd db "cls",0 ; modified!
welcome: db "GSSLOS v1.0",13, 10, 0
prompt_msg: db "[#] ",0
input_buffer: times 32 db 0
info_cmd: db "info",0
info_msg: db "GotSSLOS written in pure ASM by @gotssl. 2025",13, 10, 0
unknown_msg: db "Unknown command",13, 10, 0

times 1024-($-$$) db 0; pad the kernel to 2 sectors
