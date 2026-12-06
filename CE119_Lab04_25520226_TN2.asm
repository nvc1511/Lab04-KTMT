	.data
arr: .word 0xffffffff, 0xffffffff, 0x80000000, 0x80000000, 0x7fffffff, 0x80000000, 25520226, 25520226, -25520226, 25520226

	.text
main:

#thuc hien yeu cau 2.4
	li $a0, 25520226
	li $a1, 25520226
	jal multu_sw
	li $v0, 10
	syscall
#vong lap thuc hien yeu cau 2.3
	li $s0, 0
	la $s1, arr
loop: 
	bge $s0, 5, end
	lw $a0, 0($s1)
	lw $a1, 4($s1)
	jal multu_sw
	move $a0, $v1
	move $a1, $v0
	jal print_pair
	lw $a0, 0($s1)
	lw $a1, 4($s1)
	multu $a0, $a1
	mfhi $a0
	mflo $a1
	jal print_pair
	lw $a0, 0($s1)
	lw $a1, 4($s1)
	jal mult_sw
	move $a0, $v1
	move $a1, $v0
	jal print_pair
	lw $a0, 0($s1)
	lw $a1, 4($s1)
	mult $a0, $a1
	mfhi $a0
	mflo $a1
	jal print_pair
	addi $s0, $s0, 1
	addi $s1, $s1, 8
	j loop
end:
	li $v0, 10
	syscall
# multu_sw: nhan khong dau
#   vao: $a0 = so bi nhan, $a1 = so nhan
#   ra : $v0 = 32 bit th?p, $v1 = 32 bit cao
multu_sw:
        move $t0, $a0              # so bi nhan, nua thap
        move $t1, $zero            # so bi nhan, nua cao
        move $v0, $zero            # tich, nua thap
        move $v1, $zero            # tich, nua cao
        li   $t2, 32
mu_loop:
        andi $t3, $a1, 1           # bit 0 cua so nhan
        beq  $t3, $zero, mu_shift
        addu $v0, $v0, $t0         # tich = tich + so bi nhan
        sltu $t3, $v0, $t0         # nho tu nua thap
        addu $v1, $v1, $t1
        addu $v1, $v1, $t3
mu_shift:
        srl $t3, $t0, 31          # lay bit 31 cua nua thap truoc khi dich
        sll $t1, $t1, 1
        or $t1, $t1, $t3
        sll $t0, $t0, 1           # dich trai so bi nhan
        srl $a1, $a1, 1           # dich phai so nhan
        addi $t2, $t2, -1
        bne $t2, $zero, mu_loop
        jr $ra

#mult_sw: nhan co dau
mult_sw:
        addi $sp, $sp, -8
        sw $ra, 4($sp)
        sw $s0, 0($sp)
        xor $s0, $a0, $a1         # dau cua tich
        bge $a0,$zero, ms_a
        subu $a0, $zero, $a0       # |a| 
ms_a:   bge $a1,$zero, ms_b
        subu $a1, $zero, $a1       # |b|
ms_b:   jal  multu_sw
        bge $s0, $zero, ms_done          #tich duong
        nor $v0, $v0, $zero       # doi sang dang bu 2
        nor $v1, $v1, $zero
        addiu $v0, $v0, 1
        bne $v0, $zero, ms_done   
        addiu $v1, $v1, 1
ms_done:
        lw $s0, 0($sp)
        lw $ra, 4($sp)
        addi $sp, $sp, 8
        jr $ra
#----------------------------------------------------------------
# print_pair (cap san): in $a0 va $a1 dang hex, cach nhau dau cach, roi xuong dong
#   vao: $a0, $a1 ; dung: $t9, $v0 ; khong goi thu tuc khac
#----------------------------------------------------------------
print_pair:
        move  $t9, $a1
        li    $v0, 34               # in so nguyen dang hex
        syscall
        li    $a0, 32               # dau cach
        li    $v0, 11
        syscall
        move  $a0, $t9
        li    $v0, 34
        syscall
        li    $a0, 10               # xuong dong
        li    $v0, 11
        syscall
        jr    $ra
