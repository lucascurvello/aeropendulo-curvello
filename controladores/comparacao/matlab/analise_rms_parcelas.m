%% ERROS RMS E PARCELAS DO SINAL DE CONTROLE - TRÊS CONTROLADORES
% Planta real: mesmas gravações das figuras de comparação simulação x planta.
% Simulação: mesmo modelo não linear e mesmos ganhos dos scripts *_sim_vs_planta.m.
%   u_total = u_base + u_pid,  u_pid = P + I + D
%   u_base  = U_offset (PID), U_offset + K sin(ref) (FF) ou U_offset + K sin(theta) (GC)
% No ensaio, u_pid e u_base foram gravados pelo Arduino. P e D são recalculados com
% o ângulo e a referência gravados, e I = u_pid - P - D.
% Saídas: erros RMS no Command Window (Tabelas 8 e 9 do TCC) e as figuras
% completo_*.eps/.png (Figuras 19 a 22 do TCC) na pasta figuras/ ao lado do script.
clear; clc; close all;
aqui = fileparts(mfilename('fullpath'));
caminho_figuras = fullfile(aqui, 'figuras');
if ~isfolder(caminho_figuras), mkdir(caminho_figuras); end
ctrl = fullfile(aqui, '..', '..');      % pasta controladores/
EXPORTAR = true;
Ts = 0.13; OFF = 1035;

%        nome                arquivo                  tipo   Kp      Ki_d    Kd_d    K_ctrl  K_planta I_max T_fim figura
casos = {'PID digital',      fullfile('pid_digital','dados','PID_PURO_06.txt'),       'pid', 0.2213, 0.3454, 4.9792, 0,      309.28,  305,  30,   'completo_pid_digital'
         'FF+PID (309,28)',  fullfile('feedforward_pid','dados','FF_PID_DIGITAL_04.txt'), 'ff',  0.8774, 0.4617, 5.8975, 309.28, 309.28,  80,   24,   'completo_ff_pid_kgrav309'
         'FF+PID (250)',     fullfile('feedforward_pid','dados','FF_PID_DIGITAL_06.txt'), 'ff',  0.8774, 0.4617, 5.8975, 250,    250,     80,   24,   'completo_ff_pid_kgrav250'
         'Compensador',      fullfile('compensador_gravitacional','dados','COMPENSADOR_01.txt'),    'gc',  1.7646, 0.1101, 4.2529, 250,    250,     80,   24,   'completo_gc'};

