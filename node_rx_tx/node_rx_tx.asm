;--------------------------------------------------------
; File Created by SDCC : free open source ISO C Compiler
; Version 4.5.0 #15242 (Linux)
;--------------------------------------------------------
	.module node_rx_tx
	
;--------------------------------------------------------
; Public variables in this module
;--------------------------------------------------------
	.globl _PAIR_ADDR
	.globl _main
	.globl _Prepare_GPIO_Packet
	.globl _handle_packet
	.globl _SX1278_SetRxMode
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
;	node_rx_tx.c: 51: void delay(uint16_t t)
;	-----------------------------------------
;	 function delay
;	-----------------------------------------
_delay:
	pushw	x
;	node_rx_tx.c: 54: for(i=0;i<t;i++)
	clrw	x
00107$:
	cpw	x, (0x01, sp)
	jrnc	00109$
;	node_rx_tx.c: 55: for(j=0;j<120;j++);
	ldw	y, #0x0078
00105$:
	decw	y
	jrne	00105$
;	node_rx_tx.c: 54: for(i=0;i<t;i++)
	incw	x
	jra	00107$
00109$:
;	node_rx_tx.c: 56: }
	addw	sp, #2
	ret
;	node_rx_tx.c: 58: void blink(uint8_t count)
;	-----------------------------------------
;	 function blink
;	-----------------------------------------
_blink:
	sub	sp, #2
	ld	(0x01, sp), a
;	node_rx_tx.c: 60: for(uint8_t i = 0; i < count; i++)
	clr	(0x02, sp)
00103$:
	ld	a, (0x02, sp)
	cp	a, (0x01, sp)
	jrnc	00101$
;	node_rx_tx.c: 62: GPIOA_ODR |= (1<<1) | (1<<2) | (1<<3);  // HIGH
	ld	a, 0x5000
	or	a, #0x0e
	ld	0x5000, a
;	node_rx_tx.c: 63: delay(1500);
	ldw	x, #0x05dc
	call	_delay
;	node_rx_tx.c: 65: GPIOA_ODR &= ~((1<<1) | (1<<2) | (1<<3)); // LOW
	ld	a, 0x5000
	and	a, #0xf1
	ld	0x5000, a
;	node_rx_tx.c: 66: delay(1500);
	ldw	x, #0x05dc
	call	_delay
;	node_rx_tx.c: 60: for(uint8_t i = 0; i < count; i++)
	inc	(0x02, sp)
	jra	00103$
00101$:
;	node_rx_tx.c: 68: delay(7000);
	ldw	x, #0x1b58
	addw	sp, #2
;	node_rx_tx.c: 69: }
	jp	_delay
;	node_rx_tx.c: 73: void GPIO_Init(void)
;	-----------------------------------------
;	 function GPIO_Init
;	-----------------------------------------
_GPIO_Init:
;	node_rx_tx.c: 76: GPIOA_DDR |= (1<<1) | (1<<2) | (1<<3);  // Output
	ld	a, 0x5002
	or	a, #0x0e
	ld	0x5002, a
;	node_rx_tx.c: 77: GPIOA_CR1 |= (1<<1) | (1<<2) | (1<<3);  // Push-pull
	ld	a, 0x5003
	or	a, #0x0e
	ld	0x5003, a
;	node_rx_tx.c: 78: GPIOA_ODR &= ~((1<<1) | (1<<2) | (1<<3)); // Init low
	ld	a, 0x5000
	and	a, #0xf1
	ld	0x5000, a
;	node_rx_tx.c: 81: GPIOB_DDR &= ~((1<<4) | (1<<5));
	ld	a, 0x5008
	and	a, #0xcf
	ld	0x5008, a
;	node_rx_tx.c: 82: GPIOB_CR1 |= (1<<4) | (1<<5);
	ld	a, 0x5009
	or	a, #0x30
	ld	0x5009, a
;	node_rx_tx.c: 83: GPIOB_ODR |= (1<<4) | (1<<5);
	ld	a, 0x5006
	or	a, #0x30
	ld	0x5006, a
;	node_rx_tx.c: 86: GPIOD_DDR |= (1<<D1) | (1<<D2) | (1<<D3);
	ld	a, 0x5011
	or	a, #0x0e
	ld	0x5011, a
