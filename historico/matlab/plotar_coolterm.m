% Gráfico de uma gravação do CoolTerm.
dados = readmatrix(fullfile(fileparts(mfilename('fullpath')), '..', 'dados', 'Planta_Controlada_PID01.txt'), 'NumHeaderLines',3);

Ts = 0.02;
ref = dados(:, 1);
y = dados(:, 2);
cont = dados(:, 3);

clf;
yyaxis left
plot(ref,'r','DisplayName','Referência')
hold on

plot(y,'b','DisplayName','Angulação do Pêndulo',"LineStyle","-")

ylabel("Ângulo(°)")
grid on;

yyaxis  right
plot(cont,'DisplayName','Ação de Controle')
xlabel("Amostras")
ylabel("Tempo (us)")
legend('show')
grid on;
