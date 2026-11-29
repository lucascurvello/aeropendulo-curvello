% Projeto do compensador gravitacional + PID e simulação do ensaio.
clear; clc; close all;
pasta = fileparts(mfilename('fullpath'));
caminho_figuras = fullfile(fileparts(mfilename('fullpath')), 'figuras');
if ~exist(caminho_figuras, 'dir'), mkdir(caminho_figuras); end

s  = tf('s');
b0 = 4.25; a1 = 2.235;
Gc = b0/(s*(s + a1));
Ts = 0.13; P = 2/Ts;

zeta = 0.80; wn = 3.0;
p3 = a1 + P - 2*zeta*wn;
Kp = wn^2*p3/(b0*P);
Kd = (wn^2 + 2*zeta*wn*p3 - a1*P)/(b0*P);
fprintf('p3 = %.3f (5*zeta*wn = %.1f)\n', p3, 5*zeta*wn);

Ki = Kp*(zeta*wn)/5;
fprintf('GANHOS: Kp = %.4f | Ki = %.4f | Kd = %.4f | zero PI = %.3f\n', Kp, Ki, Kd, -Ki/Kp);
fprintf('ARDUINO: Kp = %.4f | Ki_d = %.4f | Kd_d = %.4f\n', Kp, Ki*Ts, Kd/Ts);
fprintf('Erro de rampa (15 graus/s, integral pausada) = %.2f graus\n', 15*(a1 + b0*Kd)/(b0*Kp));

