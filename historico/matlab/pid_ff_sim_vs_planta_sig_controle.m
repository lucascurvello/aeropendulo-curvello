% Versão anterior: Feedforward + PID no Simulink x planta real, com o sinal de controle.
caminho_figuras = fullfile(fileparts(mfilename('fullpath')), 'figuras');
if ~exist(caminho_figuras, 'dir'), mkdir(caminho_figuras); end

dados_ard = readmatrix(fullfile(fileparts(mfilename('fullpath')), '..', 'dados', 'ff_pid_12_1.txt'), 'CommentStyle', '%');

t_ard_original = dados_ard(:, 1);
theta_ref_ard  = dados_ard(:, 3);
theta_med_ard  = dados_ard(:, 4);
u_total_ard    = dados_ard(:, 7);

tempo_de_inicio_da_rampa_arduino = 15.08;
offset = tempo_de_inicio_da_rampa_arduino - 1.0;
t_ard = t_ard_original - offset;

passo = 1;
t_sim         = out.tout(1:passo:end);
theta_ref_sim = out.ref_data(1:passo:end);
theta_med_sim = out.teta_data(1:passo:end);

u_sim_puro    = out.u(1:passo:end);
u_total_sim   = u_sim_puro + 1037;

fig = figure('Color', 'w', 'Units', 'centimeters', 'Position', [5, 5, 14.5, 12]);

ax1 = subplot(2, 1, 1);
hold(ax1, 'on');

plot(ax1, t_sim, theta_ref_sim, '--k', 'LineWidth', 1.5);
plot(ax1, t_sim, theta_med_sim, '-b', 'LineWidth', 1.5);
plot(ax1, t_ard, theta_med_ard, '-r', 'LineWidth', 2);

set(ax1, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'LineWidth', 1.2, 'Box', 'on', 'TickDir', 'in');
grid(ax1, 'on'); set(ax1, 'GridColor', [0.4 0.4 0.4], 'GridAlpha', 0.25);
ylabel(ax1, '$\mathrm{\theta(t)}$ $\mathrm{(^\circ)}$', 'Interpreter', 'latex', 'Color', 'k', 'FontSize', 11);

xlim(ax1, [0, 21]);
ylim(ax1, [-5, 65]);

leg1 = legend(ax1, 'Refer\^encia', 'Planta Simulada', 'Planta Real', 'Location', 'southeast');
set(leg1, 'TextColor', 'k', 'EdgeColor', 'k', 'Color', 'w', 'Interpreter', 'latex', 'FontSize', 9);

ax2 = subplot(2, 1, 2);
hold(ax2, 'on');

plot(ax2, t_sim, u_total_sim, '-b', 'LineWidth', 1.5);
plot(ax2, t_ard, u_total_ard, '-r', 'LineWidth', 2);

set(ax2, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'LineWidth', 1.2, 'Box', 'on', 'TickDir', 'in');
grid(ax2, 'on'); set(ax2, 'GridColor', [0.4 0.4 0.4], 'GridAlpha', 0.25);
xlabel(ax2, 'Tempo $\mathrm{(s)}$', 'Interpreter', 'latex', 'Color', 'k', 'FontSize', 11);
ylabel(ax2, 'Sinal de Controle $\mathrm{(\mu s)}$', 'Interpreter', 'latex', 'Color', 'k', 'FontSize', 11);

xlim(ax2, [0, 21]);

ylim(ax2, [950, 1350]);

leg2 = legend(ax2, 'Esfor\c{c}o Simulado', 'Esfor\c{c}o Real', 'Location', 'southeast');
set(leg2, 'TextColor', 'k', 'EdgeColor', 'k', 'Color', 'w', 'Interpreter', 'latex', 'FontSize', 9);

linkaxes([ax1, ax2], 'x');

 nome_arquivo = 'comparacao_completa_angulo_controle.eps';
 exportgraphics(fig, fullfile(caminho_figuras, nome_arquivo), 'ContentType', 'vector', 'BackgroundColor', 'w');
 disp('Exportado com sucesso!');
