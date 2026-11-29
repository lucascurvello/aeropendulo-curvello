% Filtragem Butterworth dos dados de ângulo.
clear; clc; close all;

dados = readmatrix(fullfile(fileparts(mfilename('fullpath')), '..', 'dados', 'planta_potenciometro.txt'), 'NumHeaderLines', 1);
dados = rmmissing(dados);

Ts = 0.02;
Fs = 1 / Ts;
t = (0:size(dados,1)-1)' * Ts;
u = dados(:, 2);
y = dados(:, 3);

idx = (t >= 20) & (t <= 75);
t_recorte = t(idx);
u_recorte = u(idx);
y_recorte = y(idx);

u0 = mean(u_recorte(1:250));
y0 = mean(y_recorte(1:250));
u_lin = u_recorte - u0;
y_lin = y_recorte - y0;

fc = 2.0;
ordem = 4;

[b, a] = butter(ordem, fc / (Fs/2), 'low');

y_filtrado = filtfilt(b, a, y_lin);

figure('Name', 'Resultado do Filtro Butterworth no Tempo');
plot(t_recorte, y_lin, 'Color', [0.75 0.75 0.75], 'LineWidth', 1, ...
    'DisplayName', 'Sinal Original (Com vibração)');
hold on;
plot(t_recorte, y_filtrado, 'r', 'LineWidth', 1.8, ...
    'DisplayName', 'Sinal Filtrado (Butterworth fc = 2 Hz)');
xlabel('Tempo (s)');
ylabel('Ângulo Relativo (graus)');
title('Comparação: Sinal do Sensor AS5600 Antes e Depois do Filtro');
legend('Location', 'northwest');
grid on;

N = length(y_lin);
f = Fs * (0:floor(N/2)) / N;

fft_orig = abs(fft(detrend(y_lin)) / N);
P1_orig = fft_orig(1:floor(N/2)+1); P1_orig(2:end-1) = 2*P1_orig(2:end-1);

fft_filt = abs(fft(detrend(y_filtrado)) / N);
P1_filt = fft_filt(1:floor(N/2)+1); P1_filt(2:end-1) = 2*P1_filt(2:end-1);

figure('Name', 'FFT: Antes vs Depois do Filtro');
plot(f, P1_orig, 'Color', [0.7 0.7 0.7], 'LineWidth', 1, 'DisplayName', 'FFT Original');
hold on;
plot(f, P1_filt, 'b', 'LineWidth', 1.5, 'DisplayName', 'FFT Pós-Filtro (2 Hz)');
xline(fc, '--r', 'Frequência de Corte (2 Hz)', 'LineWidth', 1.2);
xlim([0 25]);
xlabel('Frequência (Hz)'); ylabel('Amplitude (graus)');
title('Espectro de Frequências: Eliminação dos Harmônicos de Vibração');
legend; grid on;

data_filtrado = iddata(y_filtrado, u_lin, Ts);

tf_2polos = tfest(data_filtrado, 2, 0)
tf_3polos = tfest(data_filtrado, 3, 0)

figure('Name', 'Fit da Funcao de Transferencia (Sinal Filtrado)');
compare(data_filtrado, tf_2polos, tf_3polos);
grid on;
