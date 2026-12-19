.intel_syntax noprefix
# Private convention: r12 cursor, r13 EOF, rdi output cursor,
# r14 next label, r15 number of visible Int slots. Input has a zero sentinel.
.equ LIMIT, 65536
.bss
src: .skip LIMIT+1
out: .skip 16777216
names: .skip 256*16
depth: .skip 8
active_loop: .skip 8
.text
.global _start

.macro literal str
    .pushsection .rodata
.Lstr\@: .asciz "\str"
    .popsection
    lea rsi, [rip+.Lstr\@]
.endm
.macro emit str
    literal "\str"
    call copy
.endm
.macro line str
    emit "\str"
    mov al, 10
    stosb
.endm
.macro accept word, target
    literal "\word"
    call match
    jc \target
.endm
.macro need word
    literal "\word"
    call match
    jc .Lmatched\@
    literal "esperado '\word\()'"
    jmp error
.Lmatched\@:
.endm
.macro fail msg
    literal "\msg"
    jmp error
.endm

_start:
    lea r12, [rip+src]
    mov r13, r12
read_more:
    xor eax, eax
    xor edi, edi
    mov rsi, r13
    lea rdx, [r12+LIMIT+1]
    sub rdx, r13
    syscall
    cmp rax, -4
    je read_more
    test rax, rax
    js io_error
    jz parse
    add r13, rax
    lea rax, [r12+LIMIT]
    cmp r13, rax
    jbe read_more
    fail "arquivo excede 64 KiB"
parse:
    lea rdi, [rip+out]
    xor r14d, r14d
    xor r15d, r15d
    lea rsi, [rip+runtime]
    call copy
    need Dear
    need Main
    need ","
    line "jmp .Lmain"
    call imports
    call definitions
    line ".Lmain:"
    call frame_start
    call block
    need Sincerely
    need ","
    call identifier
    need "."
    call skip
    cmp r12, r13
    jne syntax
    line "xor edi, edi"
    line "jmp finish"
    call frame_end
    line ".section .note.GNU-stack"
    mov rdx, rdi
    lea rsi, [rip+out]
    sub rdx, rsi
    call write_all
    xor edi, edi
    jmp finish

# Emit constants only from compiler templates. String data is encoded as bytes.
copy:
    lodsb
    test al, al
    jz 1f
    stosb
    jmp copy
1:  ret
number:
    xor edx, edx
    mov ecx, 10
    div rcx
    push rdx
    test rax, rax
    jz 1f
    call number
1:  pop rax
    add al, '0'
    stosb
    ret

skip:
    mov al, [r12]
    cmp al, '#'
    je comment
    cmp al, 32
    je 1f
    cmp al, 9
    je 1f
    cmp al, 10
    je 1f
    cmp al, 13
    jne 2f
1:  inc r12
    jmp skip
2:  ret

comment:
    inc r12
    cmp r12, r13
    jae skip
    cmp byte ptr [r12], 10
    jne comment
    jmp skip

# CF if AL is an identifier character.
word_char:
    cmp al, '0'
    jb letter
    cmp al, '9'
    jbe yes
letter:
    cmp al, '_'
    je yes
    or al, 32
    sub al, 'a'
    cmp al, 26
    ret
yes:
    stc
    ret
match:
    call skip
    xor ecx, ecx
1:  mov al, [rsi+rcx]
    test al, al
    jz 2f
    cmp al, [r12+rcx]
    jne miss
    inc rcx
    jmp 1b
2:  mov al, [rsi]
    call letter
    jnc matched
    mov al, [r12+rcx]
    call word_char
    jc miss
matched:
    add r12, rcx
    stc
    ret
miss:
    clc
    ret

# Return pointer and length in r8, r9.
identifier:
    call skip
    mov r8, r12
    mov al, [r12]
    call letter
    jnc syntax
1:  inc r12
    mov al, [r12]
    call word_char
    jc 1b
    mov r9, r12
    sub r9, r8
    ret
lookup:
    lea r10, [rip+names]
    mov r11, r15
find_name:
    xor ebx, ebx
1:  cmp rbx, r11
    je miss
    mov rcx, rbx
    shl rcx, 4
    cmp [r10+rcx+8], r9
    jne 3f
    mov rdx, [r10+rcx]
    xor ecx, ecx
