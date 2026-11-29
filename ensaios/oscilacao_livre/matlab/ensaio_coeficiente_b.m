% Ensaio de oscilação livre: decremento logarítmico, zeta, wn e coeficiente b.
clear; clc; close all;

nome_arquivo = fullfile(fileparts(mfilename('fullpath')), '..', 'dados', 'Angulos_coeficiente_b.txt');
caminho_figuras = fullfile(fileparts(mfilename('fullpath')), 'figuras');

if ~exist(caminho_figuras, 'dir')
    mkdir(caminho_figuras);
end

fileID = fopen(nome_arquivo, 'r');
if fileID == -1
    error('Erro ao abrir o arquivo %s. Verifique se está no diretório correto.', nome_arquivo);
end
dados = textscan(fileID, 'tempo_s:%f angulo_deg:%f');
fclose(fileID);

tempo_bruto  = dados{1};
angulo_bruto = dados{2};

idx = (tempo_bruto >= 22.6) & (tempo_bruto <= 28);
tempo  = tempo_bruto(idx);
angulo = angulo_bruto(idx);

tempo = tempo - tempo(1);

figure('Position', [100, 100, 800, 300], 'Color', 'w');

plot(tempo, angulo, '-b', 'LineWidth', 2);
hold on; grid on; box on;

[pks, locs] = findpeaks(angulo);

locs_positivos = locs(pks > 0);

if length(locs_positivos) >= 3
    idx_p1 = locs_positivos(1);
    idx_p2 = locs_positivos(3);

    plot(tempo(idx_p1), angulo(idx_p1), 'ro', 'MarkerFaceColor', 'r', 'MarkerSize', 6);
    plot(tempo(idx_p2), angulo(idx_p2), 'ro', 'MarkerFaceColor', 'r', 'MarkerSize', 6);

    deslocamento_y = (max(angulo) - min(angulo)) * 0.08;
    text(tempo(idx_p1), angulo(idx_p1) + deslocamento_y, '$\theta_1$', ...
        'Interpreter', 'latex', 'FontSize', 12, 'Color', 'k', 'HorizontalAlignment', 'center');
    text(tempo(idx_p2), angulo(idx_p2) + deslocamento_y, '$\theta_{1+N}$', ...
        'Interpreter', 'latex', 'FontSize', 12, 'Color', 'k', 'HorizontalAlignment', 'center');
else
    warning('Não foram encontradas 3 cristas positivas neste intervalo de dados.');
end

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

xlabel('Tempo [$\mathrm{s}$]', 'Interpreter', 'latex', 'FontSize', 12, 'Color', 'k');
ylabel('\^{A}ngulo [$^\circ$]', 'Interpreter', 'latex', 'FontSize', 12, 'Color', 'k');

xlim([0 max(tempo)]);
y_min = min(angulo);
y_max = max(angulo);
margem_y = (y_max - y_min) * 0.15;
ylim([y_min - margem_y, y_max + margem_y]);

arquivo_saida = fullfile(caminho_figuras, 'ensaio_coeficiente_b.eps');
virgula_eixos(gcf);
exportgraphics(gcf, arquivo_saida, 'ContentType', 'vector', 'BackgroundColor', 'w');
fprintf('Gráfico exportado com sucesso em:\n%s\n', arquivo_saida);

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
