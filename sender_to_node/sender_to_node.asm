;--------------------------------------------------------
; File Created by SDCC : free open source ISO C Compiler
; Version 4.5.0 #15242 (Linux)
;--------------------------------------------------------
	.module sender_to_node
	
;--------------------------------------------------------
; Public variables in this module
;--------------------------------------------------------
	.globl _PAIR_ADDR
	.globl _main
	.globl _Prepare_GPIO_Packet
	.globl _handle_packet
	.globl _SX1278_SendAndWait
	.globl _SX1278_Receive
	.globl _SX1278_Send
	.globl _SX1278_Init
	.globl _SX1278_Reset
	.globl _SX1278_Read
	.globl _SX1278_Write
	.globl _SPI_Transfer
	.globl _SPI_Init
	.globl _GPIO_Init
	.globl _blink
	.globl _delay
	.globl _last_data
;--------------------------------------------------------
; ram data
;--------------------------------------------------------
	.area DATA
;--------------------------------------------------------
; ram data
;--------------------------------------------------------
	.area INITIALIZED
_last_data::
	.ds 1
;--------------------------------------------------------
; Stack segment in internal ram
;--------------------------------------------------------
	.area SSEG
__start__stack:
	.ds	1

;--------------------------------------------------------
; absolute external ram data
;--------------------------------------------------------
	.area DABS (ABS)

; default segment ordering for linker
	.area HOME
	.area GSINIT
	.area GSFINAL
	.area CONST
	.area INITIALIZER
	.area CODE

;--------------------------------------------------------
; interrupt vector
;--------------------------------------------------------
	.area HOME
__interrupt_vect:
	int s_GSINIT ; reset
;--------------------------------------------------------
; global & static initialisations
;--------------------------------------------------------
	.area HOME
	.area GSINIT
	.area GSFINAL
	.area GSINIT
	call	___sdcc_external_startup
	tnz	a
	jreq	__sdcc_init_data
	jp	__sdcc_program_startup
__sdcc_init_data:
; stm8_genXINIT() start
	ldw x, #l_DATA
	jreq	00002$
00001$:
	clr (s_DATA - 1, x)
	decw x
	jrne	00001$
00002$:
	ldw	x, #l_INITIALIZER
	jreq	00004$
00003$:
	ld	a, (s_INITIALIZER - 1, x)
	ld	(s_INITIALIZED - 1, x), a
	decw	x
	jrne	00003$
00004$:
; stm8_genXINIT() end
	.area GSFINAL
	jp	__sdcc_program_startup
;--------------------------------------------------------
; Home
;--------------------------------------------------------
	.area HOME
	.area HOME
__sdcc_program_startup:
	jp	_main
;	return from main will return to caller
;--------------------------------------------------------
; code
;--------------------------------------------------------
	.area CODE
;	sender_to_node.c: 50: void delay(uint16_t t)
;	-----------------------------------------
;	 function delay
;	-----------------------------------------
_delay:
	pushw	x
;	sender_to_node.c: 53: for(i=0;i<t;i++)
	clrw	x
00107$:
	cpw	x, (0x01, sp)
	jrnc	00109$
;	sender_to_node.c: 54: for(j=0;j<120;j++);
	ldw	y, #0x0078
00105$:
	decw	y
	jrne	00105$
;	sender_to_node.c: 53: for(i=0;i<t;i++)
	incw	x
	jra	00107$
00109$:
;	sender_to_node.c: 55: }
	addw	sp, #2
	ret
;	sender_to_node.c: 57: void blink(uint8_t count)
;	-----------------------------------------
;	 function blink
;	-----------------------------------------
_blink:
	sub	sp, #2
	ld	(0x01, sp), a
;	sender_to_node.c: 59: for(uint8_t i = 0; i < count; i++)
	clr	(0x02, sp)
00103$:
	ld	a, (0x02, sp)
	cp	a, (0x01, sp)
	jrnc	00101$
;	sender_to_node.c: 61: GPIOA_ODR |= (1<<1) | (1<<2) | (1<<3);  // HIGH
	ld	a, 0x5000
	or	a, #0x0e
	ld	0x5000, a
;	sender_to_node.c: 62: delay(1500);
	ldw	x, #0x05dc
	call	_delay
;	sender_to_node.c: 64: GPIOA_ODR &= ~((1<<1) | (1<<2) | (1<<3)); // LOW
	ld	a, 0x5000
	and	a, #0xf1
	ld	0x5000, a
;	sender_to_node.c: 65: delay(1500);
	ldw	x, #0x05dc
	call	_delay
