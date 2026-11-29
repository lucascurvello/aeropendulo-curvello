% Simulação x planta real com K_GRAV = 250 us.
clear; clc; close all;
caminho_figuras = fullfile(fileparts(mfilename('fullpath')), 'figuras');
if ~exist(caminho_figuras, 'dir'), mkdir(caminho_figuras); end
arq_real = fullfile(fileparts(mfilename('fullpath')), '..', 'dados', 'FF_PID_DIGITAL_06.txt');
Ts = 0.13; Kp = 0.8774; Ki_d = 0.4617; Kd_d = 5.8975;
K_FF = 250; K_PLANTA = 250;

[t_sim, ref_sim, th_sim, u_sim] = simula_ff(Kp, Ki_d, Kd_d, Ts, K_FF, K_PLANTA);
d = readmatrix(arq_real, 'CommentStyle', '%', 'FileType', 'text');
t_real = d(:,1); th_real = d(:,4); u_real = d(:,7);
t_fim = min(t_sim(end), t_real(end)); r = t_real <= t_fim;
th_sim_i = interp1(t_sim, th_sim, t_real(r));
fprintf('Simulacao  : theta max = %.2f | u max = %d\n', max(th_sim), max(u_sim));
fprintf('Planta real: theta max = %.2f | u max = %d\n', max(th_real(r)), max(u_real(r)));
fprintf('Diferenca theta (real - sim): max = %.2f | RMS = %.2f graus\n', max(abs(th_real(r) - th_sim_i)), rms(th_real(r) - th_sim_i));

fig = figure('Color','w','Units','centimeters','Position',[5 5 14.5 11]);
ax1 = subplot(2,1,1); hold(ax1,'on');
plot(ax1, t_sim, ref_sim, '--k', 'LineWidth', 1.5);
plot(ax1, t_sim, th_sim, '-b', 'LineWidth', 1.5);
plot(ax1, t_real, th_real, '-r', 'LineWidth', 1.5);
ylabel(ax1,'$\theta(t)$ ($^\circ$)','Interpreter','latex','Color','k');
lg1 = legend(ax1,'Refer\^encia','Planta simulada','Planta real','Location','southeast');
ax2 = subplot(2,1,2); hold(ax2,'on');
hs = plot(ax2, t_sim, u_sim, '-b', 'LineWidth', 1.5);
hy = yline(ax2, 1340, ':k', 'LineWidth', 1.2);
hr = plot(ax2, t_real, u_real, '-r', 'LineWidth', 1.5);
lg2 = legend(ax2, [hs hr hy], {'Simula\c{c}\~ao','Planta real','Satura\c{c}\~ao (1340 $\mu$s)'}, 'Location','southeast');
ylabel(ax2,'$u(t)$ ($\mu$s)','Interpreter','latex','Color','k');
xlabel(ax2,'Tempo (s)','Interpreter','latex','Color','k');
for a = [ax1 ax2]
    set(a,'Color','w','XColor','k','YColor','k','LineWidth',1.2,'Box','on','TickDir','in', ...
        'TickLabelInterpreter','latex','FontSize',10,'GridColor',[0.4 0.4 0.4],'GridAlpha',0.25);
    grid(a,'on'); xlim(a,[0 floor(t_fim - Ts)]);
end
ylim(ax1,[-5 70]); ylim(ax2,[1000 1360]);
for l = [lg1 lg2], set(l,'Interpreter','latex','TextColor','k','EdgeColor','k','Color','w','FontSize',9); end
linkaxes([ax1 ax2],'x');
theme(fig,'light'); drawnow;
arq_fig = fullfile(caminho_figuras, 'comparacao_ff_pid_kgrav250_sim_real.eps');
virgula_eixos(fig); exportgraphics(fig, arq_fig, 'ContentType','vector','BackgroundColor','w');
virgula_eixos(fig); exportgraphics(fig, strrep(arq_fig,'.eps','.png'), 'Resolution',300,'BackgroundColor','w');
fprintf('Figura exportada em:\n  %s\n', arq_fig);

function [t, ref, th, u] = simula_ff(Kp, Ki_d, Kd_d, Ts, K_FF, K_planta)

    b0 = 4.25; a1 = 2.235; U_OFFSET = 1035;
    U_MIN = 1000; U_MAX = 1340; I_MAX = 80;
    T_ENSAIO = 24; dt = 1e-3; nsub = round(Ts/dt); N = round(T_ENSAIO/Ts);
    x = [0; 0]; I = 0; th_ant = 0; r = 0;
    t = (0:N-1)'*Ts; ref = zeros(N,1); th = zeros(N,1); u = zeros(N,1);
    for n = 1:N
        alvo = 15*min(4, max(0, floor((t(n) - 1)/5) + 1));
        passo = 15*Ts;
        if r < alvo, r = min(r + passo, alvo); elseif r > alvo, r = max(r - passo, alvo); end
        em_rampa = (r ~= alvo);
        y = x(1); e = r - y;
        ff = U_OFFSET + K_FF*sind(r);
        if ~em_rampa, I = max(min(I + Ki_d*e, I_MAX), -I_MAX); end
        D = -Kd_d*(y - th_ant); th_ant = y;
        un = round(ff + Kp*e + I + D);
        un = max(min(un, U_MAX), U_MIN);
        ref(n) = r; th(n) = y; u(n) = un;
        for j = 1:nsub
            ueff = max(un - U_OFFSET, 0);
            acc  = -a1*x(2) + b0*(ueff - K_planta*sind(x(1)));
            x    = x + dt*[x(2); acc];
        end
    end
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
