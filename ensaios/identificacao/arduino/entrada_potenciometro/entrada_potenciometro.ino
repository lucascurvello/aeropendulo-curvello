// Malha aberta com o comando definido por potenciômetro e registro do ângulo.

#include <Servo.h>
#include <Wire.h>

const int PIN_ESC = 9;
const int PIN_POT_REF = A0;

const uint8_t AS5600_ADDR = 0x36;
const uint8_t REG_RAW_ANGLE = 0x0C;

const int PULSO_MIN = 1000;
const int PULSO_MAX = 2000;

float sentidoSensor = -1.0;

const unsigned long TS_MS = 20;
unsigned long tempoAnterior = 0;
unsigned long tempoInicio = 0;

float anguloZero = 0.0;

Servo esc;

float lerAnguloAS5600() {
  Wire.beginTransmission(AS5600_ADDR);
  Wire.write(REG_RAW_ANGLE);
  Wire.endTransmission(false);

  Wire.requestFrom(AS5600_ADDR, (uint8_t)2);
  if (Wire.available() >= 2) {
    uint16_t highByte = Wire.read();
    uint16_t lowByte  = Wire.read();
    uint16_t rawAngle = ((highByte & 0x0F) << 8) | lowByte;

    return rawAngle * (360.0 / 4096.0);
  }
  return 0.0;
}

void calibrarZero(int numAmostras) {
  float soma = 0.0;
  for (int i = 0; i < numAmostras; i++) {
    soma += lerAnguloAS5600();
    delay(5);
  }
  anguloZero = soma / (float)numAmostras;
}

float lerAnguloRelativo() {
  float anguloAtual = lerAnguloAS5600();
  float diff = anguloAtual - anguloZero;

  if (diff > 180.0)  diff -= 360.0;
  if (diff < -180.0) diff += 360.0;

  return diff * sentidoSensor;
}

void setup() {
  Serial.begin(115200);

  Wire.begin();
  Wire.setClock(400000);

  esc.attach(PIN_ESC, PULSO_MIN, PULSO_MAX);

  esc.writeMicroseconds(PULSO_MIN);
  delay(3000);

  calibrarZero(50);

  Serial.println("tempo_ms,entrada_us,saida_graus");

  tempoInicio = millis();
  tempoAnterior = tempoInicio;
}

void loop() {

  while (Serial.available() > 0) {
    char c = Serial.read();
    if (c == 'z' || c == 'Z') {
      anguloZero = lerAnguloAS5600();
    } else if (c == 'i' || c == 'I') {
      sentidoSensor = -sentidoSensor;
    }
  }

  unsigned long tempoAtual = millis();

  if (tempoAtual - tempoAnterior >= TS_MS) {
    tempoAnterior += TS_MS;
    unsigned long tempoDecorrido = tempoAtual - tempoInicio;

    int leituraPot = analogRead(PIN_POT_REF);
    int pulsoEntrada = map(leituraPot, 0, 1023, PULSO_MIN, PULSO_MAX);
    esc.writeMicroseconds(pulsoEntrada);

    float anguloRelativo = lerAnguloRelativo();

    Serial.print(tempoDecorrido);
    Serial.print(",");
    Serial.print(pulsoEntrada);
    Serial.print(",");
    Serial.println(anguloRelativo, 2);
  }
}
