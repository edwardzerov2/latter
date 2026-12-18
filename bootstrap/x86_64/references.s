# An Int[] argument occupies two stack words: length, then pointer.
# Scalar parameters still occupy one. Negative lengths mark dynamic views.
.bss
array_args: .skip 256*256
words: .skip 256*8
position: .skip 256*8
.text

record_parameter:
    mov rcx, [current]
    dec rcx
    inc qword ptr [words+rcx*8]
    accept "[", array_parameter
    jmp parameter_position
array_parameter:
    need "]"
    mov rcx, [current]
    dec rcx
    inc qword ptr [words+rcx*8]
    mov qword ptr [lengths+r15*8-8], -1
    mov rax, rcx
    shl rax, 8
    mov byte ptr [array_args+rax+r15-1], 1
parameter_position:
    mov rcx, [current]
    mov rax, [words+rcx*8-8]
    mov [position+r15*8-8], rax
    ret

# A slot's length is one word above its pointer.
view_length:
    emit "[rbp+"
    mov rcx, [current]
    mov rax, [words+rcx*8-8]
    sub rax, [position+rbx*8]
    lea rax, [rax*8+24]
    call number
    line "]"
    ret

pass_view:
    call variable
    cmp byte ptr [immutable+rbx], 0
    jne readonly_error
    cmp byte ptr [is_text+rbx], 0
    jne expected_array
    mov rax, [lengths+rbx*8]
    test rax, rax
    jz expected_array
    js forward_view
    emit "push "
    mov rax, [lengths+rbx*8]
    call number
    line ""
    emit "lea rax, "
    call slot
    line ""
    ret
forward_view:
    emit "push qword ptr "
    call view_length
    emit "mov rax, "
    call slot
    line ""
    ret
expected_array:
    mov r12, r8
    fail "esperado array Int[] mutavel"
