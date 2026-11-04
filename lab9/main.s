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

srli s8, s8, 5 # k

la s4, number_buffer 
la s5 , aux_number_buffer

addi s3, s11, -1
addi s2, s10, -1

li t1, 0 # iteration counter

loop_iterations:

    bge t1, s9, end_iterations_loop

    mv t5, s4 
    mv t6, s5

    li t3, 0 # current lines processed

    slli s6, s10, 2 # one row up or down in bytes

    loop_lines:
    
        bge t3, s11, end_loop_lines

        li t4, 0 # current columns processed

        loop_columns:
        
            bge t4, s10, end_loop_columns

            beqz t3, edge_case
            beqz t4, edge_case
            beq t3, s3, edge_case
            beq t4, s2, edge_case

            lw a1, 0(t5)  # current cell
            
            sub t0, t5, s6 
            lw a0, 0(t0) # N
            add t0, t5, s6 
            lw a5, 0(t0) # S
            lw a2, -4(t5) # W
            lw a3, 4(t5) # E

            srli a4, a0, 20 # pressure_north
            srli t2, a5, 20 # pressure_south

            sub a4, a4, t2  # pressure_north - pressure_south
            srai a4, a4, 4  # grad pressure in y

            srli a6, a2, 20 # pressure_west
            srli t2, a3, 20 # pressure_east

            sub a6, a6, t2  # pressure_west - pressure_east
            srai a6, a6, 4  # gradient pressure in x


            slli t0, a0, 12 
            srai t0, t0, 22 # vx_north
            slli a0, a0, 22 
            srai a0, a0, 22 # vy_north

            slli t2, a5, 12
            srai t2, t2, 22 # vx_south
            slli a5, a5, 22
            srai a5, a5, 22 # vy_south

            slli s0, a2, 12
            srai s0, s0, 22 # vx_west
            slli a2, a2, 22
            srai a2, a2, 22 # vy_west

            slli s1, a3, 12
            srai s1, s1, 22 # vx_east
            slli a3, a3, 22
            srai a3, a3, 22 # vy_east


            add t0, t0, t2 # vx_north + vx_south
            add t0, t0, s0 # + vx_west
            add t0, t0, s1 # + vx_east
            srai t0, t0, 2 # average vx

            add a0, a0, a5 # vy_north + vy_south
            add a0, a0, a2 # + vy_west
            add a0, a0, a3 # + vy_east
            srai a0, a0, 2 # average vy

            slli a2, a1, 12
            srai a2, a2, 22 # vx atual

            slli a3, a1, 22
            srai a3, a3, 22 # vy atual

            sub t0, t0, a2 # difference vx
            sub a0, a0, a3 # difference vy

            sra t0, t0, s8
            sra a0, a0, s8
            
            add a2, a2, t0 
            add a2, a2, a6 # new vx

            add a3, a3, a0 
            add a3, a3, a4 # new vy

            li t0, 511
            li t2, -512

            bge a2, t2, vx_min_ok
            li a2, -512

            vx_min_ok:
                ble a2, t0, vx_max_ok
                li a2, 511
                
            vx_max_ok:
                bge a3, t2, vy_min_ok
                li a3, -512
                    
                vy_min_ok:
                    ble a3, t0, pack_it
                    li a3, 511

        pack_it: 
            andi a2, a2, 0x3FF # vx limpo
            andi a3, a3, 0x3FF # vy limpo

            slli a2, a2, 10

            srli a1, a1, 20
            slli a1, a1, 20

            or a1, a1, a2
            or a1, a1, a3

            sw a1, 0(t6)

            j next_cell

            edge_case: # sem alterar
                lw a0, 0(t5)
                sw a0, 0(t6)

            next_cell:
                addi t5, t5, 4
                addi t6, t6, 4
                addi t4, t4, 1
                j loop_columns

        end_loop_columns:
            addi t3, t3, 1
            j loop_lines

    end_loop_lines:
        mv t0, s4 # aux_number_buffer becomes number_buffer
        mv s4, s5 # number_buffer becomes aux_number_buffer
        mv s5, t0

        addi t1, t1, 1
        j loop_iterations

end_iterations_loop:

la a5, output_buffer
li a7, ' '
li a6, '\n'
li s0, '0'
li s1, 'x'

li t3, 0 # current line

out_loop_lines:
    
    bge t3, s11, end_out_loop_lines
    
    li t4, 0 # current column

    out_loop_columns:
        bge t4, s10, end_out_loop_columns

        lw a0, 0(s4)
        
        sb s0, 0(a5)
        sb s1, 1(a5)
        addi a5, a5, 2

        li t2, 0 # current digit
        li t5, 8

        binary_to_hex_loop:
            bge t2, t5, end_binary_to_hex_loop

            srli t1, a0, 28 # bloco formador de digito uso de ia(gemini) para entendimento da formacao e trabalho nesse bloco. 
            slli a0, a0, 4 

            li t0, 9
            bge t0, t1, digit_to_char

            addi t1, t1, 55 # to letter
            j store_it

            digit_to_char:
                addi t1, t1, 48
            
            store_it:
                sb t1, 0(a5)
                addi a5, a5, 1
                addi t2, t2, 1
                j binary_to_hex_loop

        end_binary_to_hex_loop:
            beq t4, s2, end_line

            sb a7, 0(a5) # " "
            j next_column

            end_line:
                sb a6, 0(a5) # "\n"
            
            next_column:
                addi a5, a5, 1
                addi t4, t4, 1
                addi s4, s4, 4
                j out_loop_columns

        end_out_loop_columns:
            addi t3, t3, 1
            j out_loop_lines

end_out_loop_lines:
    jal write
    li a0, 0
    li a7, 93 # exit
    ecall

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