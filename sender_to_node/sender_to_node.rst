                                      1 ;--------------------------------------------------------
                                      2 ; File Created by SDCC : free open source ISO C Compiler
                                      3 ; Version 4.5.0 #15242 (Linux)
                                      4 ;--------------------------------------------------------
                                      5 	.module sender_to_node
                                      6 	
                                      7 ;--------------------------------------------------------
                                      8 ; Public variables in this module
                                      9 ;--------------------------------------------------------
                                     10 	.globl _PAIR_ADDR
                                     11 	.globl _main
                                     12 	.globl _Prepare_GPIO_Packet
                                     13 	.globl _handle_packet
                                     14 	.globl _SX1278_SendAndWait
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
      008007 CD 84 DD         [ 4]   70 	call	___sdcc_external_startup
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
      008004 CC 83 B4         [ 2]  100 	jp	_main
                                    101 ;	return from main will return to caller
                                    102 ;--------------------------------------------------------
                                    103 ; code
                                    104 ;--------------------------------------------------------
                                    105 	.area CODE
                                    106 ;	sender_to_node.c: 50: void delay(uint16_t t)
                                    107 ;	-----------------------------------------
                                    108 ;	 function delay
                                    109 ;	-----------------------------------------
      008034                        110 _delay:
      008034 89               [ 2]  111 	pushw	x
                                    112 ;	sender_to_node.c: 53: for(i=0;i<t;i++)
      008035 5F               [ 1]  113 	clrw	x
      008036                        114 00107$:
      008036 13 01            [ 2]  115 	cpw	x, (0x01, sp)
      008038 24 0B            [ 1]  116 	jrnc	00109$
                                    117 ;	sender_to_node.c: 54: for(j=0;j<120;j++);
      00803A 90 AE 00 78      [ 2]  118 	ldw	y, #0x0078
      00803E                        119 00105$:
      00803E 90 5A            [ 2]  120 	decw	y
      008040 26 FC            [ 1]  121 	jrne	00105$
                                    122 ;	sender_to_node.c: 53: for(i=0;i<t;i++)
      008042 5C               [ 1]  123 	incw	x
      008043 20 F1            [ 2]  124 	jra	00107$
      008045                        125 00109$:
                                    126 ;	sender_to_node.c: 55: }
      008045 5B 02            [ 2]  127 	addw	sp, #2
      008047 81               [ 4]  128 	ret
                                    129 ;	sender_to_node.c: 57: void blink(uint8_t count)
                                    130 ;	-----------------------------------------
                                    131 ;	 function blink
                                    132 ;	-----------------------------------------
      008048                        133 _blink:
      008048 52 02            [ 2]  134 	sub	sp, #2
      00804A 6B 01            [ 1]  135 	ld	(0x01, sp), a
                                    136 ;	sender_to_node.c: 59: for(uint8_t i = 0; i < count; i++)
      00804C 0F 02            [ 1]  137 	clr	(0x02, sp)
      00804E                        138 00103$:
      00804E 7B 02            [ 1]  139 	ld	a, (0x02, sp)
      008050 11 01            [ 1]  140 	cp	a, (0x01, sp)
      008052 24 20            [ 1]  141 	jrnc	00101$
                                    142 ;	sender_to_node.c: 61: GPIOA_ODR |= (1<<1) | (1<<2) | (1<<3);  // HIGH
      008054 C6 50 00         [ 1]  143 	ld	a, 0x5000
      008057 AA 0E            [ 1]  144 	or	a, #0x0e
      008059 C7 50 00         [ 1]  145 	ld	0x5000, a
                                    146 ;	sender_to_node.c: 62: delay(1500);
      00805C AE 05 DC         [ 2]  147 	ldw	x, #0x05dc
      00805F CD 80 34         [ 4]  148 	call	_delay
                                    149 ;	sender_to_node.c: 64: GPIOA_ODR &= ~((1<<1) | (1<<2) | (1<<3)); // LOW
      008062 C6 50 00         [ 1]  150 	ld	a, 0x5000
      008065 A4 F1            [ 1]  151 	and	a, #0xf1
      008067 C7 50 00         [ 1]  152 	ld	0x5000, a
                                    153 ;	sender_to_node.c: 65: delay(1500);
      00806A AE 05 DC         [ 2]  154 	ldw	x, #0x05dc
      00806D CD 80 34         [ 4]  155 	call	_delay
                                    156 ;	sender_to_node.c: 59: for(uint8_t i = 0; i < count; i++)
      008070 0C 02            [ 1]  157 	inc	(0x02, sp)
      008072 20 DA            [ 2]  158 	jra	00103$
      008074                        159 00101$:
                                    160 ;	sender_to_node.c: 67: delay(2000);
      008074 AE 07 D0         [ 2]  161 	ldw	x, #0x07d0
      008077 5B 02            [ 2]  162 	addw	sp, #2
                                    163 ;	sender_to_node.c: 68: }
      008079 CC 80 34         [ 2]  164 	jp	_delay
                                    165 ;	sender_to_node.c: 72: void GPIO_Init(void)
                                    166 ;	-----------------------------------------
                                    167 ;	 function GPIO_Init
                                    168 ;	-----------------------------------------
      00807C                        169 _GPIO_Init:
                                    170 ;	sender_to_node.c: 75: GPIOA_DDR |= (1<<1) | (1<<2) | (1<<3);  // Output
      00807C C6 50 02         [ 1]  171 	ld	a, 0x5002
      00807F AA 0E            [ 1]  172 	or	a, #0x0e
      008081 C7 50 02         [ 1]  173 	ld	0x5002, a
                                    174 ;	sender_to_node.c: 76: GPIOA_CR1 |= (1<<1) | (1<<2) | (1<<3);  // Push-pull
      008084 C6 50 03         [ 1]  175 	ld	a, 0x5003
      008087 AA 0E            [ 1]  176 	or	a, #0x0e
      008089 C7 50 03         [ 1]  177 	ld	0x5003, a
                                    178 ;	sender_to_node.c: 77: GPIOA_ODR &= ~((1<<1) | (1<<2) | (1<<3)); // Init low
      00808C C6 50 00         [ 1]  179 	ld	a, 0x5000
      00808F A4 F1            [ 1]  180 	and	a, #0xf1
      008091 C7 50 00         [ 1]  181 	ld	0x5000, a
                                    182 ;	sender_to_node.c: 80: GPIOD_DDR &= ~((1<<1) | (1<<2) | (1<<3)); // INPUT
      008094 C6 50 11         [ 1]  183 	ld	a, 0x5011
      008097 A4 F1            [ 1]  184 	and	a, #0xf1
      008099 C7 50 11         [ 1]  185 	ld	0x5011, a
                                    186 ;	sender_to_node.c: 81: GPIOD_CR1 |=  ((1<<1) | (1<<2) | (1<<3)); // Pull-up
      00809C C6 50 12         [ 1]  187 	ld	a, 0x5012
      00809F AA 0E            [ 1]  188 	or	a, #0x0e
      0080A1 C7 50 12         [ 1]  189 	ld	0x5012, a
                                    190 ;	sender_to_node.c: 85: GPIOD_DDR |= (1<<4) | (1<<5) | (1<<6);   // OUTPUT
      0080A4 C6 50 11         [ 1]  191 	ld	a, 0x5011
      0080A7 AA 70            [ 1]  192 	or	a, #0x70
      0080A9 C7 50 11         [ 1]  193 	ld	0x5011, a
                                    194 ;	sender_to_node.c: 86: GPIOD_CR1 |= (1<<4) | (1<<5) | (1<<6);   // Push-pull
      0080AC C6 50 12         [ 1]  195 	ld	a, 0x5012
      0080AF AA 70            [ 1]  196 	or	a, #0x70
      0080B1 C7 50 12         [ 1]  197 	ld	0x5012, a
                                    198 ;	sender_to_node.c: 87: GPIOD_ODR &= ~((1<<4) | (1<<5) | (1<<6)); // LOW
      0080B4 C6 50 0F         [ 1]  199 	ld	a, 0x500f
      0080B7 A4 8F            [ 1]  200 	and	a, #0x8f
      0080B9 C7 50 0F         [ 1]  201 	ld	0x500f, a
                                    202 ;	sender_to_node.c: 90: GPIOB_DDR |= (1<<4) | (1<<5);   // OUTPUT
      0080BC C6 50 08         [ 1]  203 	ld	a, 0x5008
      0080BF AA 30            [ 1]  204 	or	a, #0x30
      0080C1 C7 50 08         [ 1]  205 	ld	0x5008, a
                                    206 ;	sender_to_node.c: 91: GPIOB_CR1 |= (1<<4) | (1<<5);   // Push-pull
      0080C4 C6 50 09         [ 1]  207 	ld	a, 0x5009
      0080C7 AA 30            [ 1]  208 	or	a, #0x30
      0080C9 C7 50 09         [ 1]  209 	ld	0x5009, a
                                    210 ;	sender_to_node.c: 92: GPIOB_ODR &= ~((1<<4) | (1<<5)); // LOW
      0080CC C6 50 06         [ 1]  211 	ld	a, 0x5006
      0080CF A4 CF            [ 1]  212 	and	a, #0xcf
      0080D1 C7 50 06         [ 1]  213 	ld	0x5006, a
                                    214 ;	sender_to_node.c: 96: GPIOC_DDR |= (1<<NSS_PIN);
      0080D4 72 18 50 0C      [ 1]  215 	bset	0x500c, #4
                                    216 ;	sender_to_node.c: 97: GPIOC_CR1 |= (1<<NSS_PIN);
      0080D8 72 18 50 0D      [ 1]  217 	bset	0x500d, #4
                                    218 ;	sender_to_node.c: 98: GPIOC_ODR |= (1<<NSS_PIN);
      0080DC 72 18 50 0A      [ 1]  219 	bset	0x500a, #4
                                    220 ;	sender_to_node.c: 101: GPIOC_DDR |= (1<<5) | (1<<6);   // SCK + MOSI OUTPUT
      0080E0 C6 50 0C         [ 1]  221 	ld	a, 0x500c
      0080E3 AA 60            [ 1]  222 	or	a, #0x60
      0080E5 C7 50 0C         [ 1]  223 	ld	0x500c, a
                                    224 ;	sender_to_node.c: 102: GPIOC_CR1 |= (1<<5) | (1<<6);
      0080E8 C6 50 0D         [ 1]  225 	ld	a, 0x500d
      0080EB AA 60            [ 1]  226 	or	a, #0x60
      0080ED C7 50 0D         [ 1]  227 	ld	0x500d, a
                                    228 ;	sender_to_node.c: 103: GPIOC_DDR &= ~(1<<7);           // MISO INPUT
      0080F0 72 1F 50 0C      [ 1]  229 	bres	0x500c, #7
                                    230 ;	sender_to_node.c: 104: GPIOC_CR1 |= (1<<7);
      0080F4 72 1E 50 0D      [ 1]  231 	bset	0x500d, #7
                                    232 ;	sender_to_node.c: 107: GPIOC_DDR |= (1<<RESET_PIN);
      0080F8 72 16 50 0C      [ 1]  233 	bset	0x500c, #3
                                    234 ;	sender_to_node.c: 108: GPIOC_CR1 |= (1<<RESET_PIN);
      0080FC 72 16 50 0D      [ 1]  235 	bset	0x500d, #3
                                    236 ;	sender_to_node.c: 109: GPIOC_ODR |= (1<<RESET_PIN);
      008100 72 16 50 0A      [ 1]  237 	bset	0x500a, #3
                                    238 ;	sender_to_node.c: 111: }
      008104 81               [ 4]  239 	ret
                                    240 ;	sender_to_node.c: 115: void SPI_Init(void)
                                    241 ;	-----------------------------------------
                                    242 ;	 function SPI_Init
                                    243 ;	-----------------------------------------
      008105                        244 _SPI_Init:
                                    245 ;	sender_to_node.c: 117: SPI_CR1 = 0x74;  // Master, SPE enable, f/16
      008105 35 74 52 00      [ 1]  246 	mov	0x5200+0, #0x74
                                    247 ;	sender_to_node.c: 118: SPI_CR2 = 0x03;  // Software NSS
      008109 35 03 52 01      [ 1]  248 	mov	0x5201+0, #0x03
                                    249 ;	sender_to_node.c: 119: }
      00810D 81               [ 4]  250 	ret
                                    251 ;	sender_to_node.c: 123: uint8_t SPI_Transfer(uint8_t data)
                                    252 ;	-----------------------------------------
                                    253 ;	 function SPI_Transfer
                                    254 ;	-----------------------------------------
      00810E                        255 _SPI_Transfer:
                                    256 ;	sender_to_node.c: 125: SPI_DR = data;
      00810E C7 52 04         [ 1]  257 	ld	0x5204, a
                                    258 ;	sender_to_node.c: 126: while(!(SPI_SR & (1<<1)));  // Wait TXE
      008111                        259 00101$:
      008111 72 03 52 03 FB   [ 2]  260 	btjf	0x5203, #1, 00101$
                                    261 ;	sender_to_node.c: 127: while(!(SPI_SR & (1<<0)));  // Wait RXNE
      008116                        262 00104$:
      008116 72 01 52 03 FB   [ 2]  263 	btjf	0x5203, #0, 00104$
                                    264 ;	sender_to_node.c: 128: return SPI_DR;
      00811B C6 52 04         [ 1]  265 	ld	a, 0x5204
                                    266 ;	sender_to_node.c: 129: }
      00811E 81               [ 4]  267 	ret
                                    268 ;	sender_to_node.c: 133: void SX1278_Write(uint8_t addr, uint8_t data)
                                    269 ;	-----------------------------------------
                                    270 ;	 function SX1278_Write
                                    271 ;	-----------------------------------------
      00811F                        272 _SX1278_Write:
      00811F 97               [ 1]  273 	ld	xl, a
                                    274 ;	sender_to_node.c: 135: GPIOC_ODR &= ~(1<<NSS_PIN);
      008120 72 19 50 0A      [ 1]  275 	bres	0x500a, #4
                                    276 ;	sender_to_node.c: 136: SPI_Transfer(addr | 0x80); // write mode
      008124 9F               [ 1]  277 	ld	a, xl
      008125 AA 80            [ 1]  278 	or	a, #0x80
      008127 CD 81 0E         [ 4]  279 	call	_SPI_Transfer
                                    280 ;	sender_to_node.c: 137: SPI_Transfer(data);
      00812A 7B 03            [ 1]  281 	ld	a, (0x03, sp)
      00812C CD 81 0E         [ 4]  282 	call	_SPI_Transfer
                                    283 ;	sender_to_node.c: 138: GPIOC_ODR |= (1<<NSS_PIN);
      00812F C6 50 0A         [ 1]  284 	ld	a, 0x500a
      008132 AA 10            [ 1]  285 	or	a, #0x10
      008134 C7 50 0A         [ 1]  286 	ld	0x500a, a
                                    287 ;	sender_to_node.c: 139: }
      008137 85               [ 2]  288 	popw	x
      008138 84               [ 1]  289 	pop	a
      008139 FC               [ 2]  290 	jp	(x)
                                    291 ;	sender_to_node.c: 141: uint8_t SX1278_Read(uint8_t addr)
                                    292 ;	-----------------------------------------
                                    293 ;	 function SX1278_Read
                                    294 ;	-----------------------------------------
      00813A                        295 _SX1278_Read:
      00813A 97               [ 1]  296 	ld	xl, a
                                    297 ;	sender_to_node.c: 144: GPIOC_ODR &= ~(1<<NSS_PIN);
      00813B 72 19 50 0A      [ 1]  298 	bres	0x500a, #4
                                    299 ;	sender_to_node.c: 145: SPI_Transfer(addr & 0x7F); // read mode
      00813F 9F               [ 1]  300 	ld	a, xl
      008140 A4 7F            [ 1]  301 	and	a, #0x7f
      008142 CD 81 0E         [ 4]  302 	call	_SPI_Transfer
                                    303 ;	sender_to_node.c: 146: val = SPI_Transfer(0x00);
      008145 4F               [ 1]  304 	clr	a
      008146 CD 81 0E         [ 4]  305 	call	_SPI_Transfer
      008149 97               [ 1]  306 	ld	xl, a
                                    307 ;	sender_to_node.c: 147: GPIOC_ODR |= (1<<NSS_PIN);
      00814A 72 18 50 0A      [ 1]  308 	bset	0x500a, #4
                                    309 ;	sender_to_node.c: 148: return val;
      00814E 9F               [ 1]  310 	ld	a, xl
                                    311 ;	sender_to_node.c: 149: }
      00814F 81               [ 4]  312 	ret
                                    313 ;	sender_to_node.c: 153: void SX1278_Reset(void)
                                    314 ;	-----------------------------------------
                                    315 ;	 function SX1278_Reset
                                    316 ;	-----------------------------------------
      008150                        317 _SX1278_Reset:
                                    318 ;	sender_to_node.c: 155: GPIOC_ODR &= ~(1<<RESET_PIN);
      008150 72 17 50 0A      [ 1]  319 	bres	0x500a, #3
                                    320 ;	sender_to_node.c: 156: delay(200);
      008154 AE 00 C8         [ 2]  321 	ldw	x, #0x00c8
      008157 CD 80 34         [ 4]  322 	call	_delay
                                    323 ;	sender_to_node.c: 157: GPIOC_ODR |= (1<<RESET_PIN);
      00815A 72 16 50 0A      [ 1]  324 	bset	0x500a, #3
                                    325 ;	sender_to_node.c: 158: delay(200);
      00815E AE 00 C8         [ 2]  326 	ldw	x, #0x00c8
                                    327 ;	sender_to_node.c: 159: }
      008161 CC 80 34         [ 2]  328 	jp	_delay
                                    329 ;	sender_to_node.c: 163: void SX1278_Init(void)
                                    330 ;	-----------------------------------------
                                    331 ;	 function SX1278_Init
                                    332 ;	-----------------------------------------
      008164                        333 _SX1278_Init:
                                    334 ;	sender_to_node.c: 165: SX1278_Reset();
      008164 CD 81 50         [ 4]  335 	call	_SX1278_Reset
                                    336 ;	sender_to_node.c: 167: SX1278_Write(0x01,0x80); // Sleep
      008167 4B 80            [ 1]  337 	push	#0x80
      008169 A6 01            [ 1]  338 	ld	a, #0x01
      00816B CD 81 1F         [ 4]  339 	call	_SX1278_Write
                                    340 ;	sender_to_node.c: 168: delay(50);
      00816E AE 00 32         [ 2]  341 	ldw	x, #0x0032
      008171 CD 80 34         [ 4]  342 	call	_delay
                                    343 ;	sender_to_node.c: 170: SX1278_Write(0x01,0x81); // Standby
      008174 4B 81            [ 1]  344 	push	#0x81
      008176 A6 01            [ 1]  345 	ld	a, #0x01
      008178 CD 81 1F         [ 4]  346 	call	_SX1278_Write
                                    347 ;	sender_to_node.c: 171: delay(50);
      00817B AE 00 32         [ 2]  348 	ldw	x, #0x0032
      00817E CD 80 34         [ 4]  349 	call	_delay
                                    350 ;	sender_to_node.c: 175: SX1278_Write(0x06,0x6C);
      008181 4B 6C            [ 1]  351 	push	#0x6c
      008183 A6 06            [ 1]  352 	ld	a, #0x06
      008185 CD 81 1F         [ 4]  353 	call	_SX1278_Write
                                    354 ;	sender_to_node.c: 176: SX1278_Write(0x07,0x80);
      008188 4B 80            [ 1]  355 	push	#0x80
      00818A A6 07            [ 1]  356 	ld	a, #0x07
      00818C CD 81 1F         [ 4]  357 	call	_SX1278_Write
                                    358 ;	sender_to_node.c: 177: SX1278_Write(0x08,0x00);
      00818F 4B 00            [ 1]  359 	push	#0x00
      008191 A6 08            [ 1]  360 	ld	a, #0x08
      008193 CD 81 1F         [ 4]  361 	call	_SX1278_Write
                                    362 ;	sender_to_node.c: 180: SX1278_Write(0x09, 0x8F);
      008196 4B 8F            [ 1]  363 	push	#0x8f
      008198 A6 09            [ 1]  364 	ld	a, #0x09
      00819A CD 81 1F         [ 4]  365 	call	_SX1278_Write
                                    366 ;	sender_to_node.c: 181: SX1278_Write(0x4D, 0x87);  // enables +20 dBm
      00819D 4B 87            [ 1]  367 	push	#0x87
      00819F A6 4D            [ 1]  368 	ld	a, #0x4d
      0081A1 CD 81 1F         [ 4]  369 	call	_SX1278_Write
                                    370 ;	sender_to_node.c: 184: SX1278_Write(0x0E,0x00);
      0081A4 4B 00            [ 1]  371 	push	#0x00
      0081A6 A6 0E            [ 1]  372 	ld	a, #0x0e
      0081A8 CD 81 1F         [ 4]  373 	call	_SX1278_Write
                                    374 ;	sender_to_node.c: 185: SX1278_Write(0x0F,0x00);
      0081AB 4B 00            [ 1]  375 	push	#0x00
      0081AD A6 0F            [ 1]  376 	ld	a, #0x0f
      0081AF CD 81 1F         [ 4]  377 	call	_SX1278_Write
                                    378 ;	sender_to_node.c: 188: SX1278_Write(0x1D,0x72);
      0081B2 4B 72            [ 1]  379 	push	#0x72
      0081B4 A6 1D            [ 1]  380 	ld	a, #0x1d
      0081B6 CD 81 1F         [ 4]  381 	call	_SX1278_Write
                                    382 ;	sender_to_node.c: 189: SX1278_Write(0x1E,0x74);
      0081B9 4B 74            [ 1]  383 	push	#0x74
      0081BB A6 1E            [ 1]  384 	ld	a, #0x1e
      0081BD CD 81 1F         [ 4]  385 	call	_SX1278_Write
                                    386 ;	sender_to_node.c: 192: SX1278_Write(0x20,0x00);
      0081C0 4B 00            [ 1]  387 	push	#0x00
      0081C2 A6 20            [ 1]  388 	ld	a, #0x20
      0081C4 CD 81 1F         [ 4]  389 	call	_SX1278_Write
                                    390 ;	sender_to_node.c: 193: SX1278_Write(0x21,0x08);
      0081C7 4B 08            [ 1]  391 	push	#0x08
      0081C9 A6 21            [ 1]  392 	ld	a, #0x21
      0081CB CD 81 1F         [ 4]  393 	call	_SX1278_Write
                                    394 ;	sender_to_node.c: 196: SX1278_Write(0x22,64);
      0081CE 4B 40            [ 1]  395 	push	#0x40
      0081D0 A6 22            [ 1]  396 	ld	a, #0x22
      0081D2 CD 81 1F         [ 4]  397 	call	_SX1278_Write
                                    398 ;	sender_to_node.c: 199: SX1278_Write(0x1E, 0x74 | 0x04);
      0081D5 4B 74            [ 1]  399 	push	#0x74
      0081D7 A6 1E            [ 1]  400 	ld	a, #0x1e
      0081D9 CD 81 1F         [ 4]  401 	call	_SX1278_Write
                                    402 ;	sender_to_node.c: 200: }
      0081DC 81               [ 4]  403 	ret
                                    404 ;	sender_to_node.c: 204: void SX1278_Send(uint8_t *data, uint8_t len)
                                    405 ;	-----------------------------------------
                                    406 ;	 function SX1278_Send
                                    407 ;	-----------------------------------------
      0081DD                        408 _SX1278_Send:
      0081DD 52 04            [ 2]  409 	sub	sp, #4
      0081DF 1F 02            [ 2]  410 	ldw	(0x02, sp), x
      0081E1 6B 01            [ 1]  411 	ld	(0x01, sp), a
                                    412 ;	sender_to_node.c: 208: SX1278_Write(0x01,0x81); // Standby
      0081E3 4B 81            [ 1]  413 	push	#0x81
      0081E5 A6 01            [ 1]  414 	ld	a, #0x01
      0081E7 CD 81 1F         [ 4]  415 	call	_SX1278_Write
                                    416 ;	sender_to_node.c: 209: SX1278_Write(0x0D,0x00); // FIFO addr
      0081EA 4B 00            [ 1]  417 	push	#0x00
      0081EC A6 0D            [ 1]  418 	ld	a, #0x0d
      0081EE CD 81 1F         [ 4]  419 	call	_SX1278_Write
                                    420 ;	sender_to_node.c: 211: for(uint8_t i=0;i<len;i++)
      0081F1 0F 04            [ 1]  421 	clr	(0x04, sp)
      0081F3                        422 00108$:
      0081F3 7B 04            [ 1]  423 	ld	a, (0x04, sp)
      0081F5 11 01            [ 1]  424 	cp	a, (0x01, sp)
      0081F7 24 11            [ 1]  425 	jrnc	00101$
                                    426 ;	sender_to_node.c: 212: SX1278_Write(0x00,data[i]);
      0081F9 5F               [ 1]  427 	clrw	x
      0081FA 7B 04            [ 1]  428 	ld	a, (0x04, sp)
      0081FC 97               [ 1]  429 	ld	xl, a
      0081FD 72 FB 02         [ 2]  430 	addw	x, (0x02, sp)
      008200 F6               [ 1]  431 	ld	a, (x)
      008201 88               [ 1]  432 	push	a
      008202 4F               [ 1]  433 	clr	a
      008203 CD 81 1F         [ 4]  434 	call	_SX1278_Write
                                    435 ;	sender_to_node.c: 211: for(uint8_t i=0;i<len;i++)
      008206 0C 04            [ 1]  436 	inc	(0x04, sp)
      008208 20 E9            [ 2]  437 	jra	00108$
      00820A                        438 00101$:
                                    439 ;	sender_to_node.c: 214: SX1278_Write(0x22,len);   // Payload length
      00820A 7B 01            [ 1]  440 	ld	a, (0x01, sp)
      00820C 88               [ 1]  441 	push	a
      00820D A6 22            [ 1]  442 	ld	a, #0x22
      00820F CD 81 1F         [ 4]  443 	call	_SX1278_Write
                                    444 ;	sender_to_node.c: 215: SX1278_Write(0x01,0x83);  // TX mode
      008212 4B 83            [ 1]  445 	push	#0x83
      008214 A6 01            [ 1]  446 	ld	a, #0x01
      008216 CD 81 1F         [ 4]  447 	call	_SX1278_Write
                                    448 ;	sender_to_node.c: 218: while(!(SX1278_Read(0x12) & 0x08))
      008219 5F               [ 1]  449 	clrw	x
      00821A                        450 00104$:
      00821A 89               [ 2]  451 	pushw	x
      00821B A6 12            [ 1]  452 	ld	a, #0x12
      00821D CD 81 3A         [ 4]  453 	call	_SX1278_Read
      008220 85               [ 2]  454 	popw	x
      008221 A5 08            [ 1]  455 	bcp	a, #0x08
      008223 26 10            [ 1]  456 	jrne	00106$
                                    457 ;	sender_to_node.c: 220: delay(1);
      008225 89               [ 2]  458 	pushw	x
      008226 5F               [ 1]  459 	clrw	x
      008227 5C               [ 1]  460 	incw	x
      008228 CD 80 34         [ 4]  461 	call	_delay
      00822B 85               [ 2]  462 	popw	x
                                    463 ;	sender_to_node.c: 221: if(timeout++ > 3000) break;
      00822C 90 93            [ 1]  464 	ldw	y, x
      00822E 5C               [ 1]  465 	incw	x
      00822F 90 A3 0B B8      [ 2]  466 	cpw	y, #0x0bb8
      008233 23 E5            [ 2]  467 	jrule	00104$
      008235                        468 00106$:
                                    469 ;	sender_to_node.c: 224: SX1278_Write(0x12,0x08); // clear flag
      008235 4B 08            [ 1]  470 	push	#0x08
      008237 A6 12            [ 1]  471 	ld	a, #0x12
      008239 CD 81 1F         [ 4]  472 	call	_SX1278_Write
                                    473 ;	sender_to_node.c: 225: }
      00823C 5B 04            [ 2]  474 	addw	sp, #4
      00823E 81               [ 4]  475 	ret
                                    476 ;	sender_to_node.c: 229: uint8_t SX1278_Receive(uint8_t *buf)
                                    477 ;	-----------------------------------------
                                    478 ;	 function SX1278_Receive
                                    479 ;	-----------------------------------------
      00823F                        480 _SX1278_Receive:
      00823F 52 04            [ 2]  481 	sub	sp, #4
      008241 1F 02            [ 2]  482 	ldw	(0x02, sp), x
                                    483 ;	sender_to_node.c: 232: uint8_t irq = SX1278_Read(0x12);
      008243 A6 12            [ 1]  484 	ld	a, #0x12
      008245 CD 81 3A         [ 4]  485 	call	_SX1278_Read
                                    486 ;	sender_to_node.c: 235: if (!(irq & 0x40)) {      // RX_DONE flag not set
      008248 A5 40            [ 1]  487 	bcp	a, #0x40
      00824A 26 11            [ 1]  488 	jrne	00102$
                                    489 ;	sender_to_node.c: 236: SX1278_Write(0x12, 0xFF); // Clear any stale flags
      00824C 4B FF            [ 1]  490 	push	#0xff
      00824E A6 12            [ 1]  491 	ld	a, #0x12
      008250 CD 81 1F         [ 4]  492 	call	_SX1278_Write
                                    493 ;	sender_to_node.c: 237: SX1278_Write(0x0D, 0x00); // Reset FIFO pointer
      008253 4B 00            [ 1]  494 	push	#0x00
      008255 A6 0D            [ 1]  495 	ld	a, #0x0d
      008257 CD 81 1F         [ 4]  496 	call	_SX1278_Write
                                    497 ;	sender_to_node.c: 238: return 0;               // No new packet
      00825A 4F               [ 1]  498 	clr	a
      00825B 20 3C            [ 2]  499 	jra	00107$
      00825D                        500 00102$:
                                    501 ;	sender_to_node.c: 242: uint8_t len = SX1278_Read(0x13);
      00825D A6 13            [ 1]  502 	ld	a, #0x13
      00825F CD 81 3A         [ 4]  503 	call	_SX1278_Read
      008262 6B 01            [ 1]  504 	ld	(0x01, sp), a
                                    505 ;	sender_to_node.c: 245: uint8_t addr = SX1278_Read(0x10);
      008264 A6 10            [ 1]  506 	ld	a, #0x10
      008266 CD 81 3A         [ 4]  507 	call	_SX1278_Read
                                    508 ;	sender_to_node.c: 246: SX1278_Write(0x0D, addr);
      008269 88               [ 1]  509 	push	a
      00826A A6 0D            [ 1]  510 	ld	a, #0x0d
      00826C CD 81 1F         [ 4]  511 	call	_SX1278_Write
                                    512 ;	sender_to_node.c: 249: for (uint8_t i = 0; i < len; i++) {
      00826F 0F 04            [ 1]  513 	clr	(0x04, sp)
      008271                        514 00105$:
      008271 7B 04            [ 1]  515 	ld	a, (0x04, sp)
      008273 11 01            [ 1]  516 	cp	a, (0x01, sp)
      008275 24 12            [ 1]  517 	jrnc	00103$
                                    518 ;	sender_to_node.c: 250: buf[i] = SX1278_Read(0x00);
      008277 5F               [ 1]  519 	clrw	x
      008278 7B 04            [ 1]  520 	ld	a, (0x04, sp)
      00827A 97               [ 1]  521 	ld	xl, a
      00827B 72 FB 02         [ 2]  522 	addw	x, (0x02, sp)
      00827E 89               [ 2]  523 	pushw	x
      00827F 4F               [ 1]  524 	clr	a
      008280 CD 81 3A         [ 4]  525 	call	_SX1278_Read
      008283 85               [ 2]  526 	popw	x
      008284 F7               [ 1]  527 	ld	(x), a
                                    528 ;	sender_to_node.c: 249: for (uint8_t i = 0; i < len; i++) {
      008285 0C 04            [ 1]  529 	inc	(0x04, sp)
      008287 20 E8            [ 2]  530 	jra	00105$
      008289                        531 00103$:
                                    532 ;	sender_to_node.c: 254: SX1278_Write(0x12, 0xFF);
      008289 4B FF            [ 1]  533 	push	#0xff
      00828B A6 12            [ 1]  534 	ld	a, #0x12
      00828D CD 81 1F         [ 4]  535 	call	_SX1278_Write
                                    536 ;	sender_to_node.c: 255: SX1278_Write(0x0D, 0x00);
      008290 4B 00            [ 1]  537 	push	#0x00
      008292 A6 0D            [ 1]  538 	ld	a, #0x0d
      008294 CD 81 1F         [ 4]  539 	call	_SX1278_Write
                                    540 ;	sender_to_node.c: 257: return len; // Return number of bytes received
      008297 7B 01            [ 1]  541 	ld	a, (0x01, sp)
      008299                        542 00107$:
                                    543 ;	sender_to_node.c: 258: }
      008299 5B 04            [ 2]  544 	addw	sp, #4
      00829B 81               [ 4]  545 	ret
                                    546 ;	sender_to_node.c: 262: void SX1278_SendAndWait(uint8_t *data, uint8_t len)
                                    547 ;	-----------------------------------------
                                    548 ;	 function SX1278_SendAndWait
                                    549 ;	-----------------------------------------
      00829C                        550 _SX1278_SendAndWait:
      00829C 52 04            [ 2]  551 	sub	sp, #4
      00829E 1F 02            [ 2]  552 	ldw	(0x02, sp), x
      0082A0 6B 01            [ 1]  553 	ld	(0x01, sp), a
                                    554 ;	sender_to_node.c: 265: SX1278_Write(0x01, 0x81);  
      0082A2 4B 81            [ 1]  555 	push	#0x81
      0082A4 A6 01            [ 1]  556 	ld	a, #0x01
      0082A6 CD 81 1F         [ 4]  557 	call	_SX1278_Write
                                    558 ;	sender_to_node.c: 266: SX1278_Write(0x0D, 0x00);  // FIFO addr
      0082A9 4B 00            [ 1]  559 	push	#0x00
      0082AB A6 0D            [ 1]  560 	ld	a, #0x0d
      0082AD CD 81 1F         [ 4]  561 	call	_SX1278_Write
                                    562 ;	sender_to_node.c: 269: for(uint8_t i = 0; i < len; i++)
      0082B0 0F 04            [ 1]  563 	clr	(0x04, sp)
      0082B2                        564 00108$:
      0082B2 7B 04            [ 1]  565 	ld	a, (0x04, sp)
      0082B4 11 01            [ 1]  566 	cp	a, (0x01, sp)
      0082B6 24 11            [ 1]  567 	jrnc	00101$
                                    568 ;	sender_to_node.c: 270: SX1278_Write(0x00, data[i]);
      0082B8 5F               [ 1]  569 	clrw	x
      0082B9 7B 04            [ 1]  570 	ld	a, (0x04, sp)
      0082BB 97               [ 1]  571 	ld	xl, a
      0082BC 72 FB 02         [ 2]  572 	addw	x, (0x02, sp)
      0082BF F6               [ 1]  573 	ld	a, (x)
      0082C0 88               [ 1]  574 	push	a
      0082C1 4F               [ 1]  575 	clr	a
      0082C2 CD 81 1F         [ 4]  576 	call	_SX1278_Write
                                    577 ;	sender_to_node.c: 269: for(uint8_t i = 0; i < len; i++)
      0082C5 0C 04            [ 1]  578 	inc	(0x04, sp)
      0082C7 20 E9            [ 2]  579 	jra	00108$
      0082C9                        580 00101$:
                                    581 ;	sender_to_node.c: 272: SX1278_Write(0x22, len);   // Payload length
      0082C9 7B 01            [ 1]  582 	ld	a, (0x01, sp)
      0082CB 88               [ 1]  583 	push	a
      0082CC A6 22            [ 1]  584 	ld	a, #0x22
      0082CE CD 81 1F         [ 4]  585 	call	_SX1278_Write
                                    586 ;	sender_to_node.c: 273: SX1278_Write(0x01, 0x83);  // TX mode
      0082D1 4B 83            [ 1]  587 	push	#0x83
      0082D3 A6 01            [ 1]  588 	ld	a, #0x01
      0082D5 CD 81 1F         [ 4]  589 	call	_SX1278_Write
                                    590 ;	sender_to_node.c: 277: while(!(SX1278_Read(0x12) & 0x08))  // TX_DONE flag
      0082D8 5F               [ 1]  591 	clrw	x
      0082D9                        592 00104$:
      0082D9 89               [ 2]  593 	pushw	x
      0082DA A6 12            [ 1]  594 	ld	a, #0x12
      0082DC CD 81 3A         [ 4]  595 	call	_SX1278_Read
      0082DF 85               [ 2]  596 	popw	x
      0082E0 A5 08            [ 1]  597 	bcp	a, #0x08
      0082E2 26 10            [ 1]  598 	jrne	00106$
                                    599 ;	sender_to_node.c: 279: delay(1);
      0082E4 89               [ 2]  600 	pushw	x
      0082E5 5F               [ 1]  601 	clrw	x
      0082E6 5C               [ 1]  602 	incw	x
      0082E7 CD 80 34         [ 4]  603 	call	_delay
      0082EA 85               [ 2]  604 	popw	x
                                    605 ;	sender_to_node.c: 280: if(timeout++ > 3000) break;     // timeout ~3s
      0082EB 90 93            [ 1]  606 	ldw	y, x
      0082ED 5C               [ 1]  607 	incw	x
      0082EE 90 A3 0B B8      [ 2]  608 	cpw	y, #0x0bb8
      0082F2 23 E5            [ 2]  609 	jrule	00104$
      0082F4                        610 00106$:
                                    611 ;	sender_to_node.c: 283: SX1278_Write(0x12, 0x08); // clear TX_DONE flag
      0082F4 4B 08            [ 1]  612 	push	#0x08
      0082F6 A6 12            [ 1]  613 	ld	a, #0x12
      0082F8 CD 81 1F         [ 4]  614 	call	_SX1278_Write
                                    615 ;	sender_to_node.c: 284: }
      0082FB 5B 04            [ 2]  616 	addw	sp, #4
      0082FD 81               [ 4]  617 	ret
                                    618 ;	sender_to_node.c: 288: void handle_packet(uint8_t *data, uint8_t len)
                                    619 ;	-----------------------------------------
                                    620 ;	 function handle_packet
                                    621 ;	-----------------------------------------
      0082FE                        622 _handle_packet:
                                    623 ;	sender_to_node.c: 290: if(len < 1) return;
      0082FE A1 01            [ 1]  624 	cp	a, #0x01
      008300 24 01            [ 1]  625 	jrnc	00102$
      008302 81               [ 4]  626 	ret
      008303                        627 00102$:
                                    628 ;	sender_to_node.c: 292: if (data[0] == last_data) return;
      008303 F6               [ 1]  629 	ld	a, (x)
      008304 C1 00 01         [ 1]  630 	cp	a, _last_data+0
      008307 26 04            [ 1]  631 	jrne	00104$
      008309 81               [ 4]  632 	ret
      00830A 20 01            [ 2]  633 	jra	00104$
      00830C 81               [ 4]  634 	ret
      00830D                        635 00104$:
                                    636 ;	sender_to_node.c: 294: last_data = data[0];
      00830D C7 00 01         [ 1]  637 	ld	_last_data+0, a
                                    638 ;	sender_to_node.c: 296: uint8_t in = data[0];
      008310 F6               [ 1]  639 	ld	a, (x)
      008311 97               [ 1]  640 	ld	xl, a
                                    641 ;	sender_to_node.c: 299: GPIOD_ODR &= ~(1<<4);   // LOW
      008312 C6 50 0F         [ 1]  642 	ld	a, 0x500f
                                    643 ;	sender_to_node.c: 298: if(in & (1<<4))
      008315 88               [ 1]  644 	push	a
      008316 9F               [ 1]  645 	ld	a, xl
      008317 A5 10            [ 1]  646 	bcp	a, #0x10
      008319 84               [ 1]  647 	pop	a
      00831A 27 07            [ 1]  648 	jreq	00106$
                                    649 ;	sender_to_node.c: 299: GPIOD_ODR &= ~(1<<4);   // LOW
      00831C A4 EF            [ 1]  650 	and	a, #0xef
      00831E C7 50 0F         [ 1]  651 	ld	0x500f, a
      008321 20 05            [ 2]  652 	jra	00107$
      008323                        653 00106$:
                                    654 ;	sender_to_node.c: 301: GPIOD_ODR |= (1<<4);    // HIGH
      008323 AA 10            [ 1]  655 	or	a, #0x10
      008325 C7 50 0F         [ 1]  656 	ld	0x500f, a
      008328                        657 00107$:
                                    658 ;	sender_to_node.c: 299: GPIOD_ODR &= ~(1<<4);   // LOW
      008328 C6 50 0F         [ 1]  659 	ld	a, 0x500f
                                    660 ;	sender_to_node.c: 303: if(in & (1<<5))
      00832B 88               [ 1]  661 	push	a
      00832C 9F               [ 1]  662 	ld	a, xl
      00832D A5 20            [ 1]  663 	bcp	a, #0x20
      00832F 84               [ 1]  664 	pop	a
      008330 27 07            [ 1]  665 	jreq	00109$
                                    666 ;	sender_to_node.c: 304: GPIOD_ODR &= ~(1<<5);
      008332 A4 DF            [ 1]  667 	and	a, #0xdf
      008334 C7 50 0F         [ 1]  668 	ld	0x500f, a
      008337 20 05            [ 2]  669 	jra	00110$
      008339                        670 00109$:
                                    671 ;	sender_to_node.c: 306: GPIOD_ODR |= (1<<5);
      008339 AA 20            [ 1]  672 	or	a, #0x20
      00833B C7 50 0F         [ 1]  673 	ld	0x500f, a
      00833E                        674 00110$:
                                    675 ;	sender_to_node.c: 299: GPIOD_ODR &= ~(1<<4);   // LOW
      00833E C6 50 0F         [ 1]  676 	ld	a, 0x500f
                                    677 ;	sender_to_node.c: 308: if(in & (1<<6))
      008341 88               [ 1]  678 	push	a
      008342 9F               [ 1]  679 	ld	a, xl
      008343 A5 40            [ 1]  680 	bcp	a, #0x40
      008345 84               [ 1]  681 	pop	a
      008346 27 06            [ 1]  682 	jreq	00112$
                                    683 ;	sender_to_node.c: 309: GPIOD_ODR &= ~(1<<6);
      008348 A4 BF            [ 1]  684 	and	a, #0xbf
      00834A C7 50 0F         [ 1]  685 	ld	0x500f, a
      00834D 81               [ 4]  686 	ret
      00834E                        687 00112$:
                                    688 ;	sender_to_node.c: 311: GPIOD_ODR |= (1<<6);
      00834E AA 40            [ 1]  689 	or	a, #0x40
      008350 C7 50 0F         [ 1]  690 	ld	0x500f, a
                                    691 ;	sender_to_node.c: 313: }
      008353 81               [ 4]  692 	ret
                                    693 ;	sender_to_node.c: 317: void Prepare_GPIO_Packet(uint8_t *dest_addr, uint8_t *buf)
                                    694 ;	-----------------------------------------
                                    695 ;	 function Prepare_GPIO_Packet
                                    696 ;	-----------------------------------------
      008354                        697 _Prepare_GPIO_Packet:
      008354 52 04            [ 2]  698 	sub	sp, #4
      008356 1F 02            [ 2]  699 	ldw	(0x02, sp), x
                                    700 ;	sender_to_node.c: 322: buf[0] = 0xAA;
      008358 1E 07            [ 2]  701 	ldw	x, (0x07, sp)
      00835A A6 AA            [ 1]  702 	ld	a, #0xaa
      00835C F7               [ 1]  703 	ld	(x), a
                                    704 ;	sender_to_node.c: 325: for(i = 1; i < 7; i++)
      00835D A6 01            [ 1]  705 	ld	a, #0x01
      00835F 6B 04            [ 1]  706 	ld	(0x04, sp), a
      008361                        707 00103$:
                                    708 ;	sender_to_node.c: 326: buf[i] = dest_addr[i-1];
      008361 5F               [ 1]  709 	clrw	x
      008362 7B 04            [ 1]  710 	ld	a, (0x04, sp)
      008364 97               [ 1]  711 	ld	xl, a
      008365 72 FB 07         [ 2]  712 	addw	x, (0x07, sp)
      008368 7B 04            [ 1]  713 	ld	a, (0x04, sp)
      00836A 4A               [ 1]  714 	dec	a
      00836B 90 5F            [ 1]  715 	clrw	y
      00836D 90 97            [ 1]  716 	ld	yl, a
      00836F 72 F9 02         [ 2]  717 	addw	y, (0x02, sp)
      008372 90 F6            [ 1]  718 	ld	a, (y)
      008374 F7               [ 1]  719 	ld	(x), a
                                    720 ;	sender_to_node.c: 325: for(i = 1; i < 7; i++)
      008375 0C 04            [ 1]  721 	inc	(0x04, sp)
      008377 7B 04            [ 1]  722 	ld	a, (0x04, sp)
      008379 A1 07            [ 1]  723 	cp	a, #0x07
      00837B 25 E4            [ 1]  724 	jrc	00103$
                                    725 ;	sender_to_node.c: 329: buf[7] = 0x00;
      00837D 1E 07            [ 2]  726 	ldw	x, (0x07, sp)
      00837F 6F 07            [ 1]  727 	clr	(0x0007, x)
                                    728 ;	sender_to_node.c: 332: buf[8] = GPIOD_IDR & ((1<<1) | (1<<2) | (1<<3));
      008381 1E 07            [ 2]  729 	ldw	x, (0x07, sp)
      008383 1C 00 08         [ 2]  730 	addw	x, #0x0008
      008386 C6 50 10         [ 1]  731 	ld	a, 0x5010
      008389 A4 0E            [ 1]  732 	and	a, #0x0e
      00838B F7               [ 1]  733 	ld	(x), a
                                    734 ;	sender_to_node.c: 334: buf[9] = 0;
      00838C 1E 07            [ 2]  735 	ldw	x, (0x07, sp)
      00838E 1C 00 09         [ 2]  736 	addw	x, #0x0009
      008391 7F               [ 1]  737 	clr	(x)
                                    738 ;	sender_to_node.c: 335: for(int i = 0; i < 9; i++)
      008392 0F 04            [ 1]  739 	clr	(0x04, sp)
      008394                        740 00106$:
      008394 7B 04            [ 1]  741 	ld	a, (0x04, sp)
      008396 A1 09            [ 1]  742 	cp	a, #0x09
      008398 24 15            [ 1]  743 	jrnc	00108$
                                    744 ;	sender_to_node.c: 336: buf[9] ^= buf[i];
      00839A F6               [ 1]  745 	ld	a, (x)
      00839B 6B 01            [ 1]  746 	ld	(0x01, sp), a
      00839D 90 5F            [ 1]  747 	clrw	y
      00839F 7B 04            [ 1]  748 	ld	a, (0x04, sp)
      0083A1 90 97            [ 1]  749 	ld	yl, a
      0083A3 72 F9 07         [ 2]  750 	addw	y, (0x07, sp)
      0083A6 90 F6            [ 1]  751 	ld	a, (y)
      0083A8 18 01            [ 1]  752 	xor	a, (0x01, sp)
      0083AA F7               [ 1]  753 	ld	(x), a
                                    754 ;	sender_to_node.c: 335: for(int i = 0; i < 9; i++)
      0083AB 0C 04            [ 1]  755 	inc	(0x04, sp)
      0083AD 20 E5            [ 2]  756 	jra	00106$
      0083AF                        757 00108$:
                                    758 ;	sender_to_node.c: 338: }
      0083AF 1E 05            [ 2]  759 	ldw	x, (5, sp)
      0083B1 5B 08            [ 2]  760 	addw	sp, #8
      0083B3 FC               [ 2]  761 	jp	(x)
                                    762 ;	sender_to_node.c: 343: void main(void)
                                    763 ;	-----------------------------------------
                                    764 ;	 function main
                                    765 ;	-----------------------------------------
      0083B4                        766 _main:
      0083B4 52 53            [ 2]  767 	sub	sp, #83
                                    768 ;	sender_to_node.c: 347: uint8_t prev_packet = 0;
      0083B6 0F 4D            [ 1]  769 	clr	(0x4d, sp)
                                    770 ;	sender_to_node.c: 350: GPIO_Init();
      0083B8 CD 80 7C         [ 4]  771 	call	_GPIO_Init
                                    772 ;	sender_to_node.c: 351: SPI_Init();
      0083BB CD 81 05         [ 4]  773 	call	_SPI_Init
                                    774 ;	sender_to_node.c: 352: SX1278_Init();
      0083BE CD 81 64         [ 4]  775 	call	_SX1278_Init
                                    776 ;	sender_to_node.c: 354: blink(1);
      0083C1 A6 01            [ 1]  777 	ld	a, #0x01
      0083C3 CD 80 48         [ 4]  778 	call	_blink
                                    779 ;	sender_to_node.c: 355: delay(2000);
      0083C6 AE 07 D0         [ 2]  780 	ldw	x, #0x07d0
      0083C9 CD 80 34         [ 4]  781 	call	_delay
                                    782 ;	sender_to_node.c: 357: while(1)
      0083CC                        783 00120$:
                                    784 ;	sender_to_node.c: 360: Prepare_GPIO_Packet((uint8_t*)PAIR_ADDR, packet);
      0083CC 96               [ 1]  785 	ldw	x, sp
      0083CD 1C 00 43         [ 2]  786 	addw	x, #67
      0083D0 89               [ 2]  787 	pushw	x
      0083D1 AE 80 2D         [ 2]  788 	ldw	x, #(_PAIR_ADDR+0)
      0083D4 CD 83 54         [ 4]  789 	call	_Prepare_GPIO_Packet
                                    790 ;	sender_to_node.c: 363: if(packet[8] != prev_packet)
      0083D7 7B 4B            [ 1]  791 	ld	a, (0x4b, sp)
      0083D9 11 4D            [ 1]  792 	cp	a, (0x4d, sp)
      0083DB 27 EF            [ 1]  793 	jreq	00120$
                                    794 ;	sender_to_node.c: 365: blink(2);
      0083DD A6 02            [ 1]  795 	ld	a, #0x02
      0083DF CD 80 48         [ 4]  796 	call	_blink
                                    797 ;	sender_to_node.c: 367: SX1278_SendAndWait(packet, 10);  // Send and wait TX_DONE
      0083E2 A6 0A            [ 1]  798 	ld	a, #0x0a
      0083E4 96               [ 1]  799 	ldw	x, sp
      0083E5 1C 00 43         [ 2]  800 	addw	x, #67
      0083E8 CD 82 9C         [ 4]  801 	call	_SX1278_SendAndWait
                                    802 ;	sender_to_node.c: 370: SX1278_Write(0x01, 0x81);  // Standby
      0083EB 4B 81            [ 1]  803 	push	#0x81
      0083ED A6 01            [ 1]  804 	ld	a, #0x01
      0083EF CD 81 1F         [ 4]  805 	call	_SX1278_Write
                                    806 ;	sender_to_node.c: 371: SX1278_Write(0x12, 0xFF);  // Clear IRQ flags
      0083F2 4B FF            [ 1]  807 	push	#0xff
      0083F4 A6 12            [ 1]  808 	ld	a, #0x12
      0083F6 CD 81 1F         [ 4]  809 	call	_SX1278_Write
                                    810 ;	sender_to_node.c: 372: SX1278_Write(0x0D, 0x00);  // Reset FIFO
      0083F9 4B 00            [ 1]  811 	push	#0x00
      0083FB A6 0D            [ 1]  812 	ld	a, #0x0d
      0083FD CD 81 1F         [ 4]  813 	call	_SX1278_Write
                                    814 ;	sender_to_node.c: 373: SX1278_Write(0x01, 0x85);  // RX_CONTINUOUS
      008400 4B 85            [ 1]  815 	push	#0x85
      008402 A6 01            [ 1]  816 	ld	a, #0x01
      008404 CD 81 1F         [ 4]  817 	call	_SX1278_Write
                                    818 ;	sender_to_node.c: 376: uint8_t len = 0;
      008407 0F 4E            [ 1]  819 	clr	(0x4e, sp)
                                    820 ;	sender_to_node.c: 378: while(len == 0 && wait++ < 500)  // ~500 ms wait
      008409 5F               [ 1]  821 	clrw	x
      00840A 1F 51            [ 2]  822 	ldw	(0x51, sp), x
      00840C                        823 00114$:
      00840C 0D 4E            [ 1]  824 	tnz	(0x4e, sp)
      00840E 27 03            [ 1]  825 	jreq	00233$
      008410 CC 84 D3         [ 2]  826 	jp	00116$
      008413                        827 00233$:
      008413 1E 51            [ 2]  828 	ldw	x, (0x51, sp)
      008415 16 51            [ 2]  829 	ldw	y, (0x51, sp)
      008417 90 5C            [ 1]  830 	incw	y
      008419 17 51            [ 2]  831 	ldw	(0x51, sp), y
      00841B A3 01 F4         [ 2]  832 	cpw	x, #0x01f4
      00841E 25 03            [ 1]  833 	jrc	00234$
      008420 CC 84 D3         [ 2]  834 	jp	00116$
      008423                        835 00234$:
                                    836 ;	sender_to_node.c: 380: delay(1);
      008423 5F               [ 1]  837 	clrw	x
      008424 5C               [ 1]  838 	incw	x
      008425 CD 80 34         [ 4]  839 	call	_delay
                                    840 ;	sender_to_node.c: 381: len = SX1278_Receive(rx_buf);
      008428 96               [ 1]  841 	ldw	x, sp
      008429 1C 00 03         [ 2]  842 	addw	x, #3
      00842C CD 82 3F         [ 4]  843 	call	_SX1278_Receive
                                    844 ;	sender_to_node.c: 383: if(len > 0)
      00842F 6B 4E            [ 1]  845 	ld	(0x4e, sp), a
      008431 27 D9            [ 1]  846 	jreq	00114$
                                    847 ;	sender_to_node.c: 386: if(rx_buf[0] != 0xAA) { len = 0; continue; }
      008433 7B 03            [ 1]  848 	ld	a, (0x03, sp)
      008435 A1 AA            [ 1]  849 	cp	a, #0xaa
      008437 27 04            [ 1]  850 	jreq	00102$
      008439 0F 4E            [ 1]  851 	clr	(0x4e, sp)
      00843B 20 CF            [ 2]  852 	jra	00114$
      00843D                        853 00102$:
                                    854 ;	sender_to_node.c: 389: uint8_t checksum = 0;
      00843D 0F 50            [ 1]  855 	clr	(0x50, sp)
                                    856 ;	sender_to_node.c: 390: for(uint8_t i = 0; i < len-1; i++)
      00843F 0F 53            [ 1]  857 	clr	(0x53, sp)
      008441                        858 00123$:
      008441 5F               [ 1]  859 	clrw	x
      008442 7B 4E            [ 1]  860 	ld	a, (0x4e, sp)
      008444 97               [ 1]  861 	ld	xl, a
      008445 5A               [ 2]  862 	decw	x
      008446 1F 01            [ 2]  863 	ldw	(0x01, sp), x
      008448 5F               [ 1]  864 	clrw	x
      008449 7B 53            [ 1]  865 	ld	a, (0x53, sp)
      00844B 97               [ 1]  866 	ld	xl, a
      00844C 13 01            [ 2]  867 	cpw	x, (0x01, sp)
      00844E 2E 17            [ 1]  868 	jrsge	00103$
                                    869 ;	sender_to_node.c: 391: checksum ^= rx_buf[i];
      008450 5F               [ 1]  870 	clrw	x
      008451 7B 53            [ 1]  871 	ld	a, (0x53, sp)
      008453 97               [ 1]  872 	ld	xl, a
      008454 89               [ 2]  873 	pushw	x
      008455 96               [ 1]  874 	ldw	x, sp
      008456 1C 00 05         [ 2]  875 	addw	x, #5
      008459 72 FB 01         [ 2]  876 	addw	x, (1, sp)
      00845C 5B 02            [ 2]  877 	addw	sp, #2
      00845E F6               [ 1]  878 	ld	a, (x)
      00845F 18 50            [ 1]  879 	xor	a, (0x50, sp)
      008461 6B 50            [ 1]  880 	ld	(0x50, sp), a
                                    881 ;	sender_to_node.c: 390: for(uint8_t i = 0; i < len-1; i++)
      008463 0C 53            [ 1]  882 	inc	(0x53, sp)
      008465 20 DA            [ 2]  883 	jra	00123$
      008467                        884 00103$:
                                    885 ;	sender_to_node.c: 392: if(checksum != rx_buf[len-1]) { len = 0; continue; }
      008467 7B 4E            [ 1]  886 	ld	a, (0x4e, sp)
      008469 4A               [ 1]  887 	dec	a
      00846A 6B 02            [ 1]  888 	ld	(0x02, sp), a
      00846C 49               [ 1]  889 	rlc	a
      00846D 4F               [ 1]  890 	clr	a
      00846E A2 00            [ 1]  891 	sbc	a, #0x00
      008470 6B 01            [ 1]  892 	ld	(0x01, sp), a
      008472 96               [ 1]  893 	ldw	x, sp
      008473 1C 00 03         [ 2]  894 	addw	x, #3
      008476 72 FB 01         [ 2]  895 	addw	x, (0x01, sp)
      008479 F6               [ 1]  896 	ld	a, (x)
      00847A 11 50            [ 1]  897 	cp	a, (0x50, sp)
      00847C 27 04            [ 1]  898 	jreq	00105$
      00847E 0F 4E            [ 1]  899 	clr	(0x4e, sp)
      008480 20 8A            [ 2]  900 	jra	00114$
      008482                        901 00105$:
                                    902 ;	sender_to_node.c: 395: bool match = true;
                                    903 ;	sender_to_node.c: 396: for(uint8_t i = 1; i < 7; i++)
      008482 A6 01            [ 1]  904 	ld	a, #0x01
      008484 6B 4F            [ 1]  905 	ld	(0x4f, sp), a
      008486 6B 53            [ 1]  906 	ld	(0x53, sp), a
      008488                        907 00126$:
      008488 7B 53            [ 1]  908 	ld	a, (0x53, sp)
      00848A A1 07            [ 1]  909 	cp	a, #0x07
      00848C 24 27            [ 1]  910 	jrnc	00108$
                                    911 ;	sender_to_node.c: 398: if(rx_buf[i] != PAIR_ADDR[i-1])
      00848E 5F               [ 1]  912 	clrw	x
      00848F 7B 53            [ 1]  913 	ld	a, (0x53, sp)
      008491 97               [ 1]  914 	ld	xl, a
      008492 89               [ 2]  915 	pushw	x
      008493 96               [ 1]  916 	ldw	x, sp
      008494 1C 00 05         [ 2]  917 	addw	x, #5
      008497 72 FB 01         [ 2]  918 	addw	x, (1, sp)
      00849A 9F               [ 1]  919 	ld	a, xl
      00849B 5B 02            [ 2]  920 	addw	sp, #2
      00849D 97               [ 1]  921 	ld	xl, a
      00849E F6               [ 1]  922 	ld	a, (x)
      00849F 6B 50            [ 1]  923 	ld	(0x50, sp), a
      0084A1 7B 53            [ 1]  924 	ld	a, (0x53, sp)
      0084A3 4A               [ 1]  925 	dec	a
      0084A4 5F               [ 1]  926 	clrw	x
      0084A5 97               [ 1]  927 	ld	xl, a
      0084A6 D6 80 2D         [ 1]  928 	ld	a, (_PAIR_ADDR+0, x)
      0084A9 11 50            [ 1]  929 	cp	a, (0x50, sp)
      0084AB 27 04            [ 1]  930 	jreq	00127$
                                    931 ;	sender_to_node.c: 400: match = false;
      0084AD 0F 4F            [ 1]  932 	clr	(0x4f, sp)
                                    933 ;	sender_to_node.c: 401: break;
      0084AF 20 04            [ 2]  934 	jra	00108$
      0084B1                        935 00127$:
                                    936 ;	sender_to_node.c: 396: for(uint8_t i = 1; i < 7; i++)
      0084B1 0C 53            [ 1]  937 	inc	(0x53, sp)
      0084B3 20 D3            [ 2]  938 	jra	00126$
      0084B5                        939 00108$:
                                    940 ;	sender_to_node.c: 405: if(!match) { len = 0; continue; }
      0084B5 0D 4F            [ 1]  941 	tnz	(0x4f, sp)
      0084B7 26 05            [ 1]  942 	jrne	00110$
      0084B9 0F 4E            [ 1]  943 	clr	(0x4e, sp)
      0084BB CC 84 0C         [ 2]  944 	jp	00114$
      0084BE                        945 00110$:
                                    946 ;	sender_to_node.c: 408: prev_packet = packet[8];
      0084BE 7B 4B            [ 1]  947 	ld	a, (0x4b, sp)
      0084C0 6B 4D            [ 1]  948 	ld	(0x4d, sp), a
                                    949 ;	sender_to_node.c: 409: handle_packet(rx_buf + 8, 1);
      0084C2 A6 01            [ 1]  950 	ld	a, #0x01
      0084C4 96               [ 1]  951 	ldw	x, sp
      0084C5 1C 00 0B         [ 2]  952 	addw	x, #11
      0084C8 CD 82 FE         [ 4]  953 	call	_handle_packet
                                    954 ;	sender_to_node.c: 410: blink(7);
      0084CB A6 07            [ 1]  955 	ld	a, #0x07
      0084CD CD 80 48         [ 4]  956 	call	_blink
      0084D0 CC 84 0C         [ 2]  957 	jp	00114$
      0084D3                        958 00116$:
                                    959 ;	sender_to_node.c: 415: SX1278_Write(0x01, 0x81);
      0084D3 4B 81            [ 1]  960 	push	#0x81
      0084D5 A6 01            [ 1]  961 	ld	a, #0x01
      0084D7 CD 81 1F         [ 4]  962 	call	_SX1278_Write
                                    963 ;	sender_to_node.c: 418: }
      0084DA CC 83 CC         [ 2]  964 	jp	00120$
                                    965 	.area CODE
                                    966 	.area CONST
                                    967 	.area CONST
      00802D                        968 _PAIR_ADDR:
      00802D 00                     969 	.db #0x00	; 0
      00802E 00                     970 	.db #0x00	; 0
      00802F 00                     971 	.db #0x00	; 0
      008030 00                     972 	.db #0x00	; 0
      008031 00                     973 	.db #0x00	; 0
      008032 FF                     974 	.db #0xff	; 255
                                    975 	.area CODE
                                    976 	.area INITIALIZER
      008033                        977 __xinit__last_data:
      008033 FF                     978 	.db #0xff	; 255
                                    979 	.area CABS (ABS)
