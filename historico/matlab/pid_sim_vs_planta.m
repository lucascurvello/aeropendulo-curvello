% Versão anterior: PID no Simulink x planta real.
caminho_figuras = fullfile(fileparts(mfilename('fullpath')), 'figuras');
if ~exist(caminho_figuras, 'dir'), mkdir(caminho_figuras); end

dados_ard = readmatrix(fullfile(fileparts(mfilename('fullpath')), '..', 'dados', 'PID_PURO_04.txt'), 'CommentStyle', '%');

t_ard_original = dados_ard(:, 1);
theta_ref_ard  = dados_ard(:, 2);
theta_med_ard  = dados_ard(:, 3);
u_total_ard    = dados_ard(:, 5)-1035;

tempo_inicio_arduino = 3.0;
tempo_inicio_simulink = 3.0;
offset = tempo_inicio_arduino - tempo_inicio_simulink;
t_ard = t_ard_original - offset;

if exist('out', 'var')
    if isprop(out, 'ref'),  v_ref  = out.ref;  else, v_ref  = ref;  end
    if isprop(out, 'teta'), v_teta = out.teta; else, v_teta = teta; end
    if isprop(out, 'u'),    v_u    = out.u;    else, v_u    = u;    end
    if isprop(out, 'tout'), v_tout = out.tout; else, v_tout = tout; end
else
    v_ref  = ref;
    v_teta = teta;
    v_u    = u;
    v_tout = tout;
end

if isa(v_ref, 'timeseries')
    t_ref_sim     = double(squeeze(v_ref.Time));
    theta_ref_sim = double(squeeze(v_ref.Data));
else
    t_ref_sim     = double(squeeze(v_tout));
    theta_ref_sim = double(squeeze(v_ref));
end
t_ref_sim = t_ref_sim(:); theta_ref_sim = theta_ref_sim(:);

if isa(v_teta, 'timeseries')
    t_med_sim     = double(squeeze(v_teta.Time));
    theta_med_sim = double(squeeze(v_teta.Data));
else
    t_med_sim     = double(squeeze(v_tout));
    theta_med_sim = double(squeeze(v_teta));
end
t_med_sim = t_med_sim(:); theta_med_sim = theta_med_sim(:);

if isa(v_u, 'timeseries')
    t_u_sim       = double(squeeze(v_u.Time));
    u_total_sim   = double(squeeze(v_u.Data));
else
    t_u_sim       = double(squeeze(v_tout));
    u_total_sim   = double(squeeze(v_u));
end
t_u_sim = t_u_sim(:); u_total_sim = u_total_sim(:);

min_u = min(length(t_u_sim), length(u_total_sim));
t_u_sim = t_u_sim(1:min_u);
u_total_sim = u_total_sim(1:min_u);

fig = figure('Color', 'w', 'Units', 'centimeters', 'Position', [5, 5, 14.5, 12]);

ax1 = subplot(2, 1, 1);
hold(ax1, 'on');

plot(ax1, t_ref_sim, theta_ref_sim, '--k', 'LineWidth', 1.5);
plot(ax1, t_med_sim, theta_med_sim, '-b', 'LineWidth', 1.5);
plot(ax1, t_ard, theta_med_ard, '-r', 'LineWidth', 2);

set(ax1, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'LineWidth', 1.2, 'Box', 'on', 'TickDir', 'in');
grid(ax1, 'on'); set(ax1, 'GridColor', [0.4 0.4 0.4], 'GridAlpha', 0.25);
ylabel(ax1, '$\mathrm{\theta(t)}$ $\mathrm{(^\circ)}$', 'Interpreter', 'latex', 'Color', 'k', 'FontSize', 11);

xlim(ax1, [0, 30]);
ylim(ax1, [-5, 75]);

leg1 = legend(ax1, 'Refer\^encia', 'Planta Simulada', 'Planta Real', 'Location', 'southeast');
set(leg1, 'TextColor', 'k', 'EdgeColor', 'k', 'Color', 'w', 'Interpreter', 'latex', 'FontSize', 9);

ax2 = subplot(2, 1, 2);
hold(ax2, 'on');

plot(ax2, t_u_sim, u_total_sim, '-b', 'LineWidth', 1.5);
plot(ax2, t_ard, u_total_ard, '-r', 'LineWidth', 2);

set(ax2, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'LineWidth', 1.2, 'Box', 'on', 'TickDir', 'in');
grid(ax2, 'on'); set(ax2, 'GridColor', [0.4 0.4 0.4], 'GridAlpha', 0.25);
xlabel(ax2, 'Tempo $\mathrm{(s)}$', 'Interpreter', 'latex', 'Color', 'k', 'FontSize', 11);
ylabel(ax2, 'Sinal de Controle $\mathrm{(\mu s)}$', 'Interpreter', 'latex', 'Color', 'k', 'FontSize', 11);

xlim(ax2, [0, 30]);
ylim(ax2, [0, 350]);

leg2 = legend(ax2, 'Esfor\c{c}o Simulado', 'Esfor\c{c}o Real', 'Location', 'southeast');
set(leg2, 'TextColor', 'k', 'EdgeColor', 'k', 'Color', 'w', 'Interpreter', 'latex', 'FontSize', 9);

linkaxes([ax1, ax2], 'x');

nome_arquivo = 'comparacao_pid_puro_angulo_controle.eps';
exportgraphics(fig, fullfile(caminho_figuras, nome_arquivo), 'ContentType', 'vector', 'BackgroundColor', 'w');
disp('Exportado com sucesso!');
