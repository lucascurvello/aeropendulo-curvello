% Diagramas de Bode e Nyquist da malha aberta e margens de estabilidade.
clear; clc; close all;
caminho_figuras = fullfile(fileparts(mfilename('fullpath')), 'figuras');
if ~exist(caminho_figuras, 'dir'), mkdir(caminho_figuras); end

s  = tf('s');
b0 = 4.25; a1 = 2.235; a0 = 11.82;
G  = b0/(s^2 + a1*s + a0);
Ts = 0.13; Gz = c2d(G, Ts, 'zoh'); z = tf('z', Ts);
zeta = 0.80; wn = 2.5; p3 = 2.5; Pz = 2/Ts;
Kd1 = (2*zeta*wn + p3 - a1)/b0; Kp1 = (wn^2 + 2*zeta*wn*p3 - a0)/b0; Ki1 = wn^2*p3/b0;
p4  = a1 + Pz - 2*zeta*wn - p3; Dd = conv(conv([1 2*zeta*wn wn^2],[1 p3]),[1 p4]);
Kd2 = (Dd(3) - a0 - a1*Pz)/(b0*Pz); Kp2 = (Dd(4) - a0*Pz)/(b0*Pz); Ki2 = Dd(5)/(b0*Pz);

L1c = G*(Kp1 + Ki1/s + Kd1*s);
L1d = Gz*(Kp1 + Ki1*Ts*z/(z-1) + (Kd1/Ts)*(z-1)/z);
L2d = Gz*(Kp2 + Ki2*Ts*z/(z-1) + (Kd2/Ts)*(z-1)/z);

wN = pi/Ts;
w  = logspace(-1, log10(wN*0.999), 2000);
[m1c,f1c] = bode(L1c, w); [m1d,f1d] = bode(L1d, w); [m2d,f2d] = bode(L2d, w);
m1c = 20*log10(squeeze(m1c)); m1d = 20*log10(squeeze(m1d)); m2d = 20*log10(squeeze(m2d));
f1c = squeeze(f1c); f1d = squeeze(f1d); f2d = squeeze(f2d);

f1c = f1c - 360*round((f1c(1)+90)/360); f1d = f1d - 360*round((f1d(1)+90)/360); f2d = f2d - 360*round((f2d(1)+90)/360);

M1 = allmargin(L1d); M2 = allmargin(L2d);
fprintf('P1d: MF = %s em %s rad/s | MG = %s dB em %s rad/s\n', mat2str(M1.PhaseMargin,4), mat2str(M1.PMFrequency,3), mat2str(20*log10(M1.GainMargin),3), mat2str(M1.GMFrequency,4));
fprintf('P2d: MF = %s em %s rad/s | MG = %s dB em %s rad/s\n', mat2str(M2.PhaseMargin,4), mat2str(M2.PMFrequency,3), mat2str(20*log10(M2.GainMargin),3), mat2str(M2.GMFrequency,4));

estilo_eixo = {'Color','w','XColor','k','YColor','k','LineWidth',1.0,'Box','on','TickDir','in', ...
    'TickLabelInterpreter','latex','FontSize',10,'GridColor',[0.4 0.4 0.4],'GridAlpha',0.25,'XScale','log'};
cinza = [0.5 0.5 0.5];

fig1 = figure('Color','w','Units','centimeters','Position',[5 5 14.5 11]);
ax1 = subplot(2,1,1); hold(ax1,'on');
plot(ax1, w, m1c, '--', 'Color', cinza, 'LineWidth', 1.3);
plot(ax1, w, m1d, '-r', 'LineWidth', 1.5);
plot(ax1, w, m2d, '-b', 'LineWidth', 1.5);
yline(ax1, 0, '-k', 'LineWidth', 0.8);

