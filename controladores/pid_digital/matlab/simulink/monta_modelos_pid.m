% Gera os modelos Simulink: PID contínuo, PID digital e PID digital com planta não linear.
clear; clc;
pasta = fileparts(mfilename('fullpath'));
cd(pasta);
parametros_pid;

m = 'pid_continuo';
novo(m);
blk(m,'Referencia r',     'simulink/Sources/Step',          [30 100 60 130], 'Time','0','After','1');
blk(m,'Erro e = r - theta','simulink/Math Operations/Sum',  [110 105 130 125], 'Inputs','+-','IconShape','round');
blk(m,'Kp',               'simulink/Math Operations/Gain',  [190 40 230 70],  'Gain','Kp');
blk(m,'Ki',               'simulink/Math Operations/Gain',  [190 100 230 130], 'Gain','Ki');
blk(m,'Integrador',     'simulink/Continuous/Integrator', [260 100 290 130]);
blk(m,'Kd',               'simulink/Math Operations/Gain',  [330 240 290 270], 'Gain','Kd','Orientation','left');
blk(m,'Derivada na medicao','simulink/Continuous/Derivative',[260 240 230 270],'Orientation','left');
blk(m,'u = P + I - D',    'simulink/Math Operations/Sum',   [350 60 370 140], 'Inputs','++-','IconShape','rectangular');
blk(m,'Planta G(s)',      'simulink/Continuous/Transfer Fcn',[420 85 520 115], 'Numerator','b0','Denominator','[1 a1 a0]');
blk(m,'Mux',              'simulink/Signal Routing/Mux',    [600 60 605 140], 'Inputs','2');
blk(m,'Scope',            'simulink/Sinks/Scope',           [640 85 670 115]);
tw(m,'theta',[600 170 650 190]); tw(m,'ref',[110 170 160 190]); tw(m,'u',[420 170 470 190]);

ln(m,'Referencia r/1','Erro e = r - theta/1');
ln(m,'Erro e = r - theta/1','Kp/1');
ln(m,'Erro e = r - theta/1','Ki/1');
ln(m,'Ki/1','Integrador/1');
ln(m,'Kp/1','u = P + I - D/1');
ln(m,'Integrador/1','u = P + I - D/2');
ln(m,'Derivada na medicao/1','u = P + I - D/3');
ln(m,'u = P + I - D/1','Planta G(s)/1');
ln(m,'Planta G(s)/1','Erro e = r - theta/2');
ln(m,'Planta G(s)/1','Kd/1');
ln(m,'Kd/1','Derivada na medicao/1');
ln(m,'Referencia r/1','Mux/1');
ln(m,'Planta G(s)/1','Mux/2');
ln(m,'Mux/1','Scope/1');
ln(m,'Planta G(s)/1','theta/1'); ln(m,'Referencia r/1','ref/1'); ln(m,'u = P + I - D/1','u/1');
fecha(m, '8');

m = 'pid_digital';
novo(m);
blk(m,'Referencia r',     'simulink/Sources/Step',          [30 100 60 130], 'Time','0','After','1');
blk(m,'ZOH referencia',   'simulink/Discrete/Zero-Order Hold',[80 100 110 130],'SampleTime','Ts');
blk(m,'Erro e[n]',        'simulink/Math Operations/Sum',   [140 105 160 125], 'Inputs','+-','IconShape','round');
blk(m,'Kp',               'simulink/Math Operations/Gain',  [200 40 240 70],  'Gain','Kp');
blk(m,'Ki',               'simulink/Math Operations/Gain',  [200 100 240 130], 'Gain','Ki');
blk(m,'Integral I[n] (Backward Euler)','simulink/Discrete/Discrete-Time Integrator',[270 100 310 130], ...
    'IntegratorMethod','Integration: Backward Euler','SampleTime','Ts');
blk(m,'theta[n-1]',       'simulink/Discrete/Unit Delay',   [380 280 340 310], 'SampleTime','Ts','Orientation','left');
blk(m,'theta[n] - theta[n-1]','simulink/Math Operations/Sum',[310 240 290 260],'Inputs','+-','IconShape','round','Orientation','left');
blk(m,'Kd_Ts',            'simulink/Math Operations/Gain',  [260 235 220 265], 'Gain','Kd/Ts','Orientation','left');
blk(m,'u[n] = P + I - D', 'simulink/Math Operations/Sum',   [360 60 380 140], 'Inputs','++-','IconShape','rectangular');
blk(m,'Planta G(s)',      'simulink/Continuous/Transfer Fcn',[430 85 530 115], 'Numerator','b0','Denominator','[1 a1 a0]');
blk(m,'ZOH sensor (leitura AS5600)','simulink/Discrete/Zero-Order Hold',[570 200 540 230],'SampleTime','Ts','Orientation','left');
blk(m,'Mux',              'simulink/Signal Routing/Mux',    [610 60 615 140], 'Inputs','2');
blk(m,'Scope',            'simulink/Sinks/Scope',           [650 85 680 115]);
tw(m,'theta',[610 170 660 190]); tw(m,'ref',[140 170 190 190]); tw(m,'u',[430 170 480 190]);

