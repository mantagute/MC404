.section .text
.globl _start

.set CAR_BASE, 0xFFFF0100
.set GPS_TRIGGER, 0x00
.set GPS_EULER_Y, 0x08
.set GPS_X, 0x10
.set GPS_Z, 0x18
.set STEERING, 0x20
.set ENGINE, 0x21
.set HANDBRAKE, 0x22

# empirico, rodando simulador para pegar waypoints
.set TARGET_X, 75
.set Z_MIN, 200
.set Z_MAX, 210

_start:
    jal drive_car

    li a0, 0
    li a7, 93
    ecall

drive_car:
    addi sp, sp, -16
    sw ra, 12(sp)

    # Solta freio de mao, entra virando a direita e liga o motor
    li a0, 0
    jal set_handbrake
    li a0, 115
    jal set_steering
    li a0, 1
    jal set_engine

estercando:
    addi a0, sp, 8 # &pos_x
    addi a1, sp, 4 # &pos_z
    mv a2, sp # &angle_y
    jal read_gps

    lw t0, 0(sp) # angle_y
    li t1, 82
    blt t0, t1, estercando
    li t1, 100
    bgt t0, t1, estercando # protege contra zerinho

retona:
    addi a0, sp, 8 # &pos_x
    addi a1, sp, 4 # &pos_z
    mv a2, sp # &angle_y
    jal read_gps

    lw t0, 8(sp) # pos_x
    li t1, TARGET_X
    bge t0, t1, parada

    lw t0, 4(sp) # pos_z
    li t1, 90

    li t2, Z_MAX
    ble t0, t2, checa_z_min
    li t1, 95

    checa_z_min:
        li t2, Z_MIN
        bge t0, t2, ajusta_volante
        li t1, 85

    # 2. Da o toque empirico (+10, -10 ou 0) ate bater no angulo alvo
    ajusta_volante:
        lw t0, 0(sp) # angle_y atual
        li a0, 0
        beq t0, t1, aplica_volante
        li a0, 10
        blt t0, t1, aplica_volante
        li a0, -10

    aplica_volante:
        jal set_steering
        j retona

parada:
    li a0, 0
    jal set_steering
    li a0, 0
    jal set_engine
    li a0, 1
    jal set_handbrake

    lw ra, 12(sp)
    addi sp, sp, 16
    ret

set_steering:
    li t0, CAR_BASE
    sb a0, STEERING(t0)
    ret

set_engine:
    li t0, CAR_BASE
    sb a0, ENGINE(t0)
    ret

set_handbrake:
    li t0, CAR_BASE
    sb a0, HANDBRAKE(t0)
    ret

read_gps:
    li t0, CAR_BASE
    li t1, 1
    sb t1, GPS_TRIGGER(t0)

read_gps_busy_wait:
    lb t1, GPS_TRIGGER(t0)
    bnez t1, read_gps_busy_wait

    lw t1, GPS_X(t0)
    sw t1, 0(a0)
    lw t1, GPS_Z(t0)
    sw t1, 0(a1)
    lw t1, GPS_EULER_Y(t0)
    sw t1, 0(a2)
    ret