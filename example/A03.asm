# MIPS Assembly for Selection Sort (Corrected Version)
# This code will only print 5 numbers and terminate correctly.

.data
prompt_msg: .asciiz "Please enter 5 integers:\n"
result_msg: .asciiz "Sorted array:\n"
newline:    .asciiz "\n"

.text
.globl main
 j main
#========================================================================
# selectionSort(int* arr, int size)
#========================================================================
selectionSort:
    addiu   $sp, $sp, -32
    sw      $ra, 28($sp)
    sw      $fp, 24($sp)
    sw      $s0, 20($sp)        # s0 for i
    sw      $s1, 16($sp)        # s1 for j
    sw      $s2, 12($sp)        # s2 for min_idx
    sw      $s3, 8($sp)         # s3 for size
    sw      $s4, 4($sp)         # s4 for array address
    move    $fp, $sp

    move    $s4, $a0
    move    $s3, $a1
    li      $s0, 0
outer_loop_start:
    addiu   $t0, $s3, -1
    bge     $s0, $t0, outer_loop_end

    move    $s2, $s0
    addiu   $s1, $s0, 1
inner_loop_start:
    bge     $s1, $s3, inner_loop_end

    sll     $t0, $s1, 2
    addu    $t0, $s4, $t0
    lw      $t1, 0($t0)

    sll     $t2, $s2, 2
    addu    $t2, $s4, $t2
    lw      $t3, 0($t2)

    slt     $t4, $t1, $t3
    beq     $t4, $zero, skip_update
    move    $s2, $s1
skip_update:
    addiu   $s1, $s1, 1
    j       inner_loop_start
inner_loop_end:
    sll     $t0, $s0, 2
    addu    $t0, $s4, $t0
    lw      $t1, 0($t0)

    sll     $t2, $s2, 2
    addu    $t2, $s4, $t2
    lw      $t3, 0($t2)

    sw      $t3, 0($t0)
    sw      $t1, 0($t2)

    addiu   $s0, $s0, 1
    j       outer_loop_start
outer_loop_end:
    move    $sp, $fp
    lw      $s4, 4($sp)
    lw      $s3, 8($sp)
    lw      $s2, 12($sp)
    lw      $s1, 16($sp)
    lw      $s0, 20($sp)
    lw      $fp, 24($sp)
    lw      $ra, 28($sp)
    addiu   $sp, $sp, 32
    jr      $ra

#========================================================================
# main()
#========================================================================
main:
    addiu   $sp, $sp, -32
    sw      $ra, 28($sp)
    sw      $fp, 24($sp)
    move    $fp, $sp

    li      $v0, 4
    la      $a0, prompt_msg
    syscall

    li      $t0, 0
    li      $t1, 5
    move    $t2, $sp
input_loop:
    bge     $t0, $t1, input_end
    
    li      $v0, 5
    syscall
    sw      $v0, 0($t2)
    
    addiu   $t2, $t2, 4
    addiu   $t0, $t0, 1
    j       input_loop
input_end:

    move    $a0, $sp
    li      $a1, 5
    jal     selectionSort

    li      $v0, 4
    la      $a0, result_msg
    syscall

    # --- 關鍵修正：確保迴圈只執行5次 ---
    li      $t0, 0              # i = 0
    li      $t1, 5              # 設定迴圈上限為 5
    move    $t2, $sp
output_loop:
    bge     $t0, $t1, output_end # 如果 i >= 5，就跳出迴圈

    lw      $a0, 0($t2)
    li      $v0, 1
    syscall

    li      $v0, 4
    la      $a0, newline
    syscall

    addiu   $t2, $t2, 4
    addiu   $t0, $t0, 1
    j       output_loop
output_end:
    
    move    $sp, $fp
    lw      $fp, 24($sp)
    lw      $ra, 28($sp)
    addiu   $sp, $sp, 32
    
    li      $v0, 10
    syscall