# Stack ABI: last Int argument at rsp+8. Both backends use this convention.
.text
math_min:
    mov rax, [rsp+16]
    cmp rax, [rsp+8]
    cmovg rax, [rsp+8]
    ret
math_max:
    mov rax, [rsp+16]
    cmp rax, [rsp+8]
    cmovl rax, [rsp+8]
    ret

# Restoring integer square root, two input bits per iteration.
# RDX tracks the remainder, RCX the current power of four.
math_sqrt:
    mov rdx, [rsp+8]
    test rdx, rdx
    js math_domain
    mov rcx, 0x4000000000000000
    xor eax, eax
1:  lea r8, [rax+rcx]
    shr rax, 1
    cmp rdx, r8
    jb 2f
    sub rdx, r8
    add rax, rcx
2:  shr rcx, 2
    jnz 1b
    ret
math_domain:
    mov eax, 1
    mov edi, 2
    lea rsi, [rip+math_msg]
    mov edx, OFFSET math_len
    syscall
    mov edi, 4
    jmp finish
.section .rodata
math_msg: .ascii "mailman: Sqrt espera um inteiro nao negativo\n"
.equ math_len, .-math_msg
.text
