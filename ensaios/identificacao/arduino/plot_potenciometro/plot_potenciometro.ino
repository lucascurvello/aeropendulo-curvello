// Comando por potenciômetro e ângulo no Serial Plotter (Arduino Mega).

#include <Servo.h>
#include <Wire.h>

const int PIN_ESC = 9;
const int PIN_POT = A0;

const byte AS5600_ADDR = 0x36;
const byte REG_RAW_ANGLE = 0x0C;

const float DIRECAO = -1.0;

const int PULSO_MIN = 1000;
const int PULSO_MAX = 2000;

const unsigned long TS_MS = 20;
unsigned long tempoAnterior = 0;

float anguloZero = 0.0;
Servo esc;

float lerAnguloBruto() {
  Wire.beginTransmission(AS5600_ADDR);
  Wire.write(REG_RAW_ANGLE);
  Wire.endTransmission(false);

  Wire.requestFrom(AS5600_ADDR, (byte)2);
  if (Wire.available() >= 2) {
    uint16_t highByte = Wire.read();
    uint16_t lowByte  = Wire.read();
    uint16_t rawAngle = ((highByte & 0x0F) << 8) | lowByte;
    return rawAngle * (360.0 / 4096.0);
  }
  return 0.0;
}

float lerAnguloRelativo() {
  float atual = lerAnguloBruto();
  float diff = atual - anguloZero;

  if (diff > 180.0)  diff -= 360.0;
  if (diff < -180.0) diff += 360.0;

  return diff * DIRECAO;
}

void setup() {
  Serial.begin(115200);

  Wire.begin();
  Wire.setClock(400000);

  esc.attach(PIN_ESC, PULSO_MIN, PULSO_MAX);

  esc.writeMicroseconds(PULSO_MIN);
  delay(3000);

  float soma = 0.0;
  for (int i = 0; i < 20; i++) {
    soma += lerAnguloBruto();
    delay(5);
  }
  anguloZero = soma / 20.0;
}

void loop() {

  if (Serial.available() > 0) {
    char c = Serial.read();
    if (c == 'z' || c == 'Z') {
      anguloZero = lerAnguloBruto();
    }
  }

  unsigned long tempoAtual = millis();

  if (tempoAtual - tempoAnterior >= TS_MS) {
    tempoAnterior = tempoAtual;

    int leituraPot = analogRead(PIN_POT);
    int pulsoESC = map(leituraPot, 0, 1023, PULSO_MIN, PULSO_MAX);
    esc.writeMicroseconds(pulsoESC);

    float potenciaPct = (pulsoESC - PULSO_MIN) * 100.0 / (PULSO_MAX - PULSO_MIN);

    float angulo = lerAnguloRelativo();

    Serial.print("Potencia_Pct:");
    Serial.print(potenciaPct, 1);
    Serial.print(",");
    Serial.print("Angulo_Graus:");
    Serial.println(angulo, 2);
  }
}
