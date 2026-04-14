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

uint8_t last_data = 0xFF ;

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
    delay(2000);
}

/* ================= GPIO INIT ================= */

void GPIO_Init(void)
{
    // PORT A: PA0 = DIN, PA1 = CLK, PA2 = CS
    GPIOA_DDR |= (1<<1) | (1<<2) | (1<<3);  // Output
    GPIOA_CR1 |= (1<<1) | (1<<2) | (1<<3);  // Push-pull
    GPIOA_ODR &= ~((1<<1) | (1<<2) | (1<<3)); // Init low
    
    // ===== INPUTS: PD1 PD2 PD3 =====
    GPIOD_DDR &= ~((1<<1) | (1<<2) | (1<<3)); // INPUT
    GPIOD_CR1 |=  ((1<<1) | (1<<2) | (1<<3)); // Pull-up
    // (ODR not required for input, but OK if set)

    // ===== OUTPUTS: PD4 PD5 PD6 =====
    GPIOD_DDR |= (1<<4) | (1<<5) | (1<<6);   // OUTPUT
    GPIOD_CR1 |= (1<<4) | (1<<5) | (1<<6);   // Push-pull
    GPIOD_ODR &= ~((1<<4) | (1<<5) | (1<<6)); // LOW

    // ===== OUTPUTS: PB4 PB5 =====
    GPIOB_DDR |= (1<<4) | (1<<5);   // OUTPUT
    GPIOB_CR1 |= (1<<4) | (1<<5);   // Push-pull
    GPIOB_ODR &= ~((1<<4) | (1<<5)); // LOW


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
    SX1278_Reset();

    SX1278_Write(0x01,0x80); // Sleep
    delay(50);

    SX1278_Write(0x01,0x81); // Standby
    delay(50);


    // Frequency 433 MHz
    SX1278_Write(0x06,0x6C);
    SX1278_Write(0x07,0x80);
    SX1278_Write(0x08,0x00);

    // PA config
    SX1278_Write(0x09, 0x8F);
    SX1278_Write(0x4D, 0x87);  // enables +20 dBm

    // FIFO
    SX1278_Write(0x0E,0x00);
    SX1278_Write(0x0F,0x00);

    // Modem config
    SX1278_Write(0x1D,0x72);
    SX1278_Write(0x1E,0x74);

    // Preamble
    SX1278_Write(0x20,0x00);
    SX1278_Write(0x21,0x08);

    // Payload length max 64
    SX1278_Write(0x22,64);
    
    // Enable CRC
    SX1278_Write(0x1E, 0x74 | 0x04);
}

/* ================= SX1278 SEND ================= */

void SX1278_Send(uint8_t *data, uint8_t len)
{
    uint16_t timeout = 0;

    SX1278_Write(0x01,0x81); // Standby
    SX1278_Write(0x0D,0x00); // FIFO addr

    for(uint8_t i=0;i<len;i++)
        SX1278_Write(0x00,data[i]);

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
    // Read IRQ flags
    uint8_t irq = SX1278_Read(0x12);

    // No new packet
    if (!(irq & 0x40)) {      // RX_DONE flag not set
        SX1278_Write(0x12, 0xFF); // Clear any stale flags
        SX1278_Write(0x0D, 0x00); // Reset FIFO pointer
        return 0;               // No new packet
    }

    // Get number of received bytes
    uint8_t len = SX1278_Read(0x13);

    // Set FIFO address to start of received packet
    uint8_t addr = SX1278_Read(0x10);
    SX1278_Write(0x0D, addr);

    // Read packet bytes into buffer
    for (uint8_t i = 0; i < len; i++) {
        buf[i] = SX1278_Read(0x00);
    }

    // Clear IRQ flags and reset FIFO to avoid returning old packet
    SX1278_Write(0x12, 0xFF);
    SX1278_Write(0x0D, 0x00);

    return len; // Return number of bytes received
}

/* ================= PACKET SEND AND WAIT ================= */

