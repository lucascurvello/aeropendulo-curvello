% Validação das funções de transferência com cálculo do RMSE.
clear; clc; close all;

nome_arquivo = fullfile(fileparts(mfilename('fullpath')), '..', 'dados', 'validacao_TFs.txt');
if ~exist(nome_arquivo, 'file')
    error('Arquivo "%s" não encontrado. Salve o CSV do CoolTerm na mesma pasta.', nome_arquivo);
end

dados = readmatrix(nome_arquivo);
t_raw = dados(:, 1) / 1000;
u_raw = dados(:, 2);
y_raw = dados(:, 3);

u_eq = u_raw(1);
y_eq = y_raw(1);

u_delta = u_raw - u_eq;
y_delta = y_raw - y_eq;

Ts = 0.02;
t = (0:length(u_delta)-1)' * Ts;

s = tf('s');
theta0_deg = 59.4;

G_num = 4.306 / (s^2 + 0.977055*s + 23.2434 * cosd(theta0_deg));
G_exp = 4.25 / (s^2 + 2.235*s + 11.82);
G_nova = 4.0353411 / (s^2 + 0.91564866*s + 11.086922);

zona_morta_us = 90;
u_sim = u_delta - zona_morta_us;
u_sim(u_sim < 0) = 0;

[y_num, ~]  = lsim(G_num, u_sim, t);
[y_exp, ~]  = lsim(G_exp, u_sim, t);
[y_nova, ~] = lsim(G_nova, u_sim, t);

t_inicial_rmse = 5.0;
t_final_rmse = 48.5;

idx_rmse = (t >= t_inicial_rmse) & (t <= t_final_rmse);

y_real_val = y_delta(idx_rmse);
y_num_val  = y_num(idx_rmse);
y_exp_val  = y_exp(idx_rmse);
y_nova_val = y_nova(idx_rmse);

rmse_num  = sqrt(mean((y_real_val - y_num_val).^2));
rmse_exp  = sqrt(mean((y_real_val - y_exp_val).^2));
rmse_nova = sqrt(mean((y_real_val - y_nova_val).^2));

fprintf('\n--- RESULTADOS DO RMSE (Janela: %.1f s a %.1f s) ---\n', t_inicial_rmse, t_final_rmse);
fprintf('TF Analítica - Wn      : %.4f graus\n', rmse_num);
fprintf('TF Experimental        : %.4f graus\n', rmse_exp);
fprintf('TF Analítica - J Puro  : %.4f graus\n', rmse_nova);
fprintf('-----------------------------------------------------\n');

fig = figure('Position', [100, 100, 800, 450], 'Color', 'w');

ax1 = subplot(2, 1, 1);
hold(ax1, 'on');

plot(ax1, t, y_delta, '-k', 'LineWidth', 1.5, 'DisplayName', 'Planta Real');
plot(ax1, t, y_num, '-b', 'LineWidth', 1, 'DisplayName', 'TF Anal\''itica - Wn');
plot(ax1, t, y_exp, '-r', 'LineWidth', 1, 'DisplayName', 'TF Experimental');
plot(ax1, t, y_nova, '-', 'Color', [0 0.5 0], 'LineWidth', 1, 'DisplayName', 'TF Anal\''itica - J Puro');

grid(ax1, 'on');
box(ax1, 'on');
set(ax1, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', ...
    'LineWidth', 1.2, 'TickDir', 'in', ...
    'GridColor', [0.4 0.4 0.4], 'GridAlpha', 0.25, ...
    'FontSize', 12, 'TickLabelInterpreter', 'latex');

ylabel(ax1, 'Varia\c{c}\~ao $\Delta\theta$ [$^\circ$]', 'Interpreter', 'latex', 'Color', 'k', 'FontSize', 12);

lgd1 = legend(ax1, 'show', 'Location', 'best');
set(lgd1, 'TextColor', 'k', 'EdgeColor', 'k', 'Color', 'w', 'Interpreter', 'latex', 'FontSize', 10);

ax2 = subplot(2, 1, 2);
hold(ax2, 'on');

stairs(ax2, t, u_delta, '-k', 'LineWidth', 1.5, 'DisplayName', 'Enviado \`a Planta Real ($\Delta u$)');
stairs(ax2, t, u_sim, '--b', 'LineWidth', 1, 'DisplayName', 'Aplicado nas TFs ($\Delta u - 90\,\mathrm{\mu s}$)');

grid(ax2, 'on');
box(ax2, 'on');
set(ax2, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', ...
    'LineWidth', 1.2, 'TickDir', 'in', ...
    'GridColor', [0.4 0.4 0.4], 'GridAlpha', 0.25, ...
    'FontSize', 12, 'TickLabelInterpreter', 'latex');

xlabel(ax2, 'Tempo [$\mathrm{s}$]', 'Interpreter', 'latex', 'Color', 'k', 'FontSize', 12);
ylabel(ax2, 'Comando [$\mathrm{\mu s}$]', 'Interpreter', 'latex', 'Color', 'k', 'FontSize', 12);

lgd2 = legend(ax2, 'show', 'Location', 'best');
set(lgd2, 'TextColor', 'k', 'EdgeColor', 'k', 'Color', 'w', 'Interpreter', 'latex', 'FontSize', 10);

linkaxes([ax1, ax2], 'x');
xlim(ax1, [5, 48.5]);

caminho_figuras = fullfile(fileparts(mfilename('fullpath')), 'figuras');
if ~exist(caminho_figuras, 'dir')
    mkdir(caminho_figuras);
end
arquivo_saida = fullfile(caminho_figuras, 'validacao_planta_csv.eps');
exportgraphics(fig, arquivo_saida, 'ContentType', 'vector', 'BackgroundColor', 'w');
fprintf('Gráfico exportado com sucesso em:\n%s\n', arquivo_saida);
