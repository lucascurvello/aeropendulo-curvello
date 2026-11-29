// Versão preliminar: Feedforward + PID.

#include <Servo.h>
#include <Wire.h>

Servo esc;
const int PINO_ESC = 9;

const int AS5600_ADDR = 0x36;
const int REG_RAW_ANGLE = 0x0E;

float theta_offset = 0.0;

float Kp = 3.995;
float Ki = 7.529;
float Kd = 1.451;

const float U_OFFSET = 1037.0;
const float K_GRAV   = 309.28;

const int U_MIN = 1000;
const int U_MAX = 1340;

float theta_alvo = 0.0;
float theta_ref  = 0.0;
const float VELOCIDADE_REF = 15.0;

unsigned long tempo_degrau_anterior = 0;
const unsigned long INTERVALO_DEGRAU = 5000;
bool inicio_sequencia = false;

float I_out = 0.0;
float theta_medido_anterior = 0.0;
unsigned long tempo_anterior = 0;
unsigned long tempo_serial_anterior = 0;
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

  Serial.println("% Calibrando AS5600... Deixe a haste pendurada na vertical e parada.");
  delay(2000);

  float soma_leituras = 0;
  for(int i=0; i<10; i++) {
    soma_leituras += lerAnguloAS5600();
    delay(10);
  }
  theta_offset = soma_leituras / 10.0;
  Serial.print("% Zero calibrado em: ");
  Serial.println(theta_offset);

  esc.attach(PINO_ESC);

  Serial.println("% Armando o ESC...");
  esc.writeMicroseconds(1000);
  delay(3000);
  Serial.println("% ESC Armado! Aguardando 5 segundos antes de iniciar a sequencia...");
  delay(5000);

  tempo_anterior = millis();
  tempo_serial_anterior = millis();
  tempo_degrau_anterior = millis();
  inicio_sequencia = true;
}

void loop() {
  unsigned long tempo_atual = millis();

  if (inicio_sequencia && (tempo_atual - tempo_degrau_anterior >= INTERVALO_DEGRAU)) {
    tempo_degrau_anterior = tempo_atual;

    if (theta_alvo < 60.0) {
      theta_alvo += 15.0;
      I_out = 0.0;
      Serial.print("% >> NOVO SETPOINT: ");
      Serial.println(theta_alvo);
    } else {

      Serial.println("% >> Sequencia concluida. Mantendo em 60 graus.");
      inicio_sequencia = false;
    }
  }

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
    theta_medido_anterior = theta_medido;
    float D_out = -Kd * vel_angular;

    if (!em_rampa || abs(theta_alvo - theta_ref) < 3.0) {
      I_out += (Ki * erro * dt);
    }

    const float limite_I = 45.0;
    if (I_out > limite_I)  I_out = limite_I;
    if (I_out < -limite_I) I_out = -limite_I;

    float u_pid = P_out + I_out + D_out;

    float u_total_float = u_ff + u_pid;
    int u_total = (int)round(u_total_float);

    if (theta_alvo == 0.0 && theta_ref == 0.0 && theta_medido < 1.0) {
      u_total = 1015;
    }

    if (u_total > U_MAX) u_total = U_MAX;
    if (u_total < U_MIN) u_total = U_MIN;

    esc.writeMicroseconds(u_total);

    if (tempo_atual - tempo_serial_anterior >= 50) {
      tempo_serial_anterior = tempo_atual;

      float tempo_segundos = tempo_atual / 1000.0;

      Serial.print(tempo_segundos, 3);
      Serial.print("\t");
      Serial.print(theta_alvo);
      Serial.print("\t");
      Serial.print(theta_ref);
      Serial.print("\t");
      Serial.print(theta_medido);
      Serial.print("\t");
      Serial.print(u_pid);
      Serial.print("\t");
      Serial.print(u_ff);
      Serial.print("\t");
      Serial.println(u_total);
    }
  }
}