;	node_rx_tx.c: 87: GPIOD_ODR &= ~((1<<D1) | (1<<D2) | (1<<D3));
	ld	a, 0x500f
	and	a, #0xf1
	ld	0x500f, a
;	node_rx_tx.c: 88: GPIOD_CR1 |= (1<<D1) | (1<<D2) | (1<<D3);
	ld	a, 0x5012
	or	a, #0x0e
	ld	0x5012, a
;	node_rx_tx.c: 91: GPIOD_DDR &= ~((1<<4)|(1<<5)|(1<<6));
	ld	a, 0x5011
	and	a, #0x8f
	ld	0x5011, a
;	node_rx_tx.c: 92: GPIOD_CR1 |= ((1<<4)|(1<<5)|(1<<6));
	ld	a, 0x5012
	or	a, #0x70
	ld	0x5012, a
;	node_rx_tx.c: 93: GPIOD_ODR |= ((1<<4)|(1<<5)|(1<<6));
	ld	a, 0x500f
	or	a, #0x70
	ld	0x500f, a
;	node_rx_tx.c: 97: GPIOC_DDR |= (1<<NSS_PIN);
	bset	0x500c, #4
;	node_rx_tx.c: 98: GPIOC_CR1 |= (1<<NSS_PIN);
	bset	0x500d, #4
;	node_rx_tx.c: 99: GPIOC_ODR |= (1<<NSS_PIN);
	bset	0x500a, #4
;	node_rx_tx.c: 102: GPIOC_DDR |= (1<<5) | (1<<6);   // SCK + MOSI OUTPUT
	ld	a, 0x500c
	or	a, #0x60
	ld	0x500c, a
;	node_rx_tx.c: 103: GPIOC_CR1 |= (1<<5) | (1<<6);
	ld	a, 0x500d
	or	a, #0x60
	ld	0x500d, a
;	node_rx_tx.c: 104: GPIOC_DDR &= ~(1<<7);           // MISO INPUT
	bres	0x500c, #7
;	node_rx_tx.c: 105: GPIOC_CR1 |= (1<<7);
	bset	0x500d, #7
;	node_rx_tx.c: 108: GPIOC_DDR |= (1<<RESET_PIN);
	bset	0x500c, #3
;	node_rx_tx.c: 109: GPIOC_CR1 |= (1<<RESET_PIN);
	bset	0x500d, #3
;	node_rx_tx.c: 110: GPIOC_ODR |= (1<<RESET_PIN);
	bset	0x500a, #3
;	node_rx_tx.c: 112: }
	ret
;	node_rx_tx.c: 116: void SPI_Init(void)
;	-----------------------------------------
;	 function SPI_Init
;	-----------------------------------------
_SPI_Init:
;	node_rx_tx.c: 118: SPI_CR1 = 0x74;  // Master, SPE enable, f/16
	mov	0x5200+0, #0x74
;	node_rx_tx.c: 119: SPI_CR2 = 0x03;  // Software NSS
	mov	0x5201+0, #0x03
;	node_rx_tx.c: 120: }
	ret
;	node_rx_tx.c: 124: uint8_t SPI_Transfer(uint8_t data)
;	-----------------------------------------
;	 function SPI_Transfer
;	-----------------------------------------
_SPI_Transfer:
;	node_rx_tx.c: 126: SPI_DR = data;
	ld	0x5204, a
;	node_rx_tx.c: 127: while(!(SPI_SR & (1<<1)));  // Wait TXE
00101$:
	btjf	0x5203, #1, 00101$
;	node_rx_tx.c: 128: while(!(SPI_SR & (1<<0)));  // Wait RXNE
00104$:
	btjf	0x5203, #0, 00104$
;	node_rx_tx.c: 129: return SPI_DR;
	ld	a, 0x5204
;	node_rx_tx.c: 130: }
	ret
;	node_rx_tx.c: 134: void SX1278_Write(uint8_t addr, uint8_t data)
;	-----------------------------------------
;	 function SX1278_Write
;	-----------------------------------------
_SX1278_Write:
	ld	xl, a
;	node_rx_tx.c: 136: GPIOC_ODR &= ~(1<<NSS_PIN);
	bres	0x500a, #4
;	node_rx_tx.c: 137: SPI_Transfer(addr | 0x80); // write mode
	ld	a, xl
	or	a, #0x80
	call	_SPI_Transfer
