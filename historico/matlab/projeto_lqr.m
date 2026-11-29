% Projeto de LQR com uma função de transferência preliminar.
clc
num = [-0.8996, 23.56];
den = [1 6.67 25.73 103];
G = tf(num, den);

[A, B, C, D] = tf2ss(num,den);

if rank(ctrb(A,B))==3
    disp('Sistema Totalmente Controlável.')
else
    disp('Sistema Parcialmente Controlável.')
end

if rank(obsv(A,C))==3
    disp('Sistema Totalmente Observável.')
else
    disp('Sistema Parcialmente Observável.')
end

ymax = 5;

umax = 300;

qy = 1/((ymax)^2);

Q = C'*qy*C;

R = 1/((umax)^2);

K = lqr(A,B,Q,R);

disp(K);

polos_abertos = eig(A);
polos_fechados = eig(A - B*K);

sys_mf = ss(A - B*K, B, C, 0);

Nbar = 1 / dcgain(sys_mf);

sys_mf_escalado = ss(A - B*K, B * Nbar, C, 0);

step(30 * sys_mf_escalado);