;	sender_to_node.c: 59: for(uint8_t i = 0; i < count; i++)
	inc	(0x02, sp)
	jra	00103$
00101$:
;	sender_to_node.c: 67: delay(2000);
	ldw	x, #0x07d0
	addw	sp, #2
;	sender_to_node.c: 68: }
	jp	_delay
;	sender_to_node.c: 72: void GPIO_Init(void)
;	-----------------------------------------
;	 function GPIO_Init
;	-----------------------------------------
_GPIO_Init:
;	sender_to_node.c: 75: GPIOA_DDR |= (1<<1) | (1<<2) | (1<<3);  // Output
	ld	a, 0x5002
	or	a, #0x0e
	ld	0x5002, a
;	sender_to_node.c: 76: GPIOA_CR1 |= (1<<1) | (1<<2) | (1<<3);  // Push-pull
	ld	a, 0x5003
	or	a, #0x0e
	ld	0x5003, a
;	sender_to_node.c: 77: GPIOA_ODR &= ~((1<<1) | (1<<2) | (1<<3)); // Init low
	ld	a, 0x5000
	and	a, #0xf1
	ld	0x5000, a
;	sender_to_node.c: 80: GPIOD_DDR &= ~((1<<1) | (1<<2) | (1<<3)); // INPUT
	ld	a, 0x5011
	and	a, #0xf1
	ld	0x5011, a
;	sender_to_node.c: 81: GPIOD_CR1 |=  ((1<<1) | (1<<2) | (1<<3)); // Pull-up
	ld	a, 0x5012
	or	a, #0x0e
	ld	0x5012, a
;	sender_to_node.c: 85: GPIOD_DDR |= (1<<4) | (1<<5) | (1<<6);   // OUTPUT
	ld	a, 0x5011
	or	a, #0x70
	ld	0x5011, a
;	sender_to_node.c: 86: GPIOD_CR1 |= (1<<4) | (1<<5) | (1<<6);   // Push-pull
	ld	a, 0x5012
	or	a, #0x70
	ld	0x5012, a
;	sender_to_node.c: 87: GPIOD_ODR &= ~((1<<4) | (1<<5) | (1<<6)); // LOW
	ld	a, 0x500f
	and	a, #0x8f
	ld	0x500f, a
;	sender_to_node.c: 90: GPIOB_DDR |= (1<<4) | (1<<5);   // OUTPUT
	ld	a, 0x5008
	or	a, #0x30
	ld	0x5008, a
;	sender_to_node.c: 91: GPIOB_CR1 |= (1<<4) | (1<<5);   // Push-pull
	ld	a, 0x5009
	or	a, #0x30
	ld	0x5009, a
;	sender_to_node.c: 92: GPIOB_ODR &= ~((1<<4) | (1<<5)); // LOW
	ld	a, 0x5006
	and	a, #0xcf
	ld	0x5006, a
;	sender_to_node.c: 96: GPIOC_DDR |= (1<<NSS_PIN);
	bset	0x500c, #4
;	sender_to_node.c: 97: GPIOC_CR1 |= (1<<NSS_PIN);
	bset	0x500d, #4
;	sender_to_node.c: 98: GPIOC_ODR |= (1<<NSS_PIN);
	bset	0x500a, #4
;	sender_to_node.c: 101: GPIOC_DDR |= (1<<5) | (1<<6);   // SCK + MOSI OUTPUT
	ld	a, 0x500c
	or	a, #0x60
	ld	0x500c, a
;	sender_to_node.c: 102: GPIOC_CR1 |= (1<<5) | (1<<6);
	ld	a, 0x500d
	or	a, #0x60
	ld	0x500d, a
;	sender_to_node.c: 103: GPIOC_DDR &= ~(1<<7);           // MISO INPUT
	bres	0x500c, #7
;	sender_to_node.c: 104: GPIOC_CR1 |= (1<<7);
	bset	0x500d, #7
;	sender_to_node.c: 107: GPIOC_DDR |= (1<<RESET_PIN);
	bset	0x500c, #3
;	sender_to_node.c: 108: GPIOC_CR1 |= (1<<RESET_PIN);
	bset	0x500d, #3
;	sender_to_node.c: 109: GPIOC_ODR |= (1<<RESET_PIN);
	bset	0x500a, #3
;	sender_to_node.c: 111: }
	ret
;	sender_to_node.c: 115: void SPI_Init(void)
;	-----------------------------------------
;	 function SPI_Init
;	-----------------------------------------
_SPI_Init:
;	sender_to_node.c: 117: SPI_CR1 = 0x74;  // Master, SPE enable, f/16
	mov	0x5200+0, #0x74
