# Linux x86-64 stdin. Buffered bytes are always ready, including for Ask(0).
# -1 = EOF, -2 = timeout. Blocking reads skip poll entirely.
.bss
.balign 16
input_buffer: .skip 4096
input_next: .skip 8
input_end: .skip 8
.text
read_byte:
    cmp rax, -1
    jl io_error
    cmp rax, 2147483647
    jg io_error
    mov rcx, [rip+input_next]
    cmp rcx, [rip+input_end]
    jb byte_ready
    sub rsp, 16
    mov [rsp+8], eax
    mov qword ptr [rsp], 0
    mov word ptr [rsp+4], 1
read_retry:
    mov edx, [rsp+8]
    cmp edx, -1
    je refill
    mov eax, 7
    mov rdi, rsp
    mov esi, 1
    syscall
    cmp rax, -4
    je read_retry
    test rax, rax
    js io_error
    jz timed_out
refill:
    xor eax, eax
    xor edi, edi
    lea rsi, [rip+input_buffer]
    mov edx, 4096
    syscall
    cmp rax, -4
    je read_retry
    test rax, rax
    js io_error
    jz input_eof
    add rsp, 16
    mov [rip+input_end], rax
    xor ecx, ecx
byte_ready:
    lea rdx, [rip+input_buffer]
    movzx eax, byte ptr [rdx+rcx]
    inc rcx
    mov [rip+input_next], rcx
    ret
timed_out:
    mov rax, -2
    add rsp, 16
    ret
input_eof:
    mov rax, -1
    add rsp, 16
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