wg1 = M1.GMFrequency(1); wg2 = M2.GMFrequency(1);
plot(ax1, [wg1 wg1], [-20*log10(M1.GainMargin(1)) 0], '-r', 'LineWidth', 2);
plot(ax1, [wg2 wg2], [-20*log10(M2.GainMargin(1)) 0], '-b', 'LineWidth', 2);
set(ax1, estilo_eixo{:}); grid(ax1,'on'); xlim(ax1,[0.1 wN]); ylim(ax1,[-40 40]);
ylabel(ax1, 'M\''odulo (dB)', 'Interpreter','latex');
lg = legend(ax1, 'Projeto 1 cont\''inuo', 'Projeto 1 discreto', 'Projeto 2 discreto', 'Location','southwest');
set(lg,'Interpreter','latex','TextColor','k','EdgeColor','k','Color','w','FontSize',8);
text(ax1, wg1*1.08, -10, 'MG$_1$', 'Interpreter','latex','Color','r','FontSize',9);
text(ax1, wg2*0.62, -20, 'MG$_2$', 'Interpreter','latex','Color','b','FontSize',9);

ax2 = subplot(2,1,2); hold(ax2,'on');
plot(ax2, w, f1c, '--', 'Color', cinza, 'LineWidth', 1.3);
plot(ax2, w, f1d, '-r', 'LineWidth', 1.5);
plot(ax2, w, f2d, '-b', 'LineWidth', 1.5);
yline(ax2, -180, '-k', 'LineWidth', 0.8);

[~,k1] = min(M1.PhaseMargin); wc1 = M1.PMFrequency(k1); wc2 = M2.PMFrequency(1);
plot(ax2, [wc1 wc1], [-180 -180+M1.PhaseMargin(k1)], '-r', 'LineWidth', 2);
plot(ax2, [wc2 wc2], [-180 -180+M2.PhaseMargin(1)], '-b', 'LineWidth', 2);
set(ax2, estilo_eixo{:}); grid(ax2,'on'); xlim(ax2,[0.1 wN]); ylim(ax2,[-270 90]); yticks(ax2,-270:90:90);
ylabel(ax2, 'Fase ($^\circ$)', 'Interpreter','latex'); xlabel(ax2, 'Frequ\^encia (rad/s)', 'Interpreter','latex');
text(ax2, wc1*1.08, -150, 'MF$_1$', 'Interpreter','latex','Color','r','FontSize',9);
text(ax2, wc2*1.08, -150, 'MF$_2$', 'Interpreter','latex','Color','b','FontSize',9);
theme(fig1,'light'); drawnow;
virgula_eixos(fig1); exportgraphics(fig1, fullfile(caminho_figuras,'pid_bode_malha_aberta.eps'), 'ContentType','vector','BackgroundColor','w');

wq = logspace(-1.3, log10(wN*0.999), 3000);
H1 = squeeze(freqresp(L1d, wq)); H2 = squeeze(freqresp(L2d, wq));
Hc = squeeze(freqresp(L1c, logspace(-1.3,3,3000)));
[~,k1] = min(M1.PhaseMargin);
dados = { H1, M1.GainMargin(1), M1.PhaseMargin(k1), M1.PMFrequency(k1), L1d, 'r', 'Projeto 1 discreto';
          H2, M2.GainMargin(1), M2.PhaseMargin(1),  M2.PMFrequency(1),  L2d, 'b', 'Projeto 2 discreto' };
th  = linspace(0, 2*pi, 400);
fig2 = figure('Color','w','Units','centimeters','Position',[5 5 15 7.8]);
for k = 1:2
    [H, GM, PM, wc, Lk, cor, nome] = dados{k,:};
    ax = subplot(1,2,k); hold(ax,'on');
    xline(ax, 0, '-', 'Color', [0.6 0.6 0.6]); yline(ax, 0, '-', 'Color', [0.6 0.6 0.6]);
    plot(ax, cos(th), sin(th), '-', 'Color', [0.65 0.65 0.65], 'LineWidth', 0.8);
    if k == 1, hc = plot(ax, real(Hc), imag(Hc), '--', 'Color', cinza, 'LineWidth', 1.2); end
    hL = plot(ax, real(H), imag(H), ['-' cor], 'LineWidth', 1.6);

    d = min(abs(1+H)); plot(ax, -1+d*cos(th), d*sin(th), ':', 'Color', [0.25 0.25 0.25], 'LineWidth', 1.0);

    g = -1/GM;
    plot(ax, [-1 g], [0 0], '-', 'Color', [0 0.6 0], 'LineWidth', 2);
    plot(ax, g, 0, 'o', 'MarkerSize', 5, 'MarkerFaceColor', [0 0.6 0], 'MarkerEdgeColor', [0 0.6 0]);
    text(ax, (g-1)/2, 0.24, ['MG = ' strrep(sprintf('%.1f', 20*log10(GM)), '.', ',') ' dB'], 'Interpreter','latex', ...
        'Color',[0 0.5 0],'FontSize',8,'HorizontalAlignment','center');

    Lc = squeeze(freqresp(Lk, wc)); a = linspace(angle(Lc), -pi, 80);
    plot(ax, [0 real(Lc)], [0 imag(Lc)], ':k', 'LineWidth', 1.0);
    plot(ax, cos(a), sin(a), '-', 'Color', [0.85 0.45 0], 'LineWidth', 2.4);
    plot(ax, real(Lc), imag(Lc), 's', 'MarkerSize', 5, 'MarkerFaceColor', [0.85 0.45 0], 'MarkerEdgeColor', [0.85 0.45 0]);
    am = mean(a);
    text(ax, 1.12*cos(am), 1.12*sin(am), ['MF = ' strrep(sprintf('%.1f', PM), '.', ',') '$^\circ$'], 'Interpreter','latex', ...
        'Color',[0.75 0.35 0],'FontSize',8,'HorizontalAlignment','right');
    plot(ax, -1, 0, 'k+', 'MarkerSize', 9, 'LineWidth', 1.6);
    text(ax, -1.05, -0.13, '$-1$', 'Interpreter','latex','FontSize',9,'HorizontalAlignment','right');
    set(ax,'Color','w','XColor','k','YColor','k','LineWidth',1.0,'Box','on','TickDir','in', ...
        'TickLabelInterpreter','latex','FontSize',9,'GridColor',[0.4 0.4 0.4],'GridAlpha',0.25,'DataAspectRatio',[1 1 1]);
    grid(ax,'on'); xlim(ax,[-1.9 1.3]); ylim(ax,[-1.9 0.9]);
    xlabel(ax, 'Re$\{L\}$', 'Interpreter','latex');
    if k == 1, ylabel(ax, 'Im$\{L\}$', 'Interpreter','latex'); end
    if k == 1, lgN = legend(ax, [hc hL], {'Cont\''inuo','Discreto'}, 'Location','southwest'); set(lgN,'Interpreter','latex','TextColor','k','EdgeColor','k','Color','w','FontSize',7); end
    title(ax, nome, 'Interpreter','latex','FontSize',10,'Color','k','FontWeight','normal');
    fprintf('%s: -1/MG = %.3f | MF = %.1f graus em %.2f rad/s | 1/Ms = %.3f\n', nome, g, PM, wc, d);
end
theme(fig2,'light'); drawnow;
virgula_eixos(fig2); exportgraphics(fig2, fullfile(caminho_figuras,'pid_nyquist_malha_aberta.eps'), 'ContentType','vector','BackgroundColor','w');
disp('Figuras exportadas.');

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
