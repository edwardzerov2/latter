.intel_syntax noprefix
.text
# Write all bytes at RSI, length RDX.
write_all:
    test rdx, rdx
    jz 2f
1:
    mov eax, 1
    mov edi, 1
    syscall
    cmp rax, -4
    je 1b
    test rax, rax
    jle io_error
    add rsi, rax
    sub rdx, rax
    jnz 1b
2:  ret
io_error:
    mov edi, 1
    jmp finish
finish:
    mov eax, 60
    syscall
