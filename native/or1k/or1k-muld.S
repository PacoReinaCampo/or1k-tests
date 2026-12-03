/* Check the full 32-by-32 product and the GNU l.muldu encoding. */
#include "or1k-test.h"

	.org 0x700
	OR1K_DELAYED_NOP(l.j test_fail)

	.text
	.global _start
_start:
	load32 r3, 0xfffffffe
	l.ori r4, r0, 3
	l.muld r3,r4
	l.mfspr r5,r0,SPR_MACHI
	check32 r5, 0xffffffff
	l.mfspr r5,r0,SPR_MACLO
	check32 r5, 0xfffffffa

	/* The architecture manual uses 0xC for the low nibble. */
	.long 0xe003230c
	l.mfspr r5,r0,SPR_MACHI
	check32 r5, 2
	l.mfspr r5,r0,SPR_MACLO
	check32 r5, 0xfffffffa

	/* The installed GNU assembler currently emits the legacy 0xD nibble. */
	load32 r3, 0xffffffff
	l.ori r4, r0, 2
	.long 0xe003230d
	l.mfspr r5,r0,SPR_MACHI
	check32 r5, 1
	l.mfspr r5,r0,SPR_MACLO
	check32 r5, 0xfffffffe

	finish_test
