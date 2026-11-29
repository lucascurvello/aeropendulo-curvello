% Parâmetros usados pelos modelos Simulink do PID digital.
b0 = 4.25;  a1 = 2.235;  a0 = 11.82;

Ts = 0.13;

Kp = 0.2213;  Ki = 2.6573;  Kd = 0.6473;

K_grav   = 309.28;
U_OFFSET = 1035;
U_MIN    = 1000;
U_MAX    = 1340;
I_MAX    = U_MAX - U_OFFSET;
