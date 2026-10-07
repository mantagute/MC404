.data
    # Buffers na memória para ler a entrada e gravar a saída
    input_buffer:   .skip 32
    output_buffer:  .skip 12

.text
.globl _start

_start:

    jal read

    la t0, input_buffer # ponteiro para buffer de input

    li t1, 3 # index

    li s3, 48

    li s11, 0 # XC

    li s10, 0 # YB

    li t4, 10 # carrega multiplicador 10 no registrador t4.

    li s4, 0  # number

    li s1, 43 # carrega o char '+'

    li s5, 32 # carrega o char ' '

    li s6, 0 # flag de XC/YB 1 - XC 0 - YB

    li t7, 0 # number 0

    char_to_number_coordinates_loop:

        lb s2, 0(t0) # Carrega o caractere que define sinal do numero

        bne s2, s1, is_negative

        is_positive: 

            addi t0, t0, 1 # avanca o ponteiro do buffer de input

            lb t5, 0(t0) # Carrega byte do numero

            beq t5, s5, deactivate_XC

            sub t5, t5, s3 # converte de char para int

            blt t5, t7, end_char_to_number_coordinates_loop 

            li t2, 1 # multiplicador

            mv t6, t1 # index local

            define_OG:
                
                ble t6, t7, end_define_OG
                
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

            beq t5, s5, deactivate_XC

            sub t5, t5, s3 # converte de char para int

            blt t5, t7, end_char_to_number_coordinates_loop

            li t2, 1 # multiplicador 

            mv t6, t1 # index local

            define_OG_neg:

                ble t6, t7, end_define_OG_neg
                
                mul t2, t2, t4

                addi t6, t6, -1

                j define_OG_neg

            end_define_OG_neg:

            addi t1, t1, -1

            mul t5, t5, t2 # multiplicando digito pela ordem de grandeza

            sub s4, s4, t5

            j is_negative

        deactivate_XC:
        
            mv s11, s4 # salva o valor de XC

            li s4, 0 # reseta o valor de number

            li t1, 3 # reseta o index

            addi t0, t0, 1 # avanca o ponteiro do buffer de input

            j char_to_number_coordinates_loop


        j char_to_number_coordinates_loop

    end_char_to_number_coordinates_loop:

    mv s10, s4

  # TODO: Implementar o cálculo das distâncias
  j calculate_distances

  # TODO: Converter os resultados de X e Y (inteiros) de volta
  j write

  li a0, 0
  li a7, 93                   # syscall de exit (93)
  ecall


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
    li a2, 32           # size - Reads input
    li a7, 63           # syscall read (63)
    ecall
    ret