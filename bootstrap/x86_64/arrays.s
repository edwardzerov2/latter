# Metadata is indexed by symbol number. An empty String is distinguished by is_text.
.bss
lengths: .skip 256*8
offsets: .skip 256*8
used: .skip 8
.text

# Allocate RAX words at the low end of the frame. Block exit restores used.
allocate:
    add rax, [used]
    cmp rax, 65536
    ja frame_full
    mov [used], rax
    mov [offsets+rbx*8], rax
    cmp rax, [high_water]
    jbe 1f
    mov [high_water], rax
1:  ret

array_declaration:
    call skip
    movzx eax, byte ptr [r12]
    sub eax, '0'
    cmp eax, 9
    ja invalid_length
    call integer_literal
    test rax, rax
    jz invalid_length
    mov [lengths+r15*8], rax
    need "]"
    jmp bind_local

clear_array:
    emit "lea rdi, "
    call slot
    line ""
    emit "mov ecx, "
    mov rax, [lengths+rbx*8]
    call number
    line ""
    line "xor eax, eax"
    line "rep stosq"
    jmp period

# Bounds are checked before computing the address. Unsigned comparison
# catches negative indices too. RAX receives the address, not the element.
element:
    need "["
    push rbx
    call expression
    pop rbx
    need "]"
    cmp qword ptr [lengths+rbx*8], -1
    jne fixed_element
    emit "cmp rax, "
    call view_length
    line "jae bounds_error"
    emit "mov rcx, "
    call slot
    line ""
    line "lea rax, [rcx+rax*8]"
    ret
fixed_element:
    emit "cmp rax, "
    mov rax, [lengths+rbx*8]
    call number
    line ""
    line "jae bounds_error"
    emit "lea rcx, "
    call slot
    line ""
    cmp byte ptr [is_text+rbx], 0
    je 1f
    line "add rax, rcx"
    ret
1:  line "lea rax, [rcx+rax*8]"
    ret
set_element:
    call element
    line "push rax"
    need "="
    push rbx
    call expression
    pop rbx
    line "pop rcx"
    cmp byte ptr [is_text+rbx], 0
    je 1f
    line "mov [rcx], al"
    jmp period
1:
    line "mov [rcx], rax"
    jmp period
get_element:
    call element
    cmp byte ptr [is_text+rbx], 0
    je 1f
    line "movzx eax, byte ptr [rax]"
    ret
1:  line "mov rax, [rax]"
    ret

put_byte:
    call skip
    cmp byte ptr [r12], 34
    je put_literal
    call expression
    line "call put_byte"
    jmp period
ask_byte:
    need "("
    accept ")", blocking
    call expression
    need ")"
    line "call read_byte"
    ret
blocking:
    line "mov rax, -1"
    line "call read_byte"
    ret
invalid_length:
    fail "tamanho de array invalido"
frame_full:
    fail "limite de 65536 inteiros locais"
