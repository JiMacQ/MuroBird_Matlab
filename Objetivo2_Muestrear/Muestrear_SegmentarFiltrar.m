function Analisis_Por_Bloque_Final(t_baja_array, t_media_array, t_alta_array)
% -------------------------------------------------------------------------
% FUNCIÓN MATLAB: MUESTREO HIPER-FOCALIZADO Y VISUALIZACIÓN GLOBAL 24H
% Procesa un arreglo de puntos de muestreo para cada una de las tres partes
% (Baja, Media, Alta), generando:
% 1. Un análisis detallado de 100s (Filtrado Pasa-Bajo 16 kHz) por cada punto.
% 2. Una única gráfica de contexto (24h) por parte, marcando todos los 
%    segmentos analizados en esa parte.
% 
% Argumentos Opcionales:
% t_baja_array: Array de segundos de inicio para la Parte Baja (cíclico).
% t_media_array: Array de segundos de inicio para la Parte Media (cíclico).
% t_alta_array: Array de segundos de inicio para la Parte Alta (cíclico).
% -------------------------------------------------------------------------

clc;        % Limpia la ventana de comandos
close all;  % Cierra todas las figuras abiertas

% 1. MANEJO DE ARGUMENTOS Y VALORES POR DEFECTO (5 Segmentos)
% =================================================================
% ATENCIÓN: Debes reemplazar los valores 'XXXX' con los segundos reales de inicio que te interesen.
T_BAJA_DEFECTOS = [4960, 13240, 29650, 48500, 71200]; % 5 Segmentos por defecto para la Parte Baja
T_MEDIA_DEFECTOS = [4150, 16500, 31200, 53400, 79990]; % 5 Segmentos por defecto para la Parte Media
T_ALTA_DEFECTOS = [650, 12560, 35780, 55900, 83250]; % 5 Segmentos por defecto para la Parte Alta

% Asignación de arrays de tiempo, usando los valores por defecto si no se pasan como argumento.
if nargin >= 1 && ~isempty(t_baja_array) && isnumeric(t_baja_array)
    tiempos_baja = t_baja_array;
else
    tiempos_baja = T_BAJA_DEFECTOS;
end

if nargin >= 2 && ~isempty(t_media_array) && isnumeric(t_media_array)
    tiempos_media = t_media_array;
else
    tiempos_media = T_MEDIA_DEFECTOS;
end

if nargin >= 3 && ~isempty(t_alta_array) && isnumeric(t_alta_array)
    tiempos_alta = t_alta_array;
else
    tiempos_alta = T_ALTA_DEFECTOS;
end

disp(['--- Iniciando análisis hiper-focalizado ---']);


% 2. CONFIGURACIÓN DE RUTAS Y PARÁMETROS
% ===================================================
% ¡IMPORTANTE! Reemplaza esta ruta con la ubicación real de tus archivos .mat
ruta_base = 'C:\Users\JiMacQ\Documents\MATLAB\Examples\R2024b\dsp\TimeScopeMeasurementsExample\tesis';

% --- PARÁMETROS DEFINIDOS POR EL USUARIO ---
duracion_analisis_s = 100; % Duración total del segmento a analizar (100s)
duracion_segmento_s = 10;  % Separación visual de las líneas entrecortadas
DURACION_BLOQUE_S = 10800; % Duración de 3 horas en segundos
DURACION_PARTE_S = 8 * DURACION_BLOQUE_S; % 86400 segundos (24 horas)
bloques_por_parte = 8;     % 8 bloques de 3 horas = 24 horas

% 3. DEFINICIÓN DE LAS PARTES Y SUS TIEMPOS DE MUESTREO
% ======================================================
partes_a_analizar = [
    struct('nombre', 'Baja', 'codigo', 'PB', 'bloque_abs_base', 1, 'tiempos', tiempos_baja);
    struct('nombre', 'Media', 'codigo', 'PM', 'bloque_abs_base', 9, 'tiempos', tiempos_media);
    struct('nombre', 'Alta', 'codigo', 'PA', 'bloque_abs_base', 17, 'tiempos', tiempos_alta);
];

