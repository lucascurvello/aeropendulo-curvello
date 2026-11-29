// Teste do motor: o potenciômetro define o pulso enviado ao ESC (1000 a 2000 us).

#include <Servo.h>

const int PIN_ESC = 9;
const int PIN_POT = A0;

const int PULSO_MIN = 1000;
const int PULSO_MAX = 2000;

Servo esc;

void setup() {
  Serial.begin(115200);

  esc.attach(PIN_ESC, PULSO_MIN, PULSO_MAX);

  Serial.println("Iniciando sequencia de armamento do ESC...");

  esc.writeMicroseconds(PULSO_MIN);

  delay(3000);

  Serial.println("ESC pronto para operacao!");
}

void loop() {

  int leituraPot = analogRead(PIN_POT);

  int pulso = map(leituraPot, 0, 1023, PULSO_MIN, PULSO_MAX);

  esc.writeMicroseconds(pulso);

  Serial.print("Potenciometro: ");
  Serial.print(leituraPot);
  Serial.print(" | Pulso: ");
  Serial.print(pulso);
  Serial.println(" us");

  delay(20);
}
