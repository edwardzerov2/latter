division_error:
    mov edi, 2
    mov eax, 1
    lea rsi, [rip+zero_msg]
    mov edx, OFFSET zero_len
    syscall
    mov edi, 2
    jmp finish
.section .rodata
zero_msg: .ascii "mailman: divisao por zero\n"
.equ zero_len, .-zero_msg
.text
.ifndef PRINT_INCLUDED
.include "bootstrap/x86_64/print.s"
.endif
.global _start
_start:
