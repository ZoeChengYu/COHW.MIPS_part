# MIPS Assembly translation of the C code for 3x3 matrix transposition.
# This code is structured to match the C code, with 5 distinct functions.

.data
space:      .asciiz " "
newline:    .asciiz "\n"

.text
.globl main
j main
#========================================================================
# void inputMatrix(int A[3][3])
# Reads 9 integers from the user to populate the matrix.
# $a0: Base address of matrix A
#========================================================================
inputMatrix:
    # --- Prologue ---
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $fp, 16($sp)
    sw      $s0, 12($sp)        # s0 for i
    sw      $s1, 8($sp)         # s1 for j
    sw      $s2, 4($sp)         # s2 for base address of A
    move    $fp, $sp

    move    $s2, $a0            # Save base address
    li      $s0, 0              # i = 0

i_loop_input:
    bge     $s0, 3, i_loop_input_end # if (i >= 3) break
    li      $s1, 0              # j = 0

j_loop_input:
    bge     $s1, 3, j_loop_input_end # if (j >= 3) break

    # Calculate address of A[i][j] = base + (i * 3 + j) * 4
    li      $t0, 3
    mul     $t1, $s0, $t0       # t1 = i * 3
    addu    $t1, $t1, $s1       # t1 = i * 3 + j
    sll     $t1, $t1, 2         # t1 = (i * 3 + j) * 4 (offset)
    addu    $t2, $s2, $t1       # t2 = address of A[i][j]

    # Read integer and store it
    li      $v0, 5              # syscall read_int
    syscall
    sw      $v0, 0($t2)         # A[i][j] = read value

    addiu   $s1, $s1, 1         # j++
    j       j_loop_input

j_loop_input_end:
    addiu   $s0, $s0, 1         # i++
    j       i_loop_input

i_loop_input_end:
    # --- Epilogue ---
    move    $sp, $fp
    lw      $s2, 4($sp)
    lw      $s1, 8($sp)
    lw      $s0, 12($sp)
    lw      $fp, 16($sp)
    lw      $ra, 20($sp)
    addiu   $sp, $sp, 24
    jr      $ra

#========================================================================
# void transposeMatrixA1(int A[3][3], int T[3][3], int size)
# Transposes matrix using 2D array indexing. T[j][i] = A[i][j]
# $a0: Base address of A
# $a1: Base address of T (transpose matrix)
# $a2: size (3)
#========================================================================
transposeMatrixA1:
    # --- Prologue ---
    addiu   $sp, $sp, -28
    sw      $ra, 24($sp)
    sw      $fp, 20($sp)
    sw      $s0, 16($sp)        # s0 for i
    sw      $s1, 12($sp)        # s1 for j
    sw      $s2, 8($sp)         # s2 for &A
    sw      $s3, 4($sp)         # s3 for &T
    sw      $s4, 0($sp)         # s4 for size
    move    $fp, $sp
    
    move    $s2, $a0
    move    $s3, $a1
    move    $s4, $a2
    li      $s0, 0              # i = 0

i_loop_A1:
    bge     $s0, $s4, i_loop_A1_end
    li      $s1, 0              # j = 0
j_loop_A1:
    bge     $s1, $s4, j_loop_A1_end
    
    # Calculate address of A[i][j] = &A + (i * size + j) * 4
    mul     $t0, $s0, $s4       # t0 = i * size
    addu    $t0, $t0, $s1       # t0 = i * size + j
    sll     $t0, $t0, 2         # offset for A
    addu    $t1, $s2, $t0       # address of A[i][j]
    lw      $t2, 0($t1)         # t2 = A[i][j]
    
    # Calculate address of T[j][i] = &T + (j * size + i) * 4
    mul     $t0, $s1, $s4       # t0 = j * size
    addu    $t0, $t0, $s0       # t0 = j * size + i
    sll     $t0, $t0, 2         # offset for T
    addu    $t1, $s3, $t0       # address of T[j][i]
    
    # T[j][i] = A[i][j]
    sw      $t2, 0($t1)

    addiu   $s1, $s1, 1         # j++
    j       j_loop_A1
j_loop_A1_end:
    addiu   $s0, $s0, 1         # i++
    j       i_loop_A1
i_loop_A1_end:
    # --- Epilogue ---
    move    $sp, $fp
    lw      $s4, 0($sp)
    lw      $s3, 4($sp)
    lw      $s2, 8($sp)
    lw      $s1, 12($sp)
    lw      $s0, 16($sp)
    lw      $fp, 20($sp)
    lw      $ra, 24($sp)
    addiu   $sp, $sp, 28
    jr      $ra

#========================================================================
# void transposeMatrixA2(int *B, int *T, int size)
# Transposes matrix using pointer arithmetic.
# $a0: Pointer B (&A[0][0])
# $a1: Pointer T (&transposeOfA2[0][0])
# $a2: size (3)
#========================================================================
transposeMatrixA2:
    # --- Prologue ---
    addiu   $sp, $sp, -28
    sw      $ra, 24($sp)
    sw      $fp, 20($sp)
    sw      $s0, 16($sp)        # s0 for ptrB
    sw      $s1, 12($sp)        # s1 for ptrT
    sw      $s2, 8($sp)         # s2 for i
    sw      $s3, 4($sp)         # s3 for size
    sw      $s4, 0($sp)         # s4 for B (original start)
    move    $fp, $sp
    
    move    $s0, $a0            # ptrB = B
    move    $s1, $a1            # ptrT = T
    move    $s3, $a2            # size
    move    $s4, $a0            # save original B
    li      $s2, 1              # i = 1

    # Calculate end pointer for loop condition: B + (size*size)
    mul     $t0, $s3, $s3       # t0 = size*size
    sll     $t0, $t0, 2         # byte offset
    addu    $t0, $s4, $t0       # end_ptr = B + (size*size*4)

