% Gráfico de uma gravação do Arduino.
dados = readmatrix(fullfile(fileparts(mfilename('fullpath')), '..', 'dados', 'ff_pid_09.txt'), 'CommentStyle', '%');

setpoint = dados(:, 2);
angulo = dados(:, 3);

figure('Color', 'w', 'Units', 'centimeters', 'Position', [5, 5, 14.5, 6]);

plot(setpoint, '-r', 'LineWidth', 2);
hold on;
plot(angulo, '-b', 'LineWidth', 2);
hold off;

grid on;
set(gca, 'GridColor', [0.4 0.4 0.4], 'GridAlpha', 0.25);

set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', ...
    'LineWidth', 1.2, 'Box', 'on', 'TickDir', 'in');

xlabel('$\mathrm{Amostras}$', 'Interpreter', 'latex', 'Color', 'k', 'FontSize', 11);
ylabel('$\mathrm{\hat{A}ngulo\ (^\circ)}$', 'Interpreter', 'latex', 'Color', 'k', 'FontSize', 11);

caminho_figuras = fullfile(fileparts(mfilename('fullpath')), 'figuras');

if ~exist(caminho_figuras, 'dir')
    mkdir(caminho_figuras);
end

nome_do_grafico = fullfile(caminho_figuras, 'grafico_comparacao_pid.eps');
exportgraphics(gcf, nome_do_grafico, 'ContentType', 'vector', 'BackgroundColor', 'w');
