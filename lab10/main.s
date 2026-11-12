.text

.globl puts
.globl gets
.globl atoi
.globl itoa
.globl exit
.globl Huffman
.globl distancia
.globl min
.globl means

exit:
    li a7, 93
    ecall


puts:
    mv t0, a0
    mv t3, a0 # ponteiro para o inicio da string
    li t1, 0 # length 

    puts_loop:
        
        lbu t2, 0(t0)
        beqz t2, end_puts_loop
            addi t1, t1, 1
            addi t0, t0, 1
        j puts_loop 

    end_puts_loop:

        li t2, 10 # '\n' 
        sb t2, 0(t0)# '\0' -> '\n'
        addi t1, t1, 1

        li a0, 1 # write to stdout
        mv a1, t3
        mv a2, t1
        li a7, 64
        ecall

        sb zero, 0(t0) # '\n' -> '\0'
        ret

gets:
    mv t0, a0
    mv t3, a0 # ponteiro para inicio da string
    li t4, 10

    gets_loop:

        li a0, 0 # stdin
        mv a1, t0
        li a2, 1 # 1 byte
        li a7, 63
        ecall
        
        lbu t2, 0(t0)

        beqz t2, end_gets_loop
        beq t2, t4, end_gets_loop
            addi t0, t0, 1
        j gets_loop
        
    end_gets_loop:
        
        sb zero, 0(t0) # '\n' -> '\0'
        mv a0, t3
        ret
atoi:



