#include <stdint.h>
#include <stdbool.h>

/* ================= GPIO REGISTERS ================= */

#define GPIOA_ODR   *((volatile uint8_t*)0x5000)  // Output data
#define GPIOA_IDR   *((volatile uint8_t*)0x5001)  // Input data
#define GPIOA_DDR   *((volatile uint8_t*)0x5002)  // Data direction
#define GPIOA_CR1   *((volatile uint8_t*)0x5003)  // Control 1: push-pull / pull-up
#define GPIOA_CR2   *((volatile uint8_t*)0x5004)  // Control 2: output speed / interrupts

#define GPIOB_ODR   *((volatile uint8_t*)0x5006)
#define GPIOB_DDR   *((volatile uint8_t*)0x5008)
#define GPIOB_CR1   *((volatile uint8_t*)0x5009)
#define GPIOB_IDR   *((volatile uint8_t*)0x5007)

#define GPIOC_ODR   *((volatile uint8_t*)0x500A)
#define GPIOC_DDR   *((volatile uint8_t*)0x500C)
#define GPIOC_CR1   *((volatile uint8_t*)0x500D)

#define GPIOD_ODR   *((volatile uint8_t*)0x500F)
#define GPIOD_DDR   *((volatile uint8_t*)0x5011)
#define GPIOD_CR1   *((volatile uint8_t*)0x5012)
#define GPIOD_IDR   *((volatile uint8_t*)0x5010)

/* ================= SPI REGISTERS ================= */

#define SPI_CR1     *((volatile uint8_t*)0x5200)
#define SPI_CR2     *((volatile uint8_t*)0x5201)
#define SPI_SR      *((volatile uint8_t*)0x5203)
#define SPI_DR      *((volatile uint8_t*)0x5204)

/* ================= PIN DEFINITIONS ================= */

#define NSS_PIN     4   // PC4
#define RESET_PIN   3   // PC3

#define D1 1   // PD1
#define D2 2   // PD2
#define D3 3   // PD3

uint8_t last_data = 0xFF;

/* ================= NODE CONFIG ================= */

const uint8_t PAIR_ADDR[6] = {0x00, 0x00, 0x00, 0x00, 0x00, 0xFF};


/* ================= DELAY ================= */

void delay(uint16_t t)
{
    uint16_t i,j;
    for(i=0;i<t;i++)
        for(j=0;j<120;j++);
}

void blink(uint8_t count)
{
    for(uint8_t i = 0; i < count; i++)
    {
        GPIOA_ODR |= (1<<1) | (1<<2) | (1<<3);  // HIGH
        delay(1500);

        GPIOA_ODR &= ~((1<<1) | (1<<2) | (1<<3)); // LOW
        delay(1500);
    }
    delay(7000);
}

/* ================= GPIO INIT ================= */

void GPIO_Init(void)
{
    // PORT A: PA0 = DIN, PA1 = CLK, PA2 = CS
    GPIOA_DDR |= (1<<1) | (1<<2) | (1<<3);  // Output
    GPIOA_CR1 |= (1<<1) | (1<<2) | (1<<3);  // Push-pull
    GPIOA_ODR &= ~((1<<1) | (1<<2) | (1<<3)); // Init low
    
    // PB4 and PB5 input pull-up
    GPIOB_DDR &= ~((1<<4) | (1<<5));
    GPIOB_CR1 |= (1<<4) | (1<<5);
    GPIOB_ODR |= (1<<4) | (1<<5);
    
    // OUTPUT PIN D1 D2 D3
    GPIOD_DDR |= (1<<D1) | (1<<D2) | (1<<D3);
    GPIOD_ODR &= ~((1<<D1) | (1<<D2) | (1<<D3));
    GPIOD_CR1 |= (1<<D1) | (1<<D2) | (1<<D3);
    
    // D4 D5 D6 input pull up
    GPIOD_DDR &= ~((1<<4)|(1<<5)|(1<<6));
    GPIOD_CR1 |= ((1<<4)|(1<<5)|(1<<6));
    GPIOD_ODR |= ((1<<4)|(1<<5)|(1<<6));


    // NSS (PC4)
    GPIOC_DDR |= (1<<NSS_PIN);
    GPIOC_CR1 |= (1<<NSS_PIN);
    GPIOC_ODR |= (1<<NSS_PIN);

    // SPI PINS
    GPIOC_DDR |= (1<<5) | (1<<6);   // SCK + MOSI OUTPUT
    GPIOC_CR1 |= (1<<5) | (1<<6);
    GPIOC_DDR &= ~(1<<7);           // MISO INPUT
    GPIOC_CR1 |= (1<<7);

    // RESET (PC3)
    GPIOC_DDR |= (1<<RESET_PIN);
    GPIOC_CR1 |= (1<<RESET_PIN);
    GPIOC_ODR |= (1<<RESET_PIN);

}

/* ================= SPI INIT ================= */

void SPI_Init(void)
{
    SPI_CR1 = 0x74;  // Master, SPE enable, f/16
    SPI_CR2 = 0x03;  // Software NSS
}

/* ================= SPI TRANSFER ================= */

uint8_t SPI_Transfer(uint8_t data)
{
    SPI_DR = data;
    while(!(SPI_SR & (1<<1)));  // Wait TXE
    while(!(SPI_SR & (1<<0)));  // Wait RXNE
    return SPI_DR;
}

/* ================= SX1278 WRITE/READ ================= */

void SX1278_Write(uint8_t addr, uint8_t data)
{
    GPIOC_ODR &= ~(1<<NSS_PIN);
    SPI_Transfer(addr | 0x80); // write mode
    SPI_Transfer(data);
    GPIOC_ODR |= (1<<NSS_PIN);
}

uint8_t SX1278_Read(uint8_t addr)
{
    uint8_t val;
    GPIOC_ODR &= ~(1<<NSS_PIN);
    SPI_Transfer(addr & 0x7F); // read mode
    val = SPI_Transfer(0x00);
    GPIOC_ODR |= (1<<NSS_PIN);
    return val;
}

/* ================= SX1278 RESET ================= */

void SX1278_Reset(void)
{
    GPIOC_ODR &= ~(1<<RESET_PIN);
    delay(200);
    GPIOC_ODR |= (1<<RESET_PIN);
    delay(200);
}

/* ================= SX1278 INIT ================= */

void SX1278_Init(void)
{
    SX1278_Reset();                  // Hardware reset

    // --- Enter Sleep Mode first ---
    SX1278_Write(0x01, 0x80);        // RegOpMode: Sleep
    delay(50);

    // --- Standby Mode ---
    SX1278_Write(0x01, 0x81);        // RegOpMode: Standby
    delay(50);

    // --- Frequency 433 MHz ---
    SX1278_Write(0x06, 0x6C);        // RegFrfMsb
    SX1278_Write(0x07, 0x80);        // RegFrfMid
    SX1278_Write(0x08, 0x00);        // RegFrfLsb

    // --- PA Config ---
    SX1278_Write(0x09, 0x80);        // PA output +14 dBm (PA_BOOST)
    // Optional: For +20 dBm, also set RegPaDac (0x4D) = 0x87

    // --- FIFO ---
    SX1278_Write(0x0E, 0x00);        // RegFifoTxBaseAddr
    SX1278_Write(0x0F, 0x00);        // RegFifoRxBaseAddr

    // --- Modem Config ---
    SX1278_Write(0x1D, 0x72);        // RegModemConfig1
    SX1278_Write(0x1E, 0x74);        // RegModemConfig2

    // --- Preamble ---
    SX1278_Write(0x20, 0x00);        // RegPreambleMsb
    SX1278_Write(0x21, 0x08);        // RegPreambleLsb

    // --- Max payload length ---
    SX1278_Write(0x22, 64);          // RegPayloadLength

    // --- Optional: enable CRC ---
    SX1278_Write(0x1E, 0x74 | 0x04); // RegModemConfig2, enable CRC

    // --- Continuous RX Mode ---
    SX1278_Write(0x01, 0x85);        // RegOpMode: RxContinuous
}

/* ================= SX1278 SEND ================= */

void SX1278_Send(uint8_t *data, uint8_t len)
{
    uint16_t timeout = 0;

    SX1278_Write(0x01,0x81); // Standby
    SX1278_Write(0x0D,0x00); // FIFO addr

    for(uint8_t i=0;i<len;i++){
        SX1278_Write(0x00,data[i]);
    }

    SX1278_Write(0x22,len);   // Payload length
    SX1278_Write(0x01,0x83);  // TX mode

    // Wait TX done
    while(!(SX1278_Read(0x12) & 0x08))
    {
        delay(1);
        if(timeout++ > 3000) break;
    }

    SX1278_Write(0x12,0x08); // clear flag
}

/* ================= SX1278 RECEIVE ================= */

uint8_t SX1278_Receive(uint8_t *buf)
{
    uint8_t irq = SX1278_Read(0x12);

    // No new packet
    if(!(irq & 0x40)) {
        SX1278_Write(0x12, 0xFF); // clear any pending flags
        return 0;
    }

    // CRC error → reject
    if(irq & 0x20) {
        SX1278_Write(0x12, 0xFF);
        SX1278_Write(0x0D, 0x00);
        return 0;
    }

    uint8_t len = SX1278_Read(0x13);

    uint8_t addr = SX1278_Read(0x10);
    SX1278_Write(0x0D, addr);

    for(uint8_t i = 0; i < len; i++){
        buf[i] = SX1278_Read(0x00);
    }

    // Clear everything after read
    SX1278_Write(0x12, 0xFF);  // clear IRQ flags
    SX1278_Write(0x0D, 0x00);  // reset FIFO

    return len;
}

/* ================= sx1278 setrxmode ================= */

void SX1278_SetRxMode(void)
{
    SX1278_Write(0x01, 0x85); // LoRa + RX Continuous
}

/* ================= PACKET HANDLER ================= */

void handle_packet(uint8_t *data, uint8_t len)
{
    if(len < 1) return;

    uint8_t val = data[0];

    //if(val == last_data) return;  // avoid repeat
    last_data = val;

    if(val & (1<<1))
        GPIOD_ODR |= (1<<1);
    else
        GPIOD_ODR &= ~(1<<1);

    if(val & (1<<2))
        GPIOD_ODR |= (1<<2);
    else
        GPIOD_ODR &= ~(1<<2);
        
    if(val & (1<<3))
        GPIOD_ODR |= (1<<3);
    else
        GPIOD_ODR &= ~(1<<3);
}

/* ================= READ GPIO ================= */

void Prepare_GPIO_Packet(uint8_t *dest_addr, uint8_t *buf)
{
    uint8_t i;
    
    // Start
    buf[0] = 0xAA;
    
    // Copy 6-byte destination address
    for(i = 1; i < 7; i++){
        buf[i] = dest_addr[i-1];
    }

    // Set hop count (initially 0)
    buf[7] = 0x00;


    // GPIO data
    buf[8] = GPIOD_IDR & ((1<<4) | (1<<5) | (1<<6));
    
    buf[9] = 0;
    for(int i = 0; i < 9; i++){
        buf[9] ^= buf[i];
    }
    
}

/* ================= MAIN LOOP ================= */
void main(void)
{
    uint8_t rx_buf[64];
    uint8_t packet[10];
    uint8_t len;

    GPIO_Init();
    SPI_Init();
    SX1278_Init();  // ends in continuous RX mode (0x85)

    blink(1);       // startup blink

    while(1)
    {
        // 1️⃣ Check if a packet has been received
        len = SX1278_Receive(rx_buf);

        if(len > 0)
        {
            // 2️⃣ Validate start byte
            if(rx_buf[0] != 0xAA)
                continue;

            // 3️⃣ Check address
            bool match = true;
            for(uint8_t i = 1; i < 7; i++)
            {
                if(rx_buf[i] != PAIR_ADDR[i-1])
                {
                    match = false;
                    break;
                }
            }
            if(!match)
                continue;

            // 4️⃣ Minimum length & checksum
            if(len < 2)
                continue;

            uint8_t checksum = 0;
            for(uint8_t i = 0; i < len - 1; i++)
                checksum ^= rx_buf[i];

            if(checksum != rx_buf[len-1])
                continue;

            // ✅ Valid packet received
            blink(2);  // short blink to indicate RX

            // 5️⃣ Handle GPIO outputs
            handle_packet(rx_buf + 8, 1);

            // 6️⃣ Prepare and send response
            Prepare_GPIO_Packet((uint8_t*)PAIR_ADDR, packet);
            SX1278_Send(packet, 10);
            
            SX1278_SetRxMode();
            blink(1);  // indicate response sent
        }

        // 7️⃣ Small delay to reduce CPU usage
        delay(10);
    }
}
