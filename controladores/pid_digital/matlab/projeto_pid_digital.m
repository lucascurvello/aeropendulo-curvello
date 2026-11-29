% Projeto do PID digital por alocação de polos, com o ZOH aproximado por Padé.
clear; clc; close all;

caminho_figuras = fullfile(fileparts(mfilename('fullpath')), 'figuras');
if ~exist(caminho_figuras, 'dir'), mkdir(caminho_figuras); end

s  = tf('s');
b0 = 4.25; a1 = 2.235; a0 = 11.82;
G  = b0 / (s^2 + a1*s + a0);

[wn_p, zeta_p] = damp(G); wn_p = wn_p(1); zeta_p = zeta_p(1);
wd_p  = wn_p*sqrt(1 - zeta_p^2);
Td_p  = 2*pi/wd_p;
Ts    = round(Td_p/15, 2);
ws    = 2*pi/Ts;
fprintf('PLANTA: wn = %.4f rad/s | zeta = %.4f | wd = %.4f rad/s | Td = %.4f s\n', wn_p, zeta_p, wd_p, Td_p);
fprintf('AMOSTRAGEM: Ts = %.2f s | ws = %.2f rad/s | 2/Ts = %.4f\n\n', Ts, ws, 2/Ts);

zeta = 0.80;
wn   = 2.5;
p3   = 2.5;

