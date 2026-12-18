# The bootstrap uses a private stack convention. Arguments are pushed
# left to right. The caller cleans up and receives the result in RAX.
.bss
functions: .skip 256*16
arity: .skip 256*8
fn_count: .skip 8
current: .skip 8                 # zero for Main, function index + 1 otherwise
high_water: .skip 8
.text

find_function:
    lea r10, [rip+functions]
    mov r11, [fn_count]
    jmp find_name

# The assembler resolves the final frame size after parsing the body.
frame_start:
    mov qword ptr [high_water], 0
    mov qword ptr [used], 0
    line "push rbp"
    line "mov rbp, rsp"
    emit "sub rsp, OFFSET .Lsize"
    mov rax, [current]
    call number
    line ""
    ret
frame_end:
    emit ".set .Lsize"
    mov rax, [current]
    call number
    emit ", "
    mov rax, [high_water]
    shl rax, 3
    call number
    line ""
    ret

# Parameters are above saved RBP and the return address. Locals below
# RBP use only slots needed at the deepest point in the current frame.
slot:
    mov rcx, [current]
    xor edx, edx
    test rcx, rcx
    jz local_slot
    mov rdx, [arity+rcx*8-8]
    cmp rbx, rdx
    jae local_slot
    emit "[rbp+"
    mov rdx, [words+rcx*8-8]
    sub rdx, [position+rbx*8]
    lea rax, [rdx*8+16]
    jmp slot_end
local_slot:
    emit "[rbp-"
    mov rax, [offsets+rbx*8]
    shl rax, 3
slot_end:
    call number
    emit "]"
    ret

definitions:
    accept Define, define
    ret
define:
    call binding_name
    call register_function
    mov rax, [fn_count]
    mov [current], rax
    need "("
    accept ")", signature
parameter:
    call new_name
    mov qword ptr [lengths+r15*8], 0
    mov byte ptr [is_text+r15], 0
    mov byte ptr [immutable+r15], 0
    mov rcx, r15
    shl rcx, 4
    mov [names+rcx], r8
    mov [names+rcx+8], r9
    inc r15
    need ":"
    need Int
    call record_parameter
    accept ",", parameter
    need ")"
signature:
    need ":"
    need Int
    need ","
    mov rcx, [current]
    mov [arity+rcx*8-8], r15
    emit ".Lfn"
    mov rax, [current]
    call number
    line ":"
    call frame_start
    call block
    need End
    need "."
    line "xor eax, eax"
    line "leave"
    line "ret"
    call frame_end
    xor r15d, r15d
    mov qword ptr [current], 0
    jmp definitions

invoke:
    call find_function
    jnc unknown_function
    push r8
    push rbx
    push 0
    accept ")", arguments_done
argument:
    mov rax, [rsp+8]
    mov rcx, [rsp]
    cmp rcx, [arity+rax*8]
    jae wrong_count
    shl rax, 8
    cmp byte ptr [array_args+rax+rcx], 0
    je 1f
    call pass_view
    jmp 2f
1:  call expression
2:
    line "push rax"
    inc qword ptr [rsp]
    accept ",", argument
    need ")"
arguments_done:
    pop rdx
    pop rbx
    pop r8
    cmp [arity+rbx*8], rdx
    jne wrong_arity
    emit "call .Lfn"
    lea rax, [rbx+1]
    call number
    line ""
    cmp qword ptr [arity+rbx*8], 0
    je 1f
    emit "add rsp, "
    mov rax, [words+rbx*8]
    shl rax, 3
    call number
    line ""
1:  ret
duplicate_function:
    mov r12, r8
    fail "funcao duplicada"
too_many_functions:
    fail "limite de 256 funcoes"
unknown_function:
    mov r12, r8
    fail "funcao desconhecida"
wrong_count:
    mov r8, [rsp+16]
wrong_arity:
    mov r12, r8
    fail "quantidade incorreta de argumentos"

register_function:
    call find_function
    jc duplicate_function
    cmp rbx, 256
    jae too_many_functions
    mov rcx, rbx
    shl rcx, 4
    mov [functions+rcx], r8
    mov [functions+rcx+8], r9
    inc qword ptr [fn_count]
    ret
