// Versão preliminar: controle com referência por potenciômetro.

#include <Servo.h>
#include <Wire.h>

const int PIN_ESC = 9;
const int PIN_POT_REF = A0;

const byte AS5600_ADDR = 0x36;
const byte REG_RAW_ANGLE = 0x0C;

const int PULSO_MIN = 1000;
const int PULSO_U0  = 1180;
const int PULSO_MAX = 1420;

const float SENTIDO_SENSOR = 1.0;

float Kp = 0.65;
float Ki = 2.20;
float Kd = 0.35;
float Tf = 0.05;

const unsigned long TS_MS = 20;
const float Ts = 0.02;
unsigned long tempoAnterior = 0;
unsigned long tempoInicio = 0;

float anguloZero = 0.0;
float anguloFiltrado = 0.0;
float termoIntegral = 0.0;
float termoDerivativo = 0.0;
float anguloAnterior = 0.0;

Servo esc;

float lerAnguloAS5600() {
  Wire.beginTransmission(AS5600_ADDR);
  Wire.write(REG_RAW_ANGLE);
  Wire.endTransmission(false);
  Wire.requestFrom(AS5600_ADDR, (byte)2);
  if (Wire.available() >= 2) {
    uint16_t highByte = Wire.read();
    uint16_t lowByte = Wire.read();
    uint16_t rawAngle = ((highByte & 0x0F) << 8) | lowByte;
    return rawAngle * (360.0 / 4096.0);
  }
  return 0.0;
}

void setup() {
  Serial.begin(115200);
  Wire.begin();
  Wire.setClock(400000);

  esc.attach(PIN_ESC, 1000, 2000);
  esc.writeMicroseconds(PULSO_MIN);
  delay(3000);

  float soma = 0;
  for (int i = 0; i < 10; i++) {
    soma += lerAnguloAS5600();
    delay(5);
  }
  anguloZero = soma / 10.0;

  Serial.println("tempo_ms,setpoint_graus,angulo_graus,pulso_us");
  tempoInicio = millis();
  tempoAnterior = tempoInicio;
}

void loop() {
  unsigned long tempoAtual = millis();

  if (Serial.available() > 0) {
    char cmd = Serial.read();
    if (cmd == 'z' || cmd == 'Z') {
      anguloZero = lerAnguloAS5600();
      termoIntegral = 0.0;
    }
  }

  if (tempoAtual - tempoAnterior >= TS_MS) {
    tempoAnterior += TS_MS;
    unsigned long tempoDecorrido = tempoAtual - tempoInicio;

    int leituraPot = analogRead(PIN_POT_REF);
    float setpoint = map(leituraPot, 0, 1023, 0, 700) / 10.0;

    float anguloAtual = lerAnguloAS5600();
    float anguloMedido = (anguloAtual - anguloZero) * SENTIDO_SENSOR;

    if (anguloMedido > 180.0)  anguloMedido -= 360.0;
    if (anguloMedido < -180.0) anguloMedido += 360.0;

    anguloFiltrado = 0.80 * anguloFiltrado + 0.20 * anguloMedido;

    float erro = setpoint - anguloFiltrado;

    float P = Kp * erro;

    termoIntegral += Ki * erro * Ts;
    termoIntegral = constrain(termoIntegral, -120.0, 220.0);

    float alphaD = Tf / (Tf + Ts);
    float derivadaAngulo = (anguloFiltrado - anguloAnterior) / Ts;
    termoDerivativo = alphaD * termoDerivativo - (1.0 - alphaD) * Kd * derivadaAngulo;
    anguloAnterior = anguloFiltrado;

    int pulsoSaida = PULSO_U0 + (int)(P + termoIntegral + termoDerivativo);

    if (setpoint < 2.0) {
      pulsoSaida = PULSO_MIN;
      termoIntegral = 0.0;
      termoDerivativo = 0.0;
    } else {
      pulsoSaida = constrain(pulsoSaida, 1100, PULSO_MAX);
    }

    esc.writeMicroseconds(pulsoSaida);

    Serial.print(tempoDecorrido);
    Serial.print(",");
    Serial.print(setpoint, 1);
    Serial.print(",");
    Serial.print(anguloFiltrado, 2);
    Serial.print(",");
    Serial.println(pulsoSaida);
  }
}