2:  mov al, [rdx+rcx]
    cmp al, [r8+rcx]
    jne 3f
    inc rcx
    cmp rcx, r9
    jb 2b
    stc
    ret
3:  inc rbx
    jmp 1b
variable:
    call identifier
resolve_variable:
    call lookup
    jc 1f
    mov r12, r8
    fail "variavel desconhecida"
1:  ret

enter_level:
    inc qword ptr [depth]
    cmp qword ptr [depth], 256
    ja too_deep
    ret
too_deep:
    fail "aninhamento excessivo"

# A block stops before its delimiter. Drop its local bindings on return.
block:
    call enter_level
    push r15
    push qword ptr [used]
stmt:
    call skip
    mov rbp, r12
    accept Sincerely, done
    accept End, done
    accept Otherwise, done
    accept Put, put_byte
    accept Say, say
    accept Return, result
    accept Keep, constant
    accept Let, declare
    accept If, condition
    accept While, loop_begin
    accept Break, break_stmt
    accept Continue, continue_stmt
    call variable
    cmp byte ptr [immutable+rbx], 0
    jne readonly_error
    cmp byte ptr [is_text+rbx], 0
    jne set_element
    cmp qword ptr [lengths+rbx*8], 0
    jne set_element
    push rbx
    need "="
    call expression
    pop rbx
    jmp store_value
done:
    mov r12, rbp
    pop qword ptr [used]
    pop r15
    dec qword ptr [depth]
    ret
binding_name:
    call skip
    mov rbp, r12
    accept From, reserved
    accept import, reserved
    accept Define, reserved
    accept Dear, reserved
    accept Sincerely, reserved
    accept Ask, reserved
    accept Put, reserved
    accept Say, reserved
    accept Return, reserved
    accept Let, reserved
    accept If, reserved
    accept Otherwise, reserved
    accept While, reserved
    accept Break, reserved
    accept Continue, reserved
    accept End, reserved
    accept Int, reserved
    accept Len, reserved
    accept String, reserved
    accept Keep, reserved
    accept And, reserved
    accept Or, reserved
    accept Not, reserved
    jmp identifier
new_name:
    call binding_name
    call lookup
    jc duplicate
    cmp r15, 256
    jae full
    ret
constant:
    call new_name
    mov byte ptr [immutable+r15], 1
    jmp declaration
declare:
    call new_name
    mov byte ptr [immutable+r15], 0
declaration:
    mov byte ptr [is_text+r15], 0
    push r8
    push r9
    need ":"
    accept String, string_declaration
    need Int
    mov qword ptr [lengths+r15*8], 0
    accept "[", array_declaration
    need "="
    call skip
    cmp byte ptr [r12], 34
    jne 1f
    fail "esperado Int, recebido String"
1:  call expression
bind_local:
    mov rcx, r15
    shl rcx, 4
    pop qword ptr [names+rcx+8]
    pop qword ptr [names+rcx]
    mov rbx, r15
    inc r15
    mov rax, [lengths+rbx*8]
    cmp byte ptr [is_text+rbx], 0
    jne copy_string
    test rax, rax
    jz scalar
    call allocate
    jmp clear_array
scalar:
    mov eax, 1
    call allocate
store_value:
    emit "mov "
    call slot
    line ", rax"
period:
    need "."
    jmp stmt
reserved:
    mov r12, rbp
    fail "nome reservado"
duplicate:
    mov r12, r8
    fail "variavel duplicada"
full:
    fail "limite de 256 variaveis"
result:
    call expression
    cmp qword ptr [current], 0
    je 1f
    line "leave"
    line "ret"
    jmp period
1:
    line "mov rdi, rax"
    line "jmp finish"
    jmp period
say:
    call skip
    cmp byte ptr [r12], 34
    jne try_text
    jmp string
say_int:
    call expression
    line "call print_int"
    jmp period
literal_bytes:
    inc r12
    mov r8, r12
    line ".pushsection .rodata"
    emit "1: .byte "
1:  movzx eax, byte ptr [r12]
    cmp al, 34
    je 2f
    cmp al, 32
    jb bad_string
    call number
    mov al, ','
    stosb
    inc r12
    jmp 1b
2:  line "10"
    line ".popsection"
    line "lea rsi, [rip+1b]"
    ret
put_literal:
    call literal_bytes
    emit "mov edx, "
    mov rax, r12
    jmp write_literal
