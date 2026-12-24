// SPDX-License-Identifier: MIT
// T4 Q2: use the result of an add as the next load's base address.

    .text
    .globl main
    .type main, @function
main:
    addi    sp, sp, -16
    sw      ra, 12(sp)
    sw      s0, 8(sp)

    // The word is aligned, so doubling its half-address recovers it exactly.
    la      t1, cell
    srli    t1, t1, 1
    li      t0, 10

loop:
    addi    t0, t0, -1
    add     a1, t1, t1
    lw      s0, 0(a1)
    bnez    t0, loop

    // Report the final load and return a nonzero status if it was wrong.
    la      a0, message
    mv      a1, s0
    call    printf
    xori    a0, s0, 42
    lw      s0, 8(sp)
    lw      ra, 12(sp)
    snez    a0, a0
    addi    sp, sp, 16
    ret
    .size main, . - main

    .section .rodata
    .balign 4
cell:
    .word   42
message:
    .string "myhazard: %d\n"
