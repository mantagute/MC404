.data
    # Buffers na memória para ler a entrada e gravar a saída
    input_buffer:   .skip 50
    output_buffer:  .skip 50
    .align 2
    number_buffer: .skip 200 


.text
.globl _start

_start:

    jal read

    la t0, input_buffer # ponteiro para buffer de input

    la a6, number_buffer # ponteiro para buffer de trabalho

    li s11, '0'

    li s10, '-'

    li s9, ' '

    li s8, 10

    li s7, '.'
    
char_to_fixed_point_notation_loop:

    char_to_fixed_point_notation:

        li s1, 0

        li t6, 2 # index

        li a0, 0 # result

        lb t1, 0(t0) # Carrega o caractere que define sinal do numero

        beq s10, t1, setup_negative

        is_positive: 

            lb t2, 0(t0) # Carrega byte do numero

            beq t2, s7, fractional_area

            sub t2, t2, s11 # converte de char para int

            li t3, 1 # multiplicador

            mv t5, t6 # index local

            define_OG:
                    
                bge zero, t5, end_define_OG
                    
                mul t3, t3, s8

                addi t5, t5, -1

                j define_OG

            end_define_OG:

            mul t2, t2, t3 # multiplicando digito pela ordem de grandeza

            add s1, s1, t2

            addi t6, t6, -1 # reduz o indice global

            addi t0, t0, 1 # avanca o ponteiro do buffer de input

            j is_positive

        setup_negative:

            addi t0, t0, 1 # avanca o ponteiro do buffer de input

        is_negative: 

            lb t2, 0(t0) # Carrega byte do numero

            beq t2, s7, fractional_area

            sub t2, t2, s11 # converte de char para int

            li t3, 1 # multiplicador 

            mv t5, t6 # index local

            define_OG_neg:

                bge zero, t5, end_define_OG_neg
                
                mul t3, t3, s8

                addi t5, t5, -1

                j define_OG_neg

            end_define_OG_neg:

            mul t2, t2, t3 # multiplicando digito pela ordem de grandeza

            add s1, s1, t2 # inversao do valor vai ser realizada quando converter para binario, por enquanto ha uma repeticao de codigo mesmo

            addi t0, t0, 1 # avanca o ponteiro do buffer de input

            addi t6, t6, -1 # reduz o indice global

            j is_negative

        go_to_next_number:

            addi t0, t0, 1 # avanca o ponteiro do buffer de input pula ' ' ou '\n'

        fractional_area: 

            addi t0, t0, 1 # # avanca o ponteiro do buffer de input pula '.'

            li s2, 0 # acumulador inicializado em 0 -> ideia de algoritmo mais padrao para conversao sugerida por IA. 
        
            read_fraction:

                lb t2, 0(t0)    # Carrega byte do digito fracionario
                
                beq t2, s9, apply_q24_8_scale  # ' '
                beq t2, s8, apply_q24_8_scale  # '\n'

        sub t2, t2, s11  # Agora sim, converte de char para int
                mul s2, s2, s8  # Multiplica o valor atual por 10
                add s2, s2, t2  # Soma o novo digito lido

                addi t0, t0, 1  # Avanca o ponteiro do buffer

                j read_fraction 

        apply_q24_8_scale:

            slli s1, s1, 8 

            slli s2, s2, 8 # left shift/multiplicacao antes para nao truncar o valor com divisao

            li t4, 1000
            div s2, s2, t4

        get_final_number:

            add a0, s1, s2 # binary number

            bne t1, s10, regular_number

            xori a0, a0, -1 # complemento de 1

            addi a0, a0, 1 # complemento de 2

            regular_number:

                sw a0, 0(a6)
                addi a6, a6, 4 # avanca para posicao de insercao do proximo inteiro no vetor de numero

        lb t2, 0(t0)

        beq t2, s8, end_char_to_fixed_point_notation_loop # '\n'
        beq t2, zero, end_char_to_fixed_point_notation_loop # '\0'

        sub t2, t2, s11  # Converte de char para int
        
        addi t0, t0, 1

        j char_to_fixed_point_notation_loop

end_char_to_fixed_point_notation_loop:


read:
    li a0, 0            # file descriptor = 0 (stdin)
    la a1, input_buffer # buffer
    li a2, 50           # size - Reads input
    li a7, 63           # syscall read (63)
    ecall
    ret

