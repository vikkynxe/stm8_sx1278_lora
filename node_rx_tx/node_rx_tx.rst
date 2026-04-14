                                      1 ;--------------------------------------------------------
                                      2 ; File Created by SDCC : free open source ISO C Compiler
                                      3 ; Version 4.5.0 #15242 (Linux)
                                      4 ;--------------------------------------------------------
                                      5 	.module node_rx_tx
                                      6 	
                                      7 ;--------------------------------------------------------
                                      8 ; Public variables in this module
                                      9 ;--------------------------------------------------------
                                     10 	.globl _PAIR_ADDR
                                     11 	.globl _main
                                     12 	.globl _Prepare_GPIO_Packet
                                     13 	.globl _handle_packet
                                     14 	.globl _SX1278_SetRxMode
                                     15 	.globl _SX1278_Receive
                                     16 	.globl _SX1278_Send
                                     17 	.globl _SX1278_Init
                                     18 	.globl _SX1278_Reset
                                     19 	.globl _SX1278_Read
                                     20 	.globl _SX1278_Write
                                     21 	.globl _SPI_Transfer
                                     22 	.globl _SPI_Init
                                     23 	.globl _GPIO_Init
                                     24 	.globl _blink
                                     25 	.globl _delay
                                     26 	.globl _last_data
                                     27 ;--------------------------------------------------------
                                     28 ; ram data
                                     29 ;--------------------------------------------------------
                                     30 	.area DATA
                                     31 ;--------------------------------------------------------
                                     32 ; ram data
                                     33 ;--------------------------------------------------------
                                     34 	.area INITIALIZED
      000001                         35 _last_data::
      000001                         36 	.ds 1
                                     37 ;--------------------------------------------------------
                                     38 ; Stack segment in internal ram
                                     39 ;--------------------------------------------------------
                                     40 	.area SSEG
      000002                         41 __start__stack:
      000002                         42 	.ds	1
                                     43 
                                     44 ;--------------------------------------------------------
                                     45 ; absolute external ram data
                                     46 ;--------------------------------------------------------
                                     47 	.area DABS (ABS)
                                     48 
                                     49 ; default segment ordering for linker
                                     50 	.area HOME
                                     51 	.area GSINIT
                                     52 	.area GSFINAL
                                     53 	.area CONST
                                     54 	.area INITIALIZER
                                     55 	.area CODE
                                     56 
                                     57 ;--------------------------------------------------------
                                     58 ; interrupt vector
                                     59 ;--------------------------------------------------------
                                     60 	.area HOME
      008000                         61 __interrupt_vect:
      008000 82 00 80 07             62 	int s_GSINIT ; reset
                                     63 ;--------------------------------------------------------
                                     64 ; global & static initialisations
                                     65 ;--------------------------------------------------------
                                     66 	.area HOME
                                     67 	.area GSINIT
                                     68 	.area GSFINAL
                                     69 	.area GSINIT
      008007 CD 84 35         [ 4]   70 	call	___sdcc_external_startup
      00800A 4D               [ 1]   71 	tnz	a
      00800B 27 03            [ 1]   72 	jreq	__sdcc_init_data
      00800D CC 80 04         [ 2]   73 	jp	__sdcc_program_startup
      008010                         74 __sdcc_init_data:
                                     75 ; stm8_genXINIT() start
      008010 AE 00 00         [ 2]   76 	ldw x, #l_DATA
      008013 27 07            [ 1]   77 	jreq	00002$
      008015                         78 00001$:
      008015 72 4F 00 00      [ 1]   79 	clr (s_DATA - 1, x)
      008019 5A               [ 2]   80 	decw x
      00801A 26 F9            [ 1]   81 	jrne	00001$
      00801C                         82 00002$:
      00801C AE 00 01         [ 2]   83 	ldw	x, #l_INITIALIZER
      00801F 27 09            [ 1]   84 	jreq	00004$
      008021                         85 00003$:
      008021 D6 80 32         [ 1]   86 	ld	a, (s_INITIALIZER - 1, x)
      008024 D7 00 00         [ 1]   87 	ld	(s_INITIALIZED - 1, x), a
      008027 5A               [ 2]   88 	decw	x
      008028 26 F7            [ 1]   89 	jrne	00003$
      00802A                         90 00004$:
                                     91 ; stm8_genXINIT() end
                                     92 	.area GSFINAL
      00802A CC 80 04         [ 2]   93 	jp	__sdcc_program_startup
                                     94 ;--------------------------------------------------------
                                     95 ; Home
                                     96 ;--------------------------------------------------------
                                     97 	.area HOME
                                     98 	.area HOME
      008004                         99 __sdcc_program_startup:
      008004 CC 83 66         [ 2]  100 	jp	_main
                                    101 ;	return from main will return to caller
                                    102 ;--------------------------------------------------------
                                    103 ; code
                                    104 ;--------------------------------------------------------
                                    105 	.area CODE
                                    106 ;	node_rx_tx.c: 51: void delay(uint16_t t)
                                    107 ;	-----------------------------------------
                                    108 ;	 function delay
                                    109 ;	-----------------------------------------
      008034                        110 _delay:
      008034 89               [ 2]  111 	pushw	x
                                    112 ;	node_rx_tx.c: 54: for(i=0;i<t;i++)
      008035 5F               [ 1]  113 	clrw	x
      008036                        114 00107$:
      008036 13 01            [ 2]  115 	cpw	x, (0x01, sp)
      008038 24 0B            [ 1]  116 	jrnc	00109$
                                    117 ;	node_rx_tx.c: 55: for(j=0;j<120;j++);
      00803A 90 AE 00 78      [ 2]  118 	ldw	y, #0x0078
      00803E                        119 00105$:
      00803E 90 5A            [ 2]  120 	decw	y
      008040 26 FC            [ 1]  121 	jrne	00105$
                                    122 ;	node_rx_tx.c: 54: for(i=0;i<t;i++)
      008042 5C               [ 1]  123 	incw	x
      008043 20 F1            [ 2]  124 	jra	00107$
      008045                        125 00109$:
                                    126 ;	node_rx_tx.c: 56: }
      008045 5B 02            [ 2]  127 	addw	sp, #2
      008047 81               [ 4]  128 	ret
                                    129 ;	node_rx_tx.c: 58: void blink(uint8_t count)
                                    130 ;	-----------------------------------------
                                    131 ;	 function blink
                                    132 ;	-----------------------------------------
      008048                        133 _blink:
      008048 52 02            [ 2]  134 	sub	sp, #2
      00804A 6B 01            [ 1]  135 	ld	(0x01, sp), a
                                    136 ;	node_rx_tx.c: 60: for(uint8_t i = 0; i < count; i++)
      00804C 0F 02            [ 1]  137 	clr	(0x02, sp)
      00804E                        138 00103$:
      00804E 7B 02            [ 1]  139 	ld	a, (0x02, sp)
      008050 11 01            [ 1]  140 	cp	a, (0x01, sp)
      008052 24 20            [ 1]  141 	jrnc	00101$
                                    142 ;	node_rx_tx.c: 62: GPIOA_ODR |= (1<<1) | (1<<2) | (1<<3);  // HIGH
      008054 C6 50 00         [ 1]  143 	ld	a, 0x5000
      008057 AA 0E            [ 1]  144 	or	a, #0x0e
      008059 C7 50 00         [ 1]  145 	ld	0x5000, a
                                    146 ;	node_rx_tx.c: 63: delay(1500);
      00805C AE 05 DC         [ 2]  147 	ldw	x, #0x05dc
      00805F CD 80 34         [ 4]  148 	call	_delay
                                    149 ;	node_rx_tx.c: 65: GPIOA_ODR &= ~((1<<1) | (1<<2) | (1<<3)); // LOW
      008062 C6 50 00         [ 1]  150 	ld	a, 0x5000
      008065 A4 F1            [ 1]  151 	and	a, #0xf1
      008067 C7 50 00         [ 1]  152 	ld	0x5000, a
                                    153 ;	node_rx_tx.c: 66: delay(1500);
      00806A AE 05 DC         [ 2]  154 	ldw	x, #0x05dc
      00806D CD 80 34         [ 4]  155 	call	_delay
                                    156 ;	node_rx_tx.c: 60: for(uint8_t i = 0; i < count; i++)
      008070 0C 02            [ 1]  157 	inc	(0x02, sp)
      008072 20 DA            [ 2]  158 	jra	00103$
      008074                        159 00101$:
                                    160 ;	node_rx_tx.c: 68: delay(7000);
      008074 AE 1B 58         [ 2]  161 	ldw	x, #0x1b58
      008077 5B 02            [ 2]  162 	addw	sp, #2
                                    163 ;	node_rx_tx.c: 69: }
      008079 CC 80 34         [ 2]  164 	jp	_delay
                                    165 ;	node_rx_tx.c: 73: void GPIO_Init(void)
                                    166 ;	-----------------------------------------
                                    167 ;	 function GPIO_Init
                                    168 ;	-----------------------------------------
      00807C                        169 _GPIO_Init:
                                    170 ;	node_rx_tx.c: 76: GPIOA_DDR |= (1<<1) | (1<<2) | (1<<3);  // Output
      00807C C6 50 02         [ 1]  171 	ld	a, 0x5002
      00807F AA 0E            [ 1]  172 	or	a, #0x0e
      008081 C7 50 02         [ 1]  173 	ld	0x5002, a
                                    174 ;	node_rx_tx.c: 77: GPIOA_CR1 |= (1<<1) | (1<<2) | (1<<3);  // Push-pull
      008084 C6 50 03         [ 1]  175 	ld	a, 0x5003
      008087 AA 0E            [ 1]  176 	or	a, #0x0e
      008089 C7 50 03         [ 1]  177 	ld	0x5003, a
                                    178 ;	node_rx_tx.c: 78: GPIOA_ODR &= ~((1<<1) | (1<<2) | (1<<3)); // Init low
      00808C C6 50 00         [ 1]  179 	ld	a, 0x5000
      00808F A4 F1            [ 1]  180 	and	a, #0xf1
      008091 C7 50 00         [ 1]  181 	ld	0x5000, a
                                    182 ;	node_rx_tx.c: 81: GPIOB_DDR &= ~((1<<4) | (1<<5));
      008094 C6 50 08         [ 1]  183 	ld	a, 0x5008
      008097 A4 CF            [ 1]  184 	and	a, #0xcf
      008099 C7 50 08         [ 1]  185 	ld	0x5008, a
                                    186 ;	node_rx_tx.c: 82: GPIOB_CR1 |= (1<<4) | (1<<5);
      00809C C6 50 09         [ 1]  187 	ld	a, 0x5009
      00809F AA 30            [ 1]  188 	or	a, #0x30
      0080A1 C7 50 09         [ 1]  189 	ld	0x5009, a
                                    190 ;	node_rx_tx.c: 83: GPIOB_ODR |= (1<<4) | (1<<5);
      0080A4 C6 50 06         [ 1]  191 	ld	a, 0x5006
      0080A7 AA 30            [ 1]  192 	or	a, #0x30
      0080A9 C7 50 06         [ 1]  193 	ld	0x5006, a
                                    194 ;	node_rx_tx.c: 86: GPIOD_DDR |= (1<<D1) | (1<<D2) | (1<<D3);
      0080AC C6 50 11         [ 1]  195 	ld	a, 0x5011
      0080AF AA 0E            [ 1]  196 	or	a, #0x0e
      0080B1 C7 50 11         [ 1]  197 	ld	0x5011, a
                                    198 ;	node_rx_tx.c: 87: GPIOD_ODR &= ~((1<<D1) | (1<<D2) | (1<<D3));
      0080B4 C6 50 0F         [ 1]  199 	ld	a, 0x500f
      0080B7 A4 F1            [ 1]  200 	and	a, #0xf1
      0080B9 C7 50 0F         [ 1]  201 	ld	0x500f, a
                                    202 ;	node_rx_tx.c: 88: GPIOD_CR1 |= (1<<D1) | (1<<D2) | (1<<D3);
      0080BC C6 50 12         [ 1]  203 	ld	a, 0x5012
      0080BF AA 0E            [ 1]  204 	or	a, #0x0e
      0080C1 C7 50 12         [ 1]  205 	ld	0x5012, a
                                    206 ;	node_rx_tx.c: 91: GPIOD_DDR &= ~((1<<4)|(1<<5)|(1<<6));
      0080C4 C6 50 11         [ 1]  207 	ld	a, 0x5011
      0080C7 A4 8F            [ 1]  208 	and	a, #0x8f
      0080C9 C7 50 11         [ 1]  209 	ld	0x5011, a
                                    210 ;	node_rx_tx.c: 92: GPIOD_CR1 |= ((1<<4)|(1<<5)|(1<<6));
      0080CC C6 50 12         [ 1]  211 	ld	a, 0x5012
      0080CF AA 70            [ 1]  212 	or	a, #0x70
      0080D1 C7 50 12         [ 1]  213 	ld	0x5012, a
                                    214 ;	node_rx_tx.c: 93: GPIOD_ODR |= ((1<<4)|(1<<5)|(1<<6));
      0080D4 C6 50 0F         [ 1]  215 	ld	a, 0x500f
      0080D7 AA 70            [ 1]  216 	or	a, #0x70
      0080D9 C7 50 0F         [ 1]  217 	ld	0x500f, a
                                    218 ;	node_rx_tx.c: 97: GPIOC_DDR |= (1<<NSS_PIN);
      0080DC 72 18 50 0C      [ 1]  219 	bset	0x500c, #4
                                    220 ;	node_rx_tx.c: 98: GPIOC_CR1 |= (1<<NSS_PIN);
      0080E0 72 18 50 0D      [ 1]  221 	bset	0x500d, #4
                                    222 ;	node_rx_tx.c: 99: GPIOC_ODR |= (1<<NSS_PIN);
      0080E4 72 18 50 0A      [ 1]  223 	bset	0x500a, #4
                                    224 ;	node_rx_tx.c: 102: GPIOC_DDR |= (1<<5) | (1<<6);   // SCK + MOSI OUTPUT
      0080E8 C6 50 0C         [ 1]  225 	ld	a, 0x500c
      0080EB AA 60            [ 1]  226 	or	a, #0x60
      0080ED C7 50 0C         [ 1]  227 	ld	0x500c, a
                                    228 ;	node_rx_tx.c: 103: GPIOC_CR1 |= (1<<5) | (1<<6);
      0080F0 C6 50 0D         [ 1]  229 	ld	a, 0x500d
      0080F3 AA 60            [ 1]  230 	or	a, #0x60
      0080F5 C7 50 0D         [ 1]  231 	ld	0x500d, a
                                    232 ;	node_rx_tx.c: 104: GPIOC_DDR &= ~(1<<7);           // MISO INPUT
      0080F8 72 1F 50 0C      [ 1]  233 	bres	0x500c, #7
                                    234 ;	node_rx_tx.c: 105: GPIOC_CR1 |= (1<<7);
      0080FC 72 1E 50 0D      [ 1]  235 	bset	0x500d, #7
                                    236 ;	node_rx_tx.c: 108: GPIOC_DDR |= (1<<RESET_PIN);
      008100 72 16 50 0C      [ 1]  237 	bset	0x500c, #3
                                    238 ;	node_rx_tx.c: 109: GPIOC_CR1 |= (1<<RESET_PIN);
      008104 72 16 50 0D      [ 1]  239 	bset	0x500d, #3
                                    240 ;	node_rx_tx.c: 110: GPIOC_ODR |= (1<<RESET_PIN);
      008108 72 16 50 0A      [ 1]  241 	bset	0x500a, #3
                                    242 ;	node_rx_tx.c: 112: }
      00810C 81               [ 4]  243 	ret
                                    244 ;	node_rx_tx.c: 116: void SPI_Init(void)
                                    245 ;	-----------------------------------------
                                    246 ;	 function SPI_Init
                                    247 ;	-----------------------------------------
      00810D                        248 _SPI_Init:
                                    249 ;	node_rx_tx.c: 118: SPI_CR1 = 0x74;  // Master, SPE enable, f/16
      00810D 35 74 52 00      [ 1]  250 	mov	0x5200+0, #0x74
                                    251 ;	node_rx_tx.c: 119: SPI_CR2 = 0x03;  // Software NSS
      008111 35 03 52 01      [ 1]  252 	mov	0x5201+0, #0x03
                                    253 ;	node_rx_tx.c: 120: }
      008115 81               [ 4]  254 	ret
                                    255 ;	node_rx_tx.c: 124: uint8_t SPI_Transfer(uint8_t data)
                                    256 ;	-----------------------------------------
                                    257 ;	 function SPI_Transfer
                                    258 ;	-----------------------------------------
      008116                        259 _SPI_Transfer:
                                    260 ;	node_rx_tx.c: 126: SPI_DR = data;
      008116 C7 52 04         [ 1]  261 	ld	0x5204, a
                                    262 ;	node_rx_tx.c: 127: while(!(SPI_SR & (1<<1)));  // Wait TXE
      008119                        263 00101$:
      008119 72 03 52 03 FB   [ 2]  264 	btjf	0x5203, #1, 00101$
                                    265 ;	node_rx_tx.c: 128: while(!(SPI_SR & (1<<0)));  // Wait RXNE
      00811E                        266 00104$:
      00811E 72 01 52 03 FB   [ 2]  267 	btjf	0x5203, #0, 00104$
                                    268 ;	node_rx_tx.c: 129: return SPI_DR;
      008123 C6 52 04         [ 1]  269 	ld	a, 0x5204
                                    270 ;	node_rx_tx.c: 130: }
      008126 81               [ 4]  271 	ret
                                    272 ;	node_rx_tx.c: 134: void SX1278_Write(uint8_t addr, uint8_t data)
                                    273 ;	-----------------------------------------
                                    274 ;	 function SX1278_Write
                                    275 ;	-----------------------------------------
      008127                        276 _SX1278_Write:
      008127 97               [ 1]  277 	ld	xl, a
                                    278 ;	node_rx_tx.c: 136: GPIOC_ODR &= ~(1<<NSS_PIN);
      008128 72 19 50 0A      [ 1]  279 	bres	0x500a, #4
                                    280 ;	node_rx_tx.c: 137: SPI_Transfer(addr | 0x80); // write mode
      00812C 9F               [ 1]  281 	ld	a, xl
      00812D AA 80            [ 1]  282 	or	a, #0x80
      00812F CD 81 16         [ 4]  283 	call	_SPI_Transfer
                                    284 ;	node_rx_tx.c: 138: SPI_Transfer(data);
      008132 7B 03            [ 1]  285 	ld	a, (0x03, sp)
      008134 CD 81 16         [ 4]  286 	call	_SPI_Transfer
                                    287 ;	node_rx_tx.c: 139: GPIOC_ODR |= (1<<NSS_PIN);
      008137 C6 50 0A         [ 1]  288 	ld	a, 0x500a
      00813A AA 10            [ 1]  289 	or	a, #0x10
      00813C C7 50 0A         [ 1]  290 	ld	0x500a, a
                                    291 ;	node_rx_tx.c: 140: }
      00813F 85               [ 2]  292 	popw	x
      008140 84               [ 1]  293 	pop	a
      008141 FC               [ 2]  294 	jp	(x)
                                    295 ;	node_rx_tx.c: 142: uint8_t SX1278_Read(uint8_t addr)
                                    296 ;	-----------------------------------------
                                    297 ;	 function SX1278_Read
                                    298 ;	-----------------------------------------
      008142                        299 _SX1278_Read:
      008142 97               [ 1]  300 	ld	xl, a
                                    301 ;	node_rx_tx.c: 145: GPIOC_ODR &= ~(1<<NSS_PIN);
      008143 72 19 50 0A      [ 1]  302 	bres	0x500a, #4
                                    303 ;	node_rx_tx.c: 146: SPI_Transfer(addr & 0x7F); // read mode
      008147 9F               [ 1]  304 	ld	a, xl
      008148 A4 7F            [ 1]  305 	and	a, #0x7f
      00814A CD 81 16         [ 4]  306 	call	_SPI_Transfer
                                    307 ;	node_rx_tx.c: 147: val = SPI_Transfer(0x00);
      00814D 4F               [ 1]  308 	clr	a
      00814E CD 81 16         [ 4]  309 	call	_SPI_Transfer
      008151 97               [ 1]  310 	ld	xl, a
                                    311 ;	node_rx_tx.c: 148: GPIOC_ODR |= (1<<NSS_PIN);
      008152 72 18 50 0A      [ 1]  312 	bset	0x500a, #4
                                    313 ;	node_rx_tx.c: 149: return val;
      008156 9F               [ 1]  314 	ld	a, xl
                                    315 ;	node_rx_tx.c: 150: }
      008157 81               [ 4]  316 	ret
                                    317 ;	node_rx_tx.c: 154: void SX1278_Reset(void)
                                    318 ;	-----------------------------------------
                                    319 ;	 function SX1278_Reset
                                    320 ;	-----------------------------------------
      008158                        321 _SX1278_Reset:
                                    322 ;	node_rx_tx.c: 156: GPIOC_ODR &= ~(1<<RESET_PIN);
      008158 72 17 50 0A      [ 1]  323 	bres	0x500a, #3
                                    324 ;	node_rx_tx.c: 157: delay(200);
      00815C AE 00 C8         [ 2]  325 	ldw	x, #0x00c8
      00815F CD 80 34         [ 4]  326 	call	_delay
                                    327 ;	node_rx_tx.c: 158: GPIOC_ODR |= (1<<RESET_PIN);
      008162 72 16 50 0A      [ 1]  328 	bset	0x500a, #3
                                    329 ;	node_rx_tx.c: 159: delay(200);
      008166 AE 00 C8         [ 2]  330 	ldw	x, #0x00c8
                                    331 ;	node_rx_tx.c: 160: }
      008169 CC 80 34         [ 2]  332 	jp	_delay
                                    333 ;	node_rx_tx.c: 164: void SX1278_Init(void)
                                    334 ;	-----------------------------------------
                                    335 ;	 function SX1278_Init
                                    336 ;	-----------------------------------------
      00816C                        337 _SX1278_Init:
                                    338 ;	node_rx_tx.c: 166: SX1278_Reset();                  // Hardware reset
      00816C CD 81 58         [ 4]  339 	call	_SX1278_Reset
                                    340 ;	node_rx_tx.c: 169: SX1278_Write(0x01, 0x80);        // RegOpMode: Sleep
      00816F 4B 80            [ 1]  341 	push	#0x80
      008171 A6 01            [ 1]  342 	ld	a, #0x01
      008173 CD 81 27         [ 4]  343 	call	_SX1278_Write
                                    344 ;	node_rx_tx.c: 170: delay(50);
      008176 AE 00 32         [ 2]  345 	ldw	x, #0x0032
      008179 CD 80 34         [ 4]  346 	call	_delay
                                    347 ;	node_rx_tx.c: 173: SX1278_Write(0x01, 0x81);        // RegOpMode: Standby
      00817C 4B 81            [ 1]  348 	push	#0x81
      00817E A6 01            [ 1]  349 	ld	a, #0x01
      008180 CD 81 27         [ 4]  350 	call	_SX1278_Write
                                    351 ;	node_rx_tx.c: 174: delay(50);
      008183 AE 00 32         [ 2]  352 	ldw	x, #0x0032
      008186 CD 80 34         [ 4]  353 	call	_delay
                                    354 ;	node_rx_tx.c: 177: SX1278_Write(0x06, 0x6C);        // RegFrfMsb
      008189 4B 6C            [ 1]  355 	push	#0x6c
      00818B A6 06            [ 1]  356 	ld	a, #0x06
      00818D CD 81 27         [ 4]  357 	call	_SX1278_Write
                                    358 ;	node_rx_tx.c: 178: SX1278_Write(0x07, 0x80);        // RegFrfMid
      008190 4B 80            [ 1]  359 	push	#0x80
      008192 A6 07            [ 1]  360 	ld	a, #0x07
      008194 CD 81 27         [ 4]  361 	call	_SX1278_Write
                                    362 ;	node_rx_tx.c: 179: SX1278_Write(0x08, 0x00);        // RegFrfLsb
      008197 4B 00            [ 1]  363 	push	#0x00
      008199 A6 08            [ 1]  364 	ld	a, #0x08
      00819B CD 81 27         [ 4]  365 	call	_SX1278_Write
                                    366 ;	node_rx_tx.c: 182: SX1278_Write(0x09, 0x80);        // PA output +14 dBm (PA_BOOST)
      00819E 4B 80            [ 1]  367 	push	#0x80
      0081A0 A6 09            [ 1]  368 	ld	a, #0x09
      0081A2 CD 81 27         [ 4]  369 	call	_SX1278_Write
                                    370 ;	node_rx_tx.c: 186: SX1278_Write(0x0E, 0x00);        // RegFifoTxBaseAddr
      0081A5 4B 00            [ 1]  371 	push	#0x00
      0081A7 A6 0E            [ 1]  372 	ld	a, #0x0e
      0081A9 CD 81 27         [ 4]  373 	call	_SX1278_Write
                                    374 ;	node_rx_tx.c: 187: SX1278_Write(0x0F, 0x00);        // RegFifoRxBaseAddr
      0081AC 4B 00            [ 1]  375 	push	#0x00
      0081AE A6 0F            [ 1]  376 	ld	a, #0x0f
      0081B0 CD 81 27         [ 4]  377 	call	_SX1278_Write
                                    378 ;	node_rx_tx.c: 190: SX1278_Write(0x1D, 0x72);        // RegModemConfig1
      0081B3 4B 72            [ 1]  379 	push	#0x72
      0081B5 A6 1D            [ 1]  380 	ld	a, #0x1d
      0081B7 CD 81 27         [ 4]  381 	call	_SX1278_Write
                                    382 ;	node_rx_tx.c: 191: SX1278_Write(0x1E, 0x74);        // RegModemConfig2
      0081BA 4B 74            [ 1]  383 	push	#0x74
      0081BC A6 1E            [ 1]  384 	ld	a, #0x1e
      0081BE CD 81 27         [ 4]  385 	call	_SX1278_Write
                                    386 ;	node_rx_tx.c: 194: SX1278_Write(0x20, 0x00);        // RegPreambleMsb
      0081C1 4B 00            [ 1]  387 	push	#0x00
      0081C3 A6 20            [ 1]  388 	ld	a, #0x20
      0081C5 CD 81 27         [ 4]  389 	call	_SX1278_Write
                                    390 ;	node_rx_tx.c: 195: SX1278_Write(0x21, 0x08);        // RegPreambleLsb
      0081C8 4B 08            [ 1]  391 	push	#0x08
      0081CA A6 21            [ 1]  392 	ld	a, #0x21
      0081CC CD 81 27         [ 4]  393 	call	_SX1278_Write
                                    394 ;	node_rx_tx.c: 198: SX1278_Write(0x22, 64);          // RegPayloadLength
      0081CF 4B 40            [ 1]  395 	push	#0x40
      0081D1 A6 22            [ 1]  396 	ld	a, #0x22
      0081D3 CD 81 27         [ 4]  397 	call	_SX1278_Write
                                    398 ;	node_rx_tx.c: 201: SX1278_Write(0x1E, 0x74 | 0x04); // RegModemConfig2, enable CRC
      0081D6 4B 74            [ 1]  399 	push	#0x74
      0081D8 A6 1E            [ 1]  400 	ld	a, #0x1e
      0081DA CD 81 27         [ 4]  401 	call	_SX1278_Write
                                    402 ;	node_rx_tx.c: 204: SX1278_Write(0x01, 0x85);        // RegOpMode: RxContinuous
      0081DD 4B 85            [ 1]  403 	push	#0x85
      0081DF A6 01            [ 1]  404 	ld	a, #0x01
      0081E1 CD 81 27         [ 4]  405 	call	_SX1278_Write
                                    406 ;	node_rx_tx.c: 205: }
      0081E4 81               [ 4]  407 	ret
                                    408 ;	node_rx_tx.c: 209: void SX1278_Send(uint8_t *data, uint8_t len)
                                    409 ;	-----------------------------------------
                                    410 ;	 function SX1278_Send
                                    411 ;	-----------------------------------------
      0081E5                        412 _SX1278_Send:
      0081E5 52 04            [ 2]  413 	sub	sp, #4
      0081E7 1F 02            [ 2]  414 	ldw	(0x02, sp), x
      0081E9 6B 01            [ 1]  415 	ld	(0x01, sp), a
                                    416 ;	node_rx_tx.c: 213: SX1278_Write(0x01,0x81); // Standby
      0081EB 4B 81            [ 1]  417 	push	#0x81
      0081ED A6 01            [ 1]  418 	ld	a, #0x01
      0081EF CD 81 27         [ 4]  419 	call	_SX1278_Write
                                    420 ;	node_rx_tx.c: 214: SX1278_Write(0x0D,0x00); // FIFO addr
      0081F2 4B 00            [ 1]  421 	push	#0x00
      0081F4 A6 0D            [ 1]  422 	ld	a, #0x0d
      0081F6 CD 81 27         [ 4]  423 	call	_SX1278_Write
                                    424 ;	node_rx_tx.c: 216: for(uint8_t i=0;i<len;i++){
      0081F9 0F 04            [ 1]  425 	clr	(0x04, sp)
      0081FB                        426 00108$:
      0081FB 7B 04            [ 1]  427 	ld	a, (0x04, sp)
      0081FD 11 01            [ 1]  428 	cp	a, (0x01, sp)
      0081FF 24 11            [ 1]  429 	jrnc	00101$
                                    430 ;	node_rx_tx.c: 217: SX1278_Write(0x00,data[i]);
      008201 5F               [ 1]  431 	clrw	x
      008202 7B 04            [ 1]  432 	ld	a, (0x04, sp)
      008204 97               [ 1]  433 	ld	xl, a
      008205 72 FB 02         [ 2]  434 	addw	x, (0x02, sp)
      008208 F6               [ 1]  435 	ld	a, (x)
      008209 88               [ 1]  436 	push	a
      00820A 4F               [ 1]  437 	clr	a
      00820B CD 81 27         [ 4]  438 	call	_SX1278_Write
                                    439 ;	node_rx_tx.c: 216: for(uint8_t i=0;i<len;i++){
      00820E 0C 04            [ 1]  440 	inc	(0x04, sp)
      008210 20 E9            [ 2]  441 	jra	00108$
      008212                        442 00101$:
                                    443 ;	node_rx_tx.c: 220: SX1278_Write(0x22,len);   // Payload length
      008212 7B 01            [ 1]  444 	ld	a, (0x01, sp)
      008214 88               [ 1]  445 	push	a
      008215 A6 22            [ 1]  446 	ld	a, #0x22
      008217 CD 81 27         [ 4]  447 	call	_SX1278_Write
                                    448 ;	node_rx_tx.c: 221: SX1278_Write(0x01,0x83);  // TX mode
      00821A 4B 83            [ 1]  449 	push	#0x83
      00821C A6 01            [ 1]  450 	ld	a, #0x01
      00821E CD 81 27         [ 4]  451 	call	_SX1278_Write
                                    452 ;	node_rx_tx.c: 224: while(!(SX1278_Read(0x12) & 0x08))
      008221 5F               [ 1]  453 	clrw	x
      008222                        454 00104$:
      008222 89               [ 2]  455 	pushw	x
      008223 A6 12            [ 1]  456 	ld	a, #0x12
      008225 CD 81 42         [ 4]  457 	call	_SX1278_Read
      008228 85               [ 2]  458 	popw	x
      008229 A5 08            [ 1]  459 	bcp	a, #0x08
      00822B 26 10            [ 1]  460 	jrne	00106$
                                    461 ;	node_rx_tx.c: 226: delay(1);
      00822D 89               [ 2]  462 	pushw	x
      00822E 5F               [ 1]  463 	clrw	x
      00822F 5C               [ 1]  464 	incw	x
      008230 CD 80 34         [ 4]  465 	call	_delay
      008233 85               [ 2]  466 	popw	x
                                    467 ;	node_rx_tx.c: 227: if(timeout++ > 3000) break;
      008234 90 93            [ 1]  468 	ldw	y, x
      008236 5C               [ 1]  469 	incw	x
      008237 90 A3 0B B8      [ 2]  470 	cpw	y, #0x0bb8
      00823B 23 E5            [ 2]  471 	jrule	00104$
      00823D                        472 00106$:
                                    473 ;	node_rx_tx.c: 230: SX1278_Write(0x12,0x08); // clear flag
      00823D 4B 08            [ 1]  474 	push	#0x08
      00823F A6 12            [ 1]  475 	ld	a, #0x12
      008241 CD 81 27         [ 4]  476 	call	_SX1278_Write
                                    477 ;	node_rx_tx.c: 231: }
      008244 5B 04            [ 2]  478 	addw	sp, #4
      008246 81               [ 4]  479 	ret
                                    480 ;	node_rx_tx.c: 235: uint8_t SX1278_Receive(uint8_t *buf)
                                    481 ;	-----------------------------------------
                                    482 ;	 function SX1278_Receive
                                    483 ;	-----------------------------------------
      008247                        484 _SX1278_Receive:
      008247 52 04            [ 2]  485 	sub	sp, #4
      008249 1F 02            [ 2]  486 	ldw	(0x02, sp), x
                                    487 ;	node_rx_tx.c: 237: uint8_t irq = SX1278_Read(0x12);
      00824B A6 12            [ 1]  488 	ld	a, #0x12
      00824D CD 81 42         [ 4]  489 	call	_SX1278_Read
                                    490 ;	node_rx_tx.c: 240: if(!(irq & 0x40)) {
      008250 A5 40            [ 1]  491 	bcp	a, #0x40
      008252 26 0A            [ 1]  492 	jrne	00102$
                                    493 ;	node_rx_tx.c: 241: SX1278_Write(0x12, 0xFF); // clear any pending flags
      008254 4B FF            [ 1]  494 	push	#0xff
      008256 A6 12            [ 1]  495 	ld	a, #0x12
      008258 CD 81 27         [ 4]  496 	call	_SX1278_Write
                                    497 ;	node_rx_tx.c: 242: return 0;
      00825B 4F               [ 1]  498 	clr	a
      00825C 20 51            [ 2]  499 	jra	00109$
      00825E                        500 00102$:
                                    501 ;	node_rx_tx.c: 246: if(irq & 0x20) {
      00825E A5 20            [ 1]  502 	bcp	a, #0x20
      008260 27 11            [ 1]  503 	jreq	00104$
                                    504 ;	node_rx_tx.c: 247: SX1278_Write(0x12, 0xFF);
      008262 4B FF            [ 1]  505 	push	#0xff
      008264 A6 12            [ 1]  506 	ld	a, #0x12
      008266 CD 81 27         [ 4]  507 	call	_SX1278_Write
                                    508 ;	node_rx_tx.c: 248: SX1278_Write(0x0D, 0x00);
      008269 4B 00            [ 1]  509 	push	#0x00
      00826B A6 0D            [ 1]  510 	ld	a, #0x0d
      00826D CD 81 27         [ 4]  511 	call	_SX1278_Write
                                    512 ;	node_rx_tx.c: 249: return 0;
      008270 4F               [ 1]  513 	clr	a
      008271 20 3C            [ 2]  514 	jra	00109$
      008273                        515 00104$:
                                    516 ;	node_rx_tx.c: 252: uint8_t len = SX1278_Read(0x13);
      008273 A6 13            [ 1]  517 	ld	a, #0x13
      008275 CD 81 42         [ 4]  518 	call	_SX1278_Read
      008278 6B 01            [ 1]  519 	ld	(0x01, sp), a
                                    520 ;	node_rx_tx.c: 254: uint8_t addr = SX1278_Read(0x10);
      00827A A6 10            [ 1]  521 	ld	a, #0x10
      00827C CD 81 42         [ 4]  522 	call	_SX1278_Read
                                    523 ;	node_rx_tx.c: 255: SX1278_Write(0x0D, addr);
      00827F 88               [ 1]  524 	push	a
      008280 A6 0D            [ 1]  525 	ld	a, #0x0d
      008282 CD 81 27         [ 4]  526 	call	_SX1278_Write
                                    527 ;	node_rx_tx.c: 257: for(uint8_t i = 0; i < len; i++){
      008285 0F 04            [ 1]  528 	clr	(0x04, sp)
      008287                        529 00107$:
      008287 7B 04            [ 1]  530 	ld	a, (0x04, sp)
      008289 11 01            [ 1]  531 	cp	a, (0x01, sp)
      00828B 24 12            [ 1]  532 	jrnc	00105$
                                    533 ;	node_rx_tx.c: 258: buf[i] = SX1278_Read(0x00);
      00828D 5F               [ 1]  534 	clrw	x
      00828E 7B 04            [ 1]  535 	ld	a, (0x04, sp)
      008290 97               [ 1]  536 	ld	xl, a
      008291 72 FB 02         [ 2]  537 	addw	x, (0x02, sp)
      008294 89               [ 2]  538 	pushw	x
      008295 4F               [ 1]  539 	clr	a
      008296 CD 81 42         [ 4]  540 	call	_SX1278_Read
      008299 85               [ 2]  541 	popw	x
      00829A F7               [ 1]  542 	ld	(x), a
                                    543 ;	node_rx_tx.c: 257: for(uint8_t i = 0; i < len; i++){
      00829B 0C 04            [ 1]  544 	inc	(0x04, sp)
      00829D 20 E8            [ 2]  545 	jra	00107$
      00829F                        546 00105$:
                                    547 ;	node_rx_tx.c: 262: SX1278_Write(0x12, 0xFF);  // clear IRQ flags
      00829F 4B FF            [ 1]  548 	push	#0xff
      0082A1 A6 12            [ 1]  549 	ld	a, #0x12
      0082A3 CD 81 27         [ 4]  550 	call	_SX1278_Write
                                    551 ;	node_rx_tx.c: 263: SX1278_Write(0x0D, 0x00);  // reset FIFO
      0082A6 4B 00            [ 1]  552 	push	#0x00
      0082A8 A6 0D            [ 1]  553 	ld	a, #0x0d
      0082AA CD 81 27         [ 4]  554 	call	_SX1278_Write
                                    555 ;	node_rx_tx.c: 265: return len;
      0082AD 7B 01            [ 1]  556 	ld	a, (0x01, sp)
      0082AF                        557 00109$:
                                    558 ;	node_rx_tx.c: 266: }
      0082AF 5B 04            [ 2]  559 	addw	sp, #4
      0082B1 81               [ 4]  560 	ret
                                    561 ;	node_rx_tx.c: 270: void SX1278_SetRxMode(void)
                                    562 ;	-----------------------------------------
                                    563 ;	 function SX1278_SetRxMode
                                    564 ;	-----------------------------------------
      0082B2                        565 _SX1278_SetRxMode:
                                    566 ;	node_rx_tx.c: 272: SX1278_Write(0x01, 0x85); // LoRa + RX Continuous
      0082B2 4B 85            [ 1]  567 	push	#0x85
      0082B4 A6 01            [ 1]  568 	ld	a, #0x01
      0082B6 CD 81 27         [ 4]  569 	call	_SX1278_Write
                                    570 ;	node_rx_tx.c: 273: }
      0082B9 81               [ 4]  571 	ret
                                    572 ;	node_rx_tx.c: 277: void handle_packet(uint8_t *data, uint8_t len)
                                    573 ;	-----------------------------------------
                                    574 ;	 function handle_packet
                                    575 ;	-----------------------------------------
      0082BA                        576 _handle_packet:
                                    577 ;	node_rx_tx.c: 279: if(len < 1) return;
      0082BA A1 01            [ 1]  578 	cp	a, #0x01
      0082BC 24 01            [ 1]  579 	jrnc	00102$
      0082BE 81               [ 4]  580 	ret
      0082BF                        581 00102$:
                                    582 ;	node_rx_tx.c: 281: uint8_t val = data[0];
      0082BF F6               [ 1]  583 	ld	a, (x)
                                    584 ;	node_rx_tx.c: 284: last_data = val;
      0082C0 97               [ 1]  585 	ld	xl, a
      0082C1 C7 00 01         [ 1]  586 	ld	_last_data+0, a
                                    587 ;	node_rx_tx.c: 287: GPIOD_ODR |= (1<<1);
      0082C4 C6 50 0F         [ 1]  588 	ld	a, 0x500f
                                    589 ;	node_rx_tx.c: 286: if(val & (1<<1))
      0082C7 88               [ 1]  590 	push	a
      0082C8 9F               [ 1]  591 	ld	a, xl
      0082C9 A5 02            [ 1]  592 	bcp	a, #0x02
      0082CB 84               [ 1]  593 	pop	a
      0082CC 27 07            [ 1]  594 	jreq	00104$
                                    595 ;	node_rx_tx.c: 287: GPIOD_ODR |= (1<<1);
      0082CE AA 02            [ 1]  596 	or	a, #0x02
      0082D0 C7 50 0F         [ 1]  597 	ld	0x500f, a
      0082D3 20 05            [ 2]  598 	jra	00105$
      0082D5                        599 00104$:
                                    600 ;	node_rx_tx.c: 289: GPIOD_ODR &= ~(1<<1);
      0082D5 A4 FD            [ 1]  601 	and	a, #0xfd
      0082D7 C7 50 0F         [ 1]  602 	ld	0x500f, a
      0082DA                        603 00105$:
                                    604 ;	node_rx_tx.c: 287: GPIOD_ODR |= (1<<1);
      0082DA C6 50 0F         [ 1]  605 	ld	a, 0x500f
                                    606 ;	node_rx_tx.c: 291: if(val & (1<<2))
      0082DD 88               [ 1]  607 	push	a
      0082DE 9F               [ 1]  608 	ld	a, xl
      0082DF A5 04            [ 1]  609 	bcp	a, #0x04
      0082E1 84               [ 1]  610 	pop	a
      0082E2 27 07            [ 1]  611 	jreq	00107$
                                    612 ;	node_rx_tx.c: 292: GPIOD_ODR |= (1<<2);
      0082E4 AA 04            [ 1]  613 	or	a, #0x04
      0082E6 C7 50 0F         [ 1]  614 	ld	0x500f, a
      0082E9 20 05            [ 2]  615 	jra	00108$
      0082EB                        616 00107$:
                                    617 ;	node_rx_tx.c: 294: GPIOD_ODR &= ~(1<<2);
      0082EB A4 FB            [ 1]  618 	and	a, #0xfb
      0082ED C7 50 0F         [ 1]  619 	ld	0x500f, a
      0082F0                        620 00108$:
                                    621 ;	node_rx_tx.c: 287: GPIOD_ODR |= (1<<1);
      0082F0 C6 50 0F         [ 1]  622 	ld	a, 0x500f
                                    623 ;	node_rx_tx.c: 296: if(val & (1<<3))
      0082F3 88               [ 1]  624 	push	a
      0082F4 9F               [ 1]  625 	ld	a, xl
      0082F5 A5 08            [ 1]  626 	bcp	a, #0x08
      0082F7 84               [ 1]  627 	pop	a
      0082F8 27 06            [ 1]  628 	jreq	00110$
                                    629 ;	node_rx_tx.c: 297: GPIOD_ODR |= (1<<3);
      0082FA AA 08            [ 1]  630 	or	a, #0x08
      0082FC C7 50 0F         [ 1]  631 	ld	0x500f, a
      0082FF 81               [ 4]  632 	ret
      008300                        633 00110$:
                                    634 ;	node_rx_tx.c: 299: GPIOD_ODR &= ~(1<<3);
      008300 A4 F7            [ 1]  635 	and	a, #0xf7
      008302 C7 50 0F         [ 1]  636 	ld	0x500f, a
                                    637 ;	node_rx_tx.c: 300: }
      008305 81               [ 4]  638 	ret
                                    639 ;	node_rx_tx.c: 304: void Prepare_GPIO_Packet(uint8_t *dest_addr, uint8_t *buf)
                                    640 ;	-----------------------------------------
                                    641 ;	 function Prepare_GPIO_Packet
                                    642 ;	-----------------------------------------
      008306                        643 _Prepare_GPIO_Packet:
      008306 52 04            [ 2]  644 	sub	sp, #4
      008308 1F 02            [ 2]  645 	ldw	(0x02, sp), x
                                    646 ;	node_rx_tx.c: 309: buf[0] = 0xAA;
      00830A 1E 07            [ 2]  647 	ldw	x, (0x07, sp)
      00830C A6 AA            [ 1]  648 	ld	a, #0xaa
      00830E F7               [ 1]  649 	ld	(x), a
                                    650 ;	node_rx_tx.c: 312: for(i = 1; i < 7; i++){
      00830F A6 01            [ 1]  651 	ld	a, #0x01
      008311 6B 04            [ 1]  652 	ld	(0x04, sp), a
      008313                        653 00103$:
                                    654 ;	node_rx_tx.c: 313: buf[i] = dest_addr[i-1];
      008313 5F               [ 1]  655 	clrw	x
      008314 7B 04            [ 1]  656 	ld	a, (0x04, sp)
      008316 97               [ 1]  657 	ld	xl, a
      008317 72 FB 07         [ 2]  658 	addw	x, (0x07, sp)
      00831A 7B 04            [ 1]  659 	ld	a, (0x04, sp)
      00831C 4A               [ 1]  660 	dec	a
      00831D 90 5F            [ 1]  661 	clrw	y
      00831F 90 97            [ 1]  662 	ld	yl, a
      008321 72 F9 02         [ 2]  663 	addw	y, (0x02, sp)
      008324 90 F6            [ 1]  664 	ld	a, (y)
      008326 F7               [ 1]  665 	ld	(x), a
                                    666 ;	node_rx_tx.c: 312: for(i = 1; i < 7; i++){
      008327 0C 04            [ 1]  667 	inc	(0x04, sp)
      008329 7B 04            [ 1]  668 	ld	a, (0x04, sp)
      00832B A1 07            [ 1]  669 	cp	a, #0x07
      00832D 25 E4            [ 1]  670 	jrc	00103$
                                    671 ;	node_rx_tx.c: 317: buf[7] = 0x00;
      00832F 1E 07            [ 2]  672 	ldw	x, (0x07, sp)
      008331 6F 07            [ 1]  673 	clr	(0x0007, x)
                                    674 ;	node_rx_tx.c: 321: buf[8] = GPIOD_IDR & ((1<<4) | (1<<5) | (1<<6));
      008333 1E 07            [ 2]  675 	ldw	x, (0x07, sp)
      008335 1C 00 08         [ 2]  676 	addw	x, #0x0008
      008338 C6 50 10         [ 1]  677 	ld	a, 0x5010
      00833B A4 70            [ 1]  678 	and	a, #0x70
      00833D F7               [ 1]  679 	ld	(x), a
                                    680 ;	node_rx_tx.c: 323: buf[9] = 0;
      00833E 1E 07            [ 2]  681 	ldw	x, (0x07, sp)
      008340 1C 00 09         [ 2]  682 	addw	x, #0x0009
      008343 7F               [ 1]  683 	clr	(x)
                                    684 ;	node_rx_tx.c: 324: for(int i = 0; i < 9; i++){
      008344 0F 04            [ 1]  685 	clr	(0x04, sp)
      008346                        686 00106$:
      008346 7B 04            [ 1]  687 	ld	a, (0x04, sp)
      008348 A1 09            [ 1]  688 	cp	a, #0x09
      00834A 24 15            [ 1]  689 	jrnc	00108$
                                    690 ;	node_rx_tx.c: 325: buf[9] ^= buf[i];
      00834C F6               [ 1]  691 	ld	a, (x)
      00834D 6B 01            [ 1]  692 	ld	(0x01, sp), a
      00834F 90 5F            [ 1]  693 	clrw	y
      008351 7B 04            [ 1]  694 	ld	a, (0x04, sp)
      008353 90 97            [ 1]  695 	ld	yl, a
      008355 72 F9 07         [ 2]  696 	addw	y, (0x07, sp)
      008358 90 F6            [ 1]  697 	ld	a, (y)
      00835A 18 01            [ 1]  698 	xor	a, (0x01, sp)
      00835C F7               [ 1]  699 	ld	(x), a
                                    700 ;	node_rx_tx.c: 324: for(int i = 0; i < 9; i++){
      00835D 0C 04            [ 1]  701 	inc	(0x04, sp)
      00835F 20 E5            [ 2]  702 	jra	00106$
      008361                        703 00108$:
                                    704 ;	node_rx_tx.c: 328: }
      008361 1E 05            [ 2]  705 	ldw	x, (5, sp)
      008363 5B 08            [ 2]  706 	addw	sp, #8
      008365 FC               [ 2]  707 	jp	(x)
                                    708 ;	node_rx_tx.c: 331: void main(void)
                                    709 ;	-----------------------------------------
                                    710 ;	 function main
                                    711 ;	-----------------------------------------
      008366                        712 _main:
      008366 52 50            [ 2]  713 	sub	sp, #80
                                    714 ;	node_rx_tx.c: 337: GPIO_Init();
      008368 CD 80 7C         [ 4]  715 	call	_GPIO_Init
                                    716 ;	node_rx_tx.c: 338: SPI_Init();
      00836B CD 81 0D         [ 4]  717 	call	_SPI_Init
                                    718 ;	node_rx_tx.c: 339: SX1278_Init();  // ends in continuous RX mode (0x85)
      00836E CD 81 6C         [ 4]  719 	call	_SX1278_Init
                                    720 ;	node_rx_tx.c: 341: blink(1);       // startup blink
      008371 A6 01            [ 1]  721 	ld	a, #0x01
      008373 CD 80 48         [ 4]  722 	call	_blink
                                    723 ;	node_rx_tx.c: 343: while(1)
      008376                        724 00116$:
                                    725 ;	node_rx_tx.c: 346: len = SX1278_Receive(rx_buf);
      008376 96               [ 1]  726 	ldw	x, sp
      008377 5C               [ 1]  727 	incw	x
      008378 CD 82 47         [ 4]  728 	call	_SX1278_Receive
                                    729 ;	node_rx_tx.c: 348: if(len > 0)
      00837B 6B 4B            [ 1]  730 	ld	(0x4b, sp), a
      00837D 26 03            [ 1]  731 	jrne	00204$
      00837F CC 84 2C         [ 2]  732 	jp	00114$
      008382                        733 00204$:
                                    734 ;	node_rx_tx.c: 351: if(rx_buf[0] != 0xAA)
      008382 7B 01            [ 1]  735 	ld	a, (0x01, sp)
                                    736 ;	node_rx_tx.c: 355: bool match = true;
                                    737 ;	node_rx_tx.c: 356: for(uint8_t i = 1; i < 7; i++)
      008384 A0 AA            [ 1]  738 	sub	a, #0xaa
      008386 26 EE            [ 1]  739 	jrne	00116$
      008388 4C               [ 1]  740 	inc	a
      008389 6B 4C            [ 1]  741 	ld	(0x4c, sp), a
      00838B 6B 50            [ 1]  742 	ld	(0x50, sp), a
      00838D                        743 00119$:
      00838D 7B 50            [ 1]  744 	ld	a, (0x50, sp)
      00838F A1 07            [ 1]  745 	cp	a, #0x07
      008391 24 29            [ 1]  746 	jrnc	00105$
                                    747 ;	node_rx_tx.c: 358: if(rx_buf[i] != PAIR_ADDR[i-1])
      008393 5F               [ 1]  748 	clrw	x
      008394 7B 50            [ 1]  749 	ld	a, (0x50, sp)
      008396 97               [ 1]  750 	ld	xl, a
      008397 89               [ 2]  751 	pushw	x
      008398 96               [ 1]  752 	ldw	x, sp
      008399 1C 00 03         [ 2]  753 	addw	x, #3
      00839C 72 FB 01         [ 2]  754 	addw	x, (1, sp)
      00839F 1F 4F            [ 2]  755 	ldw	(0x4f, sp), x
      0083A1 5B 02            [ 2]  756 	addw	sp, #2
      0083A3 1E 4D            [ 2]  757 	ldw	x, (0x4d, sp)
      0083A5 F6               [ 1]  758 	ld	a, (x)
      0083A6 6B 4F            [ 1]  759 	ld	(0x4f, sp), a
      0083A8 7B 50            [ 1]  760 	ld	a, (0x50, sp)
      0083AA 4A               [ 1]  761 	dec	a
      0083AB 5F               [ 1]  762 	clrw	x
      0083AC 97               [ 1]  763 	ld	xl, a
      0083AD D6 80 2D         [ 1]  764 	ld	a, (_PAIR_ADDR+0, x)
      0083B0 11 4F            [ 1]  765 	cp	a, (0x4f, sp)
      0083B2 27 04            [ 1]  766 	jreq	00120$
                                    767 ;	node_rx_tx.c: 360: match = false;
      0083B4 0F 4C            [ 1]  768 	clr	(0x4c, sp)
                                    769 ;	node_rx_tx.c: 361: break;
      0083B6 20 04            [ 2]  770 	jra	00105$
      0083B8                        771 00120$:
                                    772 ;	node_rx_tx.c: 356: for(uint8_t i = 1; i < 7; i++)
      0083B8 0C 50            [ 1]  773 	inc	(0x50, sp)
      0083BA 20 D1            [ 2]  774 	jra	00119$
      0083BC                        775 00105$:
                                    776 ;	node_rx_tx.c: 364: if(!match)
      0083BC 0D 4C            [ 1]  777 	tnz	(0x4c, sp)
      0083BE 27 B6            [ 1]  778 	jreq	00116$
                                    779 ;	node_rx_tx.c: 368: if(len < 2)
      0083C0 7B 4B            [ 1]  780 	ld	a, (0x4b, sp)
      0083C2 A1 02            [ 1]  781 	cp	a, #0x02
      0083C4 25 B0            [ 1]  782 	jrc	00116$
                                    783 ;	node_rx_tx.c: 371: uint8_t checksum = 0;
      0083C6 0F 4F            [ 1]  784 	clr	(0x4f, sp)
                                    785 ;	node_rx_tx.c: 372: for(uint8_t i = 0; i < len - 1; i++)
      0083C8 0F 50            [ 1]  786 	clr	(0x50, sp)
      0083CA                        787 00122$:
      0083CA 7B 4B            [ 1]  788 	ld	a, (0x4b, sp)
      0083CC 4A               [ 1]  789 	dec	a
      0083CD 6B 4E            [ 1]  790 	ld	(0x4e, sp), a
      0083CF 7B 50            [ 1]  791 	ld	a, (0x50, sp)
      0083D1 11 4E            [ 1]  792 	cp	a, (0x4e, sp)
      0083D3 24 17            [ 1]  793 	jrnc	00110$
                                    794 ;	node_rx_tx.c: 373: checksum ^= rx_buf[i];
      0083D5 5F               [ 1]  795 	clrw	x
      0083D6 7B 50            [ 1]  796 	ld	a, (0x50, sp)
      0083D8 97               [ 1]  797 	ld	xl, a
      0083D9 89               [ 2]  798 	pushw	x
      0083DA 96               [ 1]  799 	ldw	x, sp
      0083DB 1C 00 03         [ 2]  800 	addw	x, #3
      0083DE 72 FB 01         [ 2]  801 	addw	x, (1, sp)
      0083E1 5B 02            [ 2]  802 	addw	sp, #2
      0083E3 F6               [ 1]  803 	ld	a, (x)
      0083E4 18 4F            [ 1]  804 	xor	a, (0x4f, sp)
      0083E6 6B 4F            [ 1]  805 	ld	(0x4f, sp), a
                                    806 ;	node_rx_tx.c: 372: for(uint8_t i = 0; i < len - 1; i++)
      0083E8 0C 50            [ 1]  807 	inc	(0x50, sp)
      0083EA 20 DE            [ 2]  808 	jra	00122$
      0083EC                        809 00110$:
                                    810 ;	node_rx_tx.c: 375: if(checksum != rx_buf[len-1])
      0083EC 7B 4B            [ 1]  811 	ld	a, (0x4b, sp)
      0083EE 4A               [ 1]  812 	dec	a
      0083EF 6B 4E            [ 1]  813 	ld	(0x4e, sp), a
      0083F1 49               [ 1]  814 	rlc	a
      0083F2 4F               [ 1]  815 	clr	a
      0083F3 A2 00            [ 1]  816 	sbc	a, #0x00
      0083F5 6B 4D            [ 1]  817 	ld	(0x4d, sp), a
      0083F7 96               [ 1]  818 	ldw	x, sp
      0083F8 5C               [ 1]  819 	incw	x
      0083F9 72 FB 4D         [ 2]  820 	addw	x, (0x4d, sp)
      0083FC F6               [ 1]  821 	ld	a, (x)
      0083FD 11 4F            [ 1]  822 	cp	a, (0x4f, sp)
      0083FF 27 03            [ 1]  823 	jreq	00217$
      008401 CC 83 76         [ 2]  824 	jp	00116$
      008404                        825 00217$:
                                    826 ;	node_rx_tx.c: 379: blink(2);  // short blink to indicate RX
      008404 A6 02            [ 1]  827 	ld	a, #0x02
      008406 CD 80 48         [ 4]  828 	call	_blink
                                    829 ;	node_rx_tx.c: 382: handle_packet(rx_buf + 8, 1);
      008409 A6 01            [ 1]  830 	ld	a, #0x01
      00840B 96               [ 1]  831 	ldw	x, sp
      00840C 1C 00 09         [ 2]  832 	addw	x, #9
      00840F CD 82 BA         [ 4]  833 	call	_handle_packet
                                    834 ;	node_rx_tx.c: 385: Prepare_GPIO_Packet((uint8_t*)PAIR_ADDR, packet);
      008412 96               [ 1]  835 	ldw	x, sp
      008413 1C 00 41         [ 2]  836 	addw	x, #65
      008416 89               [ 2]  837 	pushw	x
      008417 89               [ 2]  838 	pushw	x
      008418 AE 80 2D         [ 2]  839 	ldw	x, #(_PAIR_ADDR+0)
      00841B CD 83 06         [ 4]  840 	call	_Prepare_GPIO_Packet
      00841E 85               [ 2]  841 	popw	x
                                    842 ;	node_rx_tx.c: 386: SX1278_Send(packet, 10);
      00841F A6 0A            [ 1]  843 	ld	a, #0x0a
      008421 CD 81 E5         [ 4]  844 	call	_SX1278_Send
                                    845 ;	node_rx_tx.c: 388: SX1278_SetRxMode();
      008424 CD 82 B2         [ 4]  846 	call	_SX1278_SetRxMode
                                    847 ;	node_rx_tx.c: 389: blink(1);  // indicate response sent
      008427 A6 01            [ 1]  848 	ld	a, #0x01
      008429 CD 80 48         [ 4]  849 	call	_blink
      00842C                        850 00114$:
                                    851 ;	node_rx_tx.c: 393: delay(10);
      00842C AE 00 0A         [ 2]  852 	ldw	x, #0x000a
      00842F CD 80 34         [ 4]  853 	call	_delay
                                    854 ;	node_rx_tx.c: 395: }
      008432 CC 83 76         [ 2]  855 	jp	00116$
                                    856 	.area CODE
                                    857 	.area CONST
                                    858 	.area CONST
      00802D                        859 _PAIR_ADDR:
      00802D 00                     860 	.db #0x00	; 0
      00802E 00                     861 	.db #0x00	; 0
      00802F 00                     862 	.db #0x00	; 0
      008030 00                     863 	.db #0x00	; 0
      008031 00                     864 	.db #0x00	; 0
      008032 FF                     865 	.db #0xff	; 255
                                    866 	.area CODE
                                    867 	.area INITIALIZER
      008033                        868 __xinit__last_data:
      008033 FF                     869 	.db #0xff	; 255
                                    870 	.area CABS (ABS)
