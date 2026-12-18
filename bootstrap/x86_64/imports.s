# Bind only explicitly imported names, never a source-supplied path.
imports:
    accept From, import_math
    ret
import_math:
    need Math
    need ","
    need import
    call skip
    mov rbp, r12
    call identifier
    call register_function
    mov r12, rbp
    cmp qword ptr [fn_count], 1
    jne 1f
    lea rsi, [rip+math_source]
    call copy
1:  emit ".Lfn"
    mov rax, [fn_count]
    call number
    line ":"
    mov qword ptr [arity+rbx*8], 2
    mov qword ptr [words+rbx*8], 2
    accept Min, min_import
    accept Max, max_import
    need Sqrt
    mov qword ptr [arity+rbx*8], 1
    mov qword ptr [words+rbx*8], 1
    line "jmp math_sqrt"
    jmp import_done
min_import:
    line "jmp math_min"
    jmp import_done
max_import:
    line "jmp math_max"
import_done:
    need "."
    jmp imports
.section .rodata
math_source:
    .incbin "std/math.s"
    .byte 0
.text
