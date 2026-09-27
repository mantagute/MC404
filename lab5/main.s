.globl _start

_start:
    jal main
    li a0, 0
    li a7, 93 # exit
    ecall


main:
    
    jal read

    la t0, input_address # carrega o endereco do buffer de input

    lbu t1, 0(t0) # carrega o primeiro byte do buffer. Consulta com o github copilot.
    lbu t2, 1(t0) # carrega o segundo byte do buffer

    lbu t4, 3(t0) # carrega o quarto byte do buffer
    lbu t5, 4(t0) # carrega o quinto byte do buffer

    li t6, -48 # carrega o subtrator 48 no registrador t6

    add a1, t1, t6 # convertendo o valor de char para inteiro, para o digito das dezenas do primeiro numero
    add a2, t2, t6 # convertendo o valor de char para inteiro, para o digito das unidades do primeiro numero
    add a3, t4, t6 # convertendo o valor de char para inteiro, para o digito das dezenas do segundo numero
    add a4, t5, t6 # convertendo o valor de char para inteiro, para o digito das unidades do segundo numero

    li t3, 10 # carrega o multiplicador 10 no registrador t3

    mul a1, a1, t3 # multiplica o valor armazenado no registrador a1 pelo valor armazenado no registrador t3 e guarda o resultado em a1.
    mul a3, a3, t3 # multiplica o valor armazenado no registrador a3 pelo valor armazenado no registrador t3 e guarda o resultado em a3.

    add a5, a1, a2 # soma o valor armazenado no registrador a1 com o valor armazenado no registrador a2 e armazena em a5. Representa o valor do primeiro numero
    add a6, a3, a4 # soma o valor armazenado no registrador a3 com o valor armazenado no registrador a4 e armazena em a6. Representa o valor do segundo numero.

    mul a9, a5, a6 # numerador do calculo de mmc, armazenado em a9, para 2 numeros A e B armazenados em a5 e a6, respectivamente.

    while: 
        
        beqz a6, fim_while # verifica se o numero B, armazenado no registrador a6, eh equivalente a 0, e nesse caso termina o loop.

        remu  a7, a5, a6 # calcula o resto do numero A, armazenado em a5, por B, armazenado em a6, e guarda o resultado em a7.
        mv a5, a6 # novo valor de A, a5, passa a ser o valor de B, a6.
        mv a6, a7 # novo valor de B, a6, passa a ser o valor do resto, a7.

        j while # repete o loop. # entendimento de jal x j pelo gemini.

    fim_while: 
    
    mv a8, a5 # valor do MDC, armazenado em a8, corresponde ao valor anterior de A, antes da quebra do loop.

    divu a1, a9, a8 # valor do MMC, armazenado em a1, obtido pela multiplicacao entre A e B, armazenada em a9, dividida pelo MDC de A e B, armazenada em a8.

    la t0, result # carrega o endereco do bufffer de output.

    li t6, 48 # carrega o adicionador 48 ("0") no registrador t6.
    li t1, 10 # carrega o caractere '\n' no registrador t1.

    sb t6, 0(t0) # preenche byte 0 do buffer de output com "0". 
    sb t6, 1(t0) # preenche byte 1 do buffer de output com "0".
    sb t6, 2(t0) # preenche byte 2 do buffer de output com "0".
    sb t6, 3(t0) # preenche byte 3 do buffer de output com "0".
    sb t1, 4(t0) # preenche byte 4 do buffer de output com "\n".

    li t2, 3 # carrega o valor 3 no registrador t2, que representa o byte 3 do buffer de output, LSB.

    loop_decimal_to_string:

        bltz t2, fim_loop_decimal_to_string # verifica se o valor armazenado no registrador t2 eh menor que 0, e nesse caso termina o loop. Checagem com auxilio do github copilot.

        remu t5, a1, t3 # calcula o resto da divisao do valor inteiro armazenado no registrador a1 por 10, e armazena o resultado em t5.
        divu a1, a1, t3 # realiza a divisao do valor inteiro armazenado no registrador a1 por 10, e armazena o resultado em a1

        add t4, t0, t2 # calcula o endereco do byte a ser preenchido no buffer de output, e armazena em t4.

        add t5, t5, t6 # converte o valor inteiro do digito armazenaso em t5 para o valor ASCII correspondente e armazena em t5.

        sb t5, 0(t4) # preenche o byte do buffer de output com o digito armazenado em t5.

        addi t2, t2, -1 # decrementa o valor armazenado no registrador t2 em 1.

        j loop_decimal_to_string # repete.
    
    fim_loop_decimal_to_string:

    jal write

    ret


read:
    li a0, 0            # file descriptor = 0 (stdin)
    la a1, input_address # buffer
    li a2, 6            # size - Reads 6 bytes.
    li a7, 63           # syscall read (63)
    ecall
    ret

write:
    li a0, 1            # file descriptor = 1 (stdout)
    la a1, result       # buffer
    li a2, 5           # size - Writes 5 bytes.
    li a7, 64           # syscall write (64)
    ecall
    ret


.bss

input_address: .skip 0x06  # buffer

result: .skip 0x5