% 4. BUCLE PRINCIPAL DE PROCESAMIENTO (Itera sobre las 3 PARTES)
% ===============================================================
for p_idx = 1:length(partes_a_analizar)
    info_parte = partes_a_analizar(p_idx);
    
    disp(['\n=== Procesando todos los segmentos para la ' info_parte.nombre ' ===']);

    % --- 4.1. Bucle para generar análisis DETALLADOS (100s) por cada segmento ---
    for k = 1:length(info_parte.tiempos)
        tiempo_acumulado_en_parte = info_parte.tiempos(k);
        
        % *** CÁLCULOS DE TIEMPO Y BLOQUE ***
        bloque_offset = floor((tiempo_acumulado_en_parte - 1) / DURACION_BLOQUE_S);
        bloque_abs_inicio_real = info_parte.bloque_abs_base + bloque_offset;
        segundo_inicio_en_bloque = mod(tiempo_acumulado_en_parte - 1, DURACION_BLOQUE_S) + 1;
        
        % Cálculo del Segundo Global (Necesario para la extracción)
        numero_parte = (info_parte.bloque_abs_base - 1) / 8 + 1;
        base_tiempo_global = (numero_parte - 1) * DURACION_PARTE_S;
        segundo_inicio_global = base_tiempo_global + tiempo_acumulado_en_parte;
        
        % Definición de carpetas de destino
        nombre_carpeta_parte = ['Parte' info_parte.nombre 'Muestreo'];
        carpeta_parte = fullfile(ruta_base, nombre_carpeta_parte);
        subcarpeta_guardado = fullfile(carpeta_parte, 'AnalisisFocalizadoFinal');
        
        if ~isfolder(subcarpeta_guardado)
            mkdir(subcarpeta_guardado);
            disp(['Carpeta de análisis creada: ' subcarpeta_guardado]);
        end

        disp(['>>> Procesando Segmento ' num2str(k) ' de ' info_parte.nombre ' | Bloque ABS. ' num2str(bloque_abs_inicio_real) ...
              ' | Tiempo Cíclico: ' num2str(tiempo_acumulado_en_parte) 's. <<<']);

        % LLamada a la función de análisis detallado (3 subplots: 100s)
        % Nota: El índice de ejecución (indice_ejecucion) se elimina de los argumentos 
        % porque ya no se usa para nombrar los archivos de 100s.
        generar_analisis_focalizado_final(ruta_base, subcarpeta_guardado, ...
            tiempo_acumulado_en_parte, segundo_inicio_global, duracion_analisis_s, duracion_segmento_s, ...
            info_parte.nombre, info_parte.codigo, bloque_abs_inicio_real, segundo_inicio_en_bloque, DURACION_BLOQUE_S); 
    end % Fin del bucle de segmentos de 100s para la parte actual

    % --- 4.2. Generar UNA ÚNICA gráfica de 24h para la parte actual con TODOS los segmentos marcados ---
    tiempo_inicio_horas_en_parte_array = info_parte.tiempos / 3600; % Convertir todos los inicios a horas

    % El índice de ejecución solo se mantiene para los archivos de 24H para evitar sobreescritura
    base_nombre_24h = ['Visualizacion_24H_Todos_Segmentos_' info_parte.nombre];
    indice_ejecucion_24h = obtener_siguiente_indice(subcarpeta_guardado, base_nombre_24h);

    generar_grafica_24h_con_segmentacion(ruta_base, subcarpeta_guardado, info_parte.nombre, ...
        info_parte.bloque_abs_base, bloques_por_parte, DURACION_BLOQUE_S, ...
        tiempo_inicio_horas_en_parte_array, duracion_analisis_s/3600, ...
        indice_ejecucion_24h); 

end % Fin del bucle de partes

disp('--- Proceso de análisis por bloque y visualización 24h completado exitosamente ---');

