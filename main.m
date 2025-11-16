%% Simulação da Assistência Gravitacional Cassini-Júpiter (Dez 2000)
% Disciplina: Física I (F01) - Inatel
% Contexto: 39º SEFITEL - A Física e a Inteligência Artificial
% Objetivo: Simular a alteração de velocidade heliocêntrica via R3BP.
clear; clc; close all;

%% 1. Parâmetros Físicos e Constantes Universais
G = 6.67430e-11;                    % Constante Gravitacional [m^3/kg/s^2]
M_Sun = 1.9885e30;                  % Massa do Sol [kg]
M_Jup = 1.898e27;                   % Massa de Júpiter [kg]
mu_S = G * M_Sun;                   % Parâmetro Gravitacional do Sol
mu_J = G * M_Jup;                   % Parâmetro Gravitacional de Júpiter
AU = 1.495978707e11;                % Unidade Astronômica [m]

%% 2. Condições Iniciais (Extraídas do JPL Horizons)
% Data de Início da Simulação: 01 Out 2000
% Cassini (Estado Inicial em 01/Out/2000)
r0_C = [2.993676027581894E+08, 6.006749350945126E+08, -8.258310336509973E+06] * 1000; 
v0_C = [-2.684306721101603E+00, 1.296094418620286E+01, -1.143786179757553E-01] * 1000;

% Júpiter (Estado Inicial em 01/Out/2000)
r0_J = [3.634973532919154E+08, 6.559670493068403E+08, -1.085630312536117E+07] * 1000;
v0_J = [-1.158930886644685E+01, 6.953921888671391E+00, 2.305738886523634E-01] * 1000;

% Y = [rc_full, vc_full, rj, vj, rc_control, vc_control]
Y0_sistema_full    = [r0_C, v0_C, r0_J, v0_J]; % 12 elementos
Y0_sistema_control = [r0_C, v0_C];             % 6 elementos
Y0 = [Y0_sistema_full, Y0_sistema_control];    % 18 elementos

%% 3. Configuração da Integração Numérica (ÚNICA)
% Tempo de simulação: 01 Out 2000 + 150 dias
t_start = 0;
t_end = 150 * 24 * 3600; % segundos
tspan = [t_start t_end];

% Configuração do Solver ODE45
options = odeset('RelTol', 1e-9, 'AbsTol', 1e-9);

fprintf('Iniciando integração numérica combinada...\n');

[t, Y] = ode45(@(t,y) eom_combined_system(t, y, mu_S, mu_J), tspan, Y0, options);
fprintf('Integração concluída.\n');

%% 4. Pós-Processamento e Análise de Dados
% --- Extração dos resultados (Matriz Y de 18 colunas) ---
% Sistema 1: Simulação Completa (Com Júpiter)
r_C_full = Y(:, 1:3);
v_C_full = Y(:, 4:6);
r_J_full = Y(:, 7:9);

% Sistema 2: Simulação de Controle (Sem Júpiter)
r_C_no_jup = Y(:, 13:15);
v_C_no_jup = Y(:, 16:18);

% --- Conversão e Cálculos ---
% Converte tempo para dias
t_days = t / (24 * 3600); 

% Magnitude da Velocidade (Com Júpiter)
v_mag_full = sqrt(sum(v_C_full.^2, 2));
% Magnitude da Velocidade (Sem Júpiter)
v_mag_no_jup = sqrt(sum(v_C_no_jup.^2, 2));

% --- Identificação do Ponto de Máxima Aproximação ---
dist_CJ_full = sqrt(sum((r_C_full - r_J_full).^2, 2));
[min_dist, idx_min] = min(dist_CJ_full);
t_closest = t_days(idx_min);
v_at_closest_sim = v_mag_full(idx_min); % Velocidade no periastro

% --- Cálculo de pontos de interesse ---
% Para a simulação COM Júpiter
v_start_full = v_mag_full(1);
v_end_full = v_mag_full(end);
delta_v_full = v_end_full - v_start_full;

% Para a simulação SEM Júpiter
v_start_no_jup = v_mag_no_jup(1); % (será igual ao v_start_full)
v_end_no_jup = v_mag_no_jup(end);
delta_v_no_jup = v_end_no_jup - v_start_no_jup;

% --- Impressões no console ---
fprintf('\n--- Análise da Assistência Gravitacional (Com Júpiter) ---\n');
fprintf('Mínima distância Cassini-Júpiter: %.2f mil km\n', min_dist/1e6);
fprintf('Tempo da mínima distância: Dia %.2f da simulação\n', t_closest);
fprintf('Velocidade inicial: \t\t%.2f km/s\n', v_start_full/1000);
fprintf('Velocidade na máx. aprox.: \t%.2f km/s\n', v_at_closest_sim/1000);
fprintf('Velocidade final: \t\t%.2f km/s\n', v_end_full/1000);
fprintf('Ganho líquido de velocidade (Δv): %.2f km/s\n', delta_v_full/1000);
fprintf('--------------------------------------------\n');

fprintf('\n--- Análise da Trajetória Natural (Sem Júpiter) ---\n');
fprintf('Velocidade inicial: \t\t%.2f km/s\n', v_start_no_jup/1000);
fprintf('Velocidade final: \t\t%.2f km/s\n', v_end_no_jup/1000);
fprintf('Mudança natural de velocidade (Δv): %.2f km/s\n', delta_v_no_jup/1000);
fprintf('--------------------------------------------\n');

