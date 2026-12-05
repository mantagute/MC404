.section .rodata 
    output_template: .ascii "class 000 with 000.000% confidence\n"


.text

.globl _start

_start:

    addi sp, sp, -1024

    mv a0, sp
    li a1, 1024

    jal ra, read

    mv a0, sp

    jal ra, get_k

    mv s0, a0 # k
    mv s1, a1 # worker_buffer

    mv a0, s1

    jal ra, get_data

    mv s2, a0 # number q24.8

    mv a0, s0
    mv a1, s2
    jal ra, print_result

    addi sp, sp, 1024
    
    li a0, 0
    li a7, 93
    ecall

read:
    mv a2, a1          # size
    mv a1, a0          # buffer
    li a0, 0           # stdin
    li a7, 63          # syscall read (63)
    ecall
    ret

get_k:

    lbu t0, 0(a0)
    lbu t1, 1(a0)

    # char to int 
    addi t0, t0, -48
    addi t1, t1, -48 

    addi a0, a0, 2

    mv a1, a0

    li t2, 10 
    mul t0, t0, t2
    add t0, t0, t1 # k

    mv a0, t0
    ret 

get_data:

    li t0, 32
    li t5, 45 # '-'
    li t6, 0 # signal flag

    get_data_loop:

        lbu t1, 0(a0)

        beq t1, t0, deal_with_space

        beq t1, t5, deal_with_negative

        j get_digits

        deal_with_space:
            addi a0, a0, 1
            j get_data_loop

        deal_with_negative:
            li t6, 1 # negative on
            addi a0, a0, 1
            j get_data_loop

        get_digits:
        
            lbu t1, 0(a0)
            lbu t2, 1(a0)
            lbu t3, 2(a0)

            addi t1, t1, -48
            addi t2, t2, -48
            addi t3, t3, -48

            li t0, 100
            li t5, 10

            mul t1, t1, t0
            mul t2, t2, t5
            add t1, t1, t2
            add t1, t1, t3

            lbu t2, 4(a0)
            lbu t3, 5(a0)
            lbu t4, 6(a0)

            addi t2, t2, -48
            addi t3, t3, -48
            addi t4, t4, -48

            mul t2, t2, t0
            mul t3, t3, t5
            add t2, t2, t3
            add t2, t2, t4

            addi a1, a0, 7

            slli t1, t1, 8 # int

            slli t2, t2, 8
            li t0, 1000
            div t2, t2, t0

            add t1, t1, t2 

            beq t6, zero, its_over

            xori t1, t1, -1
            addi t1, t1, 1

    its_over:
        mv a0, t1
        ret

print_result:
    addi sp, sp, -64

    sw s2, 48(sp) 
    sw s1, 52(sp)
    sw s0, 56(sp)
    sw ra, 60(sp)

    mv s0, a0 # classe
    mv s1, a1 # confianca 
    mv s2, sp # buffer 

    la t0, output_template
    mv t1, s2
    li t2, 0 # counter
    li t3, 35 # max

    loop_copy:

    bge t2, t3, end_copy

        lbu t4, 0(t0)
        sb t4, 0(t1)
        addi t0, t0, 1
        addi t1, t1, 1
        addi t2, t2, 1
    
        j loop_copy
    
    end_copy:

        mv a0, s0
        addi a1, s2, 6
        jal ra, format_output

        srli a0, s1, 8
        addi a1, s2, 15
        jal ra, format_output

        andi t0, s1, 255
        li t6, 1000
        mul t0, t0, t6
        srli a0, t0, 8
        addi a1, s2, 19

        jal ra, format_output

        li a0, 1 # stdout
        mv a1, s2 # buffer na pilha
        li a2, 35 # size
        li a7, 64 
        ecall

        lw s2, 48(sp)
        lw s1, 52(sp)
        lw s0, 56(sp)
        lw ra, 60(sp)
        addi sp, sp, 64
        ret

format_output:
    li t0, 10
    li t1, 100

    div t2, a0, t1 # centena
    rem t3, a0, t1

    div t4, t3, t0 # dezena
    rem t3, a0, t0 # unidade

    addi t2, t2, 48
    addi t4, t4, 48
    addi t3, t3, 48

    sb t2, 0(a1)
    sb t4, 1(a1)
    sb t3, 2(a1)

    ret 