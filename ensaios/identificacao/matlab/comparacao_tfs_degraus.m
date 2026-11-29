% Comparação das funções de transferência para degraus em torno do ponto de operação.
clear; clc; close all;

s = tf('s');

theta0_deg = 59.4;

G_num = 4.306 / (s^2 + 0.977055*s + 23.2434 * cosd(theta0_deg));

G_exp = 4.25 / (s^2 + 2.235*s + 11.82);

G_nova = 4.0353411 / (s^2 + 0.91564866*s + 11.086922);

Ts = 0.01;
t = 0:Ts:30;
u = zeros(size(t));

t_step = 7;
for i = 1:floor(t(end)/t_step)+1
    idx = (t >= (i-1)*t_step) & (t < i*t_step);

    u(idx) = (rand() - 0.5) * 200;
end

[y_num, ~] = lsim(G_num, u, t);
[y_exp, ~] = lsim(G_exp, u, t);
[y_nova, ~] = lsim(G_nova, u, t);

fig = figure('Color', 'w', 'Units', 'centimeters', 'Position', [5, 5, 14.5, 11]);

ax1 = subplot(2, 1, 1);
hold(ax1, 'on');
plot(ax1, t, y_num, '-b', 'LineWidth', 2, 'DisplayName', 'TF Num\''erica (Anal\''itica)');
plot(ax1, t, y_exp, '-r', 'LineWidth', 2, 'DisplayName', 'TF Experimental (Identificada)');
plot(ax1, t, y_nova, '-', 'Color', [0 0.5 0], 'LineWidth', 2, 'DisplayName', 'TF Nova');
grid(ax1, 'on');
set(ax1, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', ...
    'LineWidth', 1.2, 'Box', 'on', 'TickDir', 'in', ...
    'GridColor', [0.4 0.4 0.4], 'GridAlpha', 0.25, ...
    'FontSize', 10, 'TickLabelInterpreter', 'latex');
ylabel(ax1, 'Varia\c{c}\~ao $\Delta\theta$ [$^\circ$]', 'Interpreter', 'latex', 'Color', 'k', 'FontSize', 11);
title(ax1, 'Compara\c{c}\~ao de Modelos: Resposta a Degraus Aleat\''orios', 'Interpreter', 'latex', 'Color', 'k', 'FontSize', 11);

lgd = legend(ax1, 'show', 'Location', 'best');
set(lgd, 'TextColor', 'k', 'EdgeColor', 'k', 'Color', 'w', 'Interpreter', 'latex', 'FontSize', 10);

ax2 = subplot(2, 1, 2);
hold(ax2, 'on');
stairs(ax2, t, u, '-b', 'LineWidth', 2);
grid(ax2, 'on');
set(ax2, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', ...
    'LineWidth', 1.2, 'Box', 'on', 'TickDir', 'in', ...
    'GridColor', [0.4 0.4 0.4], 'GridAlpha', 0.25, ...
    'FontSize', 10, 'TickLabelInterpreter', 'latex');
xlabel(ax2, 'Tempo [$\mathrm{s}$]', 'Interpreter', 'latex', 'Color', 'k', 'FontSize', 11);
ylabel(ax2, 'Comando $\Delta u(t)$ [$\mathrm{\mu s}$]', 'Interpreter', 'latex', 'Color', 'k', 'FontSize', 11);

linkaxes([ax1, ax2], 'x');
xlim(ax1, [0, 30]);

caminho_figuras = fullfile(fileparts(mfilename('fullpath')), 'figuras');
if ~exist(caminho_figuras, 'dir')
    mkdir(caminho_figuras);
end
exportgraphics(fig, fullfile(caminho_figuras, 'comparacao_TF_degraus.eps'), 'ContentType', 'vector', 'BackgroundColor', 'w');
