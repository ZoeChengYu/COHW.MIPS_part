.data
	space:.asciiz " "
	endl:.asciiz "\n"
.text
	j main
	inputMatrix:
		add $sp,$sp,-24
		sw $ra,20($sp)
		sw $fp,16($sp)
		sw $s0,12($sp)
		sw $s1,8($sp)
		sw $s2,4($sp)
		move $fp,$sp
		
		move $s2,$a0
		li $s0,0
	i_loop_input:
		bge $s0,3,i_loop_input_end
		li $s1,0
	j_loop_input:
		bge $s1,3,j_loop_input_end
		
		li $t0,3
		mul $t1,$s0,$t0
		addu $t1,$t1,$s1
		sll $t1,$t1,2
		addu $t2,$s2,$t1
		
		li $v0,5
		syscall
		sw $v0,0($t2)
		
		addiu $s1,$s1,1
		j j_loop_input
	j_loop_input_end:
		addiu $s0,$s0,1
		j i_loop_input
	i_loop_input_end:
		move $sp,$fp
		lw $s2,4($sp)
		lw $s1,8($sp)
		lw $s0,12($sp)
		lw $fp,16($sp)
		lw $ra,20($sp)
		addiu $sp,$sp,24
		jr $ra
	transposeMatrixA1:
		addiu $sp,$sp,-28
		sw $ra,24($sp)
		sw $fp,20($sp)
		sw $s0,16($sp)
		sw $s1,12($sp)
		sw $s2,8($sp)
		sw $s3,4($sp)
		sw $s4,0($sp)
		move $fp,$sp
		
		move $s2,$a0
		move $s3,$a1
		move $s4,$a2
		li $s0,0
	i_loop_A1:
		bge $s0,$s4,i_loop_A1_end
		li $s1,0
	j_loop_A1:
		bge $s1,$s4,j_loop_A1_end
		
		mul $t0,$s0,$s4
		addu $t0,$t0,$s1
		sll $t0,$t0,2
		addu $t1,$s2,$t0
		lw $t2,0($t1)
		
		mul $t0,$s1,$s4
		addu $t0,$t0,$s0
		sll $t0,$t0,2
		addu $t1,$s3,$t0
		
		sw $t2,0($t1)
		
		addiu $s1,$s1,1
		j j_loop_A1
	j_loop_A1_end:
		addiu $s0,$s0,1
		j i_loop_A1
	i_loop_A1_end:
		move $sp,$fp
		lw $s4,0($sp)
		lw $s3,4($sp)
		lw $s2,8($sp)
		lw $s1,12($sp)
		lw $s0,16($sp)
		lw $fp,20($sp)
		lw $ra,24($sp)
		addiu $sp,$sp,28
		jr $ra
	transposeMatrixA2:
		addiu $sp,$sp,-28
		sw $ra,24($sp)
		sw $fp,20($sp)
		sw $s0,16($sp)
		sw $s1,12($sp)
		sw $s2,8($sp)
		sw $s3,4($sp)
		sw $s4,0($sp)
		move $fp,$sp
		
		move $s0,$a0
		move $s1,$a1
		move $s3,$a2
		move $s4,$a0
		li $s2,1
		
		mul $t0,$s3,$s3
		sll $t0,$t0,2
		addu $t0,$s4,$t0
	loop_A2:
		bge $s0,$t0,loop_A2_end
		
		lw $t1,0($s0)
		sw $t1,0($s1)
		
		slt $t1,$s2,$s3
		beq $t1,$zero,else_A2
		
		sll $t1,$s3,2
		addu $s1,$s1,$t1
		addiu $s2,$s2,1
		j endif_A2
	else_A2:
		addiu $t1,$s3,-1
		mul $t2,$s3,$t1
		addiu $t2,$t2,-1
		sll $t2,$t2,2
		subu $s1,$s1,$t2
		li $s2,1
	endif_A2:
		addiu $s0,$s0,4
		j loop_A2
	loop_A2_end:
		move $sp,$fp
		lw $s4,0($sp)
		lw $s3,4($sp)
		lw $s2,8($sp)
		lw $s1,12($sp)
		lw $s0,16($sp)
		lw $fp,20($sp)
		lw $ra,24($sp)
		addiu $sp,$sp,28
		jr $ra
	outputMatrix:
		add $sp,$sp,-24
		sw $ra,20($sp)
		sw $fp,16($sp)
		sw $s0,12($sp)
		sw $s1,8($sp)
		sw $s2,4($sp)
		move $fp,$sp
		
		move $s2,$a0
		li $s0,0
	i_loop_output:
		bge $s0,3,i_loop_output_end
		li $s1,0
	j_loop_output:
		bge $s1,3,j_loop_output_end
		
		li $t0,3
		mul $t1,$s0,$t0
		addu $t1,$t1,$s1
		sll $t1,$t1,2
		addu $t2,$s2,$t1
		
		lw $a0,0($t2)
		li $v0,1
		syscall
		
		li $v0,4
		la $a0,space
		syscall
		
		addiu $s1,$s1,1
		j j_loop_output
	j_loop_output_end:
		li $v0,4
		la $a0,endl
		syscall
		addiu $s0,$s0,1
		j i_loop_output
	i_loop_output_end:
		move $sp,$fp
		lw $s2,4($sp)
		lw $s1,8($sp)
		lw $s0,12($sp)
		lw $fp,16($sp)
		lw $ra,20($sp)
		addiu $sp,$sp,24
		jr $ra
	main:
		addiu $sp,$sp,-120
		sw $ra,116($sp)
		sw $fp,112($sp)
		move $fp,$sp
		
		move $a0,$fp
		jal inputMatrix
		
		move $a0,$fp
		addiu $a1,$fp,36
		li $a2,3
		jal transposeMatrixA1
		
		move $a0,$fp
		addiu $a1,$fp,72
		li $a2,3
		jal transposeMatrixA2
		
		addiu $a0,$fp,36
		jal outputMatrix
		
		addiu $a0,$fp,72
		jal outputMatrix
		
		move $sp,$fp
		lw $fp,112($sp)
		lw $ra,116($sp)
		addiu $sp,$sp,120
		
		li $v0,10
		syscall