string:
    call literal_bytes
    emit "mov edx, "
    lea rax, [r12+1]
write_literal:
    sub rax, r8
    call number
    line ""
    line "call write_all"
    inc r12
    cmp byte ptr [r12-2], '.'
    jne period
    accept ".", stmt
    jmp stmt
bad_string:
    fail "texto invalido ou sem aspas finais"

# Labels are allocated before descending into nested blocks.
.macro label prefix, offset, suffix
    emit "\prefix"
    mov rax, [rsp+\offset]
    call number
    line "\suffix"
.endm
test_expr:
    call expression
    need ","
    line "test rax, rax"
    ret
condition:
    inc r14
    push r14
    call test_expr
    label "jz .Lelse", 0, ""
    call block
    label "jmp .Lend", 0, ""
    label ".Lelse", 0, ":"
    accept Otherwise, alternative
    jmp close_block
alternative:
    need ","
    call block
    jmp close_block
break_stmt:
    emit "jmp .Lend"
    jmp loop_jump
continue_stmt:
    emit "jmp .Lwhile"
loop_jump:
    mov rax, [active_loop]
    test rax, rax
    jz outside_loop
    call number
    line ""
    jmp period
outside_loop:
    mov r12, rbp
    fail "controle de laco fora de While"
loop_begin:
    push qword ptr [active_loop]
    inc r14
    mov [active_loop], r14
    push r14
    label ".Lwhile", 0, ":"
    call test_expr
    label "jz .Lend", 0, ""
    call block
    label "jmp .Lwhile", 0, ""
    pop rax
    pop qword ptr [active_loop]
    push rax
close_block:
    need End
    label ".Lend", 0, ":"
    pop rax
    jmp period

# Each expression leaves its value in RAX in the generated program.
expression:
    call conjunction
or_next:
    accept Or, or_right
    ret
or_right:
    inc r14
    push r14
    line "test rax, rax"
    label "jnz .Lbool", 0, ""
    call conjunction
    call normalize
    pop rax
    jmp or_next

conjunction:
    call comparison
and_next:
    accept And, and_right
    ret
and_right:
    inc r14
    push r14
    line "test rax, rax"
    label "jz .Lbool", 0, ""
    call comparison
    call normalize
    pop rax
    jmp and_next

normalize:
    label ".Lbool", 8, ":"
    line "test rax, rax"
    line "setne al"
    line "movzx eax, al"
    ret

comparison:
    call bit_or
    accept "==", equal
    accept "!=", unequal
    accept "<=", less_equal
    accept ">=", greater_equal
    accept "<", less
    accept ">", greater
    ret
.macro compare name, op
\name:
    line "push rax"
    call bit_or
    line "pop rcx"
    line "cmp rcx, rax"
    line "\op al"
    line "movzx eax, al"
    ret
.endm
compare equal, sete
compare unequal, setne
compare less_equal, setle
compare greater_equal, setge
compare less, setl
compare greater, setg

.macro bit_level name, child, token, insn
\name:
    call \child
.Lagain\@:
    accept "\token", .Lright\@
    ret
.Lright\@:
    line "push rax"
    call \child
    line "pop rcx"
    line "\insn rax, rcx"
    jmp .Lagain\@
.endm
bit_level bit_or, bit_xor, "|", or
bit_level bit_xor, bit_and, "^", xor
bit_level bit_and, shift_expr, "&", and

shift_expr:
    call sum
shift_next:
    accept "<<", shift_left
    accept ">>", shift_right
    ret
.macro shift_body name, insn
\name:
    line "push rax"
    call sum
    line "mov rcx, rax"
    line "pop rax"
    line "\insn rax, cl"
    jmp shift_next
.endm
shift_body shift_left, shl
shift_body shift_right, shr

sum:
    call product
more_sum:
    accept "+", plus
    accept "-", minus
    ret
plus:
    line "push rax"
    call product
    line "pop rcx"
    line "add rax, rcx"
    jmp more_sum
minus:
    line "push rax"
    call product
    line "pop rcx"
    line "sub rcx, rax"
    line "mov rax, rcx"
    jmp more_sum
product:
    call unary
more_product:
    accept "*", times
    accept "/", divide
    accept "%", remainder
    ret
times:
    line "push rax"
    call unary
    line "pop rcx"
    line "imul rax, rcx"
    jmp more_product
remainder:
    push 1
    jmp divmod
