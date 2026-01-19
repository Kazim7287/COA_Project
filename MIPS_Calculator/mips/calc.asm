.data
mode: .word 0
op: .space 4
msg_undefined: .asciiz "undefined"
newline: .asciiz "\n"

.text
.globl main

main:
    # Read mode (0=int, 1=float, 2=double)
    li $v0, 5
    syscall
    sw $v0, mode

    lw $t9, mode
    beq $t9, 0, int_mode
    beq $t9, 1, float_mode
    beq $t9, 2, double_mode
    j exit

# ================= INTEGER MODE =================
int_mode:
    li $v0, 5
    syscall
    move $t0, $v0

    li $v0, 8
    la $a0, op
    li $a1, 4
    syscall
    lb $t1, op

    li $v0, 5
    syscall
    move $t2, $v0

    beq $t1, '+', i_add
    beq $t1, '-', i_sub
    beq $t1, '*', i_mul
    beq $t1, '/', i_div
    j exit

i_add: add $t3, $t0, $t2; j print_int
i_sub: sub $t3, $t0, $t2; j print_int
i_mul: mul $t3, $t0, $t2; j print_int

i_div:
    beq $t2, $zero, print_undefined
    div $t0, $t2
    mflo $t3
    j print_int

print_int:
    li $v0, 1
    move $a0, $t3
    syscall
    j exit

# ================= FLOAT MODE =================
float_mode:
    li $v0, 6        # read float
    syscall
    mov.s $f0, $f0

    li $v0, 8
    la $a0, op
    li $a1, 4
    syscall
    lb $t1, op

    li $v0, 6
    syscall
    mov.s $f1, $f0

    beq $t1, '+', f_add
    beq $t1, '-', f_sub
    beq $t1, '*', f_mul
    beq $t1, '/', f_div
    j exit

f_add: add.s $f2, $f0, $f1; j print_float
f_sub: sub.s $f2, $f0, $f1; j print_float
f_mul: mul.s $f2, $f0, $f1; j print_float
f_div: div.s $f2, $f0, $f1; j print_float

print_float:
    li $v0, 2
    mov.s $f12, $f2
    syscall
    j exit

# ================= DOUBLE MODE =================
double_mode:
    li $v0, 7
    syscall
    mov.d $f0, $f0

    li $v0, 8
    la $a0, op
    li $a1, 4
    syscall
    lb $t1, op

    li $v0, 7
    syscall
    mov.d $f2, $f0

    beq $t1, '+', d_add
    beq $t1, '-', d_sub
    beq $t1, '*', d_mul
    beq $t1, '/', d_div
    j exit

d_add: add.d $f4, $f0, $f2; j print_double
d_sub: sub.d $f4, $f0, $f2; j print_double
d_mul: mul.d $f4, $f0, $f2; j print_double
d_div: div.d $f4, $f0, $f2; j print_double

print_double:
    li $v0, 3
    mov.d $f12, $f4
    syscall
    j exit

print_undefined:
    li $v0, 4
    la $a0, msg_undefined
    syscall

exit:
    li $v0, 10
    syscall
