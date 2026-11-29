% Comparação entre a simulação e a planta real (rode antes projeto_pid_digital.m).
clear; clc; close all;

caminho_figuras = fullfile(fileparts(mfilename('fullpath')), 'figuras');

if ~exist(caminho_figuras, 'dir'), mkdir(caminho_figuras); end
pasta = fileparts(mfilename('fullpath'));
EXPORTAR = true;

arq_real = fullfile(fileparts(mfilename('fullpath')), '..', 'dados', 'PID_PURO_06.txt');
d = readmatrix(arq_real, 'CommentStyle', '%', 'FileType', 'text');
t_real   = d(:,1);
ref_real = d(:,2);
th_real  = d(:,3);
u_real   = d(:,5);

S = load(fullfile(pasta, 'sim_pid_digital.mat'));
t_sim = S.t_sim;  ref_sim = S.ref_sim;  th_sim = S.th_sim;  u_sim = S.u_sim;
t_fim = min(t_sim(end), t_real(end));

r = t_real <= t_fim;  s = t_sim <= t_fim;
th_sim_i = interp1(t_sim, th_sim, t_real(r));
reg_r = t_real > 20 & r;   reg_s = t_sim > 20 & s;
fprintf('                 theta max   erro medio (t>20 s)   u max   u medio (t>20 s)\n');
fprintf('Simulacao     : %7.2f     %8.3f               %5.0f   %7.1f\n', ...
    max(th_sim(s)), mean(60 - th_sim(reg_s)), max(u_sim(s)), mean(u_sim(reg_s)));
fprintf('Planta real   : %7.2f     %8.3f               %5.0f   %7.1f\n', ...
    max(th_real(r)), mean(60 - th_real(reg_r)), max(u_real(r)), mean(u_real(reg_r)));
fprintf('Diferenca maxima theta (real - sim) = %.2f graus | RMS = %.2f graus\n', ...
    max(abs(th_real(r) - th_sim_i)), rms(th_real(r) - th_sim_i));

fig = figure('Color','w','Units','centimeters','Position',[5 5 14.5 11]);
ax1 = subplot(2,1,1); hold(ax1,'on');
plot(ax1, t_sim, ref_sim, '--k', 'LineWidth', 1.5);
plot(ax1, t_sim, th_sim, '-b', 'LineWidth', 1.5);
plot(ax1, t_real, th_real, '-r', 'LineWidth', 1.5);
ylabel(ax1,'$\theta(t)$ ($^\circ$)','Interpreter','latex','Color','k');
lg1 = legend(ax1,'Refer\^encia','Planta simulada','Planta real','Location','southeast');

ax2 = subplot(2,1,2); hold(ax2,'on');
plot(ax2, t_sim, u_sim, '-b', 'LineWidth', 1.5);
plot(ax2, t_real, u_real, '-r', 'LineWidth', 1.5);
yline(ax2, 1340, ':k', 'LineWidth', 1.2);
ylabel(ax2,'$u(t)$ ($\mu$s)','Interpreter','latex','Color','k');
xlabel(ax2,'Tempo (s)','Interpreter','latex','Color','k');
lg2 = legend(ax2,'Simula\c{c}\~ao','Planta real','Satura\c{c}\~ao (1340 $\mu$s)','Location','southeast');

for a = [ax1 ax2]
    set(a,'Color','w','XColor','k','YColor','k','LineWidth',1.2,'Box','on','TickDir','in', ...
        'TickLabelInterpreter','latex','FontSize',10,'GridColor',[0.4 0.4 0.4],'GridAlpha',0.25);
    grid(a,'on'); xlim(a,[0 t_fim]);
end
ylim(ax1,[-5 75]); ylim(ax2,[1000 1360]);
for l = [lg1 lg2], set(l,'Interpreter','latex','TextColor','k','EdgeColor','k','Color','w','FontSize',9); end
linkaxes([ax1 ax2],'x');

if EXPORTAR
    drawnow;
    arq_fig = fullfile(caminho_figuras, 'comparacao_pid_digital_sim_real.eps');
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
