% Parâmetros carregados antes de rodar PID.slx.
clear; clc;

Ts = 0.13;
Kp = 0.75;
Ki = 0.15;
Kd = 1.33;

U_OFFSET = 1037.0;
U_MIN = 1000.0;
U_MAX = 1340.0;

I_MAX = 270.0;
I_out = 0;

b0 = 4.25;  a1 = 2.235;  a0 = 11.82;
s  = tf('s');
G  = b0/(s^2 + a1*s + a0);

Ts = 0.13;

Kp = 0.2213;  Ki = 2.6573;  Kd = 0.6473;

K_grav   = 309.28;
U_OFFSET = 1037;  U_MIN = 1000;  U_MAX = 1340;
I_MAX    = U_MAX - U_OFFSET;