% -------------------------------------------------------------------------
% 6. FUNCIÓN AUXILIAR PARA OBTENER EL SIGUIENTE ÍNDICE (SOLO PARA GRÁFICAS 24H)
% -------------------------------------------------------------------------
function siguiente_indice = obtener_siguiente_indice(directorio, base_nombre)
    % Esta función se mantiene para el nombre de los archivos de 24H
    patron = fullfile(directorio, [base_nombre '_*.png']);
    archivos = dir(patron);
    
    indices = [];
    if ~isempty(archivos)
        for i = 1:length(archivos)
            nombre_actual = archivos(i).name;
            % Ajustado el patrón para buscar solo el índice al final del nombre base
            token = regexp(nombre_actual, [base_nombre '_(\d+)\.png$'], 'tokens', 'once');
            if ~isempty(token)
                indices = [indices, str2double(token{1})];
            end
        end
    end
    
    if isempty(indices)
        siguiente_indice = 1;
    else
        siguiente_indice = max(indices) + 1;
    end
end


% -------------------------------------------------------------------------
% 7. FUNCIÓN CENTRAL DE EXTRACCIÓN Y GRÁFICOS (100 segundos)
%    Se elimina el argumento indice_ejecucion
% -------------------------------------------------------------------------
function generar_analisis_focalizado_final(ruta_base, carpeta_guardado, segundo_inicio_en_parte, segundo_inicio_global, duracion_analisis_s, duracion_segmento_s, prefijo_parte, codigo_parte, bloque_abs_inicio_real, segundo_inicio_en_bloque, DURACION_BLOQUE_S)
    
    segundo_fin_global = segundo_inicio_global + duracion_analisis_s;
    
    bloque_inicio_a_cargar = floor((segundo_inicio_global - 1) / DURACION_BLOQUE_S) + 1;
    bloque_fin_a_cargar = floor((segundo_fin_global - 1) / DURACION_BLOQUE_S) + 1;
    
    if (bloque_inicio_a_cargar < 1) || (bloque_fin_a_cargar > 24)
        warning(['El rango de bloques (' num2str(bloque_inicio_a_cargar) '-' num2str(bloque_fin_a_cargar) ') está fuera de los límites (1-24).']);
        return;
    end
    
    disp(['  Bloques ABSOLUTOS a cargar (100s): ' num2str(bloque_inicio_a_cargar) ' a ' num2str(bloque_fin_a_cargar) '.']);

    % 1. CARGA Y EXTRACCIÓN CON MEMORIA OPTIMIZADA
    senal_original_extraida = [];
    Fs = 0; 
    
    for i = bloque_inicio_a_cargar:bloque_fin_a_cargar
        nombre_archivo = ['Bloque_' num2str(i) '.mat'];
        ruta_archivo = fullfile(ruta_base, nombre_archivo); 

        if ~isfile(ruta_archivo)
            warning(['El archivo ' nombre_archivo ' no fue encontrado en la ruta. Saltando.']);
            if Fs == 0
                error('No se pudo encontrar ningún archivo .mat para definir Fs.');
            end
            continue;
        end
        
        datos_cargados = load(ruta_archivo);
        
        try
            y_bloque = datos_cargados.senal_bloque;
            Fs_bloque = datos_cargados.Fs;
        catch ME
            error(['Error al acceder a las variables internas de ' nombre_archivo '. Verifique que contenga senal_bloque y Fs.']);
        end
        
        if Fs == 0
            Fs = Fs_bloque;
        end
        if size(y_bloque, 2) > 1
            y_bloque = y_bloque(:, 1);
        end
        
        tiempo_inicio_bloque_abs = (i - 1) * DURACION_BLOQUE_S; 
        
        t_inicio = max(segundo_inicio_global, tiempo_inicio_bloque_abs);
        t_fin = min(segundo_fin_global, i * DURACION_BLOQUE_S);
        
        if t_fin > t_inicio
            indice_inicio_local = round((t_inicio - tiempo_inicio_bloque_abs) * Fs) + 1;
            indice_fin_local = round((t_fin - tiempo_inicio_bloque_abs) * Fs);
            
            if indice_inicio_local <= length(y_bloque) && indice_fin_local <= length(y_bloque) && indice_inicio_local <= indice_fin_local
                segmento_extraido = y_bloque(indice_inicio_local:indice_fin_local);
                senal_original_extraida = [senal_original_extraida; segmento_extraido];
            else
                warning(['Índices no válidos para el Bloque ' num2str(i) '. Revisar cálculo de tiempo.']);
            end
        end
        
        clear datos_cargados y_bloque; 
    end
    
    if isempty(senal_original_extraida) || Fs == 0
        disp('  ERROR: No se pudo extraer ninguna señal o Fs no está definida.');
        return;
    end
    
    muestras_deseadas = round(duracion_analisis_s * Fs);
    if length(senal_original_extraida) > muestras_deseadas
        senal_original_extraida = senal_original_extraida(1:muestras_deseadas);
    elseif length(senal_original_extraida) < muestras_deseadas
        warning(['Señal extraída más corta de 100s. Longitud: ' num2str(length(senal_original_extraida)/Fs) 's.']);
    end
    
    % 2. DISEÑO DE FILTRO FIR PASA-BAJO (Lowpass)
    Fcut = 16000;  % Frecuencia de corte superior (16 kHz)
    orden_filtro = 200; 
    Wn = Fcut / (Fs/2); 
    b_fir = fir1(orden_filtro, Wn, 'low');
    a_fir = 1; 
    senal_filtrada = filter(b_fir, a_fir, senal_original_extraida);
    
    % 3. VECTORES DE TIEMPO Y LÍMITES DE SEGMENTACIÓN
    tiempo_analisis = (0:length(senal_filtrada)-1) / Fs;
    limites_segundos = (duracion_segmento_s:duracion_segmento_s:duracion_analisis_s - 1);
    
    % 4. CREACIÓN DE LA FIGURA DETALLADA (3 Subplots)
    % Se elimina el 'Ejecución X' del nombre de la figura
    figura = figure('Name', ['Análisis Detallado 100s | ' prefijo_parte ' | Tiempo: ' num2str(segundo_inicio_en_parte)], 'Visible', 'on', 'Position', [100 100 1200 1000]);
    
    segundo_fin_en_parte = segundo_inicio_en_parte + duracion_analisis_s;
    rango_tiempo_str = ['del ' num2str(segundo_inicio_en_parte) ' al ' num2str(segundo_fin_en_parte)];
    
    % Se elimina 'Ejecución #' del subtítulo
    sgtitle(['Muestreo | Análisis de la segmentación y filtrado| ' prefijo_parte ...
             ' | Segundos: ' rango_tiempo_str]);
    
    % --- Subplot 1: Señal Original (100s) ---
    subplot(3, 1, 1);
    plot(tiempo_analisis, senal_original_extraida, 'k', 'DisplayName', 'Señal Original');
    hold on;
    for t_limite = limites_segundos
        plot([t_limite, t_limite], ylim, 'r--', 'LineWidth', 1);
    end
    hold off;
    title('1. Señal Original (100s, Sin Filtrar)');
    xlabel(['Tiempo (s) (' rango_tiempo_str ')']);
    ylabel('Amplitud (dB)'); 
    grid on;
    
    % --- Subplot 2: Señal Filtrada (100s) ---
    subplot(3, 1, 2);
    plot(tiempo_analisis, senal_filtrada, 'b', 'LineWidth', 1, 'DisplayName', 'Señal Filtrada');
    hold on;
    for t_limite = limites_segundos
        plot([t_limite, t_limite], ylim, 'r--', 'LineWidth', 1);
    end
    hold off;
    title(['2. Señal Filtrada (FIR Pasa-Bajo ' num2str(Fcut/1000) ' kHz)']); 
    xlabel(['Tiempo (s) (' rango_tiempo_str ')']);
    ylabel('Amplitud Filtrada (dB)'); 
    grid on;
    
    % --- Subplot 3: Espectrograma de la Señal Filtrada ---
    subplot(3, 1, 3);
    
    ventana = 512; 
    solapamiento = 256; 
    nfft = 512;
    [S, F, T] = spectrogram(senal_filtrada, ventana, solapamiento, nfft, Fs, 'yaxis'); 
    
    imagesc(T, F, 10*log10(abs(S)));
    axis xy; 
    
    max_dB = max(max(10*log10(abs(S))));
    caxis([max_dB - 60, max_dB]); 

    hold on;
    for t_limite = limites_segundos
        plot([t_limite, t_limite], [0 Fs/2], 'w--', 'LineWidth', 1); 
    end
    hold off;
    
    ylim([0 min(Fs/2, 10000)]); 
    
    colorbar;
    title('3. Espectrograma de la Señal Filtrada (Frecuencia vs. Tiempo)');
    xlabel('Tiempo (s)');
    ylabel('Frecuencia (Hz)'); 
    
    % 5. GUARDADO DE LA FIGURA DETALLADA (Nombre de archivo simplificado)
    base_nombre = ['Filtrado_' num2str(segundo_inicio_en_parte) '-' num2str(segundo_fin_en_parte) '_' codigo_parte];
    % Se elimina el índice de ejecución del nombre del archivo
    nombre_guardado = fullfile(carpeta_guardado, [base_nombre '.png']);

    saveas(figura, nombre_guardado); 
    close(figura); 
    disp(['  Análisis Detallado (100s) ' prefijo_parte ' | Guardado en: ' nombre_guardado]);

