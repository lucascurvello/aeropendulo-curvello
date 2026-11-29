% Planta real x funções de transferência G_id, G_teo,1 e G_teo,2.
clear; clc; close all;
caminho_figuras = fullfile(fileparts(mfilename('fullpath')), 'figuras');
if ~exist(caminho_figuras, 'dir'), mkdir(caminho_figuras); end
arq_dados = fullfile(fileparts(mfilename('fullpath')), '..', 'dados', 'validacao_TFs.txt');

dados = readmatrix(arq_dados);
u_raw = dados(:,2); y_raw = dados(:,3);
u_delta = u_raw - u_raw(1);
y_delta = y_raw - y_raw(1);
Ts = 0.02;
t = (0:length(u_delta)-1)'*Ts;

s = tf('s');
G_id   = 4.25/(s^2 + 2.235*s + 11.82);
G_teo1 = 4.306/(s^2 + 0.977055*s + 23.2434*cosd(59.4));
G_teo2 = 4.0353411/(s^2 + 0.91564866*s + 11.086922);

nomes = {'Planta real', '$G_{id}$ (identificada)', '$G_{teo,1}$ ($J$ experimental)', '$G_{teo,2}$ ($J$ geom\''etrico)'};
casos = struct('zona', {0, 90}, 'arquivo', {'validacao_planta_desalinhado.eps', 'validacao_planta_csv.eps'});

for k = 1:2
    u_sim = max(u_delta - casos(k).zona, 0);
    y1 = lsim(G_id, u_sim, t); y2 = lsim(G_teo1, u_sim, t); y3 = lsim(G_teo2, u_sim, t);

    fig = figure('Color','w','Units','centimeters','Position',[5 5 14.5 13]);
    ax1 = subplot(2,1,1); hold(ax1,'on');
    plot(ax1, t, y_delta, '-k', 'LineWidth', 2.5);
    plot(ax1, t, y1, '-r', 'LineWidth', 1.5);
    plot(ax1, t, y2, '-b', 'LineWidth', 1.5);
    plot(ax1, t, y3, '-', 'Color', [0 0.5 0], 'LineWidth', 1.5);
    ylabel(ax1, 'Varia\c{c}\~ao $\Delta\theta$ [$^\circ$]', 'Interpreter','latex');
    lg1 = legend(ax1, nomes, 'Location','northwest');

    ax2 = subplot(2,1,2); hold(ax2,'on');
    stairs(ax2, t, u_delta, '-k', 'LineWidth', 2.5);
    if casos(k).zona > 0
        stairs(ax2, t, u_sim, '--b', 'LineWidth', 1.5);
        lg2 = legend(ax2, {'Enviado \`a planta real ($\Delta u$)', 'Aplicado nas TFs ($\Delta u - 90\,\mu$s)'}, 'Location','northwest');
    else
        lg2 = legend(ax2, {'Enviado \`a planta real e \`as TFs ($\Delta u$)'}, 'Location','northwest');
    end
    xlabel(ax2, 'Tempo [s]', 'Interpreter','latex'); ylabel(ax2, 'Comando [$\mu$s]', 'Interpreter','latex');

    for a = [ax1 ax2]
        set(a,'Color','w','XColor','k','YColor','k','LineWidth',1.2,'Box','on','TickDir','in', ...
            'GridColor',[0.4 0.4 0.4],'GridAlpha',0.25,'FontSize',10,'TickLabelInterpreter','latex');
        grid(a,'on');
    end
    for l = [lg1 lg2], set(l,'TextColor','k','EdgeColor','k','Color','w','Interpreter','latex','FontSize',9); end
    linkaxes([ax1 ax2],'x'); xlim(ax1,[5 48.5]);
    theme(fig,'light'); virgula_eixos(fig);
    exportgraphics(fig, fullfile(caminho_figuras, casos(k).arquivo), 'ContentType','vector','BackgroundColor','w');
    exportgraphics(fig, fullfile(caminho_figuras, strrep(casos(k).arquivo,'.eps','.png')), 'Resolution',150,'BackgroundColor','w');
end
disp('Figuras de validação exportadas.');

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
