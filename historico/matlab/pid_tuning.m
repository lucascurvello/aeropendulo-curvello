% Sintonia no PID Tuner com uma função de transferência preliminar.
num = [-9.217, 76.56];
den = [1, 14.16, 54.22, 239.4];
G = tf(num, den);

pidTuner(G, 'PID')
