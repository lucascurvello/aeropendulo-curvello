// Leitura simples do ângulo bruto e em graus do AS5600.

#include <Wire.h>

#define AS5600_ADDR 0x36
#define REG_RAW_ANGLE 0x0C

void setup() {
  Serial.begin(115200);
  Wire.begin();

  while (!Serial) {
    ;
  }

  Serial.println("Inicializando leitura do sensor AS5600...");
}

uint16_t readRawAngle() {

  Wire.beginTransmission(AS5600_ADDR);
  Wire.write(REG_RAW_ANGLE);
  Wire.endTransmission();

  Wire.requestFrom(AS5600_ADDR, 2);

  if (Wire.available() >= 2) {
    uint8_t highByte = Wire.read();
    uint8_t lowByte  = Wire.read();

    return ((highByte & 0x0F) << 8) | lowByte;
  }

  return 0;
}

void loop() {
  uint16_t rawAngle = readRawAngle();
  float degrees = (rawAngle * 360.0) / 4096.0;

  Serial.print("Bruto: ");
  Serial.print(rawAngle);
  Serial.print(" | Graus: ");
  Serial.print(degrees, 2);
  Serial.println("°");

  delay(50);
}
