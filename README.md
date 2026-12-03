# Aeropêndulo didático

Planta didática de controle desenvolvida como Trabalho de Conclusão de Curso em Engenharia Elétrica no Centro de Ciências Tecnológicas (CCT) da Universidade do Estado de Santa Catarina (Udesc), em Joinville. O aeropêndulo é uma haste articulada em um pivô e impulsionada, na outra ponta, por um motor *brushless* com hélice. O objetivo é levar a haste a um ângulo de referência controlando o empuxo do motor.

O projeto segue a abordagem da aprendizagem baseada em projetos (ABP). A bancada permite percorrer o ciclo completo de um problema de controle: construção da planta, identificação dos parâmetros, modelagem, projeto dos controladores, simulação e validação na planta real.

<p align="center">
  <img src="docs/imagens/planta_aeropendulo.svg" width="380" alt="Esquema do aeropêndulo">
</p>

Este repositório reúne todos os códigos usados no trabalho: os firmwares do Arduino, os scripts e modelos do MATLAB/Simulink e os dados dos ensaios.

## Sumário

- [Hardware](#hardware)
- [Modelo da planta](#modelo-da-planta)
- [Controladores](#controladores)
- [Resultados](#resultados)
- [Estrutura do repositório](#estrutura-do-repositório)
- [Como usar](#como-usar)
- [Histórico](#histórico)

## Hardware

| Componente | Modelo | Função | Ligação |
|---|---|---|---|
| Microcontrolador | Arduino Uno | Controlador (amostragem de 130 ms nos controladores finais) | — |
| Sensor magnético | AS5600 | Ângulo da haste (12 bits, cerca de 0,088°) | I²C a 400 kHz, endereço `0x36` (SDA em A4, SCL em A5) |
| ESC | Hobbywing Skywalker 60A | Controle de velocidade do motor | Sinal no pino 9 (pulso de 1000 a 2000 µs) |
| Motor *brushless* | DYS D3536, 1250 KV (1250 rpm/V) | Atuador | Saída do ESC |
| Hélice | 9x6E | Empuxo | — |
| Fonte de bancada | Minipa MPC-3003 | Alimentação em 11,1 V, dois canais em paralelo (até 6 A) | Entrada do ESC |
| Potenciômetro | — | Comando manual nos ensaios em malha aberta | A0 |

A haste é um tubo de alumínio de 12,5 mm de diâmetro, apoiado em dois rolamentos no pivô. A base, o suporte do pivô, a fixação do motor e a caixa do Arduino foram impressos em 3D.

O custo dos componentes foi de R$ 401,60 (preços de novembro de 2026), sem contar a fonte e a estrutura. Como o ESC de 60 A está sobredimensionado, um ESC de 20 A, como o Hobbywing Skywalker 20A V2, reduz o custo para R$ 227,28.

O comando do motor é a largura do pulso enviado ao ESC, em microssegundos. Os controladores limitam o sinal entre 1000 e 1340 µs: acima de 1340 µs, o empuxo praticamente deixa de aumentar. Os dados são enviados pela serial (115200 baud) e gravados com o CoolTerm.

## Modelo da planta

Com o ângulo θ em graus e o comando *u* em microssegundos, a dinâmica da haste é

```
θ'' = −a1·θ' + b0·[u − U_offset − K_grav·sin(θ)]
```

A função de transferência identificada com o *System Identification* do MATLAB, válida em torno de 60°, é

```
G(s) = Θ(s)/U(s) = 4,25 / (s² + 2,235 s + 11,82)
```

| Parâmetro | Valor | Como foi obtido |
|---|---|---|
| Massa do conjunto móvel, *m* | 0,240 kg | Balança |
| Distância do pivô à hélice, *L* | 0,486 m | Medição |
| Distância do pivô ao centro de massa, *L_cm* | 0,405 m | Medição |
| Momento de inércia, *J* | 0,0410 kg·m² (0,0438 kg·m² pela geometria) | Ensaio de oscilação livre |
| Atrito viscoso, *b* | 0,04008 N·m·s/rad | Ensaio de oscilação livre |
| Coeficiente de empuxo, *K_m* | 0,006344 N/µs | Regressão do empuxo medido em balança |
| Zona morta do ESC, *U_offset* | 1035 µs (1015,4 µs pela regressão de *K_m*) | Bancada |
| Ganho gravitacional, *K_grav* | 309,28 µs (modelo) / 250 µs (bancada) | Modelo e ajuste experimental na bancada |

## Controladores

Os três controladores foram projetados por alocação de polos com o segurador de ordem zero (ZOH) aproximado por Padé, discretizados com período de amostragem de 130 ms e implementados como PID posicional com a derivada aplicada sobre a medição.

### PID digital

Controlador de referência. Sem nenhuma compensação da gravidade, a ação integral precisa acumular todo o esforço que sustenta a haste.

<p align="center"><img src="docs/imagens/diagrama_pid.svg" width="620" alt="Diagrama de blocos do PID digital"></p>

- Ganhos: *K_p* = 0,2213 µs/°, *K_i* = 2,657 µs/(°·s), *K_d* = 0,6473 µs·s/°
- Margens: 86,5° de fase e 15,5 dB de ganho

<p align="center"><img src="docs/imagens/resultado_pid_digital.png" width="620" alt="PID digital: simulação x planta real"></p>

### Feedforward + PID

O termo antecipativo `U_offset + K_grav·sin(θ_ref)` fornece o esforço de equilíbrio do ângulo de referência, e o PID corrige o erro residual. A integral fica pausada durante a rampa da referência.

<p align="center"><img src="docs/imagens/diagrama_feedforward_pid.svg" width="620" alt="Diagrama de blocos do Feedforward + PID"></p>

- Ganhos: *K_p* = 0,877 µs/°, *K_i* = 3,551 µs/(°·s), *K_d* = 0,767 µs·s/°
- Margens: 80,5° de fase, 13,1 dB de ganho e 0,30 s de margem de atraso
- Com *K_grav* = 250 µs, ajustado na bancada, a parcela do PID em regime ficou próxima de zero

<p align="center"><img src="docs/imagens/resultado_ff_pid.png" width="620" alt="Feedforward + PID: simulação x planta real"></p>

### Compensador gravitacional

O termo `U_offset + K_grav·sin(θ)` usa o ângulo **medido** e cancela o torque da gravidade a cada amostra. Com isso, a planta vista pelo PID passa a ser `b0 / [s(s + a1)]` em qualquer ângulo.

<p align="center"><img src="docs/imagens/diagrama_compensador.svg" width="620" alt="Diagrama de blocos do compensador gravitacional"></p>

- Ganhos: *K_p* = 1,765 µs/°, *K_i* = 0,847 µs/(°·s), *K_d* = 0,553 µs·s/°
- Margens: 58,1° de fase, 14,8 dB de ganho e 0,355 s de margem de atraso

<p align="center"><img src="docs/imagens/resultado_compensador.png" width="620" alt="Compensador gravitacional: simulação x planta real"></p>

Nas figuras de resultado, o primeiro gráfico mostra o ângulo da haste, o segundo o sinal de controle, o terceiro as parcelas do sinal (termo baseado no modelo e PID, com o *offset* descontado) e o último os termos proporcional, integral e derivativo do PID.

## Resultados

Erro RMS de seguimento entre a referência e o ângulo medido na planta real, calculado por `analise_rms_parcelas.m`:

| Controlador | Ensaio completo | Referência em rampa | Referência parada | RMS de *u_pid* |
|---|---|---|---|---|
| PID digital | 7,43° | 18,60° | 3,14° | 195,5 µs |
| Feedforward + PID (*K_grav* = 309,28 µs) | 3,06° | 6,47° | 1,61° | 33,3 µs |
| Feedforward + PID (*K_grav* = 250 µs) | 3,09° | 6,69° | 1,48° | 9,4 µs |
| Compensador gravitacional | 4,22° | 7,24° | 3,25° | 9,5 µs |

O PID digital foi avaliado com uma única rampa até 60°, e os demais com degraus de 15° a cada 5 s, então ele não é diretamente comparável aos outros. Entre os ensaios com degraus, o Feedforward + PID teve o menor erro. A correção de *K_grav* praticamente não mudou o erro total, mas reduziu a parcela do PID de 33,3 para 9,4 µs, ou seja, o termo antecipativo passou a fornecer quase todo o esforço de sustentação.

Os ensaios também mostraram não idealidades que o modelo não representa: a zona morta do conjunto ESC e motor, o atraso do atuador (que tornou instável o primeiro projeto do Feedforward + PID, com ω_n = 4 rad/s) e a variação do ganho gravitacional equivalente com o ângulo.

## Estrutura do repositório

```
aeropendulo-curvello/
├── controladores/
│   ├── pid_digital/
│   │   ├── arduino/pid_digital/            firmware
│   │   ├── matlab/                         projeto, Bode e Nyquist, simulação e comparação
│   │   │   └── simulink/                   modelos Simulink do PID
│   │   └── dados/                          gravação do ensaio
│   ├── feedforward_pid/
│   │   ├── arduino/ff_pid_digital/         firmware final (K_grav = 250 µs)
│   │   ├── arduino/ff_pid_digital_kgrav_modelo/   firmware com K_grav do modelo (309,28 µs)
│   │   ├── matlab/
│   │   └── dados/
│   ├── compensador_gravitacional/
│   │   ├── arduino/compensador_gravitacional/
│   │   ├── matlab/
│   │   └── dados/
│   └── comparacao/matlab/          erros RMS e parcelas do sinal de controle dos três controladores
├── ensaios/
│   ├── motor_esc/            teste do motor e curva de empuxo (K_m)
│   ├── sensor_as5600/        diagnóstico e leitura do sensor
│   ├── oscilacao_livre/      registro da posição e cálculo de J e b
│   └── identificacao/        resposta ao degrau, validação das funções de transferência
├── historico/                versões preliminares (não fazem parte do resultado final)
└── docs/imagens/             figuras deste README
```

## Como usar

### Firmware

1. Abra a pasta do sketch na Arduino IDE (cada `.ino` está em uma pasta com o mesmo nome).
2. Selecione a placa **Arduino Uno** e carregue o código. Só são usadas as bibliotecas `Servo` e `Wire`, que já vêm com a IDE.
3. Deixe a haste parada na vertical ao ligar: o firmware calibra o zero do sensor e arma o ESC antes de iniciar o ensaio.
4. Grave a saída serial (115200 baud) em um arquivo `.txt`. As linhas iniciadas por `%` são cabeçalho e são ignoradas pelos scripts do MATLAB.

### MATLAB

Os scripts usam caminhos relativos e podem ser executados de qualquer pasta. As figuras são salvas em uma pasta `figuras/` ao lado de cada script.

Em cada controlador, rode primeiro o script de projeto, que gera o arquivo `.mat` usado na comparação com a planta real:

| Controlador | 1. Projeto | 2. Comparação com a planta |
|---|---|---|
| PID digital | `projeto_pid_digital.m` | `pid_digital_sim_vs_planta.m` |
| Feedforward + PID | `projeto_ff_pid_digital.m` | `ff_pid_digital_sim_vs_planta.m` e `ff_pid_digital_kgrav250_sim_vs_planta.m` |
| Compensador gravitacional | `projeto_compensador_gravitacional.m` | `gc_sim_vs_planta.m` |

Para comparar os três controladores, rode `controladores/comparacao/matlab/analise_rms_parcelas.m`. Ele lê as gravações das pastas `dados/`, refaz as simulações e mostra no Command Window os erros RMS de seguimento, no ensaio completo e em cada patamar. Também gera as figuras com o ângulo da haste, o sinal de controle, as parcelas do sinal (termo baseado no modelo e PID) e os termos proporcional, integral e derivativo.

### Dados dos ensaios

Cada pasta `dados/` guarda a saída serial gravada na bancada. Nos controladores:

| Arquivo | Ensaio |
|---|---|
| `PID_PURO_06.txt` | PID digital, rampa até 60° |
| `FF_PID_DIGITAL_03.txt` | Feedforward + PID do primeiro projeto (ω_n = 4 rad/s, p3 = 3,5), que oscilou na bancada |
| `FF_PID_DIGITAL_04.txt` | Feedforward + PID final com *K_grav* = 309,28 µs (modelo) |
| `FF_PID_DIGITAL_05.txt` e `FF_PID_DIGITAL_06.txt` | Feedforward + PID final com *K_grav* = 250 µs (duas repetições) |
| `COMPENSADOR_01.txt` | Compensador gravitacional |

O arquivo `PID_PURO_06.txt` foi cortado em 42 s, porque depois disso a gravação seguiu com a haste perturbada e, por fim, com o motor sem resposta.

Os scripts `simulacao_*.m` são versões independentes da simulação de cada ensaio, sem dependências.

Toolboxes usadas: Control System Toolbox, System Identification Toolbox (ensaios de identificação) e Simulink (modelos `.slx`).

## Histórico

A pasta `historico/` guarda as versões intermediárias do desenvolvimento: PIDs com amostragem de 20 ms, variações do Feedforward + PID, testes de LQR/LQI e os primeiros testes do ESC. Elas não fazem parte do resultado final e estão aqui como registro do processo.

## Autor

Lucas Araujo Curvello, Engenharia Elétrica, Udesc (2026).
Orientador: Prof. Dr. Douglas Wildgrube Bertol.