;	node_rx_tx.c: 138: SPI_Transfer(data);
	ld	a, (0x03, sp)
	call	_SPI_Transfer
;	node_rx_tx.c: 139: GPIOC_ODR |= (1<<NSS_PIN);
	ld	a, 0x500a
	or	a, #0x10
	ld	0x500a, a
;	node_rx_tx.c: 140: }
	popw	x
	pop	a
	jp	(x)
;	node_rx_tx.c: 142: uint8_t SX1278_Read(uint8_t addr)
;	-----------------------------------------
;	 function SX1278_Read
;	-----------------------------------------
_SX1278_Read:
	ld	xl, a
;	node_rx_tx.c: 145: GPIOC_ODR &= ~(1<<NSS_PIN);
	bres	0x500a, #4
;	node_rx_tx.c: 146: SPI_Transfer(addr & 0x7F); // read mode
	ld	a, xl
	and	a, #0x7f
	call	_SPI_Transfer
;	node_rx_tx.c: 147: val = SPI_Transfer(0x00);
	clr	a
	call	_SPI_Transfer
	ld	xl, a
;	node_rx_tx.c: 148: GPIOC_ODR |= (1<<NSS_PIN);
	bset	0x500a, #4
;	node_rx_tx.c: 149: return val;
	ld	a, xl
;	node_rx_tx.c: 150: }
	ret
;	node_rx_tx.c: 154: void SX1278_Reset(void)
;	-----------------------------------------
;	 function SX1278_Reset
;	-----------------------------------------
_SX1278_Reset:
;	node_rx_tx.c: 156: GPIOC_ODR &= ~(1<<RESET_PIN);
	bres	0x500a, #3
;	node_rx_tx.c: 157: delay(200);
	ldw	x, #0x00c8
	call	_delay
;	node_rx_tx.c: 158: GPIOC_ODR |= (1<<RESET_PIN);
	bset	0x500a, #3
;	node_rx_tx.c: 159: delay(200);
	ldw	x, #0x00c8
;	node_rx_tx.c: 160: }
	jp	_delay
;	node_rx_tx.c: 164: void SX1278_Init(void)
;	-----------------------------------------
;	 function SX1278_Init
;	-----------------------------------------
_SX1278_Init:
;	node_rx_tx.c: 166: SX1278_Reset();                  // Hardware reset
	call	_SX1278_Reset
;	node_rx_tx.c: 169: SX1278_Write(0x01, 0x80);        // RegOpMode: Sleep
	push	#0x80
	ld	a, #0x01
	call	_SX1278_Write
;	node_rx_tx.c: 170: delay(50);
	ldw	x, #0x0032
	call	_delay
;	node_rx_tx.c: 173: SX1278_Write(0x01, 0x81);        // RegOpMode: Standby
	push	#0x81
	ld	a, #0x01
	call	_SX1278_Write
;	node_rx_tx.c: 174: delay(50);
	ldw	x, #0x0032
	call	_delay
;	node_rx_tx.c: 177: SX1278_Write(0x06, 0x6C);        // RegFrfMsb
	push	#0x6c
	ld	a, #0x06
	call	_SX1278_Write
;	node_rx_tx.c: 178: SX1278_Write(0x07, 0x80);        // RegFrfMid
	push	#0x80
	ld	a, #0x07
	call	_SX1278_Write
;	node_rx_tx.c: 179: SX1278_Write(0x08, 0x00);        // RegFrfLsb
	push	#0x00
	ld	a, #0x08
	call	_SX1278_Write
;	node_rx_tx.c: 182: SX1278_Write(0x09, 0x80);        // PA output +14 dBm (PA_BOOST)
	push	#0x80
	ld	a, #0x09
	call	_SX1278_Write
;	node_rx_tx.c: 186: SX1278_Write(0x0E, 0x00);        // RegFifoTxBaseAddr
	push	#0x00
	ld	a, #0x0e
	call	_SX1278_Write
;	node_rx_tx.c: 187: SX1278_Write(0x0F, 0x00);        // RegFifoRxBaseAddr
	push	#0x00
	ld	a, #0x0f
	call	_SX1278_Write
;	node_rx_tx.c: 190: SX1278_Write(0x1D, 0x72);        // RegModemConfig1
	push	#0x72
	ld	a, #0x1d
	call	_SX1278_Write