Gz = c2d(Gc, Ts, 'zoh'); z = tf('z', Ts);
Cpd = Kp + (Kd/Ts)*(z-1)/z;
Tpd = minreal(Gz*Kp/(1 + Gz*Cpd), 1e-6); spd = stepinfo(Tpd);
C   = Kp + Ki*Ts*z/(z-1) + (Kd/Ts)*(z-1)/z; L = Gz*C;
m = allmargin(L); [pm, i] = min(m.PhaseMargin); Ms = norm(1/(1 + L), inf);
fprintf('PD em z: Mp = %.2f %% | ts = %.2f s | polos(s) %s\n', spd.Overshoot, spd.SettlingTime, mat2str(log(pole(Tpd)).'/Ts, 3));
fprintf('Margens (PID): MF = %.1f graus em %.2f rad/s | MG = %.1f dB | Ms = %.2f | margem de atraso = %.3f s\n', ...
    pm, m.PMFrequency(i), 20*log10(min(m.GainMargin)), Ms, m.DelayMargin(i)*Ts);
me = allmargin(L/z);
fprintf('Com atraso extra de uma amostra (0,13 s): MF = %.1f graus | MG = %.1f dB\n', min(me.PhaseMargin), 20*log10(min(me.GainMargin)));

K_planta = 250;
K_hat    = 250;
[t_sim, ref_sim, th_sim, u_sim] = simula_gc(Kp, Ki*Ts, Kd/Ts, Ts, K_hat, K_planta);
save(fullfile(pasta, 'sim_compensador.mat'), 't_sim','ref_sim','th_sim','u_sim','Kp','Ki','Kd','Ts','K_hat','K_planta');
ov = zeros(1,4); for k = 1:4, w = t_sim >= 1+5*(k-1) & t_sim < 6+5*(k-1); ov(k) = max(th_sim(w)) - 15*k; end
fprintf('Simulacao nominal: sobressinal por patamar = %s graus | u max = %d us\n', mat2str(ov, 2), max(u_sim));

Khat = [1.0 0.8 1.2]*K_planta;
cor_rgb = {[0 0 1], [0.85 0.45 0], [0 0.6 0]};
res = cell(1, numel(Khat));
for k = 1:numel(Khat)
    [t, ref, th, u] = simula_gc(Kp, Ki*Ts, Kd/Ts, Ts, Khat(k), K_planta);
    res{k} = struct('t',t,'th',th,'u',u,'ref',ref);
    ovk = zeros(1,4); for j = 1:4, w = t >= 1+5*(j-1) & t < 6+5*(j-1); ovk(j) = max(th(w)) - 15*j; end
    fprintf('Khat = %5.1f us: sobressinal = %s | erro final = %.2f graus | u max = %d\n', Khat(k), mat2str(ovk,2), 60 - mean(th(t > 20.5)), max(u));
end

estilo = {'Color','w','XColor','k','YColor','k','LineWidth',1.2,'Box','on','TickDir','in', ...
    'TickLabelInterpreter','latex','FontSize',10,'GridColor',[0.4 0.4 0.4],'GridAlpha',0.25};

fig1 = figure('Color','w','Units','centimeters','Position',[5 5 14.5 11]);
ax1 = subplot(2,1,1); hold(ax1,'on');
plot(ax1, t_sim, ref_sim, '--k', 'LineWidth', 1.5);
stairs(ax1, t_sim, th_sim, '-b', 'LineWidth', 1.5);
ylabel(ax1, '$\theta(t)$ ($^\circ$)', 'Interpreter','latex');
lg1 = legend(ax1, 'Refer\^encia', 'Planta simulada', 'Location','southeast');
ax2 = subplot(2,1,2); hold(ax2,'on');
hs = stairs(ax2, t_sim, u_sim, '-b', 'LineWidth', 1.5);
hy = yline(ax2, 1340, ':k', 'LineWidth', 1.2);
lg2 = legend(ax2, [hs hy], {'Sinal de controle', 'Satura\c{c}\~ao (1340 $\mu$s)'}, 'Location','southeast');
ylabel(ax2, '$u(t)$ ($\mu$s)', 'Interpreter','latex'); xlabel(ax2, 'Tempo (s)', 'Interpreter','latex');
for a = [ax1 ax2], set(a, estilo{:}); grid(a,'on'); xlim(a,[0 23]); end
ylim(ax1,[-5 70]); ylim(ax2,[1000 1360]);
for l = [lg1 lg2], set(l,'Interpreter','latex','TextColor','k','EdgeColor','k','Color','w','FontSize',9); end
theme(fig1,'light'); drawnow;
virgula_eixos(fig1); exportgraphics(fig1, fullfile(caminho_figuras,'gc_simulacao_ensaio.eps'), 'ContentType','vector','BackgroundColor','w');

fig2 = figure('Color','w','Units','centimeters','Position',[5 5 14.5 7.5]);
ax = axes(fig2); hold(ax,'on');
plot(ax, res{1}.t, res{1}.ref, '--k', 'LineWidth', 1.5);
for k = 1:numel(Khat), stairs(ax, res{k}.t, res{k}.th, '-', 'Color', cor_rgb{k}, 'LineWidth', 1.4); end
set(ax, estilo{:}); grid(ax,'on'); xlim(ax,[0 23]); ylim(ax,[-5 70]);
xlabel(ax, 'Tempo (s)', 'Interpreter','latex'); ylabel(ax, '$\theta(t)$ ($^\circ$)', 'Interpreter','latex');
lg = legend(ax, 'Refer\^encia', '$K_{grav} = 250\ \mu$s (nominal)', '$K_{grav} = 200\ \mu$s ($-20\%$)', ...
    '$K_{grav} = 300\ \mu$s ($+20\%$)', 'Location','southeast');
set(lg,'Interpreter','latex','TextColor','k','EdgeColor','k','Color','w','FontSize',9);
theme(fig2,'light'); drawnow;
virgula_eixos(fig2); exportgraphics(fig2, fullfile(caminho_figuras,'gc_robustez_kgrav.eps'), 'ContentType','vector','BackgroundColor','w');
disp('Figuras exportadas.');

function [t, ref, th, u] = simula_gc(Kp, Ki_d, Kd_d, Ts, Khat, K_planta)

    b0 = 4.25; a1 = 2.235; U_OFFSET = 1035;
    U_MIN = 1000; U_MAX = 1340; I_MAX = 80;
    T_ENSAIO = 24; dt = 1e-3; nsub = round(Ts/dt); N = round(T_ENSAIO/Ts);
    x = [0; 0]; I = 0; th_ant = 0; r = 0;
    t = (0:N-1)'*Ts; ref = zeros(N,1); th = zeros(N,1); u = zeros(N,1);
    for n = 1:N
        alvo = 15*min(4, max(0, floor((t(n) - 1)/5) + 1));
        if r < alvo, r = min(r + 15*Ts, alvo); elseif r > alvo, r = max(r - 15*Ts, alvo); end
        em_rampa = (r ~= alvo);
        y = x(1); e = r - y;
        if ~em_rampa, I = max(min(I + Ki_d*e, I_MAX), -I_MAX); end
        D = -Kd_d*(y - th_ant); th_ant = y;
        un = round(U_OFFSET + Khat*sind(y) + Kp*e + I + D);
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
