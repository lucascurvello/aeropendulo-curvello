% Sintonia no PID Tuner com uma função de transferência preliminar.
num = [-0.8996, 23.56];
den = [1 6.67 25.73 103];
G = tf(num, den);

pidTuner(G, 'PID')
