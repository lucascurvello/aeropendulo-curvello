% Confere os modelos Simulink contra o cálculo analítico.
clear; clc; close all;
cd(fileparts(mfilename('fullpath')));
parametros_pid;
s = tf('s');  G = b0/(s^2 + a1*s + a0);

out = sim('pid_continuo');
T   = minreal(G*(Kp + Ki/s)/(1 + G*(Kp + Ki/s + Kd*s)));
tt = (0:0.001:8)'; y = step(T, tt); y = interp1(tt, y, out.theta.Time);
fprintf('Etapa 1: erro max Simulink x analitico = %.2e\n', max(abs(squeeze(out.theta.Data) - y)));
fprintf('         polos de malha fechada: %s\n', mat2str(pole(T).',4));

out2 = sim('pid_digital');
Gz = c2d(G, Ts, 'zoh');  z = tf('z', Ts);
Cpi = Kp + Ki*Ts*z/(z-1);  Cd = (Kd/Ts)*(z-1)/z;
Tz  = minreal(Gz*Cpi/(1 + Gz*(Cpi + Cd)));
k   = (0:floor(8/Ts))';
yz  = step(Tz, k*Ts);
th2 = interp1(out2.theta.Time, squeeze(out2.theta.Data), k*Ts);
fprintf('Etapa 2: erro max nas amostras = %.2e | |z| max = %.4f\n', max(abs(th2 - yz)), max(abs(pole(Tz))));

out3 = sim('pid_nao_linear');
th3  = squeeze(out3.theta.Data);  t3 = out3.theta.Time;
ref  = load(fullfile('..','sim_pid_digital.mat'));
th3i = interp1(t3, th3, ref.t_sim(:));
fprintf('Etapa 3: theta max = %.2f graus | theta(40 s) = %.2f | dif. max p/ script do TCC = %.2f graus\n', ...
    max(th3), th3(end), max(abs(th3i - ref.th_sim(:))));

figure; subplot(3,1,1); plot(out.theta.Time, squeeze(out.theta.Data)); grid on; title('Etapa 1 - continuo');
subplot(3,1,2); plot(out2.theta.Time, squeeze(out2.theta.Data)); grid on; title('Etapa 2 - digital');
subplot(3,1,3); plot(t3, th3, ref.t_sim, ref.th_sim, '--'); grid on; title('Etapa 3 - nao linear');
legend('Simulink','projeto\_pid\_digital.m','Location','southeast');
saveas(gcf, 'confere_modelos.png');
