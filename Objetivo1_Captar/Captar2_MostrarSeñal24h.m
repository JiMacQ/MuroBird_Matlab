% =========================================================================
% 1. ⚙️ CONFIGURACIÓN DE LA VISUALIZACIÓN
% =========================================================================

% ❗ RUTA CRÍTICA: Confirma la carpeta donde están tus 24 archivos Bloque_N.mat
ruta_bloques = 'C:\Users\JiMacQ\Documents\MATLAB\Examples\R2024b\dsp\TimeScopeMeasurementsExample\tesis\'; 

num_bloques_total = 24; 
bloques_por_parte = 8;  
Fs = 0; 

disp('--- INICIANDO VISUALIZACIÓN DE 72 HORAS POR PARTES (3 Figuras) ---');

% =========================================================================
% 2. 🎨 DEFINICIÓN DE COLOR ÚNICO Y SUBMUESTREO
% =========================================================================

% 🔑 COLOR ÚNICO: Azul estándar de MATLAB para todos los bloques
color_uniforme = '#0072BD'; 

% Factor de submuestreo: Esencial para que la gráfica se dibuje sin fallar la RAM
factor_sub = 5000; 

% =========================================================================
% 3. 📈 BUCLE PRINCIPAL DE VISUALIZACIÓN (3 FIGURAS)
% =========================================================================

nombres_partes = {'Parte Baja (Bloques 1-8 / 0-24h)', 'Parte Media (Bloques 9-16 / 0-24h)', 'Parte Alta (Bloques 17-24 / 0-24h)'};

for n_parte = 1:3 % Iterar sobre las tres partes (1: Baja, 2: Media, 3: Alta)
    
    % Determinar el rango de bloques para esta parte
    inicio_bloque = (n_parte - 1) * bloques_por_parte + 1;
    fin_bloque = n_parte * bloques_por_parte;
    
    % Crear una nueva figura para cada parte
    figure(n_parte); 
    hold on;
    
    tiempo_acumulado_horas = 0;
    
    disp(['\n=== Generando Figura ', num2str(n_parte), ' (', nombres_partes{n_parte}, ') ===']);
    
    for id_bloque = inicio_bloque:fin_bloque
        
        nombre_archivo_mat = fullfile(ruta_bloques, ['Bloque_', num2str(id_bloque), '.mat']);
        
        if ~exist(nombre_archivo_mat, 'file')
             warning(['❌ Archivo de bloque no encontrado: ', nombre_archivo_mat, '. Saltando.']);
             continue;
        end
        
        % Carga el bloque 
        datos = load(nombre_archivo_mat, 'senal_bloque', 'Fs'); 
        
        if Fs == 0
            Fs = datos.Fs;
        end
        
        % Submuestreo para plotear
        senal_sub = datos.senal_bloque(1:factor_sub:end);
        
        % Vector de tiempo para este bloque (3 horas)
        tiempo_bloque_seg = length(datos.senal_bloque) / Fs;
        t_plot_seg = linspace(0, tiempo_bloque_seg, length(senal_sub));
        t_plot_horas = (t_plot_seg / 3600) + tiempo_acumulado_horas;
        
        % Aplicar el color y graficar
        plot(t_plot_horas, senal_sub, 'Color', color_uniforme, 'LineWidth', 0.5);
        
        tiempo_acumulado_horas = tiempo_acumulado_horas + (tiempo_bloque_seg / 3600);
        clear datos; % ❗ Liberar RAM del bloque actual inmediatamente
        
        disp(['  [Bloque ', num2str(id_bloque), '] graficado y liberado.']);
    end
    
    % AJUSTES FINALES DE LA FIGURA
    title(['Señal de 24 Horas Unida - ', nombres_partes{n_parte}, ' - Color Único']);
    
    xlabel('Tiempo (horas)');
    ylabel('Amplitud (dBFS)'); 
    grid on;

    % Escala de Amplitud (Y-axis)
    ylim([-0.4, 0.4]); 
    
    % Escala de Tiempo (X-axis) de 0 a 24
    xlim([0, 24]);
    xticks(0:3:24); % Ticks cada 3 horas
    
    hold off;
end

disp('--- VISUALIZACIÓN COMPLETA (3 FIGURAS CREADAS en AZUL) ---');