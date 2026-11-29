// Versão preliminar: PID contínuo (Ts = 20 ms) com degraus de referência.

#include <Wire.h>
#include <Servo.h>

Servo esc;

float Kp =  0.078044;
float Ki = 3.2973;
float Kd =  0.00046181;

const int PINO_ESC = 9;

const float SETPOINT_MIN = 0.0;
const float SETPOINT_MAX = 65.0;

const int U_ARMAR    = 1000;
const float U_BASE   = 1120.0;
const float U_MAX    = 1750.0;

const float SINAL_SENSOR = -1.0;

const float Ts = 0.02;
const unsigned long Ts_ms = 20;
unsigned long ultimo_tempo = 0;

float angulo_zero = 0.0;
float angulo_anterior = 0.0;

float setpoint_bruto = 0.0;
float setpoint_filtrado = 0.0;

float integral = 0.0;
float derivada_filtrada = 0.0;

const float alpha_d = 0.3;
const float alpha_pot = 0.2;

float lerAnguloBrutoAS5600() {
  Wire.beginTransmission(0x36);
  Wire.write(0x0C);
  Wire.endTransmission(false);
  Wire.requestFrom(0x36, 2);

  if (Wire.available() >= 2) {
    uint16_t raw = (Wire.read() << 8) | Wire.read();
    raw &= 0x0FFF;
    return (raw * 360.0) / 4096.0;
  }
  return angulo_zero;
}

float lerAnguloRelativo() {
  float bruto = lerAnguloBrutoAS5600();
  float delta = bruto - angulo_zero;

  if (delta > 180.0)  delta = delta - 360.0;
  if (delta < -180.0) delta = delta + 360.0;

  return SINAL_SENSOR * delta;
}

void setup() {
  Serial.begin(115200);
  Wire.begin();

  esc.attach(PINO_ESC);
  esc.writeMicroseconds(U_ARMAR);

  delay(4000);

  float soma_inicial = 0.0;
  for (int i = 0; i < 50; i++) {
    soma_inicial = soma_inicial + lerAnguloBrutoAS5600();
    delay(5);
  }
  angulo_zero = soma_inicial / 50.0;
  angulo_anterior = lerAnguloRelativo();

  ultimo_tempo = millis();
}

void loop() {

  if (Serial.available() > 0) {
    String entrada = Serial.readStringUntil('\n');
    float novo_setpoint = entrada.toFloat();

    if (novo_setpoint >= SETPOINT_MIN && novo_setpoint <= SETPOINT_MAX) {
      setpoint_bruto = novo_setpoint;
    }
  }

  unsigned long agora = millis();

  if (agora - ultimo_tempo >= Ts_ms) {
    ultimo_tempo = ultimo_tempo + Ts_ms;

    setpoint_filtrado = (alpha_pot * setpoint_bruto) + ((1.0 - alpha_pot) * setpoint_filtrado);

    float angulo_atual = lerAnguloRelativo();

    float u_total = U_ARMAR;

    if (setpoint_filtrado < 2.0) {
      integral = 0.0;
      derivada_filtrada = 0.0;
      angulo_anterior = angulo_atual;
      u_total = U_ARMAR;
    }
    else {

      float erro = setpoint_filtrado - angulo_atual;

      float P = Kp * erro;

      float derivada_bruta = -(angulo_atual - angulo_anterior) / Ts;
      derivada_filtrada = (alpha_d * derivada_bruta) + ((1.0 - alpha_d) * derivada_filtrada);
      float D = Kd * derivada_filtrada;
      angulo_anterior = angulo_atual;

      integral = integral + (Ki * erro * Ts);
      float max_integral = U_MAX - U_BASE;
      if (integral > max_integral) integral = max_integral;
      if (integral < -100.0)       integral = -100.0;

      u_total = U_BASE + P + integral + D;

      if (u_total > U_MAX)  u_total = U_MAX;
      if (u_total < U_BASE) u_total = U_BASE;
    }

    esc.writeMicroseconds((int)u_total);

    Serial.print(setpoint_filtrado, 2);
    Serial.print(",");
    Serial.print(angulo_atual, 2);
    Serial.print(",");
    Serial.println(u_total, 1);
  }
}