for c = 1:size(casos,1)
    [nome, arq, tipo, Kp, Ki, Kd, Kc, Kpl, Imax, T, figura] = casos{c,:};
    d = readmatrix(fullfile(ctrl,arq), 'CommentStyle','%', 'FileType','text');
    d = d(d(:,1) <= T, :);
    if strcmp(tipo,'pid')
        R = struct('t',d(:,1),'ref',d(:,2),'th',d(:,3),'upid',d(:,4),'u',d(:,5),'ub',OFF*ones(size(d,1),1));
    else
        R = struct('t',d(:,1),'ref',d(:,3),'th',d(:,4),'upid',d(:,5),'ub',d(:,6),'u',d(:,7));
    end
    R.P = Kp*(R.ref - R.th);
    R.D = -Kd*[0; diff(R.th)];
    R.I = R.upid - R.P - R.D;
    S = simula(tipo, Kp, Ki, Kd, Kc, Kpl, Imax, T, Ts, OFF);

    %% Conferências
    fprintf('\n===== %s =====\n', nome);
    fprintf('amostras %d | dt min/max %.3f/%.3f | max|u-(ub+upid)| = %.2f\n', ...
        numel(R.t), min(diff(R.t)), max(diff(R.t)), max(abs(R.u-(R.ub+R.upid))));
    Ic = 0; e = R.ref - R.th; dif = 0;                    % refaz a integral do firmware
    for n = 1:numel(R.t)
        em_rampa = ~strcmp(tipo,'pid') && mod(R.ref(n),15) ~= 0;
        if ~em_rampa, Ic = max(min(Ic + Ki*e(n), Imax), -Imax); end
        dif = max(dif, abs(Ic - R.I(n)));
    end
    fprintf('max|I refeita pelo firmware - I (u_pid-P-D)| = %.2f us\n', dif);

    %% Erros RMS
    ths = interp1(S.t, S.th, R.t, 'linear', 'extrap');
    fprintf('RMS ref-theta total : sim %.2f | real %.2f\n', rms(S.ref-S.th), rms(R.ref-R.th));
    fprintf('RMS sim-real        : %.2f\n', rms(R.th-ths));
    if strcmp(tipo,'pid')
        jan = [3 7; 7 30; 20 30];             rot = {'rampa','apos rampa','regime (20-30 s)'};
    else
        jan = [1 6; 6 11; 11 16; 16 21; 21 24]; rot = {'15 graus','30 graus','45 graus','60 graus','21-24 s'};
    end
    for k = 1:size(jan,1)
        fR = R.t>=jan(k,1) & R.t<jan(k,2);  fS = S.t>=jan(k,1) & S.t<jan(k,2);
        uR = fR & R.t>=jan(k,2)-1;          uS = fS & S.t>=jan(k,2)-1;
        fprintf('  %-17s RMS sim %.2f real %.2f | sim-real %.2f | ultimo 1 s: sim %.2f real %.2f\n', rot{k}, ...
            rms(S.ref(fS)-S.th(fS)), rms(R.ref(fR)-R.th(fR)), rms(R.th(fR)-ths(fR)), ...
            rms(S.ref(uS)-S.th(uS)), rms(R.ref(uR)-R.th(uR)));
    end
    rp = [false; abs(diff(R.ref))>0.01];  sp = [false; abs(diff(S.ref))>0.01];
    fprintf('  referencia em rampa: sim %.2f real %.2f | referencia parada: sim %.2f real %.2f\n', ...
        rms(S.ref(sp)-S.th(sp)), rms(R.ref(rp)-R.th(rp)), rms(S.ref(~sp)-S.th(~sp)), rms(R.ref(~rp)-R.th(~rp)));
    fprintf('  RMS u_pid: sim %.1f real %.1f | max|u_pid|: sim %.1f real %.1f\n', ...
        rms(S.upid), rms(R.upid), max(abs(S.upid)), max(abs(R.upid)));
    fprintf('  faixas reais: P [%.1f %.1f]  I [%.1f %.1f]  D [%.1f %.1f]  u_pid [%.1f %.1f]\n', ...
        min(R.P),max(R.P),min(R.I),max(R.I),min(R.D),max(R.D),min(R.upid),max(R.upid));
    for t0 = [6 11 16 21 T]
        f = R.t>=t0-1 & R.t<t0;
        fprintf('  media %2d-%2d s: P %.1f I %.1f D %.1f | u_pid %.1f | ub-off %.1f | u %.1f\n', ...
            t0-1, t0, mean(R.P(f)), mean(R.I(f)), mean(R.D(f)), mean(R.upid(f)), mean(R.ub(f))-OFF, mean(R.u(f)));
    end

    %% Figura: resposta, sinal total, parcelas e termos do PID
    np = 4 - strcmp(tipo,'pid');
    if np == 3, xfim = T-Ts; else, xfim = floor(T-Ts); end
    fig = figure('Color','w','Units','centimeters','Position',[5 1 14.5 4.2*np+0.8]);
    tl = tiledlayout(fig,np,1,'TileSpacing','compact','Padding','compact');
    a1 = nexttile(tl); hold(a1,'on');
    plot(a1,S.t,S.ref,'--k','LineWidth',1.5);
    plot(a1,S.t,S.th,'-b','LineWidth',1.5);
    plot(a1,R.t,R.th,'-r','LineWidth',1.5);
    ylabel(a1,'$\theta(t)$ ($^\circ$)','Interpreter','latex','Color','k');
    l1 = legend(a1,'Refer\^encia','Planta simulada','Planta real','Location','southeast');
    a2 = nexttile(tl); hold(a2,'on');
    hs = plot(a2,S.t,S.u,'-b','LineWidth',1.5);
    hy = yline(a2,1340,':k','LineWidth',1.2);
    hr = plot(a2,R.t,R.u,'-r','LineWidth',1.5);
    ylabel(a2,'$u(t)$ ($\mu$s)','Interpreter','latex','Color','k');
    l2 = legend(a2,[hs hr hy],{'Simula\c{c}\~ao','Planta real','Satura\c{c}\~ao (1340 $\mu$s)'},'Location','southeast');
    eixos = [a1 a2]; legs = [l1 l2];
    if np == 4
        a3 = nexttile(tl); hold(a3,'on');
        plot(a3,R.t,R.ub-OFF,'-','Color',[0 .5 0],'LineWidth',1.5);
        plot(a3,R.t,R.upid,'-','Color',[.85 .33 .1],'LineWidth',1.5);
        if strcmp(tipo,'ff'), n1 = '\textit{Feedforward}'; else, n1 = 'Compensador'; end
        ylabel(a3,'Parcelas ($\mu$s)','Interpreter','latex','Color','k');
        l3 = legend(a3,{n1,'PID'},'Location','northwest');
        ylim(a3,[-75 300]);
        eixos(end+1) = a3; legs(end+1) = l3;
    end
    a4 = nexttile(tl); hold(a4,'on');
    plot(a4,R.t,R.P,'-','Color',[0 .45 .74],'LineWidth',1.3);
    plot(a4,R.t,R.I,'-','Color',[.93 .6 0],'LineWidth',1.3);
    plot(a4,R.t,R.D,'-','Color',[.49 .18 .56],'LineWidth',1.3);
    ylabel(a4,'Termos do PID ($\mu$s)','Interpreter','latex','Color','k');
    xlabel(a4,'Tempo (s)','Interpreter','latex','Color','k');
    l4 = legend(a4,{'Proporcional','Integral','Derivativo'},'Location','northeast','Orientation','horizontal');
    eixos(end+1) = a4; legs(end+1) = l4;
    for a = eixos
        set(a,'Color','w','XColor','k','YColor','k','LineWidth',1.2,'Box','on','TickDir','in', ...
            'TickLabelInterpreter','latex','FontSize',10,'GridColor',[0.4 0.4 0.4],'GridAlpha',0.25);
        grid(a,'on'); xlim(a,[0 xfim]);
    end
    ylim(a1,[-5 70+5*(np==3)]); ylim(a2,[1000 1360]);
    if np == 3, ylim(a4,[-60 300]); l4.Location='east'; l4.Orientation='vertical'; else, ylim(a4,[-60 65]); end
    for l = legs, set(l,'Interpreter','latex','TextColor','k','EdgeColor','k','Color','w','FontSize',9); end
    for l = legs, try, l.BoxEdge.LineJoin = 'round'; catch, end, end   % sem ponta no canto da legenda
    if EXPORTAR
        theme(fig,'light'); drawnow;
        arq_fig = fullfile(caminho_figuras,[figura '.eps']);
        virgula_eixos(fig); set(eixos(1:end-1),'XTickLabel',[]);   % tempo só no último gráfico
        exportgraphics(fig,arq_fig,'ContentType','vector','BackgroundColor','w');
        exportgraphics(fig,strrep(arq_fig,'.eps','.png'),'Resolution',300,'BackgroundColor','w');
    end