;	node_rx_tx.c: 191: SX1278_Write(0x1E, 0x74);        // RegModemConfig2
	push	#0x74
	ld	a, #0x1e
	call	_SX1278_Write
;	node_rx_tx.c: 194: SX1278_Write(0x20, 0x00);        // RegPreambleMsb
	push	#0x00
	ld	a, #0x20
	call	_SX1278_Write
;	node_rx_tx.c: 195: SX1278_Write(0x21, 0x08);        // RegPreambleLsb
	push	#0x08
	ld	a, #0x21
	call	_SX1278_Write
;	node_rx_tx.c: 198: SX1278_Write(0x22, 64);          // RegPayloadLength
	push	#0x40
	ld	a, #0x22
	call	_SX1278_Write
;	node_rx_tx.c: 201: SX1278_Write(0x1E, 0x74 | 0x04); // RegModemConfig2, enable CRC
	push	#0x74
	ld	a, #0x1e
	call	_SX1278_Write
;	node_rx_tx.c: 204: SX1278_Write(0x01, 0x85);        // RegOpMode: RxContinuous
	push	#0x85
	ld	a, #0x01
	call	_SX1278_Write
;	node_rx_tx.c: 205: }
	ret
;	node_rx_tx.c: 209: void SX1278_Send(uint8_t *data, uint8_t len)
;	-----------------------------------------
;	 function SX1278_Send
;	-----------------------------------------
_SX1278_Send:
	sub	sp, #4
	ldw	(0x02, sp), x
	ld	(0x01, sp), a
;	node_rx_tx.c: 213: SX1278_Write(0x01,0x81); // Standby
	push	#0x81
	ld	a, #0x01
	call	_SX1278_Write
;	node_rx_tx.c: 214: SX1278_Write(0x0D,0x00); // FIFO addr
	push	#0x00
	ld	a, #0x0d
	call	_SX1278_Write