Kd1 = (2*zeta*wn + p3 - a1)/b0;
Kp1 = (wn^2 + 2*zeta*wn*p3 - a0)/b0;
Ki1 = (wn^2*p3)/b0;
fprintf('PROJETO 1 (sem ZOH):  Kp = %.4f | Ki = %.4f | Kd = %.4f\n', Kp1, Ki1, Kd1);
fprintf('   Mp = %.2f %% | ts = %.2f s | polos desejados: %s\n', ...
    100*exp(-pi*zeta/sqrt(1-zeta^2)), 4/(zeta*wn), mat2str(roots(conv([1 2*zeta*wn wn^2],[1 p3])).',4));

Pz   = 2/Ts;
ZOHa = Pz/(s + Pz);

Tf = @(Kp,Ki,Kd,Gx) minreal(Gx*(Kp + Ki/s) / (1 + Gx*(Kp + Ki/s + Kd*s)));
T1      = Tf(Kp1,Ki1,Kd1,G);
T1_zoh  = Tf(Kp1,Ki1,Kd1,G*ZOHa);
wb1 = bandwidth(T1);
fprintf('   banda passante MF = %.3f rad/s | ws/wb = %.1f (criterio: > 30)\n', wb1, ws/wb1);
pol1z = pole(T1_zoh);
fprintf('   polos com ZOH aproximado: %s\n', mat2str(pol1z.',4));
[wn1z, z1z] = damp(T1_zoh);
fprintf('   par dominante com ZOH: wn = %.3f rad/s | zeta = %.3f\n\n', min(wn1z(imag(pol1z)~=0)), z1z(find(imag(pol1z)~=0 & wn1z==min(wn1z(imag(pol1z)~=0)),1)));

p4  = a1 + Pz - 2*zeta*wn - p3;
Dd  = conv(conv([1 2*zeta*wn wn^2], [1 p3]), [1 p4]);
Kd2 = (Dd(3) - a0 - a1*Pz)/(b0*Pz);
Kp2 = (Dd(4) - a0*Pz)/(b0*Pz);
Ki2 = Dd(5)/(b0*Pz);
fprintf('PROJETO 2 (com ZOH):  Kp = %.4f | Ki = %.4f | Kd = %.4f\n', Kp2, Ki2, Kd2);
fprintf('   p4 = %.3f | 5*zeta*wn = %.3f -> dominancia %s\n\n', p4, 5*zeta*wn, string(p4 > 5*zeta*wn));

Gz  = c2d(G, Ts, 'zoh');
z   = tf('z', Ts);
fprintf('G(z) (ZOH):\n'); Gz
Tz = @(Kp,Ki,Kd) minreal(Gz*(Kp + Ki*Ts*z/(z-1)) / (1 + Gz*(Kp + Ki*Ts*z/(z-1) + (Kd/Ts)*(z-1)/z)));
T1d = Tz(Kp1,Ki1,Kd1);
T2d = Tz(Kp2,Ki2,Kd2);
for k = 1:2
    if k == 1, Td_ = T1d; nome = 'Projeto 1'; else, Td_ = T2d; nome = 'Projeto 2'; end
    pz = pole(Td_);
    fprintf('%s discreto: |z| max = %.4f | polos em s equivalentes: %s\n', nome, max(abs(pz)), mat2str((log(pz)/Ts).',4));
    si = stepinfo(Td_);
    fprintf('   degrau: Mp = %.2f %% | ts(2%%) = %.2f s\n', si.Overshoot, si.SettlingTime);
end
si0 = stepinfo(T1); fprintf('Projeto 1 continuo ideal: Mp = %.2f %% | ts = %.2f s\n', si0.Overshoot, si0.SettlingTime);

L1c = G*(Kp1 + Ki1/s + Kd1*s);
L1d = Gz*(Kp1 + Ki1*Ts*z/(z-1) + (Kd1/Ts)*(z-1)/z);
L2d = Gz*(Kp2 + Ki2*Ts*z/(z-1) + (Kd2/Ts)*(z-1)/z);
fprintf('\nMARGENS:\n');
nomes = {'Projeto 1 continuo','Projeto 1 discreto','Projeto 2 discreto'};
Ls = {L1c, L1d, L2d};
for k = 1:3
    m  = allmargin(Ls{k});
    Ms = norm(1/(1 + Ls{k}), inf);
    fprintf('   %-20s MF = %s graus em w = %s rad/s | MG = %s dB | Ms = %.2f\n', nomes{k}, ...
        mat2str(m.PhaseMargin,4), mat2str(m.PMFrequency,3), mat2str(20*log10(m.GainMargin),3), Ms);
end
fprintf('   atraso do ZOH (wc*Ts/2) em 5,3 rad/s = %.1f graus | em 0,84 rad/s = %.1f graus\n', ...
    rad2deg(5.3*Ts/2), rad2deg(0.84*Ts/2));

Kp_d = Kp2; Ki_d = Ki2*Ts; Kd_d = Kd2/Ts;
fprintf('\n===== GANHOS PARA O ARDUINO (Ts = %.0f ms) =====\n', 1000*Ts);
fprintf('Kp = %.4f  | Ki (x Ts) = %.4f | Kd (/ Ts) = %.4f\n', Kp_d, Ki_d, Kd_d);

Tdes = wn^2*p3 / ((s^2 + 2*zeta*wn*s + wn^2)*(s + p3));
sid = stepinfo(Tdes); fprintf('Resposta desejada (polos especificados): Mp = %.2f %% | ts = %.2f s\n', sid.Overshoot, sid.SettlingTime);
tt = 0:0.005:6.5;
y_des = step(Tdes, tt);
y_c  = step(T1, tt);
td   = (0:Ts:6.5)';
y_1d = step(T1d, td);
y_2d = step(T2d, td);

fig1 = figure('Color','w','Units','centimeters','Position',[5 5 14.5 7.5]);
ax = axes(fig1); hold(ax,'on');
plot(ax, tt, y_des, '-k', 'LineWidth', 1.5);
plot(ax, tt, y_c, '--', 'Color', [0.5 0.5 0.5], 'LineWidth', 1.3);
plot(ax, td, y_1d, '-r', 'LineWidth', 1.5);
plot(ax, td, y_2d, '-b', 'LineWidth', 1.5);
set(ax,'Color','w','XColor','k','YColor','k','LineWidth',1.2,'Box','on','TickDir','in', ...
    'TickLabelInterpreter','latex','FontSize',10,'GridColor',[0.4 0.4 0.4],'GridAlpha',0.25);
grid(ax,'on'); xlim(ax,[0 6]);
xlabel(ax,'Tempo (s)','Interpreter','latex','Color','k');
ylabel(ax,'$\Delta\theta(t)$ normalizado','Interpreter','latex','Color','k');
lg = legend(ax, 'Resposta desejada (polos especificados)', 'Projeto 1 em tempo cont\''inuo', ...
    'Projeto 1 discretizado (sem ZOH no projeto)', ...
    'Projeto 2 discretizado (com ZOH no projeto)', 'Location','southeast');
set(lg,'Interpreter','latex','TextColor','k','EdgeColor','k','Color','w','FontSize',9);
virgula_eixos(fig1); exportgraphics(fig1, fullfile(caminho_figuras,'pid_digital_efeito_zoh.eps'), 'ContentType','vector','BackgroundColor','w');

[t_sim, th_sim, u_sim, ref_sim] = simula_ensaio(Kp_d, Ki_d, Kd_d, Ts);
save(fullfile(fileparts(mfilename('fullpath')), 'sim_pid_digital.mat'), ...
    't_sim','th_sim','u_sim','ref_sim','Kp_d','Ki_d','Kd_d','Ts');

fig2 = figure('Color','w','Units','centimeters','Position',[5 5 14.5 11]);
ax1 = subplot(2,1,1); hold(ax1,'on');
plot(ax1, t_sim, ref_sim, '--k', 'LineWidth', 1.5);
stairs(ax1, t_sim, th_sim, '-b', 'LineWidth', 1.5);
ylabel(ax1,'$\theta(t)$ ($^\circ$)','Interpreter','latex','Color','k');
lg1 = legend(ax1,'Refer\^encia','Planta simulada','Location','southeast');
ax2 = subplot(2,1,2); hold(ax2,'on');
stairs(ax2, t_sim, u_sim, '-b', 'LineWidth', 1.5);
yline(ax2, 1340, ':k', 'LineWidth', 1.2);
ylabel(ax2,'$u(t)$ ($\mu$s)','Interpreter','latex','Color','k');
xlabel(ax2,'Tempo (s)','Interpreter','latex','Color','k');
lg2 = legend(ax2,'Sinal de controle','Satura\c{c}\~ao (1340 $\mu$s)','Location','southeast');
for a = [ax1 ax2]
    set(a,'Color','w','XColor','k','YColor','k','LineWidth',1.2,'Box','on','TickDir','in', ...
        'TickLabelInterpreter','latex','FontSize',10,'GridColor',[0.4 0.4 0.4],'GridAlpha',0.25);
    grid(a,'on'); xlim(a,[0 30]);
end
ylim(ax1,[-5 75]); ylim(ax2,[1000 1360]);
for l = [lg1 lg2], set(l,'Interpreter','latex','TextColor','k','EdgeColor','k','Color','w','FontSize',9); end
linkaxes([ax1 ax2],'x');
virgula_eixos(fig2); exportgraphics(fig2, fullfile(caminho_figuras,'pid_digital_simulacao_ensaio.eps'), 'ContentType','vector','BackgroundColor','w');

ss = th_sim(t_sim > 20);
fprintf('\nSIMULACAO DO ENSAIO: theta max = %.2f graus | erro medio (t>20 s) = %.3f graus | u max = %d us\n', ...
    max(th_sim), mean(60 - ss), max(u_sim));
disp('Figuras exportadas.');

function [t, th, u, ref] = simula_ensaio(Kp, Ki_d, Kd_d, Ts)

    b0 = 4.25; a1 = 2.235; K_grav = 309.28;
    U_OFFSET = 1035; U_MIN = 1000; U_MAX = 1340; I_MAX = U_MAX - U_OFFSET;
    T_final = 30; dt = 1e-3; nsub = round(Ts/dt);
    N = round(T_final/Ts);
    x = [0; 0]; I = 0; th_ant = 0; r = 0; alvo = 0;
    t = (0:N-1)'*Ts; th = zeros(N,1); u = zeros(N,1); ref = zeros(N,1);
    for n = 1:N
        if t(n) >= 3, alvo = 60; end
        r = min(r + 15*Ts, alvo);
        y = x(1); e = r - y;
        I = max(min(I + Ki_d*e, I_MAX), -I_MAX);
        D = -Kd_d*(y - th_ant); th_ant = y;
        un = round(Kp*e + I + D + U_OFFSET);
        un = max(min(un, U_MAX), U_MIN);
        th(n) = y; u(n) = un; ref(n) = r;
        for j = 1:nsub
            ueff = max(un - U_OFFSET, 0);
            acc  = -a1*x(2) + b0*(ueff - K_grav*sin(x(1)*pi/180));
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