end % <--- Cierra la subfunción generar_analisis_focalizado_final

% -------------------------------------------------------------------------
% 8. FUNCIÓN DE VISUALIZACIÓN DE 24H CON SEGMENTACIÓN (Lectura real de bloques)
% -------------------------------------------------------------------------
function generar_grafica_24h_con_segmentacion(ruta_bloques, carpeta_guardado, nombre_parte, ...
        bloque_abs_base, bloques_por_parte, DURACION_BLOQUE_S, ...
        tiempos_inicio_horas_en_parte_array, duracion_analisis_horas, indice_ejecucion)

    % --- CONFIGURACIÓN DE LA VISUALIZACIÓN ---
    color_uniforme = '#0072BD'; 
    factor_sub = 5000; % Factor de submuestreo para plotear
    Fs = 0; % Frecuencia de muestreo
    
    % Determinar el rango de bloques para esta parte
    inicio_bloque = bloque_abs_base;
    fin_bloque = bloque_abs_base + bloques_por_parte - 1;
    
    % Crear la figura para la visualización de 24 horas
    figura_24h = figure('Name', ['Visualización 24h | ' nombre_parte ' | Ejecución ' num2str(indice_ejecucion)], 'Visible', 'on', 'Position', [100 100 1200 400]);
    hold on;
    
    tiempo_acumulado_horas = 0;
    
    disp(['\n=== Generando Figura 24H (', nombre_parte, ') | Ejecución #', num2str(indice_ejecucion), ' (Lectura de archivos) ===']);
    
    % Bucle de lectura REAL de bloques
    for id_bloque = inicio_bloque:fin_bloque
        
        nombre_archivo_mat = fullfile(ruta_bloques, ['Bloque_', num2str(id_bloque), '.mat']);
        
        if ~exist(nombre_archivo_mat, 'file')
             warning(['❌ Archivo de bloque no encontrado: ', nombre_archivo_mat, '. Saltando y terminando graficado para esta parte.']);
             break; % Sale del bucle si falta un archivo
        end
        
        % Carga el bloque 
        datos = load(nombre_archivo_mat, 'senal_bloque', 'Fs'); 
        
        if Fs == 0
            Fs = datos.Fs;
        end
        
        % Submuestreo para plotear
        senal_sub = datos.senal_bloque(1:factor_sub:end);
        
        % Vector de tiempo para este bloque (3 horas)
        tiempo_bloque_seg = DURACION_BLOQUE_S; % 10800 segundos = 3 horas
        t_plot_seg = linspace(0, tiempo_bloque_seg, length(senal_sub));
        t_plot_horas = (t_plot_seg / 3600) + tiempo_acumulado_horas;
        
        % Aplicar el color y graficar
        plot(t_plot_horas, senal_sub, 'Color', color_uniforme, 'LineWidth', 0.5);
        
        tiempo_acumulado_horas = tiempo_acumulado_horas + (tiempo_bloque_seg / 3600);
        clear datos; % Liberar RAM del bloque actual
        
        disp(['  [Bloque ', num2str(id_bloque), '] graficado.']);
    end
    
    % *** MARCADO DE TODOS LOS SEGMENTOS FOCALIZADOS DE 100 SEGUNDOS ***
    colores_segmentos = lines(length(tiempos_inicio_horas_en_parte_array)); % Genera colores distintos para cada segmento
    
    % Obtener los límites Y de la gráfica después de plotear la señal
    y_limits = ylim;
    y_range = y_limits(2) - y_limits(1); % Cálculo manual del rango Y (soluciona el error 'range')
    
    for seg_idx = 1:length(tiempos_inicio_horas_en_parte_array)
        t_inicio_horas = tiempos_inicio_horas_en_parte_array(seg_idx);
        t_fin_horas = t_inicio_horas + duracion_analisis_horas;
        t_inicio_seg = t_inicio_horas * 3600;

        % Línea vertical del inicio y fin del segmento
        color_actual = colores_segmentos(seg_idx, :);
        plot([t_inicio_horas, t_inicio_horas], y_limits, '-', 'Color', color_actual, 'LineWidth', 3, 'DisplayName', ['Inicio Seg. ' num2str(seg_idx)]);
        plot([t_fin_horas, t_fin_horas], y_limits, '--', 'Color', color_actual, 'LineWidth', 1.5, 'DisplayName', ['Fin Seg. ' num2str(seg_idx)]);

        % Anotación del punto de inicio
        % Ajustar posición vertical para evitar superposición si hay muchos segmentos
        pos_y_texto = y_limits(2)*0.8 - (seg_idx-1)*0.05*y_range; 
        text(t_inicio_horas, pos_y_texto, sprintf('Inicio F%d: %.2fh\n(%.0fs)', seg_idx, t_inicio_horas, t_inicio_seg), ...
             'Color', color_actual, 'FontWeight', 'bold', 'HorizontalAlignment', 'left', 'FontSize', 9);
    end
    
    % AJUSTES FINALES DE LA FIGURA
    title(['Señal de 24 Horas Unida (', nombre_parte, ') | Segmentos Focalizados (100s) Marcados']);
    
    xlabel('Tiempo (horas)');
    ylabel('Amplitud (dB)');
    grid on;
    
    ylim([-0.4, 0.4]); 
    
    xlim([0, 24]);
    xticks(0:3:24); 
    
    hold off;

    % GUARDADO DE LA FIGURA DE 24 HORAS (Mantiene el índice de ejecución)
    base_nombre_24h = ['Visualizacion_24H_Todos_Segmentos_' nombre_parte];
    nombre_guardado_24h = fullfile(carpeta_guardado, [base_nombre_24h '_' num2str(indice_ejecucion) '.png']);

    saveas(figura_24h, nombre_guardado_24h);
    close(figura_24h); 
    disp(['  Visualización 24H ' nombre_parte ' | Ejecución #' num2str(indice_ejecucion) ' guardada en: ' nombre_guardado_24h]);
    disp('-----------------------------------------------------------');

end % <--- Cierra la subfunción generar_grafica_24h_con_segmentacion

end % <--- Cierra la función principal Analisis_Por_Bloque_Final