default rel

section .data
    ;Part 1: Register Operations
    value_a         dq 100
    value_b         dq 250
    value_c         dq 500
    byte_data       db 0x3A
    word_data       dw 0x1234

    ;Part 2: Addressing Modes
    numbers         dq 10, 20, 30, 40, 50

    ;Part 4: Bitwise Operations
    bit_a           db 0x3C
    bit_b           db 0x0F

section .bss
    res_direct      resq 1
    res_indirect    resq 1
    res_based_idx   resq 1
    res_disp_1      resq 1
    res_disp_2      resq 1
    res_disp_4      resq 1

    res_and         resb 1
    res_or          resb 1
    res_xor         resb 1
    res_not         resb 1

section .text
    global main

main:
    mov rbp, rsp            ;for correct debugging in SASM

    ;Part 1: Register Operations
    xor rdx, rdx            ;clear upper bytes of RDX
    mov rax, [value_a]
    mov rbx, [value_b]
    mov rcx, [value_c]
    mov al,  [byte_data]
    mov dx,  [word_data]

    mov rax, 0x123456789ABCDEF0
    mov al,  0x55
    mov ax,  0x1122
    mov eax, 0xAABBCCDD     ;clears upper 32 bits of RAX

    ;Part 2: Addressing Modes
    mov rax, rbx
    mov rcx, 100
    mov rdx, 0x1234

    ;Direct
    mov rax, [numbers]
    mov [res_direct], rax

    ;Register indirect
    lea rbx, [numbers]
    mov rax, [rbx]
    mov [res_indirect], rax

    ;Based-indexed
    mov rcx, 2
    mov rax, [rbx + rcx*8]
    mov [res_based_idx], rax

    ;Displacement and indexed
    mov rax, [rbx + 8]      ;numbers[1]
    mov [res_disp_1], rax

    mov rax, [rbx + 16]     ;numbers[2]
    mov [res_disp_2], rax

    mov rcx, 3
    mov rax, [rbx + rcx*8 + 8] ;numbers[4]
    mov [res_disp_4], rax

    ;Part 3: Processor Flags
    test rsp, rsp           ;reset ZF = 0
    mov rax, 25
    sub rax, 25             ;ZF=1

    mov ax, 3
    sub ax, 5               ;0xFFFE, CF=1, SF=1

    mov al, 127
    add al, 1               ;0x80, SF=1, OF=1

    ;Part 4: Bitwise Operations
    mov al, [bit_a]
    and al, [bit_b]
    mov [res_and], al       ;0x0C

    mov al, [bit_a]
    or  al, [bit_b]
    mov [res_or], al        ;0x3F

    mov al, [bit_a]
    xor al, [bit_b]
    mov [res_xor], al       ;0x33

    mov al, [bit_a]
    not al                  ;0xC3, flags unchanged
    mov [res_not], al

    xor rax, rax
    ret