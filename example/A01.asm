.data
    msg_thin: .asciiz "underweight\n"
    msg_fat:  .asciiz "overweight\n"
    newline:  .asciiz "\n"

.text
.globl main

# 程式由 main 開始，先跳轉過去
j main

#----------------------------------------------------
# 函式: calculate_BMI (浮點數版本)
# 功能: 根據身高(cm)和體重(kg)計算BMI
# 參數: $a0 = 身高, $a1 = 體重
# 返回: $v0 = BMI 整數值
#----------------------------------------------------
calculate_BMI:
    mtc1 $a0, $f0
    li   $t0, 10000
    mtc1 $t0, $f2
    mtc1 $a1, $f4
    cvt.s.w $f0, $f0
    cvt.s.w $f2, $f2
    cvt.s.w $f4, $f4
    
    mul.s $f6, $f0, $f0       # height * height
    mul.s $f8, $f2, $f4       # weight * 10000
    div.s $f10, $f8, $f6      # (weight * 10000) / (height * height)
    
    cvt.w.s $f12, $f10
    mfc1 $v0, $f12
    jr $ra
    nop

#----------------------------------------------------
# 函式: printResult (已修正 fall-through 錯誤)
# 功能: 根據BMI值印出對應結果
# 參數: $a0 = BMI 整數值
#----------------------------------------------------
printResult:
    # 設定判斷的門檻值
    li   $t0, 18
    li   $t1, 25

    blt  $a0, $t0, thin      # 如果 (BMI < 18), 跳到 thin
    bge  $a0, $t1, fat       # 如果 (BMI >= 25), 跳到 fat

# 情況 1: BMI 正常
    move $a0, $a0            # 印出 BMI 的整數值
    li   $v0, 1
    syscall
    la   $a0, newline        # 印出換行
    li   $v0, 4
    syscall
    j    print_end           # 跳到統一出口

thin:
# 情況 2: 體重過輕
    la   $a0, msg_thin
    li   $v0, 4
    syscall
    j    print_end           # 【關鍵修正】跳到統一出口，避免掉落

fat:
# 情況 3: 體重過重
    la   $a0, msg_fat
    li   $v0, 4
    syscall
    # 自動掉落到 print_end

print_end:
    # 這裡是函式唯一的出口
    jr   $ra
    nop

#----------------------------------------------------
# 主函式: main
#----------------------------------------------------
main:
    addi $sp, $sp, -4
    sw   $ra, 0($sp)
loop:
    li   $v0, 5              # 讀取身高
    syscall
    move $t0, $v0
    beq  $t0, -1, exit_program # 若為-1則結束

    li   $v0, 5              # 讀取體重
    syscall
    move $t1, $v0

    move $a0, $t0            # 呼叫 BMI 計算函式
    move $a1, $t1
    jal  calculate_BMI
    move $t2, $v0

    move $a0, $t2            # 呼叫結果印出函式
    jal  printResult

    j    loop
exit_program:
    lw   $ra, 0($sp)
    addi $sp, $sp, 4
    li   $v0, 10             # 系統呼叫碼 10 (結束程式)
    syscall