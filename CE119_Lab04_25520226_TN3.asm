	.data 
result: .space 12
arr: .word 100, 7, 0xffffffff, 10, 7, 10, 25520226, 10, 12345, 0
arr2: .word 0, 7, 10, 4294967295, 25520226, 1000000006
str: .asciiz "/"
str2: .asciiz "\n"
	.text
main: 
#chuong trinh co 3 yeu cau, xoa cac yeu cau khong can thuc hien de thuc hien 1 yeu cau duy nhat
#thuc hien yeu cau 3.4
	li $a0, 7
	la $a1, result
	jal utoa_hw
	li $v0, 10
	syscall
#thuc hien yeu cau 3.3
	li $s0, 0
	la $s1, arr2
loop3.3:
	bge $s0, 6, end
	lw $a0, 0($s1)
	la $a1, result
	jal utoa
	li $v0, 4
	la $a0, result 
	syscall
	li $v0, 4
	la $a0, str
	syscall
	li $v0, 36
	lw $a0, 0($s1)
	syscall
	li $v0, 4
	la $a0, str2
	syscall
	addi $s0, $s0, 1
	addi $s1, $s1, 4
	j loop3.3
#thuc hien yeu cau 3.2
	li $s0, 0
	la $s1, arr
loop:
	bge $s0, 5, end
	lw $a0, 0($s1)
	lw $a1, 4($s1)
	jal divu_sw
	move $a0, $v0
	move $a1, $v1
	jal print_pair
	lw $a0, 0($s1)
	lw $a1, 4($s1)
	divu $a0, $a1
	mflo $a0
	mfhi $a1
	jal print_pair 
	addi $s0, $s0, 1
	addi $s1, $s1, 8
	j loop
end:
	li $v0, 10
	syscall
# divu_sw: chia không d?u 32 bit
#   vào: $a0 = s? b? chia, $a1 = s? chia
#   ra : $v0 = th??ng, $v1 = s? d?
#        chia cho 0: $v0 = 0xFFFFFFFF, $v1 = $a0
#   s? d? 64 bit = ($t1:$t0), s? chia 64 bit = ($t3:$t2), ??m = $t4

divu_sw:
        bne   $a1, $zero, du_start
        li    $v0, -1               # chia cho 0
        move  $v1, $a0
        jr    $ra
du_start:
        move  $t0, $a0              # s? d? = s? b? chia (n?a cao = 0)
        move  $t1, $zero
        move  $t2, $zero            # s? chia ??t ? n?a cao
        move  $t3, $a1
        move  $v0, $zero            # th??ng
        li    $t4, 33
du_loop:
        sll   $v0, $v0, 1           # d?ch trái th??ng
        sltu  $t5, $t1, $t3         # so sánh 64 bit: s? d? < s? chia ?
        bne   $t5, $zero, du_next
        bne   $t1, $t3, du_sub      # n?a cao khác nhau và không nh? h?n -> l?n h?n
        sltu  $t5, $t0, $t2         # n?a cao b?ng nhau: so n?a th?p
        bne   $t5, $zero, du_next
du_sub:
        sltu  $t5, $t0, $t2         # m??n t? n?a th?p
        subu  $t0, $t0, $t2         # s? d? -= s? chia (64 bit)
        subu  $t1, $t1, $t3
        subu  $t1, $t1, $t5
        ori   $v0, $v0, 1           # bit th??ng = 1
du_next:
        sll   $t5, $t3, 31          # d?ch ph?i s? chia 64 bit
        srl   $t2, $t2, 1
        or    $t2, $t2, $t5
        srl   $t3, $t3, 1
        addi  $t4, $t4, -1
        bne   $t4, $zero, du_loop
        move  $v1, $t0              # s? d? (n?a cao luôn b?ng 0)
        jr    $ra


# utoa: ??i s? không d?u sang chu?i th?p phân (dùng divu_sw)
#   vào: $a0 = giá tr?, $a1 = ??a ch? vùng ??m (>= 11 byte)
#   ra : $v0 = s? ch? s?; chu?i k?t thúc b?ng byte 0
#   stack : $ra, $s0 (giá tr? còn l?i), $s1 (vùng ??m), $s2 (s? ch? s?)

utoa:
        addi  $sp, $sp, -16
        sw    $ra, 12($sp)
        sw    $s0, 8($sp)
        sw    $s1, 4($sp)
        sw    $s2, 0($sp)
        move  $s0, $a0
        move  $s1, $a1
        move  $s2, $zero
ut_loop:                            # do-while: giá tr? 0 v?n cho "0"
        move  $a0, $s0
        li    $a1, 10
        jal   divu_sw
        move  $s0, $v0              # th??ng
        addi  $t0, $v1, 48          # '0' + s? d?
        addu  $t1, $s1, $s2
        sb    $t0, 0($t1)           # ch? s? th?p nh?t ghi tr??c
        addi  $s2, $s2, 1
        bne   $s0, $zero, ut_loop
        addu  $t1, $s1, $s2
        sb    $zero, 0($t1)         # byte k?t thúc chu?i
        move  $a0, $s1              # ??o chu?i: $a0 = ??u, $a1 = cu?i
        addu  $a1, $s1, $s2
        addi  $a1, $a1, -1
        jal   rev_range
        move  $v0, $s2
        lw    $s2, 0($sp)
        lw    $s1, 4($sp)
        lw    $s0, 8($sp)
        lw    $ra, 12($sp)
        addi  $sp, $sp, 16
        jr    $ra

#----------------------------------------------------------------
# utoa_hw: gi?ng utoa, ch? thay divu_sw b?ng l?nh divu ph?n c?ng
#----------------------------------------------------------------
utoa_hw:
        addi  $sp, $sp, -16
        sw    $ra, 12($sp)
        sw    $s0, 8($sp)
        sw    $s1, 4($sp)
        sw    $s2, 0($sp)
        move  $s0, $a0
        move  $s1, $a1
        move  $s2, $zero
uh_loop:
        li    $t2, 10
        divu  $s0, $t2              # d?ng 2 toán h?ng: lo = th??ng, hi = s? d?
        mflo  $s0
        mfhi  $t0
        addi  $t0, $t0, 48
        addu  $t1, $s1, $s2
        sb    $t0, 0($t1)
        addi  $s2, $s2, 1
        bne   $s0, $zero, uh_loop
        addu  $t1, $s1, $s2
        sb    $zero, 0($t1)
        move  $a0, $s1
        addu  $a1, $s1, $s2
        addi  $a1, $a1, -1
        jal   rev_range
        move  $v0, $s2
        lw    $s2, 0($sp)
        lw    $s1, 4($sp)
        lw    $s0, 8($sp)
        lw    $ra, 12($sp)
        addi  $sp, $sp, 16
        jr    $ra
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
rev_range:
loop2:
	bge $a0, $a1, then2
	lbu $t0, 0($a0)
	lbu $t1, 0($a1)
	sb $t0, 0($a1)
	sb $t1, 0($a0)
	addi $a0, $a0, 1
	addi $a1, $a1, -1
	j loop2
then2:
	jr $ra
