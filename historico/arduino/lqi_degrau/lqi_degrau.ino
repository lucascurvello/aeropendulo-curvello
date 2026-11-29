// Teste de LQI (não usado no TCC).

#include <Wire.h>
#include <Servo.h>

Servo esc;

float K1 =  0.6852;
float K2 =  1.1204;
float K3 =  0.8450;
float Ki = -3.4641;

const int PINO_ESC = 9;

const float SETPOINT_MIN = 0.0;
const float SETPOINT_MAX = 65.0;

const int U_ARMAR  = 1000;
const float U_BASE = 1149.0;
const float U_MAX  = 1750.0;

const float SINAL_SENSOR = -1.0;

const float Ts = 0.02;
const unsigned long Ts_ms = 20;
unsigned long ultimo_tempo = 0;

float angulo_zero = 0.0;
float angulo_anterior = 0.0;
float vel_anterior = 0.0;

float setpoint_bruto = 0.0;
float setpoint_filtrado = 0.0;
const float alpha_pot = 0.2;

float vel_filtrada = 0.0;
float acel_filtrada = 0.0;
const float alpha_d = 0.25;

float x1 = 0.0;
float x2 = 0.0;
float x3 = 0.0;
float xi = 0.0;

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
    soma_inicial += lerAnguloBrutoAS5600();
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
    ultimo_tempo += Ts_ms;

    setpoint_filtrado = setpoint_bruto;

    float y_atual = lerAnguloRelativo();
    float u_total = U_ARMAR;

    if (setpoint_filtrado < 2.0) {
      x1 = 0.0; x2 = 0.0; x3 = 0.0;
      xi = 0.0;
      vel_filtrada = 0.0;
      acel_filtrada = 0.0;
      vel_anterior = 0.0;
      angulo_anterior = y_atual;
      u_total = U_ARMAR;
    }
    else {

      float vel_bruta = (y_atual - angulo_anterior) / Ts;
      vel_filtrada = (alpha_d * vel_bruta) + ((1.0 - alpha_d) * vel_filtrada);
      angulo_anterior = y_atual;

      float acel_bruta = (vel_filtrada - vel_anterior) / Ts;
      acel_filtrada = (alpha_d * acel_bruta) + ((1.0 - alpha_d) * acel_filtrada);
      vel_anterior = vel_filtrada;

      float erro_y = y_atual - setpoint_filtrado;

      x3 = (1.0 / 0.73625) * erro_y;
      x2 = 0.25 * (1.3582 * vel_filtrada);
      x1 = 0.25 * (0.3396 * acel_filtrada);

      float erro_ref = setpoint_filtrado - y_atual;
      float xi_tentativa = xi + (erro_ref * Ts);

      float u_lqi = -(K1 * x1 + K2 * x2 + K3 * x3 + Ki * xi_tentativa);
      u_total = U_BASE + u_lqi;

      if (u_total > U_MAX) {
        u_total = U_MAX;
        if (erro_ref < 0.0) xi = xi_tentativa;
      }
      else if (u_total < U_BASE) {
        u_total = U_BASE;
        if (erro_ref > 0.0) xi = xi_tentativa;
      }
      else {
        xi = xi_tentativa;
      }
    }

    esc.writeMicroseconds((int)u_total);

    Serial.print(setpoint_filtrado, 2);
    Serial.print(",");
    Serial.print(y_atual, 2);
    Serial.print(",");
    Serial.println(u_total, 1);
  }
}
