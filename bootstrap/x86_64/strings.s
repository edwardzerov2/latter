# String storage consists of N user bytes followed by a private newline.
# The byte immediately after the string is never addressable from Latter.
.bss
is_text: .skip 256
immutable: .skip 256
.text

string_declaration:
    need "="
    call skip
    cmp byte ptr [r12], 34
    jne bad_string
    call literal_bytes
    mov byte ptr [is_text+r15], 1
    mov rax, r12
    sub rax, r8
    mov [lengths+r15*8], rax
    inc r12
    jmp bind_local

copy_string:
    add rax, 8
    shr rax, 3
    call allocate
    emit "lea rdi, "
    call slot
    line ""
    emit "mov ecx, "
    call text_size
    line "rep movsb"
    jmp period

text_size:
    mov rax, [lengths+rbx*8]
    inc rax
    call number
    line ""
    ret

# Only a bare String directly followed by a period selects text output.
# Otherwise rewind the cursor so expressions like Say s[i]+1. still work.
try_text:
    mov al, [r12]
    call letter
    jnc say_int
    push r12
    call identifier
    call lookup
    jnc rewind
    cmp byte ptr [is_text+rbx], 0
    je rewind
    accept ".", say_text
rewind:
    pop r12
    jmp say_int
say_text:
    pop rax
    emit "lea rsi, "
    call slot
    line ""
    emit "mov edx, "
    call text_size
    line "call write_all"
    jmp stmt

length_of:
    need "("
    call variable
    need ")"
    mov rax, [lengths+rbx*8]
    test rax, rax
    js dynamic_length
    jnz emit_int
    cmp byte ptr [is_text+rbx], 0
    jne emit_int
    fail "Len espera um array ou uma String"
dynamic_length:
    emit "mov rax, "
    jmp view_length
readonly_error:
    mov r12, r8
    fail "atribuicao a constante"