delta_v_efetivo = v_end_full - v_end_no_jup;

fprintf('\n--- Resumo da Manobra de Assistência ---\n');
fprintf('Ganho Efetivo Líquido da Manobra (Δv): +%.2f km/s\n', delta_v_efetivo/1000);
fprintf('--------------------------------------------\n');

%% 5. Visualização (Geração dos Gráficos para o Relatório)
% --- Gráfico 1: Perfil de Velocidade ---
figure('Name', 'Perfil de Velocidade Comparativo', 'Color', 'w', 'NumberTitle', 'off');
hold on; 

% 1. Curva principal da velocidade (COM Júpiter)
plot(t_days, v_mag_full/1000, 'b-', 'LineWidth', 2.5, 'DisplayName', 'Com Assistência Gravitacional');

% 2. Curva da velocidade sem Júpiter (Controle)
plot(t_days, v_mag_no_jup/1000, 'k--', 'LineWidth', 1.5, 'DisplayName', 'Trajetória Natural (Sem Júpiter)');

% 3. Linha vertical da Máxima Aproximação
xline(t_closest, 'r-.', 'LineWidth', 1.5, 'DisplayName', 'Máxima Aproximação a Júpiter', 'Label', 'Máx. Aprox.');

% 4. Pontos de Interesse (Baseados na simulação COM Júpiter)
% Ponto Inicial
plot(t_days(1), v_start_full/1000, 'o', 'Color', [0 0.5 0], ...
     'MarkerFaceColor', [0 0.5 0], 'MarkerSize', 8, ...
     'DisplayName', sprintf('Vel. Inicial (%.1f km/s)', v_start_full/1000));

% Ponto de Máxima Aproximação
plot(t_closest, v_at_closest_sim/1000, 'rs', ...
     'MarkerFaceColor', 'r', 'MarkerSize', 10, ...
     'DisplayName', sprintf('Vel. na Máx. Aprox. (%.1f km/s)', v_at_closest_sim/1000));

% Ponto Final (Com Júpiter)
plot(t_days(end), v_end_full/1000, 'db', ...
     'MarkerFaceColor', 'b', 'MarkerSize', 8, ...
     'DisplayName', sprintf('Vel. Final (Com Júpiter) (%.1f km/s)', v_end_full/1000));
     
% Ponto Final (Sem Júpiter)
plot(t_days(end), v_end_no_jup/1000, 'dk', ...
     'MarkerFaceColor', 'k', 'MarkerSize', 8, ...
     'DisplayName', sprintf('Vel. Final (Sem Júpiter) (%.1f km/s)', v_end_no_jup/1000));

hold off;
grid on;
grid minor; 
box on;     

xlabel('Tempo (Dias a partir de 01/Out/2000)', 'FontSize', 12);
ylabel('Velocidade Heliocêntrica [km/s]', 'FontSize', 12);
title('Evolução da Velocidade da Cassini: Efeito da Assistência Gravitacional', 'FontSize', 14, 'FontWeight', 'bold');

% Subtítulo com o ganho de velocidade calculado
subtitle(sprintf('Ganho Efetivo da Assistência Gravitacional: +%.2f km/s', delta_v_efetivo/1000), 'FontSize', 12, 'FontWeight', 'normal');
% Legenda
legend('show', 'Location', 'best', 'FontSize', 10, 'NumColumns', 1);

% Ajusta o tamanho da fonte dos eixos
set(gca, 'FontSize', 11);


%% 6. Função das Equações de Movimento (COMBINADA)
function dydt = eom_combined_system(~, y, mu_S, mu_J)
    % Desempacotar o estado (18x1)
    % Sistema 1: Completo (Cassini + Júpiter + Sol)
    rc_full = y(1:3);
    vc_full = y(4:6);
    rj      = y(7:9);
    vj      = y(10:12);
    
    % Sistema 2: Controle (Cassini + Sol)
    rc_no_jup = y(13:15);
    vc_no_jup = y(16:18);
    
    % --- Cálculos para o Sistema 1 (Completo) ---
    vec_Sc_full = rc_full;
    r_Sc_full = norm(rc_full);
    vec_Jc_full = rc_full - rj;
    r_Jc_full = norm(vec_Jc_full);
    vec_Sj = rj;
    r_Sj = norm(rj);
    
    % Aceleração Cassini (Sol + Júpiter)
    ac_full = -mu_S * vec_Sc_full / r_Sc_full^3 - mu_J * vec_Jc_full / r_Jc_full^3;
    
    % Aceleração Júpiter (Sol)
    aj = -mu_S * vec_Sj / r_Sj^3;
    
    % --- Cálculos para o Sistema 2 (Controle) ---
    vec_Sc_control = rc_no_jup;
    r_Sc_control = norm(rc_no_jup);
    
    % Aceleração Cassini (Sol)
    ac_no_jup = -mu_S * vec_Sc_control / r_Sc_control^3;
    
    % --- Montagem do vetor de derivadas (18x1) ---
    dydt = zeros(18,1);
    
    % Sistema 1
    dydt(1:3)   = vc_full;
    dydt(4:6)   = ac_full;
    dydt(7:9)   = vj;
    dydt(10:12) = aj;
    
    % Sistema 2
    dydt(13:15) = vc_no_jup;
    dydt(16:18) = ac_no_jup;
end