;	sender_to_node.c: 118: SPI_CR2 = 0x03;  // Software NSS
	mov	0x5201+0, #0x03
;	sender_to_node.c: 119: }
	ret
;	sender_to_node.c: 123: uint8_t SPI_Transfer(uint8_t data)
;	-----------------------------------------
;	 function SPI_Transfer
;	-----------------------------------------
_SPI_Transfer:
;	sender_to_node.c: 125: SPI_DR = data;
	ld	0x5204, a
;	sender_to_node.c: 126: while(!(SPI_SR & (1<<1)));  // Wait TXE
00101$:
	btjf	0x5203, #1, 00101$
;	sender_to_node.c: 127: while(!(SPI_SR & (1<<0)));  // Wait RXNE
00104$:
	btjf	0x5203, #0, 00104$
;	sender_to_node.c: 128: return SPI_DR;
	ld	a, 0x5204
;	sender_to_node.c: 129: }
	ret
;	sender_to_node.c: 133: void SX1278_Write(uint8_t addr, uint8_t data)
;	-----------------------------------------
;	 function SX1278_Write
;	-----------------------------------------
_SX1278_Write:
	ld	xl, a
;	sender_to_node.c: 135: GPIOC_ODR &= ~(1<<NSS_PIN);
	bres	0x500a, #4
;	sender_to_node.c: 136: SPI_Transfer(addr | 0x80); // write mode
	ld	a, xl
	or	a, #0x80
	call	_SPI_Transfer
;	sender_to_node.c: 137: SPI_Transfer(data);
	ld	a, (0x03, sp)
	call	_SPI_Transfer
;	sender_to_node.c: 138: GPIOC_ODR |= (1<<NSS_PIN);
	ld	a, 0x500a
	or	a, #0x10
	ld	0x500a, a
;	sender_to_node.c: 139: }
	popw	x
	pop	a
	jp	(x)
;	sender_to_node.c: 141: uint8_t SX1278_Read(uint8_t addr)
;	-----------------------------------------
;	 function SX1278_Read
;	-----------------------------------------
_SX1278_Read:
	ld	xl, a
;	sender_to_node.c: 144: GPIOC_ODR &= ~(1<<NSS_PIN);
	bres	0x500a, #4
;	sender_to_node.c: 145: SPI_Transfer(addr & 0x7F); // read mode
	ld	a, xl
	and	a, #0x7f
	call	_SPI_Transfer
;	sender_to_node.c: 146: val = SPI_Transfer(0x00);
	clr	a
	call	_SPI_Transfer
	ld	xl, a
;	sender_to_node.c: 147: GPIOC_ODR |= (1<<NSS_PIN);
	bset	0x500a, #4
;	sender_to_node.c: 148: return val;
	ld	a, xl
;	sender_to_node.c: 149: }
	ret
;	sender_to_node.c: 153: void SX1278_Reset(void)
;	-----------------------------------------
;	 function SX1278_Reset
;	-----------------------------------------
_SX1278_Reset:
;	sender_to_node.c: 155: GPIOC_ODR &= ~(1<<RESET_PIN);
	bres	0x500a, #3
;	sender_to_node.c: 156: delay(200);
	ldw	x, #0x00c8
	call	_delay
;	sender_to_node.c: 157: GPIOC_ODR |= (1<<RESET_PIN);
	bset	0x500a, #3
;	sender_to_node.c: 158: delay(200);
	ldw	x, #0x00c8
;	sender_to_node.c: 159: }
	jp	_delay
;	sender_to_node.c: 163: void SX1278_Init(void)
;	-----------------------------------------
;	 function SX1278_Init
;	-----------------------------------------
_SX1278_Init:
;	sender_to_node.c: 165: SX1278_Reset();
	call	_SX1278_Reset
;	sender_to_node.c: 167: SX1278_Write(0x01,0x80); // Sleep
	push	#0x80
	ld	a, #0x01
	call	_SX1278_Write
;	sender_to_node.c: 168: delay(50);
	ldw	x, #0x0032
	call	_delay
;	sender_to_node.c: 170: SX1278_Write(0x01,0x81); // Standby
	push	#0x81
	ld	a, #0x01
	call	_SX1278_Write
;	sender_to_node.c: 171: delay(50);
	ldw	x, #0x0032
	call	_delay
;	sender_to_node.c: 175: SX1278_Write(0x06,0x6C);
	push	#0x6c
	ld	a, #0x06
	call	_SX1278_Write
