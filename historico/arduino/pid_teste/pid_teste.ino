// Versão preliminar: PID com Ts = 20 ms.

#include <Wire.h>
#include <Servo.h>

const int PINO_ESC = 9;
const int AS5600_ADDR = 0x36;

Servo esc;

const unsigned long Ts_ms = 20;
const float Ts = 0.020;
unsigned long ultimo_tempo_ms = 0;

float Kp = 3.21;
float Ki = 7.65;
float Kd = 1.66;

float theta_ref = 0.0;
float theta_offset = 0.0;
float theta_atual = 0.0;
float theta_anterior = 0.0;

float vel_filtrada = 0.0;
const float alpha_filtro = 0.70;

float erro_integral = 0.0;
const float LIMITE_INTEGRAL = 150.0;

const int PULSO_DESLIGADO = 1000;
const int PULSO_MIN_ATIVO = 1120;
const int PULSO_MAX_ATIVO = 1480;

bool sistema_ativo = false;

float lerAnguloBrutoAS5600() {
  Wire.beginTransmission(AS5600_ADDR);
  Wire.write(0x0C);
  Wire.endTransmission(false);
  Wire.requestFrom(AS5600_ADDR, 2);

  if (Wire.available() >= 2) {
    uint16_t highByte = Wire.read();
    uint16_t lowByte  = Wire.read();
    uint16_t rawAngle = ((highByte & 0x0F) << 8) | lowByte;
    return (rawAngle * 360.0) / 4096.0;
  }
  return 0.0;
}

float lerAnguloCalibrado() {
  float ang = lerAnguloBrutoAS5600() - theta_offset;
  if (ang > 180.0)  ang -= 360.0;
  if (ang < -180.0) ang += 360.0;

  return ang;
}

float calcularPulsoEquilibrio(float ref_deg) {

  return (-0.0981 * ref_deg * ref_deg) + (8.83 * ref_deg) + 1155.0;
}

void setup() {
  Serial.begin(115200);
  Wire.begin();
  Wire.setClock(400000);

  esc.attach(PINO_ESC);
  esc.writeMicroseconds(PULSO_DESLIGADO);

  Serial.println("=====================================================");
  Serial.println("  INICIALIZANDO BANCADA AERO-PENDULO (PID + FF)      ");
  Serial.println("=====================================================");
  Serial.println("Aguardando 3 segundos para armar o ESC em 1000 us...");
  delay(3000);

  float soma = 0.0;
  for (int i = 0; i < 50; i++) {
    soma += lerAnguloBrutoAS5600();
    delay(10);
  }
  theta_offset = soma / 50.0;

  Serial.print("Offset calibrado em repouso: ");
  Serial.print(theta_offset, 2);
  Serial.println(" graus.");
  Serial.println("-----------------------------------------------------");
  Serial.println("COMANDOS VIA SERIAL:");
  Serial.println(" -> Digite um angulo entre 5 e 55 (ex: 25) para ativar");
  Serial.println(" -> Digite 0 ou 'p' para DESLIGAR o motor (1000 us)");
  Serial.println("-----------------------------------------------------");
  Serial.println("Tempo_s,Referencia_deg,Angulo_deg,Pulso_us");

  ultimo_tempo_ms = millis();
}

void loop() {

  if (Serial.available() > 0) {
    String entrada = Serial.readStringUntil('\n');
    entrada.trim();

    if (entrada.length() > 0) {
      if (entrada.equalsIgnoreCase("p") || entrada.equalsIgnoreCase("stop")) {
        sistema_ativo = false;
        theta_ref = 0.0;
        erro_integral = 0.0;
        esc.writeMicroseconds(PULSO_DESLIGADO);
      } else {
        float novo_angulo = entrada.toFloat();
        if (novo_angulo <= 0.0) {
          sistema_ativo = false;
          theta_ref = 0.0;
          erro_integral = 0.0;
          esc.writeMicroseconds(PULSO_DESLIGADO);
        } else {

          theta_ref = constrain(novo_angulo, 5.0, 55.0);
          if (!sistema_ativo) {

            theta_anterior = lerAnguloCalibrado();
            vel_filtrada = 0.0;
            erro_integral = 0.0;
            sistema_ativo = true;
          }
        }
      }
    }
  }

  unsigned long tempo_atual_ms = millis();
  if (tempo_atual_ms - ultimo_tempo_ms >= Ts_ms) {
    ultimo_tempo_ms += Ts_ms;

    theta_atual = lerAnguloCalibrado();

    float vel_bruta = (theta_atual - theta_anterior) / Ts;
    vel_filtrada = (alpha_filtro * vel_filtrada) + ((1.0 - alpha_filtro) * vel_bruta);
    theta_anterior = theta_atual;

    int pulso_final = PULSO_DESLIGADO;

    if (sistema_ativo) {

      float erro = theta_ref - theta_atual;

      float P = Kp * erro;

      erro_integral += (Ki * erro * Ts);
      erro_integral = constrain(erro_integral, -LIMITE_INTEGRAL, LIMITE_INTEGRAL);
      float I = erro_integral;

      float D = -Kd * vel_filtrada;

      float delta_u = P + I + D;

      float u_eq = calcularPulsoEquilibrio(theta_ref);

      pulso_final = (int)round(u_eq + delta_u);
      pulso_final = constrain(pulso_final, PULSO_MIN_ATIVO, PULSO_MAX_ATIVO);
    }

    esc.writeMicroseconds(pulso_final);

    Serial.print(tempo_atual_ms / 1000.0, 2);
    Serial.print(",");
    Serial.print(theta_ref, 2);
    Serial.print(",");
    Serial.print(theta_atual, 2);
    Serial.print(",");
    Serial.println(pulso_final);
  }
}
