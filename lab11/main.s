.data
input_file: .asciz "mapa.pgm"

buffer:       .space 4109   # 13 bytes header + 4096 bytes pixels
output: .space 8

.text
.globl _start

_start:
    # 1. Abrir arquivo
    la a0, input_file
    li a1, 0          
    li a2, 0
    li a7, 1024       # syscall open
    ecall
    mv s0, a0         # salva fd em s0

    # 2. Ler arquivo para o buffer
    mv a0, s0
    la a1, buffer
    li a2, 4109
    li a7, 63         # syscall read
    ecall

    # 3. Fechar arquivo
    mv a0, s0
    li a7, 57         # syscall close
    ecall

    # 4. Configurar Canvas 64x64
    li a0, 64
    li a1, 64
    li a7, 2201       # syscall setCanvasSize
    ecall

    li s0, 0 # y
    li s3, 0 # contador de areas 
    la s4, buffer
    addi s4, s4, 13 # enedereco primeiro pixel
    li s5, 64 # edge

    # forca bruta para procurar area vazia 
    loop_y:
        bge s0, s5, end_painting
        li s2, 0 # x = 0

        loop_x:
            bge s2, s5, next_y
            slli t1, s0, 6
            add t1, t1, s2
            add t2, s4, t1

            lbu t3, 0(t2)
            li t4, 255
            bne t3, t4, next_x

            addi s3, s3, 1
            mv a0, s2
            mv a1, s0
            mv a2, s4
            jal floodfill

            next_x:
                addi s2, s2, 1
                j loop_x

        next_y:
            addi s0, s0, 1
            j loop_y

        end_painting:
            mv a0, s3 # numero de areas
            la t1, output
            mv a1, t1
            li a2, 10 # base decimal
            jal itoa

            mv t0, a0
            li t2, 0

    output_loop: 
        lbu t1, 0(t0)

        beqz t1, end_output_loop

        addi t0, t0, 1
        addi t2, t2, 1

        j output_loop

    end_output_loop:
        li t4, 10
        sb t4, 0(t0) # '\n' no fim da string
        addi t2, t2, 1
        la a0, output
        mv a1, t2 # tamanho do buffer
        jal write

    li a0, 0
    li a7, 93
    ecall

floodfill: 
    # a0 = x
    # a1 = y
    # a2 = endereco do primeiro pixel

    li t0, 64 
    bgeu a0, t0, its_over # check edge cases 
    bgeu a1, t0, its_over

    slli t1, a1, 6
    add t1, t1, a0
    add t2, a2, t1

    lbu t3, 0(t2) # byte referente aos pixels
    li t4, 255

    bne t3, t4, its_over # verifica se foi visitado

    sb x0, 0(t2) # visitado

    addi sp, sp, -16 # manutencao de estado na pilha

    sw ra, 12(sp)
    sw a0, 8(sp)
    sw a1, 4(sp)
    sw a2, 0(sp)

    # debug
    li a2, 0x00FF00FF # Green pixel
    li a7, 2200  # syscall setPixel (2200)
    ecall

    lw a0, 8(sp) # bloco recursivo para quadros adjacentes
    addi a0, a0, 1
    lw a1, 4(sp)
    lw a2, 0(sp)
    jal floodfill

    lw a0, 8(sp)
    lw a1, 4(sp)
    addi a1, a1, 1
    lw a2, 0(sp)
    jal floodfill

    lw a0, 8(sp)
    addi a0, a0, -1
    lw a1, 4(sp)
    lw a2, 0(sp)
    jal floodfill
    
    lw a0, 8(sp)
    lw a1, 4(sp)
    addi a1, a1, -1
    lw a2, 0(sp)
    jal floodfill
    

    lw ra, 12(sp) 
    addi sp, sp, 16
    
    its_over: 
        ret


itoa:
    
    mv t0, a1 # buffer de trabalho

    bnez a0, standard_itoa
    li t1, 48 # '0'
    sb t1, 0(t0)
    sb zero, 1(t0)
    mv a0, a1

    ret

    standard_itoa:

    li t1, 10

    bne a2, t1, itoa_count_setup
    bge a0, zero, itoa_count_setup

    li t1, 45 # "-"
    sb t1, 0(t0)
    addi t0, t0, 1
    li t5, -1
    mul a0, a0, t5 # trabalhar com o valor negativo

    itoa_count_setup:
        mv t1, a0 
        li t2, 0 # contador de digitos

    itoa_count_loop:
        beqz t1, itoa_write_setup
        divu t1, t1, a2
        addi t2, t2, 1
        j itoa_count_loop

    itoa_write_setup:
        add t0, t0, t2 # array[-1]
        sb zero, 0(t0)

    itoa_write_loop:
        beqz a0, end_itoa
        addi t0, t0, -1 # populando o array de tras para frente para nao precisar inverter
        remu t3, a0, a2
        divu a0, a0, a2

        li t4, 10
        blt t3, t4, itoa_unit

        addi t3, t3, 55
        j itoa_store

        itoa_unit:
            addi t3, t3, 48 # int to char 
        
        itoa_store:
            sb t3, 0(t0)
            j itoa_write_loop
        
    end_itoa:
        mv a0, a1
        ret

write: 
    # a0 = endereco do buffer
    # a1 = tamanho
    mv a2, a1
    mv a1, a0
    li a0, 1
    li a7, 64
    ecall
    ret