# MIPS Assembly translation of the C code for calculating Fibonacci numbers.
# Ready to run in the MARS simulator.

.data
comma:      .asciiz ","
newline:    .asciiz "\n"

.text
.globl main
	j main
#========================================================================
# print(int size, int* x)
# Function to print the first 'size' elements of array 'x'.
# Arguments:
#   $a0: size
#   $a1: base address of array x
#========================================================================
print:
    # --- Prologue ---
    addiu   $sp, $sp, -20
    sw      $ra, 16($sp)
    sw      $fp, 12($sp)
    sw      $s0, 8($sp)         # Save s0 (used for size)
    sw      $s1, 4($sp)         # Save s1 (used for array address)
    move    $fp, $sp

    move    $s0, $a0            # s0 = size
    move    $s1, $a1            # s1 = &x
    li      $t0, 0              # int i = 0;

print_loop:
    # --- Loop Condition: if (i >= size), exit ---
    bge     $t0, $s0, print_end

    # --- Loop Body ---
    # Calculate address of x[i]
    sll     $t1, $t0, 2         # t1 = i * 4
    addu    $t2, $s1, $t1       # t2 = &x + (i * 4) = &x[i]
    lw      $a0, 0($t2)         # a0 = x[i]

    # Print the integer
    li      $v0, 1
    syscall

    # Print the comma
    la      $a0, comma
    li      $v0, 4
    syscall

    # --- Increment i ---
    addiu   $t0, $t0, 1         # i++
    j       print_loop

print_end:
    # --- Epilogue ---
    move    $sp, $fp
    lw      $s1, 4($sp)
    lw      $s0, 8($sp)
    lw      $fp, 12($sp)
    lw      $ra, 16($sp)
    addiu   $sp, $sp, 20
    jr      $ra

#========================================================================
# fact(int n, int* x)
# Recursively calculates Fibonacci number for n and stores results in x.
# Arguments:
#   $a0: n
#   $a1: address of array x
# Returns:
#   $v0: The nth Fibonacci number
#========================================================================
fact:
    # --- Prologue ---
    addiu   $sp, $sp, -20
    sw      $ra, 16($sp)        # Save return address
    sw      $fp, 12($sp)
    sw      $a0, 8($sp)         # Save argument n
    sw      $a1, 4($sp)         # Save argument x (array pointer)
    move    $fp, $sp

    # --- Base Case: if (n < 2) ---
    slti    $t0, $a0, 2         # t0 = (n < 2) ? 1 : 0
    beq     $t0, $zero, fact_recursive

    # --- Is Base Case: n is 0 or 1 ---
    li      $v0, 1              # Return value is 1
    
    # Store result in x[n]
    sll     $t1, $a0, 2         # t1 = n * 4
    addu    $t2, $a1, $t1       # t2 = &x[n]
    sw      $v0, 0($t2)         # x[n] = 1

    j       fact_end            # Jump to epilogue

fact_recursive:
    # --- Recursive Step ---
    # Prepare for fact(n - 1, x)
    addiu   $a0, $a0, -1
    jal     fact

    # After call, v0 holds fact(n-1). Save it on the stack.
    sw      $v0, 0($sp)

    # Restore original n and x for the second call
    lw      $a0, 8($fp)
    lw      $a1, 4($fp)

    # Prepare for fact(n - 2, x)
    addiu   $a0, $a0, -2
    jal     fact

    # After call, v0 holds fact(n-2).
    # Add it to the saved result of fact(n-1).
    lw      $t0, 0($sp)         # Load fact(n-1)
    addu    $v0, $v0, $t0       # v0 = fact(n-2) + fact(n-1)

    # Store final result in x[n]
    lw      $a0, 8($fp)         # Restore original n
    lw      $a1, 4($fp)         # Restore original x
    sll     $t1, $a0, 2         # t1 = n * 4
    addu    $t2, $a1, $t1       # t2 = &x[n]
    sw      $v0, 0($t2)         # x[n] = result

fact_end:
    # --- Epilogue ---
    move    $sp, $fp
    lw      $a1, 4($sp)
    lw      $a0, 8($sp)
    lw      $fp, 12($sp)
    lw      $ra, 16($sp)
    addiu   $sp, $sp, 20
    jr      $ra

#========================================================================
# main()
# Main entry point of the program.
#========================================================================
main:
    # --- Prologue ---
    addiu   $sp, $sp, -408      # Allocate 408 bytes on stack (100*4 for array + 8 for ra/fp)
    sw      $ra, 404($sp)
    sw      $fp, 400($sp)
    move    $fp, $sp

    # --- Initialize array x ---
    # x[0] = 1;
    li      $t0, 1
    sw      $t0, 0($fp)
    
    # for (i=1; i<100; i++) x[i]=0;
    li      $t0, 1              # i = 1
init_loop:
    bge     $t0, 100, init_end  # if i >= 100, end loop
    sll     $t1, $t0, 2         # t1 = i * 4
    addu    $t2, $fp, $t1       # address of x[i]
    sw      $zero, 0($t2)       # x[i] = 0
    addiu   $t0, $t0, 1         # i++
    j       init_loop
init_end:

    # --- Get user input n ---
    li      $v0, 5              # Syscall for read_int
    syscall
    move    $s0, $v0            # Save n in a saved register, s0

    # --- Call fact(n, x) ---
    move    $a0, $s0            # Argument 1: n
    move    $a1, $fp            # Argument 2: base address of x
    jal     fact

    # --- Call print(n, x) ---
    move    $a0, $s0            # Argument 1: n
    move    $a1, $fp            # Argument 2: base address of x
    jal     print

    # Print a newline for clean output
    la      $a0, newline
    li      $v0, 4
    syscall

    # --- Epilogue & Exit ---
    move    $sp, $fp
    lw      $fp, 400($sp)
    lw      $ra, 404($sp)
    addiu   $sp, $sp, 408
    
    li      $v0, 10             # Syscall to exit program
    syscall