;	sender_to_node.c: 176: SX1278_Write(0x07,0x80);
	push	#0x80
	ld	a, #0x07
	call	_SX1278_Write
;	sender_to_node.c: 177: SX1278_Write(0x08,0x00);
	push	#0x00
	ld	a, #0x08
	call	_SX1278_Write
;	sender_to_node.c: 180: SX1278_Write(0x09, 0x8F);
	push	#0x8f
	ld	a, #0x09
	call	_SX1278_Write
;	sender_to_node.c: 181: SX1278_Write(0x4D, 0x87);  // enables +20 dBm
	push	#0x87
	ld	a, #0x4d
	call	_SX1278_Write
;	sender_to_node.c: 184: SX1278_Write(0x0E,0x00);
	push	#0x00
	ld	a, #0x0e
	call	_SX1278_Write
;	sender_to_node.c: 185: SX1278_Write(0x0F,0x00);
	push	#0x00
	ld	a, #0x0f
	call	_SX1278_Write
;	sender_to_node.c: 188: SX1278_Write(0x1D,0x72);
	push	#0x72
	ld	a, #0x1d
	call	_SX1278_Write
;	sender_to_node.c: 189: SX1278_Write(0x1E,0x74);
	push	#0x74
	ld	a, #0x1e
	call	_SX1278_Write
;	sender_to_node.c: 192: SX1278_Write(0x20,0x00);
	push	#0x00
	ld	a, #0x20
	call	_SX1278_Write
;	sender_to_node.c: 193: SX1278_Write(0x21,0x08);
	push	#0x08
	ld	a, #0x21
	call	_SX1278_Write
;	sender_to_node.c: 196: SX1278_Write(0x22,64);
	push	#0x40
	ld	a, #0x22
	call	_SX1278_Write
;	sender_to_node.c: 199: SX1278_Write(0x1E, 0x74 | 0x04);
	push	#0x74
	ld	a, #0x1e
	call	_SX1278_Write
;	sender_to_node.c: 200: }
	ret
;	sender_to_node.c: 204: void SX1278_Send(uint8_t *data, uint8_t len)
;	-----------------------------------------
;	 function SX1278_Send
;	-----------------------------------------
_SX1278_Send:
	sub	sp, #4
	ldw	(0x02, sp), x
	ld	(0x01, sp), a
;	sender_to_node.c: 208: SX1278_Write(0x01,0x81); // Standby
	push	#0x81
	ld	a, #0x01
	call	_SX1278_Write
;	sender_to_node.c: 209: SX1278_Write(0x0D,0x00); // FIFO addr
	push	#0x00
	ld	a, #0x0d
	call	_SX1278_Write
;	sender_to_node.c: 211: for(uint8_t i=0;i<len;i++)
	clr	(0x04, sp)
00108$:
	ld	a, (0x04, sp)
	cp	a, (0x01, sp)
	jrnc	00101$
;	sender_to_node.c: 212: SX1278_Write(0x00,data[i]);
	clrw	x
	ld	a, (0x04, sp)
	ld	xl, a
	addw	x, (0x02, sp)
	ld	a, (x)
	push	a
	clr	a
	call	_SX1278_Write
;	sender_to_node.c: 211: for(uint8_t i=0;i<len;i++)
	inc	(0x04, sp)
	jra	00108$
00101$:
;	sender_to_node.c: 214: SX1278_Write(0x22,len);   // Payload length
	ld	a, (0x01, sp)
	push	a
	ld	a, #0x22
	call	_SX1278_Write
;	sender_to_node.c: 215: SX1278_Write(0x01,0x83);  // TX mode
	push	#0x83
	ld	a, #0x01
	call	_SX1278_Write
;	sender_to_node.c: 218: while(!(SX1278_Read(0x12) & 0x08))
	clrw	x
00104$:
	pushw	x
	ld	a, #0x12
	call	_SX1278_Read
	popw	x
	bcp	a, #0x08
	jrne	00106$
;	sender_to_node.c: 220: delay(1);
	pushw	x
	clrw	x
	incw	x
	call	_delay
	popw	x
;	sender_to_node.c: 221: if(timeout++ > 3000) break;
	ldw	y, x
	incw	x
	cpw	y, #0x0bb8
	jrule	00104$
00106$:
;	sender_to_node.c: 224: SX1278_Write(0x12,0x08); // clear flag
	push	#0x08
	ld	a, #0x12
	call	_SX1278_Write
;	sender_to_node.c: 225: }
	addw	sp, #4
	ret
