.text
.globl _start
_start:
	la s0, frame_buffer
	addi s1, s0, 300
	la s2, colors
	la s3, colors_end

next_color:
	lw t0, 0(s2)
	mv t1, s0
fill_screen:
	sw t0, 0(t1)
	addi t1, t1, 4
	bne t1, s1, fill_screen

	li t2, 5000000
delay:
	addi t2, t2, -1
	bnez t2, delay

	addi s2, s2, 4
	bne s2, s3, next_color
	la s2, colors
	j next_color

.data
frame_buffer:
	.space 300
colors:
	.word 0x30303030 # red
	.word 0x0c0c0c0c # green
	.word 0x03030303 # blue
	.word 0x3f3f3f3f # white
colors_end:
