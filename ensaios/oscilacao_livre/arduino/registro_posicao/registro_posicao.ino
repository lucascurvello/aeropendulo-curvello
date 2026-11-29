// Registro da posição angular a 50 Hz para o ensaio de oscilação livre.

#include <Wire.h>

const byte AS5600_ADDR = 0x36;

float anguloInicial = 0.0;
unsigned long tempoInicial = 0;
unsigned long ultimoTempo = 0;
const unsigned long intervaloAmostragem = 20;

float lerAnguloBruto() {
  Wire.beginTransmission(AS5600_ADDR);
  Wire.write(0x0C);
  Wire.endTransmission(false);
  Wire.requestFrom(AS5600_ADDR, (byte)2);

  if (Wire.available() >= 2) {
    uint16_t raw = ((Wire.read() & 0x0F) << 8) | Wire.read();
    return raw * (360.0 / 4096.0);
  }
  return 0.0;
}

void setup() {
  Serial.begin(115200);
  Wire.begin();

  delay(200);

  anguloInicial = lerAnguloBruto();
  tempoInicial = millis();
}

void loop() {
  unsigned long tempoAtual = millis();

  if (tempoAtual - ultimoTempo >= intervaloAmostragem) {
    ultimoTempo = tempoAtual;

    float tempoSegundos = (tempoAtual - tempoInicial) / 1000.0;

    float anguloAtual = lerAnguloBruto();
    float anguloRelativo = anguloAtual - anguloInicial;

    while (anguloRelativo > 180.0)  anguloRelativo -= 360.0;
    while (anguloRelativo < -180.0) anguloRelativo += 360.0;

    Serial.print("tempo_s:");
    Serial.print(tempoSegundos, 3);
    Serial.print(" ");
    Serial.print("angulo_deg:");
    Serial.println(anguloRelativo, 2);
  }
}
