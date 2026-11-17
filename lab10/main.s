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

    mv t0, a0 # ponteiro para string

    skip_whitespace:
        lbu t1, 0(t0)

        li t2, 32 # ' '
        beq t2, t1, next_char
        li t2, 9 # '\t'
        blt t1, t2, check_sign     
        li t2, 13 # '\r'           
        ble t1, t2, next_char 

        j check_sign               

    next_char:
        addi t0, t0, 1
        j skip_whitespace

    check_sign:                  
        li t3, 1

        li t2, 45 # '-'
        beq t1, t2, atoi_negative  
        li t2, 43 # '+'
        bne t1, t2, atoi_setup     
        addi t0, t0, 1
        j atoi_setup
    
    atoi_negative:
        li t3, -1 # negative flag
        addi t0, t0, 1

    atoi_setup:                     
        li t4, 0 # result

    atoi_get_number:
        lbu t1, 0(t0)
        
        li t5, 48 # '0'
        blt t1, t5, atoi_end      
        li t5, 57 # '9'
        blt t5, t1, atoi_end

        addi t1, t1, -48 # char to int 
        li t5, 10
        mul t4, t4, t5 
        add t4, t4, t1

        addi t0, t0, 1
        j atoi_get_number          

    atoi_end:                    
        mul a0, t4, t3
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

Huffman:

    mv t0, a2 # buffer de trabalho

    huffman_iterate:
        lb t1, 0(a0)
        beqz t1, end_huffman
        li t5, 48 # '0'
        beq t1, t5, go_left

        lw t0, 8(t0)
        j check_val


        go_left:
            lw t0, 4(t0)

        check_val:
            lw t3, 0(t0)
            beqz t3, next_node
            sb t3, 0(a1)
            addi a1, a1, 1
            mv t0, a2

            next_node:
                addi a0, a0, 1
                j huffman_iterate
    
    end_huffman:
        sb zero, 0(a1)
        ret

min:
    mv t0, a0 # buffer de trabalho

    lw t2, 0(t0)
    addi t0, t0, 4
    li t1, 1 # counter
    li t4, 0 # min_index

    min_loop:

        bge t1, a1, end_min

        lw t3, 0(t0)

        blt t2, t3, next

        mv t2, t3
        mv t4, t1

    next:
        addi t0, t0, 4
        addi t1, t1, 1
        j min_loop

    end_min:
        mv a0, t4
        ret

distancia: 
    sub t0, a0, a2
    mul a0, t0, t0
    sub t1, a1, a3
    mul t1, t1, t1
    add a0, a0, t1

    # ============================================================
    # Método auxiliar: Raiz Quadrada (Método Babilônico - Lab 7)
    # ============================================================
    # Entrada: a0 (Valor que você deseja calcular a raiz)
    # Saída:   a0 (Resultado inteiro da raiz quadrada)
    # ============================================================
    li t2, 1
    ble a0, t2, sqrt_end 

    li t2, 21                   # t2 = Contador de iterações (precisão)
    mv t0, a0                   # Copia o valor de entrada para t0
    srli t0, t0, 1              # t0 = Chute inicial (Entrada / 2)

loop_sqrt:
    div t1, a0, t0              # t1 = Entrada / Chute
    add t1, t1, t0              # t1 = Chute + (Entrada / Chute)
    srli t0, t1, 1              # t0 = Novo Chute (Divide tudo por 2)

    addi t2, t2, -1             # Diminui o contador de iterações
    bnez t2, loop_sqrt          # Se não chegou a zero, repete o loop

    mul t1, t0, t0 
    ble t1, a0, sqrt_ok
    addi t0, t0, -1 # floor

sqrt_ok:
    mv a0, t0                   # Coloca o resultado final em a0

sqrt_end:
    ret
    
means:
    beqz a2, means_edge_case
    li t0, 0 # counter
    li t1, 0 # somador 
    mv t2, a1

    means_loop:

        bge t0, a2, end_means_loop

        lw t3, 0(t2)
        addi t2, t2, 4 # ajuda de gemini para entender a associacao entre buffer de posicoes e de valores
        slli t3, t3, 2
        add t3, a0, t3
        lw t4, 0(t3)
        add t1, t1, t4

        addi t0, t0, 1
        j means_loop

    end_means_loop:
        div a0, t1, a2
        j end_means

    means_edge_case:
        mv a0, a2

    end_means:
        ret
