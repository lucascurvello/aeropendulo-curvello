% Curva de empuxo do motor em função do sinal de controle (dados da balança).

u_t = [1040, 1070, 1090, 1100, 1120, 1140, 1160, 1180, 1200, ...
    1220, 1230, 1240, 1260, 1280, 1300, 1320, 1340, 1360, 1380, 1400];

F_p = [0.1079, 0.3139, 0.4611, 0.5101, 0.6573, 0.7946, 0.9418, 1.0595, 1.1968, ...
    1.3832, 1.4225, 1.4813, 1.5794, 1.6677, 1.7854, 1.8835, 1.9620, 1.9816, 1.9914, 1.9914];

figure('Position', [100, 100, 800, 300], 'Color', 'w');

plot(u_t, F_p, 'ob', 'MarkerFaceColor', 'b', 'MarkerSize', 5);

grid on;
box on;
set(gca, ...
    'Color', 'w', ...
    'XColor', 'k', ...
    'YColor', 'k', ...
    'LineWidth', 1.2, ...
    'TickDir', 'in', ...
    'TickLabelInterpreter', 'latex', ...
    'FontSize', 12, ...
    'GridColor', [0.4 0.4 0.4], ...
    'GridAlpha', 0.25);

xlabel('Comando $u(t) \quad [\mathrm{\mu s}]$', 'Interpreter', 'latex', 'FontSize', 12, 'Color', 'k');
ylabel('For\c{c}a de empuxo, $F_p$ [N]', 'Interpreter', 'latex', 'FontSize', 12, 'Color', 'k');

xlim([1040 1400]);
ylim([0 2.2]);

caminho_figuras = fullfile(fileparts(mfilename('fullpath')), 'figuras');
if ~exist(caminho_figuras, 'dir')
    mkdir(caminho_figuras);
end

virgula_eixos(gcf);
exportgraphics(gcf, fullfile(caminho_figuras, 'caracterizacao_motor.eps'), ...
    'ContentType', 'vector', 'BackgroundColor', 'w');

function virgula_eixos(fig)

    if nargin < 1, fig = gcf; end
    drawnow;
    eixos = findall(fig, 'Type', 'axes');
    for ax = eixos'
        for eixo = 'XY'
            if strcmp(get(ax, [eixo 'Scale']), 'linear')
                ticks = get(ax, [eixo 'Tick']);
                rotulos = strrep(compose('%g', ticks), '.', ',');
                rotulos = strrep(rotulos, '-', '$-$');
                if ~strcmp(get(ax, 'TickLabelInterpreter'), 'latex')
                    rotulos = strrep(rotulos, '$-$', char(8722));
                end
                set(ax, [eixo 'TickLabel'], rotulos, [eixo 'TickMode'], 'manual');
            end
        end
    end
end
