.bss
    input_buffer:   .skip 50000
    output_buffer:  .skip 50000
    .align 2
    number_buffer: .skip 16384
    aux_number_buffer: .skip 16384

.text
.globl _start

_start: 

    jal read

    li a7, 32 # char " "
    li a6, 10 # char "\n"

    la t0, input_buffer

    jal char_to_decimal
    mv s11, a0 # s11 = L

    jal char_to_decimal
    mv s10, a0 # s10 = C

    jal char_to_decimal
    mv s9, a0 # s9 = T iteracoes

    jal char_to_decimal
    mv s8, a0 # s8 = V (viscosidade)

    mul s7, s11, s10 # total elements

    la t6, number_buffer

    li t2, 0 # current elements processed

    get_data:
        
        bge t2, s7, end_get_data_loop
        
        addi t0, t0, 2 # pula "0x"

        li a0, 0 # acumulador

        get_data_local_loop:

            lb t1, 0(t0)
            addi t0, t0, 1

            beq t1, a7, end_get_data_local_loop
            beq t1, a6, end_get_data_local_loop

            li t3, 57 # "9"

            bge t3, t1, get_digit

            addi t1, t1, -55 # joga letra em hexa para inteiro de 2 digitos
            j get_digit_from_letter

            get_digit:
                addi t1, t1, -48 # char to decimal

            get_digit_from_letter:
                slli a0, a0, 4
                add a0, a0, t1
                j get_data_local_loop
                

        end_get_data_local_loop:
            sw a0, 0(t6)
            addi t6, t6, 4
            addi t2, t2, 1
            j get_data
    
    end_get_data_loop:


char_to_decimal:

    li a0, 0
    li t3 , 10

    loop_char_to_decimal:
        lb t1, 0(t0)
        addi t0, t0, 1

        beq t1, a7, end_char_to_decimal
        beq t1, a6, end_char_to_decimal

        addi t1, t1, -48
        mul a0, a0, t3
        add a0, a0, t1

        j loop_char_to_decimal
    
    end_char_to_decimal:
    ret


read:
    li a0, 0            # file descriptor = 0 (stdin)
    la a1, input_buffer # buffer
    li a2, 50000   # size - Reads input
    li a7, 63           # syscall read (63)
    ecall
    ret


write:
    li a0, 1             # stdout = 1
    la a1, output_buffer # ponteiro para buffer
    sub a2, a5, a1       # tamanho do buffer
    li a7, 64            # syscall write (64)
    ecall
    ret