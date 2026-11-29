// Versão preliminar: Feedforward + PID.

#include <Servo.h>
#include <Wire.h>

Servo esc;
const int PINO_ESC = 9;

const int AS5600_ADDR = 0x36;
const int REG_RAW_ANGLE = 0x0E;

float theta_offset = 0.0;

float Kp = 2.20;
float Ki = 1.60;
float Kd = 0.90;

const float U_OFFSET = 1015.4;
const float K_GRAV = 309.28;

const int U_MIN = 1000;
const int U_MAX = 1340;

float theta_alvo = 45.0;
float theta_ref  = 0.0;
const float VELOCIDADE_REF = 30.0;

float I_out = 0.0;
float theta_medido_anterior = 0.0;
float derivada_filtrada = 0.0;
unsigned long tempo_anterior = 0;
unsigned long tempo_serial_anterior = 0;
unsigned long tempo_inicio_gravacao = 0;
const int Ts_ms = 20;

float lerAnguloAS5600() {
  Wire.beginTransmission(AS5600_ADDR);
  Wire.write(REG_RAW_ANGLE);
  Wire.endTransmission(false);

  Wire.requestFrom(AS5600_ADDR, 2);

  if (Wire.available() == 2) {
    uint16_t highByte = Wire.read();
    uint16_t lowByte  = Wire.read();
    uint16_t raw_angle = (highByte << 8) | lowByte;
    return (raw_angle * 360.0) / 4096.0;
  }
  return 0.0;
}

void setup() {
  Serial.begin(115200);
  Wire.begin();
  Wire.setClock(400000);

  Serial.println("Calibrando AS5600... Deixe a haste pendurada na vertical e parada.");
  delay(2000);

  float soma_leituras = 0;
  for(int i=0; i<10; i++) {
    soma_leituras += lerAnguloAS5600();
    delay(10);
  }
  theta_offset = soma_leituras / 10.0;
  Serial.print("Zero calibrado em: ");
  Serial.println(theta_offset);

  esc.attach(PINO_ESC);

  Serial.println("Armando o ESC...");
  esc.writeMicroseconds(1000);
  delay(3000);

  Serial.println("==================================================");
  Serial.println("INICIE A GRAVAÇÃO NO COOLTERM AGORA!");
  Serial.println("==================================================");
  delay(2000);

  Serial.println("Tempo_s,Theta_Alvo,Theta_Rampa,Theta_Medido,u_PID,u_FF,u_Total");

  tempo_anterior = millis();
  tempo_serial_anterior = millis();
  tempo_inicio_gravacao = millis();
}

void loop() {

  if (Serial.available() > 0) {
    char primeiro_char = Serial.peek();
    if (primeiro_char == '\n' || primeiro_char == '\r' || primeiro_char == ' ') {
      Serial.read();
    } else {
      float novo_setpoint = Serial.parseFloat();

      while (Serial.available() > 0) {
        Serial.read();
      }

      if (novo_setpoint >= 0.0 && novo_setpoint <= 90.0) {
        theta_alvo = novo_setpoint;

      }
    }
  }

  unsigned long tempo_atual = millis();

  if (tempo_atual - tempo_anterior >= Ts_ms) {
    float dt = (tempo_atual - tempo_anterior) / 1000.0;
    tempo_anterior = tempo_atual;

    bool em_rampa = false;
    float passo_max = VELOCIDADE_REF * dt;
    if (theta_ref < theta_alvo) {
      theta_ref += passo_max;
      if (theta_ref > theta_alvo) theta_ref = theta_alvo;
      em_rampa = true;
    } else if (theta_ref > theta_alvo) {
      theta_ref -= passo_max;
      if (theta_ref < theta_alvo) theta_ref = theta_alvo;
      em_rampa = true;
    }

    float leitura_atual = lerAnguloAS5600();
    float theta_medido = leitura_atual - theta_offset;

    if (theta_medido < -180.0) theta_medido += 360.0;
    if (theta_medido > 180.0) theta_medido -= 360.0;

    float erro = theta_ref - theta_medido;

    float theta_ref_rad = theta_ref * (PI / 180.0);
    float u_ff = U_OFFSET + (K_GRAV * sin(theta_ref_rad));

    float P_out = Kp * erro;

    float vel_angular = (theta_medido - theta_medido_anterior) / dt;
    derivada_filtrada = (0.4 * vel_angular) + (0.6 * derivada_filtrada);
    theta_medido_anterior = theta_medido;
    float D_out = -Kd * derivada_filtrada;

    I_out += (Ki * erro * dt);

    float limite_I = em_rampa ? 20.0 : 65.0;
    if (I_out > limite_I)  I_out = limite_I;
    if (I_out < -limite_I) I_out = -limite_I;

    float u_pid = P_out + I_out + D_out;

    float u_total_float = u_ff + u_pid;
    int u_total = (int)round(u_total_float);

    if (u_total > U_MAX) u_total = U_MAX;
    if (u_total < U_MIN) u_total = U_MIN;

    esc.writeMicroseconds(u_total);

    if (tempo_atual - tempo_serial_anterior >= 60) {
      tempo_serial_anterior = tempo_atual;

      float tempo_decorrido = (tempo_atual - tempo_inicio_gravacao) / 1000.0;

      Serial.print(tempo_decorrido, 3); Serial.print(",");
      Serial.print(theta_alvo, 2); Serial.print(",");
      Serial.print(theta_ref, 2); Serial.print(",");
      Serial.print(theta_medido, 2); Serial.print(",");
      Serial.print(u_pid, 2); Serial.print(",");
      Serial.print(u_ff, 2); Serial.print(",");
      Serial.println(u_total);
    }
  }
}
