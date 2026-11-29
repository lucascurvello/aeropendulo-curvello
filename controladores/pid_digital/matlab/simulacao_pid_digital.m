% Simulação do ensaio do PID digital com o modelo não linear.
clear; clc; close all;

b0 = 4.25; a1 = 2.235; K_grav = 309.28;

Ts   = 0.13;
Kp   = 0.2213;
Ki_d = 2.6573*Ts;
Kd_d = 0.6473/Ts;

U_OFFSET = 1035; U_MIN = 1000; U_MAX = 1340;
I_MAX = U_MAX - U_OFFSET;
V_MAX = 15; THETA_FINAL = 60; T_RAMPA = 3; T_FINAL = 30;

dt = 1e-3; nsub = round(Ts/dt); N = round(T_FINAL/Ts);
x = [0; 0]; I = 0; th_ant = 0; r = 0; alvo = 0;
t = (0:N-1)'*Ts; th = zeros(N,1); u = zeros(N,1); ref = zeros(N,1);
for n = 1:N
    if t(n) >= T_RAMPA, alvo = THETA_FINAL; end
    r = min(r + V_MAX*Ts, alvo);
    y = x(1); e = r - y;
    I = max(min(I + Ki_d*e, I_MAX), -I_MAX);
    D = -Kd_d*(y - th_ant); th_ant = y;
    un = round(Kp*e + I + D + U_OFFSET);
    un = max(min(un, U_MAX), U_MIN);
    th(n) = y; u(n) = un; ref(n) = r;
    for j = 1:nsub
        ueff = max(un - U_OFFSET, 0);
        acc  = -a1*x(2) + b0*(ueff - K_grav*sind(x(1)));
        x    = x + dt*[x(2); acc];
    end
end

figure('Color','w');
subplot(2,1,1); plot(t, ref, '--k', 'LineWidth', 1.5); hold on; stairs(t, th, '-b', 'LineWidth', 1.5);
grid on; ylabel('\theta (graus)'); legend('Referência','Planta simulada','Location','southeast');
subplot(2,1,2); stairs(t, u, '-b', 'LineWidth', 1.5); hold on; yline(U_MAX, ':k');
grid on; ylabel('u (\mus)'); xlabel('Tempo (s)'); legend('Sinal de controle','Saturação','Location','southeast');
fprintf('theta max = %.2f graus | u max = %d us\n', max(th), max(u));