;	sender_to_node.c: 229: uint8_t SX1278_Receive(uint8_t *buf)
;	-----------------------------------------
;	 function SX1278_Receive
;	-----------------------------------------
_SX1278_Receive:
	sub	sp, #4
	ldw	(0x02, sp), x
;	sender_to_node.c: 232: uint8_t irq = SX1278_Read(0x12);
	ld	a, #0x12
	call	_SX1278_Read
;	sender_to_node.c: 235: if (!(irq & 0x40)) {      // RX_DONE flag not set
	bcp	a, #0x40
	jrne	00102$
;	sender_to_node.c: 236: SX1278_Write(0x12, 0xFF); // Clear any stale flags
	push	#0xff
	ld	a, #0x12
	call	_SX1278_Write
;	sender_to_node.c: 237: SX1278_Write(0x0D, 0x00); // Reset FIFO pointer
	push	#0x00
	ld	a, #0x0d
	call	_SX1278_Write
;	sender_to_node.c: 238: return 0;               // No new packet
	clr	a
	jra	00107$
00102$:
;	sender_to_node.c: 242: uint8_t len = SX1278_Read(0x13);
	ld	a, #0x13
	call	_SX1278_Read
	ld	(0x01, sp), a
;	sender_to_node.c: 245: uint8_t addr = SX1278_Read(0x10);
	ld	a, #0x10
	call	_SX1278_Read
;	sender_to_node.c: 246: SX1278_Write(0x0D, addr);
	push	a
	ld	a, #0x0d
	call	_SX1278_Write
;	sender_to_node.c: 249: for (uint8_t i = 0; i < len; i++) {
	clr	(0x04, sp)
00105$:
	ld	a, (0x04, sp)
	cp	a, (0x01, sp)
	jrnc	00103$
;	sender_to_node.c: 250: buf[i] = SX1278_Read(0x00);
	clrw	x
	ld	a, (0x04, sp)
	ld	xl, a
	addw	x, (0x02, sp)
	pushw	x
	clr	a
	call	_SX1278_Read
	popw	x
	ld	(x), a
;	sender_to_node.c: 249: for (uint8_t i = 0; i < len; i++) {
	inc	(0x04, sp)
	jra	00105$
00103$:
;	sender_to_node.c: 254: SX1278_Write(0x12, 0xFF);
	push	#0xff
	ld	a, #0x12
	call	_SX1278_Write
;	sender_to_node.c: 255: SX1278_Write(0x0D, 0x00);
	push	#0x00
	ld	a, #0x0d
	call	_SX1278_Write
;	sender_to_node.c: 257: return len; // Return number of bytes received
	ld	a, (0x01, sp)
00107$:
;	sender_to_node.c: 258: }
	addw	sp, #4
	ret
;	sender_to_node.c: 262: void SX1278_SendAndWait(uint8_t *data, uint8_t len)
;	-----------------------------------------
;	 function SX1278_SendAndWait
;	-----------------------------------------
_SX1278_SendAndWait:
	sub	sp, #4
	ldw	(0x02, sp), x
	ld	(0x01, sp), a
;	sender_to_node.c: 265: SX1278_Write(0x01, 0x81);  
	push	#0x81
	ld	a, #0x01
	call	_SX1278_Write
;	sender_to_node.c: 266: SX1278_Write(0x0D, 0x00);  // FIFO addr
	push	#0x00
	ld	a, #0x0d
	call	_SX1278_Write
;	sender_to_node.c: 269: for(uint8_t i = 0; i < len; i++)
	clr	(0x04, sp)
00108$:
	ld	a, (0x04, sp)
	cp	a, (0x01, sp)
	jrnc	00101$
;	sender_to_node.c: 270: SX1278_Write(0x00, data[i]);
	clrw	x
	ld	a, (0x04, sp)
	ld	xl, a
	addw	x, (0x02, sp)
	ld	a, (x)
	push	a
	clr	a
	call	_SX1278_Write
;	sender_to_node.c: 269: for(uint8_t i = 0; i < len; i++)
	inc	(0x04, sp)
	jra	00108$
00101$:
;	sender_to_node.c: 272: SX1278_Write(0x22, len);   // Payload length
	ld	a, (0x01, sp)
	push	a
	ld	a, #0x22
	call	_SX1278_Write
;	sender_to_node.c: 273: SX1278_Write(0x01, 0x83);  // TX mode
	push	#0x83
	ld	a, #0x01
	call	_SX1278_Write
;	sender_to_node.c: 277: while(!(SX1278_Read(0x12) & 0x08))  // TX_DONE flag
	clrw	x
00104$:
	pushw	x
	ld	a, #0x12
	call	_SX1278_Read
	popw	x
	bcp	a, #0x08
	jrne	00106$
;	sender_to_node.c: 279: delay(1);
	pushw	x
	clrw	x
	incw	x
	call	_delay
	popw	x
;	sender_to_node.c: 280: if(timeout++ > 3000) break;     // timeout ~3s
	ldw	y, x
	incw	x
	cpw	y, #0x0bb8
	jrule	00104$
00106$:
;	sender_to_node.c: 283: SX1278_Write(0x12, 0x08); // clear TX_DONE flag
	push	#0x08
	ld	a, #0x12
	call	_SX1278_Write
;	sender_to_node.c: 284: }
	addw	sp, #4
	ret
;	sender_to_node.c: 288: void handle_packet(uint8_t *data, uint8_t len)
;	-----------------------------------------
;	 function handle_packet
;	-----------------------------------------
_handle_packet:
;	sender_to_node.c: 290: if(len < 1) return;
	cp	a, #0x01
	jrnc	00102$
	ret
00102$:
;	sender_to_node.c: 292: if (data[0] == last_data) return;
	ld	a, (x)
	cp	a, _last_data+0
	jrne	00104$
	ret
	jra	00104$
	ret
00104$:
;	sender_to_node.c: 294: last_data = data[0];
	ld	_last_data+0, a
;	sender_to_node.c: 296: uint8_t in = data[0];
	ld	a, (x)
	ld	xl, a
;	sender_to_node.c: 299: GPIOD_ODR &= ~(1<<4);   // LOW
	ld	a, 0x500f
;	sender_to_node.c: 298: if(in & (1<<4))
	push	a
	ld	a, xl
	bcp	a, #0x10
	pop	a
	jreq	00106$
;	sender_to_node.c: 299: GPIOD_ODR &= ~(1<<4);   // LOW
	and	a, #0xef
	ld	0x500f, a
	jra	00107$
00106$:
;	sender_to_node.c: 301: GPIOD_ODR |= (1<<4);    // HIGH
	or	a, #0x10
	ld	0x500f, a
00107$:
;	sender_to_node.c: 299: GPIOD_ODR &= ~(1<<4);   // LOW
	ld	a, 0x500f
;	sender_to_node.c: 303: if(in & (1<<5))
	push	a
	ld	a, xl
	bcp	a, #0x20
	pop	a
	jreq	00109$
;	sender_to_node.c: 304: GPIOD_ODR &= ~(1<<5);
	and	a, #0xdf
	ld	0x500f, a
	jra	00110$
00109$:
;	sender_to_node.c: 306: GPIOD_ODR |= (1<<5);
	or	a, #0x20
	ld	0x500f, a
00110$:
;	sender_to_node.c: 299: GPIOD_ODR &= ~(1<<4);   // LOW
	ld	a, 0x500f
;	sender_to_node.c: 308: if(in & (1<<6))
	push	a
	ld	a, xl
	bcp	a, #0x40
	pop	a
	jreq	00112$
;	sender_to_node.c: 309: GPIOD_ODR &= ~(1<<6);
	and	a, #0xbf
	ld	0x500f, a
	ret
00112$:
;	sender_to_node.c: 311: GPIOD_ODR |= (1<<6);
	or	a, #0x40
	ld	0x500f, a
;	sender_to_node.c: 313: }
	ret
