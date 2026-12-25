# Project: Smart Toll Booth & Register Simulator
# Course: COAL (MIPS Assembly - MARS 4.5 / QtSPIM)
# Features: Interactive Menu, Array Logging, Tariff Subroutine, Stack Frame, Bitwise Flags, Bubble Sort

.data
    menu_msg:       .asciiz "\n=== SMART TOLL BOOTH SIMULATOR ===\n1. Record Vehicle Toll\n2. View Toll Log\n3. Sort Tolls (Ascending)\n4. Check Lane Status Flags\n5. Exit\nChoice (1-5): "
    err_choice:     .asciiz "\nInvalid choice! Try again.\n"
    full_msg:       .asciiz "\nLog full (max 10 records).\n"
    empty_msg:      .asciiz "\nNo records yet.\n"
    ask_type:       .asciiz "Vehicle Type (1=Bike [100], 2=Car [300], 3=Truck [800]): "
    ask_exempt:     .asciiz "Exempt/VIP? (1=Yes, 0=No): "
    saved_msg:      .asciiz "Toll recorded!\n"
    hdr_msg:        .asciiz "\n--- Recorded Tolls ---\n"
    hdr_sorted:     .asciiz "\nTolls sorted in ascending order!\n"
    flag_hdr:       .asciiz "\n--- Status Register (Bitwise) ---\n"
    flag_booth:     .asciiz "Lane Open (bit 0): "
    flag_full:      .asciiz "Buffer Full (bit 1): "
    flag_exempt:    .asciiz "Last Exempt (bit 2): "
    newline:        .asciiz "\n"
    space:          .asciiz " "

    .align 2
    toll_array:     .space 40       # 10 words * 4 bytes = 40 bytes
    count:          .word 0         # Current number of saved tolls
    status_flags:   .word 1         # Bit 0 = 1 (lane open by default)

.text
.globl main

main:
menu_loop:
    li $v0, 4
    la $a0, menu_msg
    syscall

    li $v0, 5
    syscall
    move $t0, $v0

    beq $t0, 1, do_record
    beq $t0, 2, do_view
    beq $t0, 3, do_sort
    beq $t0, 4, do_flags
    beq $t0, 5, do_exit

    li $v0, 4
    la $a0, err_choice
    syscall
    j menu_loop

do_record:
    jal record_toll
    j menu_loop

do_view:
    jal print_tolls
    j menu_loop

do_sort:
    jal sort_tolls
    j menu_loop

do_flags:
    jal print_flags
    j menu_loop

do_exit:
    li $v0, 10
    syscall

# ---------------- SUBROUTINES ----------------

# Input:  $a0 = vehicle type (1/2/3), $a1 = exempt flag (0/1)
# Output: $v0 = calculated toll amount
calc_tariff:
    bne $a1, $zero, exempt_zero
    beq $a0, 1, rate_bike
    beq $a0, 2, rate_car
    beq $a0, 3, rate_truck
    li $v0, 300
    jr $ra
rate_bike:
    li $v0, 100
    jr $ra
rate_car:
    li $v0, 300
    jr $ra
rate_truck:
    li $v0, 800
    jr $ra
exempt_zero:
    li $v0, 0
    jr $ra

# Reads vehicle input, calculates tariff, stores in toll_array, updates status_flags
record_toll:
    addi $sp, $sp, -16
    sw $ra, 12($sp)
    sw $s0, 8($sp)
    sw $s1, 4($sp)
    sw $s2, 0($sp)

    lw $s0, count
    li $t0, 10
    bge $s0, $t0, buffer_full

    li $v0, 4
    la $a0, ask_type
    syscall
    li $v0, 5
    syscall
    move $s1, $v0

    li $v0, 4
    la $a0, ask_exempt
    syscall
    li $v0, 5
    syscall
    move $s2, $v0

    move $a0, $s1
    move $a1, $s2
    jal calc_tariff
    move $t1, $v0

    la $t2, toll_array
    sll $t3, $s0, 2
    add $t2, $t2, $t3
    sw $t1, 0($t2)

    addi $s0, $s0, 1
    sw $s0, count

    # Bitwise flag update: clear bit 2, set bit 2 if exempt, set bit 1 if buffer full
    lw $t4, status_flags
    andi $t4, $t4, -5
    beq $s2, $zero, skip_set_exempt
    ori $t4, $t4, 4
skip_set_exempt:
    li $t0, 10
    blt $s0, $t0, skip_set_full
    ori $t4, $t4, 2
skip_set_full:
    sw $t4, status_flags

    li $v0, 4
    la $a0, saved_msg
    syscall
    j rec_done

buffer_full:
    li $v0, 4
    la $a0, full_msg
    syscall

rec_done:
    lw $ra, 12($sp)
    lw $s0, 8($sp)
    lw $s1, 4($sp)
    lw $s2, 0($sp)
    addi $sp, $sp, 16
    jr $ra

# Prints all stored toll amounts from toll_array
print_tolls:
    lw $t0, count
    beq $t0, $zero, list_empty

    li $v0, 4
    la $a0, hdr_msg
    syscall

    li $t1, 0
    la $t2, toll_array
print_loop:
    beq $t1, $t0, print_end
    lw $a0, 0($t2)
    li $v0, 1
    syscall

    li $v0, 4
    la $a0, space
    syscall

    addi $t2, $t2, 4
    addi $t1, $t1, 1
    j print_loop

print_end:
    li $v0, 4
    la $a0, newline
    syscall
    jr $ra

list_empty:
    li $v0, 4
    la $a0, empty_msg
    syscall
    jr $ra

# Bubble sort on toll_array in ascending order
sort_tolls:
    lw $t0, count
    ble $t0, 1, sort_done
    addi $t1, $t0, -1
    li $t2, 0

outer_loop:
    bge $t2, $t1, sort_done
    li $t3, 0
    sub $t4, $t1, $t2
    la $t5, toll_array

inner_loop:
    bge $t3, $t4, next_outer
    lw $t6, 0($t5)
    lw $t7, 4($t5)
    ble $t6, $t7, no_swap
    sw $t7, 0($t5)
    sw $t6, 4($t5)
no_swap:
    addi $t5, $t5, 4
    addi $t3, $t3, 1
    j inner_loop

next_outer:
    addi $t2, $t2, 1
    j outer_loop

sort_done:
    li $v0, 4
    la $a0, hdr_sorted
    syscall
    jr $ra

# Masks and prints bits 0, 1, and 2 of status_flags
print_flags:
    lw $t0, status_flags

    li $v0, 4
    la $a0, flag_hdr
    syscall

    li $v0, 4
    la $a0, flag_booth
    syscall
    andi $a0, $t0, 1
    li $v0, 1
    syscall
    li $v0, 4
    la $a0, newline
    syscall

    li $v0, 4
    la $a0, flag_full
    syscall
    andi $a0, $t0, 2
    srl $a0, $a0, 1
    li $v0, 1
    syscall
    li $v0, 4
    la $a0, newline
    syscall

    li $v0, 4
    la $a0, flag_exempt
    syscall
    andi $a0, $t0, 4
    srl $a0, $a0, 2
    li $v0, 1
    syscall
    li $v0, 4
    la $a0, newline
    syscall
    jr $ra