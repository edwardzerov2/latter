# Linux x86-64: poll stdin with timeout in milliseconds.
# -1 = EOF, -2 = timeout. Accept -1 for a blocking read.
read_byte:
    cmp rax, -1
    jl io_error
    cmp rax, 2147483647
    jg io_error
    sub rsp, 16
    mov [rsp+8], eax
    mov qword ptr [rsp], 0
    mov word ptr [rsp+4], 1
1:  mov eax, 7
    mov rdi, rsp
    mov esi, 1
    mov edx, [rsp+8]
    syscall
    cmp rax, -4
    je 1b
    test rax, rax
    js io_error
    jz 2f
    xor eax, eax
    xor edi, edi
    mov rsi, rsp
    mov edx, 1
    syscall
    cmp rax, -4
    je 1b
    test rax, rax
    js io_error
    jz 3f
    movzx eax, byte ptr [rsp]
    jmp 4f
2:  mov rax, -2
    jmp 4f
3:  mov rax, -1
4:  add rsp, 16
    ret

put_byte:
    push rax
    mov rsi, rsp
    mov edx, 1
    call write_all
    pop rax
    ret

bounds_error:
    mov eax, 1
    mov edi, 2
    lea rsi, [rip+bounds_msg]
    mov edx, OFFSET bounds_len
    syscall
    mov edi, 3
    jmp finish
.section .rodata
bounds_msg: .ascii "mailman: indice fora do array\n"
.equ bounds_len, .-bounds_msg
.text
