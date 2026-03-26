.data
	endl:.asciiz "\n"
	next_one:.asciiz","
.text
	j main
	print:
		addiu $sp,$sp,-20
		sw $ra,16($sp)
		sw $fp,12($sp)
		sw $s0,8($sp)
		sw $s1,4($sp)
		move $fp,$sp
		
		move $s0,$a0
		move $s1,$a1
		li $t0,0
		
	print_loop:
		bge $t0,$s0,print_end
		sll $t1,$t0,2
		addu $t2,$s1,$t1
		lw $a0,0($t2)
		li $v0,1
		syscall
		la $a0,next_one
		li $v0,4
		syscall
		addiu $t0,$t0,1
		j print_loop
		
	print_end:
		move $sp,$fp
		lw $s1,4($sp)
		lw $s0, 8($sp)
    		lw $fp, 12($sp)
    		lw $ra, 16($sp)
    		addiu $sp, $sp, 20
    		jr $ra

	fact:
		addiu $sp,$sp,-20
		sw $ra,16($sp)
		sw $fp,12($sp)
		sw $a0,8($sp)
		sw $a1,4($sp)
		move $fp,$sp
		
		slti $t0,$a0,2
		beq $t0,$zero,fact_recursive
		li $v0,1
		sll $t1,$a0,2
		addu $t2,$a1,$t1
		sw $v0,0($t2)
		
		j fact_end
		
	fact_recursive:
		addiu $a0,$a0,-1
		jal fact
		sw $v0,0($sp)
		lw $a0,8($fp)
		lw $a1,4($fp)
		addiu $a0,$a0,-2
		jal fact
		lw $t0,0($sp)
		addu $v0,$v0,$t0
		lw $a0,8($fp)
		lw $a1,4($fp)
		sll $t1,$a0,2
		addu $t2,$a1,$t1
		sw $v0,0($t2)
		
	fact_end:
		move $sp,$fp
		lw $a1,4($sp)
		lw $a0, 8($sp)
    		lw $fp, 12($sp)
    		lw $ra, 16($sp)
    		addiu $sp, $sp, 20
    		jr $ra
    		
    	main:
    		addiu $sp,$sp,-408
    		sw $ra,404($sp)
    		sw $fp,400($sp)
    		move $fp,$sp
    		
    		li $t0,1
    		sw $t0,0($fp)
    		li $t0,1
    	init_loop:
    		bge $t0,100,init_end
    		sll $t1,$t0,2
    		addu $t2,$fp,$t1
    		sw $zero,0($t2)
    		addiu $t0,$t0,1
    		j init_loop
    	init_end:
    		li $v0,5
    		syscall
    		move $s0,$v0
    		
    		move $a0,$s0
    		move $a1,$fp
    		jal fact
    		
    		move $a0,$s0
    		move $a1,$fp
    		jal print
    		
    		la $a0,endl
    		li $v0,4
    		syscall
    		
    		move $sp,$fp
    		lw $fp,400($sp)
    		lw $ra,404($sp)
    		addiu $sp,$sp,408
    		
    		li $v0,10
    		syscall