divide:
    push 0
divmod:
    line "push rax"
    call unary
    line "mov rcx, rax"
    line "pop rax"
    line "test rcx, rcx"
    line "jz division_error"
    line "cmp rcx, -1"
    line "jne 1f"
    line "neg rax"
    line "xor edx, edx"
    line "jmp 2f"
    line "1: cqo"
    line "idiv rcx"
    line "2:"
    pop rax
    test rax, rax
    jz more_product
    line "mov rax, rdx"
    jmp more_product
unary:
    call enter_level
    call atom
    dec qword ptr [depth]
    ret
atom:
    accept "~", bit_not
    accept Not, logical_not
    accept Len, length_of
    accept Ask, ask_byte
    accept "-", negative
    accept "(", paren
    cmp byte ptr [r12], 39
    je character
    movzx eax, byte ptr [r12]
    sub eax, '0'
    cmp eax, 9
    jbe integer
    call identifier
    accept "(", invoke
    call resolve_variable
    cmp byte ptr [is_text+rbx], 0
    jne get_element
    cmp qword ptr [lengths+rbx*8], 0
    jne get_element
    emit "mov rax, "
    call slot
    line ""
    ret
logical_not:
    call unary
    line "test rax, rax"
    line "sete al"
    line "movzx eax, al"
    ret
bit_not:
    call unary
    line "not rax"
    ret
negative:
    call unary
    line "neg rax"
    ret
paren:
    call expression
    need ")"
    ret
integer_literal:
    mov r8d, 10
    cmp byte ptr [r12], '0'
    jne digits
    mov al, [r12+1]
    or al, 32
    cmp al, 'x'
    je hex_prefix
    cmp al, 'b'
    jne digits
    mov r8d, 2
    jmp prefixed
hex_prefix:
    mov r8d, 16
prefixed:
    add r12, 2
digits:
    mov r9, r12
    xor eax, eax
1:  movzx ecx, byte ptr [r12]
    sub ecx, '0'
    cmp ecx, 9
    jbe 2f
    movzx ecx, byte ptr [r12]
    or ecx, 32
    sub ecx, 'a'
    cmp ecx, 5
    ja 3f
    add ecx, 10
2:  cmp ecx, r8d
    jae 3f
    imul rax, r8
    jo overflow
    add rax, rcx
    jo overflow
    inc r12
    jmp 1b
3:  cmp r12, r9
    je syntax
    ret
character:
    movzx eax, byte ptr [r12+1]
    cmp eax, 32
    jb invalid_character
    cmp eax, 126
    ja invalid_character
    cmp byte ptr [r12+2], 39
    jne invalid_character
    add r12, 3
    jmp emit_int
invalid_character:
    fail "esperado um caractere ASCII"
integer:
    call integer_literal
emit_int:
    push rax
    emit "mov rax, "
    pop rax
    call number
    line ""
    ret
overflow:
    fail "literal fora de Int64"
syntax:
    fail "sintaxe invalida"
error:
    push rsi
    lea rdi, [rip+out]
    lea rsi, [rip+src]
    mov eax, 1
    mov ebx, 1
1:  cmp rsi, r12
    jae 3f
    inc rbx
    cmp byte ptr [rsi], 10
    jne 2f
    inc rax
    mov ebx, 1
2:  inc rsi
    jmp 1b
3:  push rax
    emit "mailman:"
    pop rax
    call number
    emit ":"
    mov rax, rbx
    call number
    emit ": "
    pop rsi
    call copy
    mov al, 10
    stosb
    mov rdx, rdi
    lea rsi, [rip+out]
    sub rdx, rsi
    mov edi, 2
    mov eax, 1
    syscall
    mov edi, 1
    jmp finish

.include "bootstrap/x86_64/references.s"
.include "bootstrap/x86_64/functions.s"
.include "bootstrap/x86_64/imports.s"
.include "bootstrap/x86_64/arrays.s"
.include "bootstrap/x86_64/strings.s"
.section .rodata
runtime:
    .incbin "bootstrap/x86_64/io.s"
    .incbin "bootstrap/x86_64/terminal.s"
    .incbin "bootstrap/x86_64/print.s"
    .incbin "bootstrap/x86_64/runtime.s"
    .byte 0
.text
.include "bootstrap/x86_64/io.s"
.section .note.GNU-stack,"",@progbits
