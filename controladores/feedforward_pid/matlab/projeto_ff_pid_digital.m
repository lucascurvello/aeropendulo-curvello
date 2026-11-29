% Projeto do PID do Feedforward + PID por alocação de polos, com o ZOH aproximado por Padé.
clear; clc; close all;
pasta = fileparts(mfilename('fullpath'));

s  = tf('s');
b0 = 4.25; a1 = 2.235; a0 = 11.82;
G  = b0/(s^2 + a1*s + a0);
Ts = 0.13;  Pz = 2/Ts;

zeta = 0.80; wn = 3.0; p3 = 2.5;

al2 = 2*zeta*wn + p3; al1 = wn^2 + 2*zeta*wn*p3; al0 = wn^2*p3;
p4  = a1 + Pz - al2;
Kd  = (al1 + al2*p4 - a0 - a1*Pz)/(b0*Pz);
Kp  = (al0 + al1*p4 - a0*Pz)/(b0*Pz);
Ki  = al0*p4/(b0*Pz);
fprintf('alpha2 = %.3f | alpha1 = %.3f | alpha0 = %.3f | P = %.3f\n', al2, al1, al0, Pz);
fprintf('p4 = %.3f (5*zeta*wn = %.1f)\n', p4, 5*zeta*wn);
fprintf('GANHOS: Kp = %.4f | Ki = %.4f | Kd = %.4f | zero PI = %.2f\n', Kp, Ki, Kd, -Ki/Kp);
Kp_d = Kp; Ki_d = Ki*Ts; Kd_d = Kd/Ts;
fprintf('ARDUINO (Ts = %.0f ms): Kp = %.4f | Ki_d = Ki*Ts = %.4f | Kd_d = Kd/Ts = %.4f\n', 1000*Ts, Kp_d, Ki_d, Kd_d);

Gz = c2d(G, Ts, 'zoh'); z = tf('z', Ts);
Cz = Kp + Ki*Ts*z/(z-1) + (Kd/Ts)*(z-1)/z;
Tz = minreal(Gz*(Kp + Ki*Ts*z/(z-1))/(1 + Gz*Cz), 1e-6);
Tdes = wn^2*p3/((s^2 + 2*zeta*wn*s + wn^2)*(s + p3));
si = stepinfo(Tz); sd = stepinfo(Tdes);
m  = allmargin(Gz*Cz); Ms = norm(1/(1 + Gz*Cz), inf);
fprintf('Resposta desejada (polos especificados): Mp = %.1f %% | ts = %.2f s\n', sd.Overshoot, sd.SettlingTime);
fprintf('Malha discreta: Mp = %.1f %% | ts = %.2f s | polos (s) %s\n', si.Overshoot, si.SettlingTime, mat2str(log(pole(Tz)).'/Ts, 3));
fprintf('Margens: MF = %.1f graus em %.2f rad/s | MG = %.1f dB | Ms = %.2f\n', ...
    min(m.PhaseMargin), m.PMFrequency(m.PhaseMargin == min(m.PhaseMargin)), 20*log10(min(m.GainMargin)), Ms);

[t_sim, ref_sim, th_sim, u_sim, uff_sim] = simula_ff(Kp_d, Ki_d, Kd_d, Ts);
save(fullfile(pasta, 'sim_ff_pid_digital.mat'), 't_sim','ref_sim','th_sim','u_sim','uff_sim','Kp_d','Ki_d','Kd_d','Ts');
fprintf('Simulacao: theta max = %.2f | erro final = %.3f graus | u max = %d us\n', ...
    max(th_sim), 60 - th_sim(end), max(u_sim));
disp('sim_ff_pid_digital.mat salvo.');

function [t, ref, th, u, uff] = simula_ff(Kp, Ki_d, Kd_d, Ts)

    b0 = 4.25; a1 = 2.235; K_grav = 309.28;
    U_OFFSET = 1035; K_GRAV = 309.28;
    U_MIN = 1000; U_MAX = 1340; I_MAX = 80;
    T_ENSAIO = 24; dt = 1e-3; nsub = round(Ts/dt); N = round(T_ENSAIO/Ts);
    x = [0; 0]; I = 0; th_ant = 0; r = 0;
    t = (0:N-1)'*Ts; ref = zeros(N,1); th = zeros(N,1); u = zeros(N,1); uff = zeros(N,1);
    for n = 1:N
        alvo = 15*min(4, max(0, floor((t(n) - 1)/5) + 1));
        passo = 15*Ts;
        if r < alvo, r = min(r + passo, alvo); elseif r > alvo, r = max(r - passo, alvo); end
        em_rampa = (r ~= alvo);
        y = x(1); e = r - y;
        ff = U_OFFSET + K_GRAV*sind(r);
        if ~em_rampa, I = max(min(I + Ki_d*e, I_MAX), -I_MAX); end
        D = -Kd_d*(y - th_ant); th_ant = y;
        un = round(ff + Kp*e + I + D);
        un = max(min(un, U_MAX), U_MIN);
        ref(n) = r; th(n) = y; u(n) = un; uff(n) = ff;
        for j = 1:nsub
            ueff = max(un - U_OFFSET, 0);
            acc  = -a1*x(2) + b0*(ueff - K_grav*sind(x(1)));
            x    = x + dt*[x(2); acc];
        end
    end
end
