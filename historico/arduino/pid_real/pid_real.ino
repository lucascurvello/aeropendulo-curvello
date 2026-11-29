// Versão preliminar: PID digital com Ts = 130 ms e ganhos ajustados à mão.

#include <Servo.h>
#include <Wire.h>

Servo esc;
const int PINO_ESC = 9;

const int AS5600_ADDR = 0x36;
const int REG_RAW_ANGLE = 0x0E;
float theta_offset = 0.0;

const float Kp = 0.75;
const float Ki = 0.15;
const float Kd = 1.33;

const float U_OFFSET = 1030.0;
const int U_MIN = 1000;
const int U_MAX = 1340;

const float I_MAX = 270.0;

float theta_alvo = 0.0;
float theta_ref = 0.0;
const float VELOCIDADE_REF = 15.0;
bool degrau_aplicado = false;
unsigned long tempo_inicio_controle = 0;

float I_out = 0.0;
float theta_anterior = 0.0;
unsigned long tempo_anterior = 0;
const int Ts_ms = 130;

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

  Serial.println("% ESC Armado! Iniciando controle em 0 graus. O alvo subira para 60 graus em 3 segundos.");

  theta_anterior = lerAnguloAS5600() - theta_offset;

  tempo_inicio_controle = millis();
  tempo_anterior = millis();
}

void loop() {
  unsigned long tempo_atual = millis();

  if (!degrau_aplicado && (tempo_atual - tempo_inicio_controle >= 3000)) {
    theta_alvo = 60.0;
    degrau_aplicado = true;
    Serial.println("% >>> INICIANDO RAMPA PARA 60 GRAUS <<<");
  }

  if (tempo_atual - tempo_anterior >= Ts_ms) {
    float dt = (tempo_atual - tempo_anterior) / 1000.0;
    tempo_anterior = tempo_atual;

    float passo_max = VELOCIDADE_REF * dt;
    if (theta_ref < theta_alvo) {
      theta_ref += passo_max;
      if (theta_ref > theta_alvo) theta_ref = theta_alvo;
    } else if (theta_ref > theta_alvo) {
      theta_ref -= passo_max;
      if (theta_ref < theta_alvo) theta_ref = theta_alvo;
    }

    float leitura_atual = lerAnguloAS5600();
    float theta_medido = leitura_atual - theta_offset;
    if (theta_medido < -180.0) theta_medido += 360.0;
    if (theta_medido > 180.0) theta_medido -= 360.0;

    float erro = theta_ref - theta_medido;

    float P_out = Kp * erro;

    I_out += Ki * erro;
    if (I_out > I_MAX) I_out = I_MAX;
    if (I_out < -I_MAX) I_out = -I_MAX;

    float D_out = -Kd * (theta_medido - theta_anterior);
    theta_anterior = theta_medido;

    float u_pid = P_out + I_out + D_out;
    float u_total_float = u_pid + U_OFFSET;
    int u_total = (int)round(u_total_float);

    if (u_total > U_MAX) u_total = U_MAX;
    if (u_total < U_MIN) u_total = U_MIN;

    esc.writeMicroseconds(u_total);

    float tempo_segundos = (tempo_atual - tempo_inicio_controle) / 1000.0;
    Serial.print(tempo_segundos, 3);
    Serial.print("\t");
    Serial.print(theta_ref);
    Serial.print("\t");
    Serial.print(theta_medido);
    Serial.print("\t");
    Serial.print(u_pid);
    Serial.print("\t");
    Serial.println(u_total);
  }
}
