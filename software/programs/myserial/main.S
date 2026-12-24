// SPDX-License-Identifier: MIT
// T4 Q3: read the machine cycle counter and use each sample immediately.

    .text
    .globl main
    .type main, @function
main:
    addi    sp, sp, -16
    sw      ra, 12(sp)
    sw      s0, 8(sp)
    li      t0, 10
    li      t2, 0

    // Other tasks build every program, including for targets without Zicsr.
    .option push
    .option arch, +zicsr
loop:
    addi    t0, t0, -1
    csrr    t1, mcycle
    add     t2, t2, t1
    bnez    t0, loop
    .option pop

    // The sample sum varies with the pipeline. Check it outside the loop.
    snez    s0, t2
    mv      a1, s0
    mv      a2, t2
    la      a0, message
    call    printf
    xori    a0, s0, 1
    lw      s0, 8(sp)
    lw      ra, 12(sp)
    addi    sp, sp, 16
    ret
    .size main, . - main

    .section .rodata
message:
    .string "myserial: nonzero sum = %u\nperf: mcycle sum = %u\n"
