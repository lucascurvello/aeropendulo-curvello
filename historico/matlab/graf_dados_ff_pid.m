% Versão anterior: gráfico da simulação do Feedforward + PID.
caminho_figuras = fullfile(fileparts(mfilename('fullpath')), 'figuras');
if ~exist(caminho_figuras, 'dir')
    mkdir(caminho_figuras);
end

t = out.tout;
theta_ref = out.ref_data;
f_teta = out.teta_data;

fig = figure('Color', 'w', 'Units', 'centimeters', 'Position', [5, 5, 14.5, 6]);
ax = axes('Parent', fig);
hold(ax, 'on');

plot(ax, t, theta_ref, '-b', 'LineWidth', 2);
plot(ax, t, f_teta, '-r', 'LineWidth', 2);

set(ax, 'Color', 'w', ...
    'XColor', 'k', 'YColor', 'k', ...
    'LineWidth', 1.2, 'Box', 'on', 'TickDir', 'in');

grid(ax, 'on');
set(ax, 'GridColor', [0.4 0.4 0.4], 'GridAlpha', 0.25);

xlabel(ax, 'Tempo $\mathrm{(s)}$', 'Interpreter', 'latex', 'Color', 'k', 'FontSize', 11);
ylabel(ax, '$\mathrm{\theta(t)}$ $\mathrm{(^\circ)}$', 'Interpreter', 'latex', 'Color', 'k', 'FontSize', 11);

 xlim(ax, [0 max(t)]);

nome_arquivo = 'simulacao_dados_ff_pid.eps';
exportgraphics(fig, fullfile(caminho_figuras, nome_arquivo), 'ContentType', 'vector', 'BackgroundColor', 'w');

disp(['Gráfico exportado com sucesso para: ' fullfile(caminho_figuras, nome_arquivo)]);