ln(m,'Referencia r/1','ZOH referencia/1');
ln(m,'ZOH referencia/1','Erro e[n]/1');
ln(m,'Erro e[n]/1','Kp/1');
ln(m,'Erro e[n]/1','Ki/1');
ln(m,'Ki/1','Integral I[n] (Backward Euler)/1');
ln(m,'Kp/1','u[n] = P + I - D/1');
ln(m,'Integral I[n] (Backward Euler)/1','u[n] = P + I - D/2');
ln(m,'Kd_Ts/1','u[n] = P + I - D/3');
ln(m,'u[n] = P + I - D/1','Planta G(s)/1');
ln(m,'Planta G(s)/1','ZOH sensor (leitura AS5600)/1');
ln(m,'ZOH sensor (leitura AS5600)/1','Erro e[n]/2');
ln(m,'ZOH sensor (leitura AS5600)/1','theta[n] - theta[n-1]/1');
ln(m,'ZOH sensor (leitura AS5600)/1','theta[n-1]/1');
ln(m,'theta[n-1]/1','theta[n] - theta[n-1]/2');
ln(m,'theta[n] - theta[n-1]/1','Kd_Ts/1');
ln(m,'Referencia r/1','Mux/1');
ln(m,'Planta G(s)/1','Mux/2');
ln(m,'Mux/1','Scope/1');
ln(m,'Planta G(s)/1','theta/1'); ln(m,'Referencia r/1','ref/1'); ln(m,'u[n] = P + I - D/1','u/1');
fecha(m, '8');

m = 'pid_nao_linear';
novo(m);
blk(m,'Alvo 60 graus em t = 3 s','simulink/Sources/Step',  [20 100 50 130], 'Time','3','After','60');
blk(m,'Gerador de rampa 15 graus por s','simulink/Discontinuities/Rate Limiter',[80 100 110 130], ...
    'RisingSlewLimit','15','FallingSlewLimit','-15');
blk(m,'ZOH referencia',   'simulink/Discrete/Zero-Order Hold',[140 100 170 130],'SampleTime','Ts');
blk(m,'Erro e[n]',        'simulink/Math Operations/Sum',   [200 105 220 125], 'Inputs','+-','IconShape','round');
blk(m,'Kp',               'simulink/Math Operations/Gain',  [260 40 300 70],  'Gain','Kp');
blk(m,'Ki',               'simulink/Math Operations/Gain',  [260 100 300 130], 'Gain','Ki');
blk(m,'Integral I[n] com anti-windup','simulink/Discrete/Discrete-Time Integrator',[330 100 370 130], ...
    'IntegratorMethod','Integration: Backward Euler','SampleTime','Ts', ...
    'LimitOutput','on','UpperSaturationLimit','I_MAX','LowerSaturationLimit','-I_MAX');
blk(m,'theta[n-1]',       'simulink/Discrete/Unit Delay',   [440 300 400 330], 'SampleTime','Ts','Orientation','left');
blk(m,'theta[n] - theta[n-1]','simulink/Math Operations/Sum',[370 260 350 280],'Inputs','+-','IconShape','round','Orientation','left');
blk(m,'Kd_Ts',            'simulink/Math Operations/Gain',  [320 255 280 285], 'Gain','Kd/Ts','Orientation','left');
blk(m,'u_pid[n] = P + I - D','simulink/Math Operations/Sum',[420 60 440 140], 'Inputs','++-','IconShape','rectangular');
blk(m,'Saturacao ESC (0 a U_MAX-U_OFFSET)','simulink/Discontinuities/Saturation',[480 85 510 115], ...
    'UpperLimit','U_MAX-U_OFFSET','LowerLimit','0');

blk(m,'u - gravidade',    'simulink/Math Operations/Sum',   [550 90 570 110], 'Inputs','+-','IconShape','round');
blk(m,'b0',               'simulink/Math Operations/Gain',  [600 85 640 115], 'Gain','b0');
blk(m,'aceleracao',       'simulink/Math Operations/Sum',   [670 90 690 110], 'Inputs','+-','IconShape','round');
blk(m,'velocidade',   'simulink/Continuous/Integrator', [720 85 750 115]);
blk(m,'angulo',       'simulink/Continuous/Integrator', [790 85 820 115]);
blk(m,'a1 (amortecimento)','simulink/Math Operations/Gain', [740 160 700 190], 'Gain','a1','Orientation','left');
blk(m,'graus para rad',   'simulink/Math Operations/Gain',  [800 220 760 250], 'Gain','pi/180','Orientation','left');
blk(m,'sin',              'simulink/Math Operations/Trigonometric Function',[720 220 680 250],'Operator','sin','Orientation','left');
blk(m,'K_grav',           'simulink/Math Operations/Gain',  [640 220 600 250], 'Gain','K_grav','Orientation','left');
blk(m,'ZOH sensor (leitura AS5600)','simulink/Discrete/Zero-Order Hold',[620 330 590 360],'SampleTime','Ts','Orientation','left');
blk(m,'Mux',              'simulink/Signal Routing/Mux',    [880 60 885 140], 'Inputs','2');
blk(m,'Scope',            'simulink/Sinks/Scope',           [920 85 950 115]);
tw(m,'theta',[880 170 930 190]); tw(m,'ref',[200 170 250 190]); tw(m,'u',[480 170 530 190]);