end

%% ------------------------------------------------------------------------
function S = simula(tipo, Kp, Ki, Kd, Kc, Kpl, Imax, T, Ts, OFF)
% Mesmo laço das simulações de cada controlador, guardando as parcelas.
    b0 = 4.25; a1 = 2.235; dt = 1e-3; nsub = round(Ts/dt); N = round(T/Ts);
    x = [0;0]; I = 0; tha = 0; r = 0; z = zeros(N,1);
    S = struct('t',(0:N-1)'*Ts,'ref',z,'th',z,'u',z,'upid',z,'ub',z);
    for n = 1:N
        if strcmp(tipo,'pid')
            alvo = 60*(S.t(n) >= 3);
        else
            alvo = 15*min(4, max(0, floor((S.t(n)-1)/5)+1));
        end
        r = min(r + 15*Ts, alvo);
        y = x(1); e = r - y;
        switch tipo
            case 'pid', ub = OFF;
            case 'ff',  ub = OFF + Kc*sind(r);
            case 'gc',  ub = OFF + Kc*sind(y);
        end
        if strcmp(tipo,'pid') || r == alvo, I = max(min(I + Ki*e, Imax), -Imax); end
        D = -Kd*(y - tha); tha = y;
        upid = Kp*e + I + D;
        un = max(min(round(ub + upid), 1340), 1000);
        S.ref(n) = r; S.th(n) = y; S.u(n) = un; S.upid(n) = upid; S.ub(n) = ub;
        for j = 1:nsub
            acc = -a1*x(2) + b0*(max(un-OFF,0) - Kpl*sind(x(1)));
            x = x + dt*[x(2); acc];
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
