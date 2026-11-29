% Regressão linear do empuxo na faixa de 1040 a 1340 us para obter K_m.
clear; clc; close all;

caminho_figuras = fullfile(fileparts(mfilename('fullpath')), 'figuras');
if ~exist(caminho_figuras, 'dir')
    mkdir(caminho_figuras);
end

u = [1040, 1070, 1090, 1100, 1120, 1140, 1160, 1180, 1200, ...
    1220, 1230, 1240, 1260, 1280, 1300, 1320, 1340];
peso_g = [11, 32, 47, 52, 67, 81, 96, 108, 122, ...
    141, 145, 151, 161, 170, 182, 192, 200];

g = 9.81;
Fp = (peso_g / 1000) * g;

coef = polyfit(u, Fp, 1);
Km = coef(1);
c  = coef(2);
u_dead = -c / Km;

u_reta = linspace(1015, 1340, 100);
Fp_reta = polyval(coef, u_reta);

figure('Position', [100, 100, 800, 320], 'Color', 'w');

plot(u, Fp, 'ob', 'MarkerFaceColor', 'b', 'MarkerSize', 5, ...
    'DisplayName', 'Dados da Balan\c{c}a');
hold on;
plot(u_reta, Fp_reta, '-r', 'LineWidth', 2, ...
    'DisplayName', ['Regress\~ao: $F_p =$ ' strrep(sprintf('%.5f', Km), '.', ',') ' $\cdot\, u(t) \,-$ ' strrep(sprintf('%.2f', abs(c)), '.', ',')]);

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

xlabel('Comando $u(t) \quad [\mathrm{\mu s}]$', ...
    'Interpreter', 'latex', 'FontSize', 12, 'Color', 'k');
ylabel('For\c{c}a de Empuxo, $F_p$ [N]', ...
    'Interpreter', 'latex', 'FontSize', 12, 'Color', 'k');

leg = legend('Location', 'northwest', ...
    'Interpreter', 'latex', ...
    'FontSize', 10, ...
    'TextColor', 'k', ...
    'EdgeColor', 'k', ...
    'Color', 'w');

xlim([1000 1360]);
ylim([0 2.1]);

arquivo_saida = fullfile(caminho_figuras, 'identificacao_km.eps');
virgula_eixos(gcf);
exportgraphics(gcf, arquivo_saida, 'ContentType', 'vector', 'BackgroundColor', 'w');
fprintf('Figura exportada com sucesso em:\n%s\n', arquivo_saida);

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