ln(m,'Alvo 60 graus em t = 3 s/1','Gerador de rampa 15 graus por s/1');
ln(m,'Gerador de rampa 15 graus por s/1','ZOH referencia/1');
ln(m,'ZOH referencia/1','Erro e[n]/1');
ln(m,'Erro e[n]/1','Kp/1');
ln(m,'Erro e[n]/1','Ki/1');
ln(m,'Ki/1','Integral I[n] com anti-windup/1');
ln(m,'Kp/1','u_pid[n] = P + I - D/1');
ln(m,'Integral I[n] com anti-windup/1','u_pid[n] = P + I - D/2');
ln(m,'Kd_Ts/1','u_pid[n] = P + I - D/3');
ln(m,'u_pid[n] = P + I - D/1','Saturacao ESC (0 a U_MAX-U_OFFSET)/1');
ln(m,'Saturacao ESC (0 a U_MAX-U_OFFSET)/1','u - gravidade/1');
ln(m,'u - gravidade/1','b0/1');
ln(m,'b0/1','aceleracao/1');
ln(m,'aceleracao/1','velocidade/1');
ln(m,'velocidade/1','angulo/1');
ln(m,'velocidade/1','a1 (amortecimento)/1');
ln(m,'a1 (amortecimento)/1','aceleracao/2');
ln(m,'angulo/1','graus para rad/1');
ln(m,'graus para rad/1','sin/1');
ln(m,'sin/1','K_grav/1');
ln(m,'K_grav/1','u - gravidade/2');
ln(m,'angulo/1','ZOH sensor (leitura AS5600)/1');
ln(m,'ZOH sensor (leitura AS5600)/1','Erro e[n]/2');
ln(m,'ZOH sensor (leitura AS5600)/1','theta[n] - theta[n-1]/1');
ln(m,'ZOH sensor (leitura AS5600)/1','theta[n-1]/1');
ln(m,'theta[n-1]/1','theta[n] - theta[n-1]/2');
ln(m,'theta[n] - theta[n-1]/1','Kd_Ts/1');
ln(m,'ZOH referencia/1','Mux/1');
ln(m,'angulo/1','Mux/2');
ln(m,'Mux/1','Scope/1');
ln(m,'angulo/1','theta/1'); ln(m,'ZOH referencia/1','ref/1');
ln(m,'Saturacao ESC (0 a U_MAX-U_OFFSET)/1','u/1');
set_param(m,'MaxStep','1e-3');
fecha(m, '40');

disp('Modelos criados: pid_continuo.slx, pid_digital.slx, pid_nao_linear.slx');

function novo(m)
    if bdIsLoaded(m), close_system(m,0); end
    if exist([m '.slx'],'file'), delete([m '.slx']); end
    new_system(m);
end
function blk(m,nome,lib,pos,varargin)
    c = [(pos(1)+pos(3))*0.95, (pos(2)+pos(4))*0.85]; w = abs(pos(3)-pos(1))/2; h = abs(pos(4)-pos(2))/2; pos = round([c(1)-w c(2)-h c(1)+w c(2)+h]);
    pos = [min(pos([1 3])) min(pos([2 4])) max(pos([1 3])) max(pos([2 4]))];
    add_block(lib,[m '/' nome],'Position',pos,varargin{:});
end
function tw(m,nome,pos)
    c = [(pos(1)+pos(3))*0.95, (pos(2)+pos(4))*0.85]; w = abs(pos(3)-pos(1))/2; h = abs(pos(4)-pos(2))/2; pos = round([c(1)-w c(2)-h c(1)+w c(2)+h]);
    add_block('simulink/Sinks/To Workspace',[m '/' nome],'Position',pos, ...
        'VariableName',nome,'SaveFormat','Timeseries');
end
function ln(m,de,para)
    add_line(m,de,para,'autorouting','smart');
end
function fecha(m,tfinal)
    set_param(m,'StopTime',tfinal,'PreLoadFcn','parametros_pid');
    save_system(m,[m '.slx']);
    close_system(m);
end
