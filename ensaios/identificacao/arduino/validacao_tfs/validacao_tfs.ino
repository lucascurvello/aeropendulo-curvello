// Sequência de degraus de 1050 a 1300 us para validar as funções de transferência.

#include <Wire.h>
#include <Servo.h>

const int PIN_ESC = 9;
const uint8_t AS5600_ADDR = 0x36;
const uint8_t REG_RAW_ANGLE = 0x0C;

const int PULSO_MIN = 1000;
const int PULSO_MAX = 2000;

float sentidoSensor = -1.0;

const unsigned long TS_MS = 20;
unsigned long tempoAnterior = 0;
unsigned long tempoInicio = 0;

const unsigned long INTERVALO_DEGRAU = 7000;
unsigned long tempoUltimoDegrau = 0;
int indiceDegrau = -1;
const int sequenciaPulsos[] = {1050, 1100, 1150, 1200, 1250,1300};
const int numDegraus = 6;

Servo esc;
int pulsoAtual = PULSO_MIN;
float anguloZero = 0.0;
String serialBuffer = "";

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

void processarSerial() {
  while (Serial.available() > 0) {
    char c = Serial.read();
    if (c == '\n' || c == '\r') {
      serialBuffer.trim();
      if (serialBuffer.length() > 0) {
        if (serialBuffer.equalsIgnoreCase("p") || serialBuffer.equalsIgnoreCase("stop") || serialBuffer == "0") {
          pulsoAtual = PULSO_MIN;
          esc.writeMicroseconds(pulsoAtual);
          indiceDegrau = 999;
        } else if (serialBuffer.equalsIgnoreCase("i")) {
          sentidoSensor = -sentidoSensor;
        }
        serialBuffer = "";
      }
    } else {
      serialBuffer += c;
    }
  }
}

void setup() {
  Serial.begin(115200);
  Wire.begin();
  Wire.setClock(400000);

  esc.attach(PIN_ESC, PULSO_MIN, PULSO_MAX);
  esc.writeMicroseconds(PULSO_MIN);
  delay(3000);

  calibrarZero(50);

  Serial.println("tempo_ms,pulso_us,angulo_deg");

  tempoInicio = millis();
  tempoAnterior = tempoInicio;
  tempoUltimoDegrau = tempoInicio;
}

void loop() {
  processarSerial();

  unsigned long tempoAtual = millis();

  if (tempoAtual - tempoUltimoDegrau >= INTERVALO_DEGRAU) {
    tempoUltimoDegrau = tempoAtual;
    indiceDegrau++;

    if (indiceDegrau < numDegraus) {
      pulsoAtual = sequenciaPulsos[indiceDegrau];
      esc.writeMicroseconds(pulsoAtual);
    } else {

      pulsoAtual = PULSO_MIN;
      esc.writeMicroseconds(pulsoAtual);
    }
  }

  if (tempoAtual - tempoAnterior >= TS_MS) {
    tempoAnterior += TS_MS;
    unsigned long tempoDecorrido = tempoAtual - tempoInicio;

    float angulo = -lerAnguloRelativo();

    Serial.print(tempoDecorrido);
    Serial.print(",");
    Serial.print(pulsoAtual);
    Serial.print(",");
    Serial.println(angulo, 2);
  }
}