;	sender_to_node.c: 317: void Prepare_GPIO_Packet(uint8_t *dest_addr, uint8_t *buf)
;	-----------------------------------------
;	 function Prepare_GPIO_Packet
;	-----------------------------------------
_Prepare_GPIO_Packet:
	sub	sp, #4
	ldw	(0x02, sp), x
;	sender_to_node.c: 322: buf[0] = 0xAA;
	ldw	x, (0x07, sp)
	ld	a, #0xaa
	ld	(x), a
;	sender_to_node.c: 325: for(i = 1; i < 7; i++)
	ld	a, #0x01
	ld	(0x04, sp), a
00103$:
;	sender_to_node.c: 326: buf[i] = dest_addr[i-1];
	clrw	x
	ld	a, (0x04, sp)
	ld	xl, a
	addw	x, (0x07, sp)
	ld	a, (0x04, sp)
	dec	a
	clrw	y
	ld	yl, a
	addw	y, (0x02, sp)
	ld	a, (y)
	ld	(x), a
;	sender_to_node.c: 325: for(i = 1; i < 7; i++)
	inc	(0x04, sp)
	ld	a, (0x04, sp)
	cp	a, #0x07
	jrc	00103$
;	sender_to_node.c: 329: buf[7] = 0x00;
	ldw	x, (0x07, sp)
	clr	(0x0007, x)
