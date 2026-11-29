// Primeiro teste do ESC com potenciômetro.

#include <Servo.h>

Servo esc;

const int pinoPotenciometro = A5;
const int pinoESC = 5;

int valorPotenciometro;
int pulsoPWM;

void setup() {

  esc.attach(pinoESC);

  esc.writeMicroseconds(1000);
  Serial.begin(9600);
  delay(2000);
}

void loop() {

  valorPotenciometro = analogRead(pinoPotenciometro);

  pulsoPWM = map(valorPotenciometro, 0, 1023, 1, 2);

  esc.writeMicroseconds(pulsoPWM);
  Serial.println(valorPotenciometro);

  delay(15);
}
