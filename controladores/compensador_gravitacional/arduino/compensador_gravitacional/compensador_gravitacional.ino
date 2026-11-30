// Compensador gravitacional + PID digital (Ts = 130 ms). A compensação usa o ângulo medido.

#include <Servo.h>
#include <Wire.h>

Servo esc;
const int PINO_ESC = 9;

const int AS5600_ADDR = 0x36;
const int REG_RAW_ANGLE = 0x0E;
float theta_offset = 0.0;

const int   Ts_ms = 130;
const float Ts    = 0.130;

const float Kp   = 1.7646;
const float Ki_d = 0.1101;
const float Kd_d = 4.2529;

const float U_OFFSET = 1035.0;
const float K_GRAV   = 250.0;

const int   U_MIN = 1000;
const int   U_MAX = 1340;
const float I_MAX = 80.0;

const float VELOCIDADE_REF = 15.0;
const float PASSO_DEGRAU   = 15.0;
const float THETA_FINAL    = 60.0;
const unsigned long T_PRIMEIRO_DEGRAU_MS = 1000;
const unsigned long INTERVALO_DEGRAU_MS  = 5000;
const unsigned long T_ENSAIO_MS          = 24000;

float theta_alvo = 0.0;
float theta_ref  = 0.0;
bool  ensaio_encerrado = false;

float I_out = 0.0;
float theta_anterior = 0.0;
unsigned long tempo_inicio_controle = 0;
unsigned long proxima_amostra = 0;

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

float lerThetaMedido() {
  float th = lerAnguloAS5600() - theta_offset;
  if (th < -180.0) th += 360.0;
  if (th >  180.0) th -= 360.0;
  return th;
}

void setup() {
  Serial.begin(115200);
  Wire.begin();
  Wire.setClock(400000);

  Serial.println("% COMPENSADOR GRAVITACIONAL + PID DIGITAL: Kp=1.7646 Ki_d=0.1101 Kd_d=4.2529 wn=3 Ts=130ms");
  Serial.println("% GC: U_OFFSET=1035 K_GRAV=250.0 | I_MAX=80");
  Serial.println("% Calibrando AS5600... Deixe a haste pendurada na vertical e parada.");
  delay(2000);
  float soma = 0;
  for (int i = 0; i < 10; i++) { soma += lerAnguloAS5600(); delay(10); }
  theta_offset = soma / 10.0;
  Serial.print("% Zero calibrado em: ");
  Serial.println(theta_offset);

  esc.attach(PINO_ESC);
  Serial.println("% Armando o ESC...");
  esc.writeMicroseconds(1000);
  delay(3000);

  Serial.println("% ESC Armado! Degraus de 15 graus a cada 5 s (primeiro em t = 1 s) ate 60 graus.");
  Serial.println("% tempo[s]\talvo[graus]\tref[graus]\ttheta[graus]\tu_pid[us]\tu_gc[us]\tu_total[us]");

  theta_anterior = lerThetaMedido();
  tempo_inicio_controle = millis();
  proxima_amostra = tempo_inicio_controle;
}

void loop() {
  if (ensaio_encerrado) return;

  unsigned long agora = millis();
  if ((long)(agora - proxima_amostra) < 0) return;
  unsigned long t_rel = proxima_amostra - tempo_inicio_controle;
  proxima_amostra += Ts_ms;

  if (t_rel >= T_ENSAIO_MS) {
    esc.writeMicroseconds(U_MIN);
    ensaio_encerrado = true;
    Serial.println("% >>> FIM DO ENSAIO: motor desligado <<<");
    return;
  }

  if (t_rel >= T_PRIMEIRO_DEGRAU_MS) {
    long k = (long)((t_rel - T_PRIMEIRO_DEGRAU_MS) / INTERVALO_DEGRAU_MS) + 1;
    float novo_alvo = min(PASSO_DEGRAU * k, THETA_FINAL);
    if (novo_alvo != theta_alvo) {
      theta_alvo = novo_alvo;
      Serial.print("% >>> NOVO ALVO: ");
      Serial.println(theta_alvo);
    }
  }

  float passo_max = VELOCIDADE_REF * Ts;
  if (theta_ref < theta_alvo)      theta_ref = min(theta_ref + passo_max, theta_alvo);
  else if (theta_ref > theta_alvo) theta_ref = max(theta_ref - passo_max, theta_alvo);
  bool em_rampa = (theta_ref != theta_alvo);

  float theta_medido = lerThetaMedido();
  float erro = theta_ref - theta_medido;

  float u_gc = U_OFFSET + K_GRAV * sin(theta_medido * PI / 180.0);

  float P_out = Kp * erro;
  if (!em_rampa) {
    I_out += Ki_d * erro;
    if (I_out >  I_MAX) I_out =  I_MAX;
    if (I_out < -I_MAX) I_out = -I_MAX;
  }
  float D_out = -Kd_d * (theta_medido - theta_anterior);
  theta_anterior = theta_medido;
  float u_pid = P_out + I_out + D_out;

  int u_total = (int)round(u_gc + u_pid);
  if (u_total > U_MAX) u_total = U_MAX;
  if (u_total < U_MIN) u_total = U_MIN;
  esc.writeMicroseconds(u_total);

  Serial.print(t_rel / 1000.0, 3); Serial.print("\t");
  Serial.print(theta_alvo);        Serial.print("\t");
  Serial.print(theta_ref);         Serial.print("\t");
  Serial.print(theta_medido);      Serial.print("\t");
  Serial.print(u_pid);             Serial.print("\t");
  Serial.print(u_gc);              Serial.print("\t");
  Serial.println(u_total);
}