;	sender_to_node.c: 332: buf[8] = GPIOD_IDR & ((1<<1) | (1<<2) | (1<<3));
	ldw	x, (0x07, sp)
	addw	x, #0x0008
	ld	a, 0x5010
	and	a, #0x0e
	ld	(x), a
;	sender_to_node.c: 334: buf[9] = 0;
	ldw	x, (0x07, sp)
	addw	x, #0x0009
	clr	(x)
;	sender_to_node.c: 335: for(int i = 0; i < 9; i++)
	clr	(0x04, sp)
00106$:
	ld	a, (0x04, sp)
	cp	a, #0x09
	jrnc	00108$
;	sender_to_node.c: 336: buf[9] ^= buf[i];
	ld	a, (x)
	ld	(0x01, sp), a
	clrw	y
	ld	a, (0x04, sp)
	ld	yl, a
	addw	y, (0x07, sp)
	ld	a, (y)
	xor	a, (0x01, sp)
	ld	(x), a
;	sender_to_node.c: 335: for(int i = 0; i < 9; i++)
	inc	(0x04, sp)
	jra	00106$
00108$:
;	sender_to_node.c: 338: }
	ldw	x, (5, sp)
	addw	sp, #8
	jp	(x)
;	sender_to_node.c: 343: void main(void)
;	-----------------------------------------
;	 function main
;	-----------------------------------------
_main:
	sub	sp, #83
;	sender_to_node.c: 347: uint8_t prev_packet = 0;
	clr	(0x4d, sp)
;	sender_to_node.c: 350: GPIO_Init();
	call	_GPIO_Init
;	sender_to_node.c: 351: SPI_Init();
	call	_SPI_Init
;	sender_to_node.c: 352: SX1278_Init();
	call	_SX1278_Init
;	sender_to_node.c: 354: blink(1);
	ld	a, #0x01
	call	_blink
;	sender_to_node.c: 355: delay(2000);
	ldw	x, #0x07d0
	call	_delay
;	sender_to_node.c: 357: while(1)
00120$:
;	sender_to_node.c: 360: Prepare_GPIO_Packet((uint8_t*)PAIR_ADDR, packet);
	ldw	x, sp
	addw	x, #67
	pushw	x
	ldw	x, #(_PAIR_ADDR+0)
	call	_Prepare_GPIO_Packet
;	sender_to_node.c: 363: if(packet[8] != prev_packet)
	ld	a, (0x4b, sp)
	cp	a, (0x4d, sp)
	jreq	00120$
;	sender_to_node.c: 365: blink(2);
	ld	a, #0x02
	call	_blink
;	sender_to_node.c: 367: SX1278_SendAndWait(packet, 10);  // Send and wait TX_DONE
	ld	a, #0x0a
	ldw	x, sp
	addw	x, #67
	call	_SX1278_SendAndWait
;	sender_to_node.c: 370: SX1278_Write(0x01, 0x81);  // Standby
	push	#0x81
	ld	a, #0x01
	call	_SX1278_Write
;	sender_to_node.c: 371: SX1278_Write(0x12, 0xFF);  // Clear IRQ flags
	push	#0xff
	ld	a, #0x12
	call	_SX1278_Write
;	sender_to_node.c: 372: SX1278_Write(0x0D, 0x00);  // Reset FIFO
	push	#0x00
	ld	a, #0x0d
	call	_SX1278_Write
;	sender_to_node.c: 373: SX1278_Write(0x01, 0x85);  // RX_CONTINUOUS
	push	#0x85
	ld	a, #0x01
	call	_SX1278_Write
;	sender_to_node.c: 376: uint8_t len = 0;
	clr	(0x4e, sp)
;	sender_to_node.c: 378: while(len == 0 && wait++ < 500)  // ~500 ms wait
	clrw	x
	ldw	(0x51, sp), x
00114$:
	tnz	(0x4e, sp)
	jreq	00233$
	jp	00116$
00233$:
	ldw	x, (0x51, sp)
	ldw	y, (0x51, sp)
	incw	y
	ldw	(0x51, sp), y
	cpw	x, #0x01f4
	jrc	00234$
	jp	00116$
00234$:
;	sender_to_node.c: 380: delay(1);
	clrw	x
	incw	x
	call	_delay
