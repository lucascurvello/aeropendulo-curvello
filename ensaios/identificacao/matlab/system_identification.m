% Prepara os dados do degrau para a System Identification Toolbox.
dados = readmatrix(fullfile(fileparts(mfilename('fullpath')), '..', 'dados', 'Planta_Corrigida_Degrau03.txt'), 'NumHeaderLines', 1);

Ts = 0.02;
u = dados(:, 2);
y = dados(:, 3);

u_detrend = u - u(1);
y_detrend = (y - y(1));

data_id = iddata(y_detrend, u_detrend, Ts);
systemIdentification