loop_A2:
    bge     $s0, $t0, loop_A2_end # for (ptrB=B; ptrB < end_ptr; ptrB++)

    # *ptrT = *ptrB;
    lw      $t1, 0($s0)
    sw      $t1, 0($s1)

    # if (i < size)
    slt     $t1, $s2, $s3
    beq     $t1, $zero, else_A2

    # then block
    sll     $t1, $s3, 2         # t1 = size * 4
    addu    $s1, $s1, $t1       # ptrT += size
    addiu   $s2, $s2, 1         # i++
    j       endif_A2

else_A2:
    # ptrT -= (size * (size - 1) - 1);
    addiu   $t1, $s3, -1        # t1 = size - 1
    mul     $t2, $s3, $t1       # t2 = size * (size - 1)
    addiu   $t2, $t2, -1        # t2 = size * (size - 1) - 1
    sll     $t2, $t2, 2         # convert to bytes
    subu    $s1, $s1, $t2       # ptrT -= ...
    li      $s2, 1              # i = 1
endif_A2:
    addiu   $s0, $s0, 4         # ptrB++
    j       loop_A2

loop_A2_end:
    # --- Epilogue ---
    move    $sp, $fp
    lw      $s4, 0($sp)
    lw      $s3, 4($sp)
    lw      $s2, 8($sp)
    lw      $s1, 12($sp)
    lw      $s0, 16($sp)
    lw      $fp, 20($sp)
    lw      $ra, 24($sp)
    addiu   $sp, $sp, 28
    jr      $ra

#========================================================================
# void outputMatrix(int A[3][3])
# Prints the 9 elements of the matrix.
# $a0: Base address of matrix A
#========================================================================
outputMatrix:
    # --- Prologue ---
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $fp, 16($sp)
    sw      $s0, 12($sp)        # s0 for i
    sw      $s1, 8($sp)         # s1 for j
    sw      $s2, 4($sp)         # s2 for base address of A
    move    $fp, $sp

    move    $s2, $a0            # Save base address
    li      $s0, 0              # i = 0

i_loop_output:
    bge     $s0, 3, i_loop_output_end
    li      $s1, 0              # j = 0

j_loop_output:
    bge     $s1, 3, j_loop_output_end

    # Calculate address of A[i][j]
    li      $t0, 3
    mul     $t1, $s0, $t0
    addu    $t1, $t1, $s1
    sll     $t1, $t1, 2
    addu    $t2, $s2, $t1
    
    lw      $a0, 0($t2)         # Load A[i][j] for printing
    li      $v0, 1              # syscall print_int
    syscall

    li      $v0, 4              # syscall print_string
    la      $a0, space
    syscall

    addiu   $s1, $s1, 1         # j++
    j       j_loop_output

j_loop_output_end:
    li      $v0, 4              # syscall print_string
    la      $a0, newline
    syscall
    addiu   $s0, $s0, 1         # i++
    j       i_loop_output

i_loop_output_end:
    # --- Epilogue ---
    move    $sp, $fp
    lw      $s2, 4($sp)
    lw      $s1, 8($sp)
    lw      $s0, 12($sp)
    lw      $fp, 16($sp)
    lw      $ra, 20($sp)
    addiu   $sp, $sp, 24
    jr      $ra

#========================================================================
# main()
#========================================================================
main:
    # --- Prologue ---
    # Allocate stack space for 3 matrices (3*9*4=108 bytes) + ra/fp
    addiu   $sp, $sp, -120
    sw      $ra, 116($sp)
    sw      $fp, 112($sp)
    move    $fp, $sp
    # Matrix A:           0($fp) to 35($fp)
    # transposeOfA1:     36($fp) to 71($fp)
    # transposeOfA2:     72($fp) to 107($fp)

    # Call inputMatrix(A)
    move    $a0, $fp            # $a0 = &A
    jal     inputMatrix

    # Call transposeMatrixA1(A, transposeOfA1, 3)
    move    $a0, $fp            # $a0 = &A
    addiu   $a1, $fp, 36        # $a1 = &transposeOfA1
    li      $a2, 3              # $a2 = 3
    jal     transposeMatrixA1

    # Call transposeMatrixA2(ptrA, ptrTA2, 3)
    move    $a0, $fp            # $a0 = &A
    addiu   $a1, $fp, 72        # $a1 = &transposeOfA2
    li      $a2, 3              # $a2 = 3
    jal     transposeMatrixA2

    # Call outputMatrix(transposeOfA1)
    addiu   $a0, $fp, 36
    jal     outputMatrix
    
    # Call outputMatrix(transposeOfA2)
    addiu   $a0, $fp, 72
    jal     outputMatrix
    
    # --- Epilogue & Exit ---
    move    $sp, $fp
    lw      $fp, 112($sp)
    lw      $ra, 116($sp)
    addiu   $sp, $sp, 120
    
    li      $v0, 10             # syscall to exit
    syscall