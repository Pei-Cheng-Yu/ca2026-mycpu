// SPDX-License-Identifier: MIT
// T5 Q3: compare stores to SimCtrl PUTC and to one aligned word in RAM.
// The counter windows include CSR overhead. Use the two store PCs in the
// retire log for intervals between consecutive stores.

#ifndef SIMCTRL_PUTC
#define SIMCTRL_PUTC 0x04
#endif

    .equ stores, 100
    .text
    .globl main
    .type main, @function
main:
    addi    sp, sp, -16
    sw      ra, 12(sp)
    sw      s0, 8(sp)
    li      t2, 65                  // ASCII 'A'

    // Enable the CSR instructions locally for builds targeting plain RV32I.
    .option push
    .option arch, +zicsr
    li      t1, 0x10001000 + SIMCTRL_PUTC
    li      t0, stores
    csrr    t3, mcycle
device_loop:
    sw      t2, 0(t1)
    addi    t0, t0, -1
    bnez    t0, device_loop
    csrr    t4, mcycle
    sub     a2, t4, t3

    la      t1, ram_word
    li      t0, stores
    csrr    t3, mcycle
ram_loop:
    sw      t2, 0(t1)
    addi    t0, t0, -1
    bnez    t0, ram_loop
    csrr    t4, mcycle
    sub     a3, t4, t3
    .option pop

    // Check RAM and print only after both timed regions have ended.
    lw      a1, 0(t1)
    xor     s0, a1, t2
    la      a0, message
    call    printf
    snez    a0, s0
    lw      s0, 8(sp)
    lw      ra, 12(sp)
    addi    sp, sp, 16
    ret
    .size main, . - main

    .section .rodata
message:
    .string "\nmydevice: RAM = %u\nperf: mcycle windows PUTC=%u RAM=%u\n"

    .data
    .balign 4
ram_word:
    .word   0