;	sender_to_node.c: 381: len = SX1278_Receive(rx_buf);
	ldw	x, sp
	addw	x, #3
	call	_SX1278_Receive
;	sender_to_node.c: 383: if(len > 0)
	ld	(0x4e, sp), a
	jreq	00114$
;	sender_to_node.c: 386: if(rx_buf[0] != 0xAA) { len = 0; continue; }
	ld	a, (0x03, sp)
	cp	a, #0xaa
	jreq	00102$
	clr	(0x4e, sp)
	jra	00114$
00102$:
;	sender_to_node.c: 389: uint8_t checksum = 0;
	clr	(0x50, sp)
;	sender_to_node.c: 390: for(uint8_t i = 0; i < len-1; i++)
	clr	(0x53, sp)
00123$:
	clrw	x
	ld	a, (0x4e, sp)
	ld	xl, a
	decw	x
	ldw	(0x01, sp), x
	clrw	x
	ld	a, (0x53, sp)
	ld	xl, a
	cpw	x, (0x01, sp)
	jrsge	00103$
;	sender_to_node.c: 391: checksum ^= rx_buf[i];
	clrw	x
	ld	a, (0x53, sp)
	ld	xl, a
	pushw	x
	ldw	x, sp
	addw	x, #5
	addw	x, (1, sp)
	addw	sp, #2
	ld	a, (x)
	xor	a, (0x50, sp)
	ld	(0x50, sp), a
;	sender_to_node.c: 390: for(uint8_t i = 0; i < len-1; i++)
	inc	(0x53, sp)
	jra	00123$
00103$:
;	sender_to_node.c: 392: if(checksum != rx_buf[len-1]) { len = 0; continue; }
	ld	a, (0x4e, sp)
	dec	a
	ld	(0x02, sp), a
	rlc	a
	clr	a
	sbc	a, #0x00
	ld	(0x01, sp), a
	ldw	x, sp
	addw	x, #3
	addw	x, (0x01, sp)
	ld	a, (x)
	cp	a, (0x50, sp)
	jreq	00105$
	clr	(0x4e, sp)
	jra	00114$
00105$:
;	sender_to_node.c: 395: bool match = true;
;	sender_to_node.c: 396: for(uint8_t i = 1; i < 7; i++)
	ld	a, #0x01
	ld	(0x4f, sp), a
	ld	(0x53, sp), a
00126$:
	ld	a, (0x53, sp)
	cp	a, #0x07
	jrnc	00108$
;	sender_to_node.c: 398: if(rx_buf[i] != PAIR_ADDR[i-1])
	clrw	x
	ld	a, (0x53, sp)
	ld	xl, a
	pushw	x
	ldw	x, sp
	addw	x, #5
	addw	x, (1, sp)
	ld	a, xl
	addw	sp, #2
	ld	xl, a
	ld	a, (x)
	ld	(0x50, sp), a
	ld	a, (0x53, sp)
	dec	a
	clrw	x
	ld	xl, a
	ld	a, (_PAIR_ADDR+0, x)
	cp	a, (0x50, sp)
	jreq	00127$
;	sender_to_node.c: 400: match = false;
	clr	(0x4f, sp)
;	sender_to_node.c: 401: break;
	jra	00108$
00127$:
;	sender_to_node.c: 396: for(uint8_t i = 1; i < 7; i++)
	inc	(0x53, sp)
	jra	00126$
00108$:
;	sender_to_node.c: 405: if(!match) { len = 0; continue; }
	tnz	(0x4f, sp)
	jrne	00110$
	clr	(0x4e, sp)
	jp	00114$
00110$:
;	sender_to_node.c: 408: prev_packet = packet[8];
	ld	a, (0x4b, sp)
	ld	(0x4d, sp), a
;	sender_to_node.c: 409: handle_packet(rx_buf + 8, 1);
	ld	a, #0x01
	ldw	x, sp
	addw	x, #11
	call	_handle_packet
;	sender_to_node.c: 410: blink(7);
	ld	a, #0x07
	call	_blink
	jp	00114$
00116$:
;	sender_to_node.c: 415: SX1278_Write(0x01, 0x81);
	push	#0x81
	ld	a, #0x01
	call	_SX1278_Write
;	sender_to_node.c: 418: }
	jp	00120$
	.area CODE
	.area CONST
	.area CONST
_PAIR_ADDR:
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0x00	; 0
	.db #0xff	; 255
	.area CODE
	.area INITIALIZER
__xinit__last_data:
	.db #0xff	; 255
	.area CABS (ABS)
