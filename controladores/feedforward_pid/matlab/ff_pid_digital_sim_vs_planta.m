% Simulação x planta real com K_GRAV = 309,28 us (rode antes projeto_ff_pid_digital.m).
clear; clc; close all;
caminho_figuras = fullfile(fileparts(mfilename('fullpath')), 'figuras');
if ~exist(caminho_figuras, 'dir'), mkdir(caminho_figuras); end
pasta = fileparts(mfilename('fullpath'));
EXPORTAR = true;

S = load(fullfile(pasta, 'sim_ff_pid_digital.mat'));
t_sim = S.t_sim; ref_sim = S.ref_sim; th_sim = S.th_sim; u_sim = S.u_sim;

arq_real = fullfile(fileparts(mfilename('fullpath')), '..', 'dados', 'FF_PID_DIGITAL_04.txt');
tem_real = isfile(arq_real);
if tem_real
    d = readmatrix(arq_real, 'CommentStyle', '%', 'FileType', 'text');
    t_real = d(:,1); ref_real = d(:,3); th_real = d(:,4); u_real = d(:,7);

    t_fim = min(t_sim(end), t_real(end));
    r = t_real <= t_fim;
    th_sim_i = interp1(t_sim, th_sim, t_real(r));
    fprintf('                 theta max   erro em 60 graus (t>20 s)   u max\n');
    fprintf('Simulacao     : %7.2f     %8.3f                    %5.0f\n', max(th_sim), mean(60 - th_sim(t_sim > 20)), max(u_sim));
    fprintf('Planta real   : %7.2f     %8.3f                    %5.0f\n', max(th_real(r)), mean(60 - th_real(t_real > 20 & r)), max(u_real(r)));
    fprintf('Diferenca maxima theta (real - sim) = %.2f graus | RMS = %.2f graus\n', ...
        max(abs(th_real(r) - th_sim_i)), rms(th_real(r) - th_sim_i));
else
    warning('Arquivo da planta real não encontrado: figura gerada apenas com a simulação.');
    t_fim = t_sim(end);
end

fig = figure('Color','w','Units','centimeters','Position',[5 5 14.5 11]);
ax1 = subplot(2,1,1); hold(ax1,'on');
plot(ax1, t_sim, ref_sim, '--k', 'LineWidth', 1.5);
plot(ax1, t_sim, th_sim, '-b', 'LineWidth', 1.5);
if tem_real
    plot(ax1, t_real, th_real, '-r', 'LineWidth', 1.5);
    lg1 = legend(ax1,'Refer\^encia','Planta simulada','Planta real','Location','southeast');
else
    lg1 = legend(ax1,'Refer\^encia','Planta simulada','Location','southeast');
end
ylabel(ax1,'$\theta(t)$ ($^\circ$)','Interpreter','latex','Color','k');

ax2 = subplot(2,1,2); hold(ax2,'on');
hs = plot(ax2, t_sim, u_sim, '-b', 'LineWidth', 1.5);
hy = yline(ax2, 1340, ':k', 'LineWidth', 1.2);
if tem_real
    hr = plot(ax2, t_real, u_real, '-r', 'LineWidth', 1.5);
    lg2 = legend(ax2, [hs hr hy], {'Simula\c{c}\~ao','Planta real','Satura\c{c}\~ao (1340 $\mu$s)'}, 'Location','southeast');
else
    lg2 = legend(ax2, [hs hy], {'Simula\c{c}\~ao','Satura\c{c}\~ao (1340 $\mu$s)'}, 'Location','southeast');
end
ylabel(ax2,'$u(t)$ ($\mu$s)','Interpreter','latex','Color','k');
xlabel(ax2,'Tempo (s)','Interpreter','latex','Color','k');

for a = [ax1 ax2]
    set(a,'Color','w','XColor','k','YColor','k','LineWidth',1.2,'Box','on','TickDir','in', ...
        'TickLabelInterpreter','latex','FontSize',10,'GridColor',[0.4 0.4 0.4],'GridAlpha',0.25);
    grid(a,'on'); xlim(a,[0 floor(t_fim - S.Ts)]);
end
ylim(ax1,[-5 70]); ylim(ax2,[1000 1360]);
for l = [lg1 lg2], set(l,'Interpreter','latex','TextColor','k','EdgeColor','k','Color','w','FontSize',9); end
linkaxes([ax1 ax2],'x');

if EXPORTAR
    theme(fig,'light'); drawnow;
    arq_fig = fullfile(caminho_figuras, 'comparacao_ff_pid_digital_sim_real.eps');
    virgula_eixos(fig); exportgraphics(fig, arq_fig, 'ContentType','vector','BackgroundColor','w');
    virgula_eixos(fig); exportgraphics(fig, strrep(arq_fig,'.eps','.png'), 'Resolution',300,'BackgroundColor','w');
    fprintf('Figura exportada em:\n  %s\n', arq_fig);
end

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
