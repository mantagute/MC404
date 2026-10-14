.data
    # Buffers na memória para ler a entrada e gravar a saída
    input_buffer:   .skip 36
    output_buffer:  .skip 12

.text
.globl _start

_start:

    jal read

    la t0, input_buffer # ponteiro para buffer de input

    li s3, 48

    li s11, 0 # XC

    li s10, 0 # YB

    li t4, 10 # carrega multiplicador 10 no registrador t4.

    li s1, 43 # carrega o char '+'

    li s5, 32 # carrega o char ' '

    jal char_to_number_coordinates_loop # lê XC
    mv s11, s4 # salva o valor de XC

    jal char_to_number_coordinates_loop # lê YB
    mv s10, s4 # salva o valor de YB

    jal char_to_number_coordinates_loop # lê TR
    mv s9, s4 # salva o valor de TR

    jal char_to_number_coordinates_loop # lê TA
    mv s8, s4 # salva o valor de TA

    jal char_to_number_coordinates_loop # lê TB
    mv s7, s4 # salva o valor de TB

    jal char_to_number_coordinates_loop # lê TC
    mv s6, s4 # salva o valor de TC

# ajuda de gemini para entendimento de chamada de funcoes de calculo e distancia.

    mv a0, s8 # TA
    jal calculate_distances
    mv s0, a0 # dA

    mv a0, s7 # TB
    jal calculate_distances
    mv s1, a0 # dB

    mv a0, s6 # TC
    jal calculate_distances
    mv s2, a0 # dC

    jal define_coordinates
    mv s3, a0 # X
    mv s4, a1 # Y

    la t0, output_buffer 

    mv a0, s3
    jal number_to_char_coordinates_loop

    li t5, 32 # char ' '
    sb t5, 0(t0)
    addi t0, t0, 1

    mv a0, s4
    jal number_to_char_coordinates_loop

    li t5, 10 # char '\n'
    sb t5, 0(t0)
    addi t0, t0, 1

    jal write

    li a0, 0
    li a7, 93 # syscall de exit (93)
    ecall

char_to_number_coordinates_loop:

    li t1, 3 # index

    li s4, 0  # number

    lb s2, 0(t0) # Carrega o caractere que define sinal do numero

    # ajuda de gemini para debug, nao me recordava que o tempo vinha sem sinal

    li t5, 45 # char '-'
    beq s2, t5, is_negative

    beq s2, s1, is_positive
    addi t0, t0, -1 # se não tem sinal, compensa o primeiro avanço de is_positive (blindagem no caso de ler o tempo)

    is_positive: 

        addi t0, t0, 1 # avanca o ponteiro do buffer de input

        lb t5, 0(t0) # Carrega byte do numero

        beq t5, s5, go_to_next_number

        sub t5, t5, s3 # converte de char para int

        blt t5, zero, go_to_next_number # '\n' -> fim do número

        li t2, 1 # multiplicador

        mv t6, t1 # index local

        define_OG:
            
            ble t6, zero, end_define_OG
            
            mul t2, t2, t4

            addi t6, t6, -1

            j define_OG

        end_define_OG:

        addi t1, t1, -1

        mul t5, t5, t2 # multiplicando digito pela ordem de grandeza

        add s4, s4, t5

        j is_positive
    
    is_negative: 

        addi t0, t0, 1 # avanca o ponteiro do buffer de input

        lb t5, 0(t0) # Carrega byte do numero

        beq t5, s5, go_to_next_number

        sub t5, t5, s3 # converte de char para int

        blt t5, zero, go_to_next_number # '\n' -> fim do número

        li t2, 1 # multiplicador 

        mv t6, t1 # index local

        define_OG_neg:

            ble t6, zero, end_define_OG_neg
            
            mul t2, t2, t4

            addi t6, t6, -1

            j define_OG_neg

        end_define_OG_neg:

        addi t1, t1, -1

        mul t5, t5, t2 # multiplicando digito pela ordem de grandeza

        sub s4, s4, t5

        j is_negative

    go_to_next_number:

        addi t0, t0, 1 # avanca o ponteiro do buffer de input (pula ' ' ou '\n')

end_char_to_number_coordinates_loop:
    ret


# ============================================================
# Método auxiliar: Raiz Quadrada (Método Babilônico)
# ============================================================
# Entrada: a0 (Valor que você deseja calcular a raiz)
# Saída:   a0 (Resultado inteiro da raiz quadrada)
# ============================================================
sqrt:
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

    mv a0, t0                   # Coloca o resultado final em a0

sqrt_end:
    ret

read:
    li a0, 0            # file descriptor = 0 (stdin)
    la a1, input_buffer # buffer
    li a2, 36           # size - Reads input (2 linhas = 36 bytes)
    li a7, 63           # syscall read (63)
    ecall
    ret

calculate_distances:    

    li s4, 3 # valor da velocidade em 10m/ nanosegundos.
    li t6, 10 # divisor 10
    li s5, 0 # variavel que armazena a diferenca entre o tempo de recepcao e envio.

    sub s5, s9, a0 # deltat
    mul t0, s4, s5 
    div t0, t0, t6 # normaliza para m/s

    mv a0, t0 # retorna a distancia em a0

end_calculate_distances:
    ret

define_coordinates:

    mul t0, s0, s0 # dA*dA
    mul t1, s10, s10 # YB*YB
    mul t2, s1, s1 # dB*dB
    mul t4, s2, s2 # dC*dC
    add t3, t0, t1 
    sub t3, t3, t2 # numerator

    li t1, 2 # multiplicador 2
    mul t2, s10, t1 # 2*YB
    div t3, t3, t2 # defines Y

    mul t5, s11, s11 # XC*XC
    add t6, t0, t5 # dA*dA + XC*XC
    sub t6, t6, t4 # dA*dA + XC*XC - dC*dC
    mul t2, s11, t1 # 2*XC
    div t6, t6, t2 # defines X

    mv a0, t6 # retorna X em a0
    mv a1, t3 # retorna Y em a1

end_define_coordinates:
    ret

write:

    li a0, 1             # stdout = 1
    la a1, output_buffer # ponteiro para buffer
    li a2, 12            # tamanho do buffer
    li a7, 64            # syscall write (64)
    ecall
    ret 

number_to_char_coordinates_loop:

    li t4, 10 # base 10
    li s3, 48 # char '0'

    blt a0, zero, negative_number

    positive_number:

        li t5, 43 # char '+'
        sb t5, 0(t0) 
        addi t0, t0, 1 
        
        j digits_write

    negative_number:

        li t5, 45 # char '-'
        sb t5, 0(t0)
        addi t0, t0, 1
        li t6, -1
        mul a0, a0, t6 # a0 = -a0 para extracao dos digitos universal

    digits_write: 

        li t1, 3 # index

        digit_write_loop:

            li t2, 1 # multiplicador
            mv t6, t1 # index local

            define_OG_write:

                ble t6, zero, end_define_OG_write
                mul t2, t2, t4
                addi t6, t6, -1

                j define_OG_write

            end_define_OG_write:

            div t5, a0, t2 # pega o MSB
            rem a0, a0, t2 # resto fica em a0 para proximo digito

            add t5, t5, s3 # converte int para char

            sb t5, 0(t0)
            addi t0, t0, 1 
        
        end_digit_write_loop:

        addi t1, t1, -1 # reduz indice global
        bge t1, zero, digit_write_loop

    ret

