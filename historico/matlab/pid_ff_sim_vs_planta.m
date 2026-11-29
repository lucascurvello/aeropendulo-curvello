% Versão anterior: Feedforward + PID no Simulink x planta real.
caminho_figuras = fullfile(fileparts(mfilename('fullpath')), 'figuras');
if ~exist(caminho_figuras, 'dir'), mkdir(caminho_figuras); end

dados_ard = readmatrix(fullfile(fileparts(mfilename('fullpath')), '..', 'dados', 'ff_pid_12_1.txt'), 'CommentStyle', '%');

t_ard_original = dados_ard(:, 1);
theta_ref_ard  = dados_ard(:, 3);
theta_med_ard  = dados_ard(:, 4);

tempo_de_inicio_da_rampa_arduino = 15.08;
offset = tempo_de_inicio_da_rampa_arduino - 1.0;
t_ard = t_ard_original - offset;

passo = 1;
t_sim         = out.tout(1:passo:end);
theta_ref_sim = out.ref_data(1:passo:end);
theta_med_sim = out.teta_data(1:passo:end);

fig = figure('Color', 'w', 'Units', 'centimeters', 'Position', [5, 5, 14.5, 7.5]);
ax = axes('Parent', fig);
hold(ax, 'on');

plot(ax, t_sim, theta_ref_sim, '--k', 'LineWidth', 1.5);
plot(ax, t_sim, theta_med_sim, '-b', 'LineWidth', 1.5);

plot(ax, t_ard, theta_med_ard, '-r', 'LineWidth', 2);

set(ax, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'LineWidth', 1.2, 'Box', 'on', 'TickDir', 'in');
grid(ax, 'on'); set(ax, 'GridColor', [0.4 0.4 0.4], 'GridAlpha', 0.25);
xlabel(ax, 'Tempo $\mathrm{(s)}$', 'Interpreter', 'latex', 'Color', 'k', 'FontSize', 11);
ylabel(ax, '$\mathrm{\theta(t)}$ $\mathrm{(^\circ)}$', 'Interpreter', 'latex', 'Color', 'k', 'FontSize', 11);

xlim(ax, [0, 21]);
ylim(ax, [-5, 65]);

leg = legend(ax, 'Referência', 'Planta Simulada', 'Planta Real', 'Location', 'southeast');
set(leg, 'TextColor', 'k', 'EdgeColor', 'k', 'Color', 'w', 'Interpreter', 'latex', 'FontSize', 9);