;	node_rx_tx.c: 216: for(uint8_t i=0;i<len;i++){
	clr	(0x04, sp)
00108$:
	ld	a, (0x04, sp)
	cp	a, (0x01, sp)
	jrnc	00101$
;	node_rx_tx.c: 217: SX1278_Write(0x00,data[i]);
	clrw	x
	ld	a, (0x04, sp)
	ld	xl, a
	addw	x, (0x02, sp)
	ld	a, (x)
	push	a
	clr	a
	call	_SX1278_Write
;	node_rx_tx.c: 216: for(uint8_t i=0;i<len;i++){
	inc	(0x04, sp)
	jra	00108$
00101$:
;	node_rx_tx.c: 220: SX1278_Write(0x22,len);   // Payload length
	ld	a, (0x01, sp)
	push	a
	ld	a, #0x22
	call	_SX1278_Write
;	node_rx_tx.c: 221: SX1278_Write(0x01,0x83);  // TX mode
	push	#0x83
	ld	a, #0x01
	call	_SX1278_Write
;	node_rx_tx.c: 224: while(!(SX1278_Read(0x12) & 0x08))
	clrw	x
00104$:
	pushw	x
	ld	a, #0x12
	call	_SX1278_Read
	popw	x
	bcp	a, #0x08
	jrne	00106$
;	node_rx_tx.c: 226: delay(1);
	pushw	x
	clrw	x
	incw	x
	call	_delay
	popw	x
;	node_rx_tx.c: 227: if(timeout++ > 3000) break;
	ldw	y, x
	incw	x
	cpw	y, #0x0bb8
	jrule	00104$
00106$:
;	node_rx_tx.c: 230: SX1278_Write(0x12,0x08); // clear flag
	push	#0x08
	ld	a, #0x12
	call	_SX1278_Write
;	node_rx_tx.c: 231: }
	addw	sp, #4
	ret
;	node_rx_tx.c: 235: uint8_t SX1278_Receive(uint8_t *buf)
;	-----------------------------------------
;	 function SX1278_Receive
;	-----------------------------------------
_SX1278_Receive:
	sub	sp, #4
	ldw	(0x02, sp), x
;	node_rx_tx.c: 237: uint8_t irq = SX1278_Read(0x12);
	ld	a, #0x12
	call	_SX1278_Read
;	node_rx_tx.c: 240: if(!(irq & 0x40)) {
	bcp	a, #0x40
	jrne	00102$
;	node_rx_tx.c: 241: SX1278_Write(0x12, 0xFF); // clear any pending flags
	push	#0xff
	ld	a, #0x12
	call	_SX1278_Write
;	node_rx_tx.c: 242: return 0;
	clr	a
	jra	00109$
00102$:
;	node_rx_tx.c: 246: if(irq & 0x20) {
	bcp	a, #0x20
	jreq	00104$
;	node_rx_tx.c: 247: SX1278_Write(0x12, 0xFF);
	push	#0xff
	ld	a, #0x12
	call	_SX1278_Write
;	node_rx_tx.c: 248: SX1278_Write(0x0D, 0x00);
	push	#0x00
	ld	a, #0x0d
	call	_SX1278_Write
;	node_rx_tx.c: 249: return 0;
	clr	a
	jra	00109$
00104$:
;	node_rx_tx.c: 252: uint8_t len = SX1278_Read(0x13);
	ld	a, #0x13
	call	_SX1278_Read
	ld	(0x01, sp), a
;	node_rx_tx.c: 254: uint8_t addr = SX1278_Read(0x10);
	ld	a, #0x10
	call	_SX1278_Read
;	node_rx_tx.c: 255: SX1278_Write(0x0D, addr);
	push	a
	ld	a, #0x0d
	call	_SX1278_Write
;	node_rx_tx.c: 257: for(uint8_t i = 0; i < len; i++){
	clr	(0x04, sp)
00107$:
	ld	a, (0x04, sp)
	cp	a, (0x01, sp)
	jrnc	00105$
;	node_rx_tx.c: 258: buf[i] = SX1278_Read(0x00);
	clrw	x
	ld	a, (0x04, sp)
	ld	xl, a
	addw	x, (0x02, sp)
	pushw	x
	clr	a
	call	_SX1278_Read
	popw	x
	ld	(x), a
;	node_rx_tx.c: 257: for(uint8_t i = 0; i < len; i++){
	inc	(0x04, sp)
	jra	00107$
00105$:
;	node_rx_tx.c: 262: SX1278_Write(0x12, 0xFF);  // clear IRQ flags
	push	#0xff
	ld	a, #0x12
	call	_SX1278_Write
;	node_rx_tx.c: 263: SX1278_Write(0x0D, 0x00);  // reset FIFO
	push	#0x00
	ld	a, #0x0d
	call	_SX1278_Write
;	node_rx_tx.c: 265: return len;
	ld	a, (0x01, sp)
00109$:
;	node_rx_tx.c: 266: }
	addw	sp, #4
	ret
;	node_rx_tx.c: 270: void SX1278_SetRxMode(void)
;	-----------------------------------------
;	 function SX1278_SetRxMode
;	-----------------------------------------
_SX1278_SetRxMode:
;	node_rx_tx.c: 272: SX1278_Write(0x01, 0x85); // LoRa + RX Continuous
	push	#0x85
	ld	a, #0x01
	call	_SX1278_Write
;	node_rx_tx.c: 273: }
	ret
;	node_rx_tx.c: 277: void handle_packet(uint8_t *data, uint8_t len)
;	-----------------------------------------
;	 function handle_packet
;	-----------------------------------------
_handle_packet:
;	node_rx_tx.c: 279: if(len < 1) return;
	cp	a, #0x01
	jrnc	00102$
	ret
00102$:
;	node_rx_tx.c: 281: uint8_t val = data[0];
	ld	a, (x)
;	node_rx_tx.c: 284: last_data = val;
	ld	xl, a
	ld	_last_data+0, a
;	node_rx_tx.c: 287: GPIOD_ODR |= (1<<1);
	ld	a, 0x500f
;	node_rx_tx.c: 286: if(val & (1<<1))
	push	a
	ld	a, xl
	bcp	a, #0x02
	pop	a
	jreq	00104$
;	node_rx_tx.c: 287: GPIOD_ODR |= (1<<1);
	or	a, #0x02
	ld	0x500f, a
	jra	00105$
00104$:
;	node_rx_tx.c: 289: GPIOD_ODR &= ~(1<<1);
	and	a, #0xfd
	ld	0x500f, a
00105$:
;	node_rx_tx.c: 287: GPIOD_ODR |= (1<<1);
	ld	a, 0x500f
;	node_rx_tx.c: 291: if(val & (1<<2))
	push	a
	ld	a, xl
	bcp	a, #0x04
	pop	a
	jreq	00107$
;	node_rx_tx.c: 292: GPIOD_ODR |= (1<<2);
	or	a, #0x04
	ld	0x500f, a
	jra	00108$
00107$:
;	node_rx_tx.c: 294: GPIOD_ODR &= ~(1<<2);
	and	a, #0xfb
	ld	0x500f, a
00108$:
;	node_rx_tx.c: 287: GPIOD_ODR |= (1<<1);
	ld	a, 0x500f
;	node_rx_tx.c: 296: if(val & (1<<3))
	push	a
	ld	a, xl
	bcp	a, #0x08
	pop	a
	jreq	00110$
;	node_rx_tx.c: 297: GPIOD_ODR |= (1<<3);
	or	a, #0x08
	ld	0x500f, a
	ret
00110$:
;	node_rx_tx.c: 299: GPIOD_ODR &= ~(1<<3);
	and	a, #0xf7
	ld	0x500f, a
;	node_rx_tx.c: 300: }
	ret
;	node_rx_tx.c: 304: void Prepare_GPIO_Packet(uint8_t *dest_addr, uint8_t *buf)
;	-----------------------------------------
;	 function Prepare_GPIO_Packet
;	-----------------------------------------
_Prepare_GPIO_Packet:
	sub	sp, #4
	ldw	(0x02, sp), x
;	node_rx_tx.c: 309: buf[0] = 0xAA;
	ldw	x, (0x07, sp)
	ld	a, #0xaa
	ld	(x), a
;	node_rx_tx.c: 312: for(i = 1; i < 7; i++){
	ld	a, #0x01
	ld	(0x04, sp), a
00103$:
;	node_rx_tx.c: 313: buf[i] = dest_addr[i-1];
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
;	node_rx_tx.c: 312: for(i = 1; i < 7; i++){
	inc	(0x04, sp)
	ld	a, (0x04, sp)
	cp	a, #0x07
	jrc	00103$
;	node_rx_tx.c: 317: buf[7] = 0x00;
	ldw	x, (0x07, sp)
	clr	(0x0007, x)
;	node_rx_tx.c: 321: buf[8] = GPIOD_IDR & ((1<<4) | (1<<5) | (1<<6));
	ldw	x, (0x07, sp)
	addw	x, #0x0008
	ld	a, 0x5010
	and	a, #0x70
	ld	(x), a
;	node_rx_tx.c: 323: buf[9] = 0;
	ldw	x, (0x07, sp)
	addw	x, #0x0009
	clr	(x)
;	node_rx_tx.c: 324: for(int i = 0; i < 9; i++){
	clr	(0x04, sp)
00106$:
	ld	a, (0x04, sp)
	cp	a, #0x09
	jrnc	00108$
;	node_rx_tx.c: 325: buf[9] ^= buf[i];
	ld	a, (x)
	ld	(0x01, sp), a
	clrw	y
	ld	a, (0x04, sp)
	ld	yl, a
	addw	y, (0x07, sp)
	ld	a, (y)
	xor	a, (0x01, sp)
	ld	(x), a
;	node_rx_tx.c: 324: for(int i = 0; i < 9; i++){
	inc	(0x04, sp)
	jra	00106$
00108$:
;	node_rx_tx.c: 328: }
	ldw	x, (5, sp)
	addw	sp, #8
	jp	(x)
;	node_rx_tx.c: 331: void main(void)
;	-----------------------------------------
;	 function main
;	-----------------------------------------
_main:
	sub	sp, #80
;	node_rx_tx.c: 337: GPIO_Init();
	call	_GPIO_Init
;	node_rx_tx.c: 338: SPI_Init();
	call	_SPI_Init
;	node_rx_tx.c: 339: SX1278_Init();  // ends in continuous RX mode (0x85)
	call	_SX1278_Init
;	node_rx_tx.c: 341: blink(1);       // startup blink
	ld	a, #0x01
	call	_blink
;	node_rx_tx.c: 343: while(1)
00116$:
;	node_rx_tx.c: 346: len = SX1278_Receive(rx_buf);
	ldw	x, sp
	incw	x
	call	_SX1278_Receive
;	node_rx_tx.c: 348: if(len > 0)
	ld	(0x4b, sp), a
	jrne	00204$
	jp	00114$
00204$:
;	node_rx_tx.c: 351: if(rx_buf[0] != 0xAA)
	ld	a, (0x01, sp)
;	node_rx_tx.c: 355: bool match = true;
;	node_rx_tx.c: 356: for(uint8_t i = 1; i < 7; i++)
	sub	a, #0xaa
	jrne	00116$
	inc	a
	ld	(0x4c, sp), a
	ld	(0x50, sp), a
00119$:
	ld	a, (0x50, sp)
	cp	a, #0x07
	jrnc	00105$
;	node_rx_tx.c: 358: if(rx_buf[i] != PAIR_ADDR[i-1])
	clrw	x
	ld	a, (0x50, sp)
	ld	xl, a
	pushw	x
	ldw	x, sp
	addw	x, #3
	addw	x, (1, sp)
	ldw	(0x4f, sp), x
	addw	sp, #2
	ldw	x, (0x4d, sp)
	ld	a, (x)
	ld	(0x4f, sp), a
	ld	a, (0x50, sp)
	dec	a
	clrw	x
	ld	xl, a
	ld	a, (_PAIR_ADDR+0, x)
	cp	a, (0x4f, sp)
	jreq	00120$
;	node_rx_tx.c: 360: match = false;
	clr	(0x4c, sp)
;	node_rx_tx.c: 361: break;
	jra	00105$
00120$:
;	node_rx_tx.c: 356: for(uint8_t i = 1; i < 7; i++)
	inc	(0x50, sp)
	jra	00119$
00105$:
;	node_rx_tx.c: 364: if(!match)
	tnz	(0x4c, sp)
	jreq	00116$
;	node_rx_tx.c: 368: if(len < 2)
	ld	a, (0x4b, sp)
	cp	a, #0x02
	jrc	00116$
;	node_rx_tx.c: 371: uint8_t checksum = 0;
	clr	(0x4f, sp)
;	node_rx_tx.c: 372: for(uint8_t i = 0; i < len - 1; i++)
	clr	(0x50, sp)
00122$:
	ld	a, (0x4b, sp)
	dec	a
	ld	(0x4e, sp), a
	ld	a, (0x50, sp)
	cp	a, (0x4e, sp)
	jrnc	00110$
;	node_rx_tx.c: 373: checksum ^= rx_buf[i];
	clrw	x
	ld	a, (0x50, sp)
	ld	xl, a
	pushw	x
	ldw	x, sp
	addw	x, #3
	addw	x, (1, sp)
	addw	sp, #2
	ld	a, (x)
	xor	a, (0x4f, sp)
	ld	(0x4f, sp), a
;	node_rx_tx.c: 372: for(uint8_t i = 0; i < len - 1; i++)
	inc	(0x50, sp)
	jra	00122$
00110$:
;	node_rx_tx.c: 375: if(checksum != rx_buf[len-1])
	ld	a, (0x4b, sp)
	dec	a
	ld	(0x4e, sp), a
	rlc	a
	clr	a
	sbc	a, #0x00
	ld	(0x4d, sp), a
	ldw	x, sp
	incw	x
	addw	x, (0x4d, sp)
	ld	a, (x)
	cp	a, (0x4f, sp)
	jreq	00217$
	jp	00116$
00217$:
;	node_rx_tx.c: 379: blink(2);  // short blink to indicate RX
	ld	a, #0x02
	call	_blink
;	node_rx_tx.c: 382: handle_packet(rx_buf + 8, 1);
	ld	a, #0x01
	ldw	x, sp
	addw	x, #9
	call	_handle_packet
;	node_rx_tx.c: 385: Prepare_GPIO_Packet((uint8_t*)PAIR_ADDR, packet);
	ldw	x, sp
	addw	x, #65
	pushw	x
	pushw	x
	ldw	x, #(_PAIR_ADDR+0)
	call	_Prepare_GPIO_Packet
	popw	x
;	node_rx_tx.c: 386: SX1278_Send(packet, 10);
	ld	a, #0x0a
	call	_SX1278_Send
;	node_rx_tx.c: 388: SX1278_SetRxMode();
	call	_SX1278_SetRxMode
;	node_rx_tx.c: 389: blink(1);  // indicate response sent
	ld	a, #0x01
	call	_blink
00114$:
;	node_rx_tx.c: 393: delay(10);
	ldw	x, #0x000a
	call	_delay
;	node_rx_tx.c: 395: }
	jp	00116$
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
