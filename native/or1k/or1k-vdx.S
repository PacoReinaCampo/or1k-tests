/* ORVDX32 encodings raise the base illegal-instruction exception. */
#include "or1k-test.h"

	.org 0x700
	l.addi	r6, r6, 1
	l.mfspr	r7, r0, OR1K_SPR_SYS_EPCR_BASE
	l.addi	r7, r7, 4
	l.mtspr	r0, r7, OR1K_SPR_SYS_EPCR_BASE
	l.rfe

	.text
	.global _start
_start:
	l.or	r6, r0, r0
	lv.add.b r3, r4, r5
	lv.unpack.b r3, r4
	check32 r6, 2
	finish_test
