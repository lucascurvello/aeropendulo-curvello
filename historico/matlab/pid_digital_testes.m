% Testes iniciais do PID digital.
clear all; close all; clc;

s = tf('s');
G_teo = 4.25 / (s^2 + 2.235*s + 11.82);

[Wn, Z] = damp(G_teo);
wn = Wn(1);
zeta = Z(1);

wd = wn * sqrt(1 - zeta^2);
Td = 2*pi / wd;
Ts = round((Td / 15) * 100) / 100;

G_D = c2d(G_teo, Ts, 'zoh')

disp('Ajuste o PID na janela. Depois clique em "Export" (seta verde no menu superior).');
disp('O MATLAB vai salvar o controlador no Workspace com o nome "C".');

Kp = C.Kp;
Ki = C.Ki * Ts;
Kd = C.Kd / Ts;

fprintf('--- Parâmetros do PID Tunado Visualmente ---\n');
fprintf('Ts = %.3f s\n', Ts);
fprintf('Kp = %.4f\n', Kp);
fprintf('Ki = %.4f\n', Ki);
fprintf('Kd = %.4f\n', Kd);

Malha_Fechada = feedback(C * G_D, 1);

figure;
step(Malha_Fechada);
title('Resposta ao Degrau - PID Tunado Visualmente');
grid on;