void SX1278_SendAndWait(uint8_t *data, uint8_t len)
{
    // Put radio in standby
    SX1278_Write(0x01, 0x81);  
    SX1278_Write(0x0D, 0x00);  // FIFO addr

    // Load data into FIFO
    for(uint8_t i = 0; i < len; i++)
        SX1278_Write(0x00, data[i]);

    SX1278_Write(0x22, len);   // Payload length
    SX1278_Write(0x01, 0x83);  // TX mode

    // Wait TX done
    uint16_t timeout = 0;
    while(!(SX1278_Read(0x12) & 0x08))  // TX_DONE flag
    {
        delay(1);
        if(timeout++ > 3000) break;     // timeout ~3s
    }

    SX1278_Write(0x12, 0x08); // clear TX_DONE flag
}

/* ================= PACKET HANDLER ================= */

void handle_packet(uint8_t *data, uint8_t len)
{
    if(len < 1) return;

    if (data[0] == last_data) return;

    last_data = data[0];
    
    uint8_t in = data[0];

    if(in & (1<<4))
        GPIOD_ODR &= ~(1<<4);   // LOW
    else
        GPIOD_ODR |= (1<<4);    // HIGH

    if(in & (1<<5))
        GPIOD_ODR &= ~(1<<5);
    else
        GPIOD_ODR |= (1<<5);

    if(in & (1<<6))
        GPIOD_ODR &= ~(1<<6);
    else
        GPIOD_ODR |= (1<<6);

}

/* ================= READ GPIO ================= */

void Prepare_GPIO_Packet(uint8_t *dest_addr, uint8_t *buf)
{
    uint8_t i;
    
    // Start
    buf[0] = 0xAA;
    
    // Copy 6-byte destination address
    for(i = 1; i < 7; i++)
        buf[i] = dest_addr[i-1];

    // Set hop count (initially 0)
    buf[7] = 0x00;
    
    // GPIO data
    buf[8] = GPIOD_IDR & ((1<<1) | (1<<2) | (1<<3));
    
    buf[9] = 0;
    for(int i = 0; i < 9; i++)
        buf[9] ^= buf[i];
    
}


/* ================= MAIN LOOP ================= */

void main(void)
{
    uint8_t rx_buf[64];
    uint8_t packet[10];
    uint8_t prev_packet = 0;
    uint8_t len;

    GPIO_Init();
    SPI_Init();
    SX1278_Init();

    blink(1);
    delay(2000);

    while(1)
    {
        // Prepare packet
        Prepare_GPIO_Packet((uint8_t*)PAIR_ADDR, packet);

        // Only send if GPIO changed
        if(packet[8] != prev_packet)
        {
            blink(2);

            SX1278_SendAndWait(packet, 10);  // Send and wait TX_DONE

            // Start RX in continuous mode
            SX1278_Write(0x01, 0x81);  // Standby
            SX1278_Write(0x12, 0xFF);  // Clear IRQ flags
            SX1278_Write(0x0D, 0x00);  // Reset FIFO
            SX1278_Write(0x01, 0x85);  // RX_CONTINUOUS

            // Wait for response
            uint8_t len = 0;
            uint16_t wait = 0;
            while(len == 0 && wait++ < 500)  // ~500 ms wait
            {
                delay(1);
                len = SX1278_Receive(rx_buf);

                if(len > 0)
                {
                    // Validate start byte
                    if(rx_buf[0] != 0xAA) { len = 0; continue; }

                    // Check checksum
                    uint8_t checksum = 0;
                    for(uint8_t i = 0; i < len-1; i++)
                        checksum ^= rx_buf[i];
                    if(checksum != rx_buf[len-1]) { len = 0; continue; }

                    // Check address
                    bool match = true;
                    for(uint8_t i = 1; i < 7; i++)
                    {
                        if(rx_buf[i] != PAIR_ADDR[i-1])
                        {
                            match = false;
                            break;
                        }
                    }

                    if(!match) { len = 0; continue; }

                    // Valid response → handle GPIO
                    prev_packet = packet[8];
                    handle_packet(rx_buf + 8, 1);
                    blink(7);
                }
            }

            // Back to standby before next loop
            SX1278_Write(0x01, 0x81);
        }
    }
}
