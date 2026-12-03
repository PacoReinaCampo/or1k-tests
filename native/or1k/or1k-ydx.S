/* ORYDX32 tensor dispatch, independent agents, completion and retirement. */
#include "or1k-test.h"

	.text
	.global _start
_start:
	l.mfspr	r3, r0, 0xc001
	check32 r3, 1
	l.mfspr	r3, r0, 0xc002
	l.sfltui r3, 2
	OR1K_DELAYED_NOP(l.bf test_fail)

	load32 r4, invalid_job
	ly.launch r8, r4
	check32 r8, 0
	ly.wait r8, r8
	check32 r8, 3

	load32 r4, good_job
	load32 r6, 0xfeed
	ly.launch r8, r4
	l.sfeqi	r8, 0
	OR1K_DELAYED_NOP(l.bf test_fail)
	ly.poll	r3, r8
	check32 r3, 0
	ly.wait	r3, r8
	check32 r3, 1
	check32 r6, 0xfeed
	ly.poll	r8, r8
	check32 r8, 3

	load32 r4, data
	l.lwz	r3, 8(r4)
	check32 r3, 30
	l.lwz	r3, 20(r4)
	check32 r3, 70

	load32 r4, completion
	l.lwz	r3, 0(r4)
	check32 r3, 1
	l.lwz	r3, 4(r4)
	check32 r3, 0
	l.lwz	r3, 8(r4)
	check32 r3, 1
	l.lwz	r3, 12(r4)
	check32 r3, 0

	load32 r4, fault_job
	ly.launch r8, r4
	l.sfeqi	r8, 0
	OR1K_DELAYED_NOP(l.bf test_fail)
	ly.wait	r3, r8
	check32 r3, 2
	load32 r4, completion
	l.lwz	r3, 16(r4)
	check32 r3, 2
	l.lwz	r3, 20(r4)
	check32 r3, 0xe00
	/* Two agents contend for the same GPR-width atomic counter. */
	load32 r4, atomic_job
	ly.launch r8, r4
	l.sfeqi r8, 0
	OR1K_DELAYED_NOP(l.bf test_fail)
	ly.wait r3, r8
	check32 r3, 1
	load32 r4, counter
	l.lwz r3, 0(r4)
	check32 r3, 2
	load32 r4, good_job
	lw.launch r8, r4
	check32 r8, 0
	load32 r4, single_job
	lw.launch r8, r4
	l.sfeqi	r8, 0
	OR1K_DELAYED_NOP(l.bf test_fail)
	lw.poll	r3, r8
	check32 r3, 0
	ly.wait	r3, r8
	check32 r3, 3
	lw.wait	r3, r8
	check32 r3, 1
	lw.poll	r3, r8
	check32 r3, 3
	load32 r4, single_result
	l.lwz	r3, 0(r4)
	check32 r3, 0x80800070
	finish_test

agent_tensor:
	load32 r4, 0x80f17f8f
	load32 r5, 0x807f01f1
	ly.add.b r4, r4, r5
	load32 r5, 0x32107654
	ly.perm.n r4, r4, r5
	l.sw	0(r3), r4
	OR1K_DELAYED_NOP(l.jr r9)

	/* Agents see their argument in r3 and an independent r6. */
agent_add:
	l.lwz	r4, 0(r3)
	l.lwz	r5, 4(r3)
	l.add	r6, r6, r4
	l.add	r6, r6, r5
	l.sw	8(r3), r6
	OR1K_DELAYED_NOP(l.jr r9)
agent_fault:
	l.trap	0

agent_increment:
	l.lwa	r4, 0(r3)
	l.addi	r4, r4, 1
	l.swa	0(r3), r4
	OR1K_DELAYED_NOP(l.bnf agent_increment)
	OR1K_DELAYED_NOP(l.jr r9)

	.data
	.balign 4
good_job:
	.long	1, 1, buffer, 2, agents
invalid_job:
	.long	2, 0, 0, 0, 0
fault_job:
	.long	1, 0, 0, 1, fault_agent
atomic_job:
	.long	1, 0, 0, 2, atomic_agents
buffer:
	.long	data, 4, 2, shape
shape:
	.long	2, 12, 3, 4
agents:
	.long	agent_add, data, completion
	.long	agent_add, data + 12, completion + 8
fault_agent:
	.long	agent_fault, 0, completion + 16
atomic_agents:
	.long	agent_increment, counter, completion
	.long	agent_increment, counter, completion + 8
counter:
	.long	0
data:
	.long	10, 20, 0, 30, 40, 0
completion:
	.space	24
single_job:
	.long	1, 0, 0, 1, single_agent
single_agent:
	.long	agent_tensor, single_result, single_completion
single_result:
	.long	0
single_completion:
	.space	8
