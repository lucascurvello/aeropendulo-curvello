// Diagnóstico do AS5600: ângulo, ganho automático (AGC) e intensidade do campo do ímã.

#include <Wire.h>

const byte AS5600_ADDR = 0x36;

void setup() {
  Serial.begin(115200);
  Wire.begin();
}

void loop() {

  Wire.beginTransmission(AS5600_ADDR);
  Wire.write(0x0B);
  Wire.endTransmission(false);
  Wire.requestFrom(AS5600_ADDR, (byte)1);
  byte status = Wire.read();

  bool imaDetectado = bitRead(status, 5);
  bool imaFraco     = bitRead(status, 4);
  bool imaForte     = bitRead(status, 3);

  Wire.beginTransmission(AS5600_ADDR);
  Wire.write(0x1A);
  Wire.endTransmission(false);
  Wire.requestFrom(AS5600_ADDR, (byte)1);
  byte agc = Wire.read();

  Wire.beginTransmission(AS5600_ADDR);
  Wire.write(0x0C);
  Wire.endTransmission(false);
  Wire.requestFrom(AS5600_ADDR, (byte)2);
  uint16_t raw = ((Wire.read() & 0x0F) << 8) | Wire.read();
  float grausAbsoluto = raw * (360.0 / 4096.0);

  Serial.print("Angulo Abs: ");
  Serial.print(grausAbsoluto, 1);
  Serial.print(" graus | AGC: ");
  Serial.print(agc);
  Serial.print(" | Status: ");

  if (!imaDetectado) Serial.print("[ERRO: IMA NAO DETECTADO] ");
  if (imaFraco)      Serial.print("[ALERTA: IMA MUITO FRACO/LONGE (ML)] ");
  if (imaForte)      Serial.print("[ALERTA: IMA MUITO FORTE/PERTO (MH)] ");
  if (imaDetectado && !imaFraco && !imaForte) Serial.print("[OK - CAMPO IDEAL]");

  Serial.println();
  delay(100);
}
