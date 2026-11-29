// Teste do ESC com potenciômetro pela biblioteca Servo.

#include <Servo.h>

Servo ServoMotor;

int pino_pot = A5;

int pino_motor = 6;
int valor;

void setup()
{
  Serial.begin(9600);
  ServoMotor.attach(pino_motor);

  Serial.println("Armando o ESC...");
  ServoMotor.write(0);

  delay(5000);

  Serial.println("ESC pronto! Pode acelerar.");
}

void loop()
{

  valor = analogRead(pino_pot);

  valor = map(valor, 0, 1023, 0, 179);

  Serial.print("Potenciometro: ");
  Serial.println(valor);

  ServoMotor.write(valor);

  delay(15);
}
