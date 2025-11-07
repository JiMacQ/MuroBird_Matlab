% =========================================================================
% 1. ⚙️ CONFIGURACIÓN Y SEGMENTACIÓN DE TIEMPO
% =========================================================================

% ❗ RUTA CRÍTICA: Confirma la carpeta donde están tus 24 archivos Bloque_N.mat
ruta_bloques = 'C:\Users\JiMacQ\Documents\MATLAB\Examples\R2024b\dsp\TimeScopeMeasurementsExample\tesis\'; 

% 🔑 BLOQUES A ANALIZAR (Bloques REALES: 2, 10 y 20)
bloques_a_analizar = [2, 10, 20]; 
% Nombres de display
nombre_partes_display = {'Bloque 2 (Parte Baja)', 'Bloque 10 (Parte Media)', 'Bloque 20 (Parte Alta)'}; 

% 🔑 RANGO DE TIEMPO BASE: Dos minutos (del segundo 180 al 300)
segundo_inicio_base = 180; 
segundo_fin_base = 300;    
duracion_muestra_s = segundo_fin_base - segundo_inicio_base; % 120 segundos (2 minutos)

% Parámetros de Visualización
frecuencia_max = 15000;   % 15 kHz para el espectrograma
amplitud_max = 0.4;       % Límite de amplitud para la gráfica de tiempo

disp('--- INICIANDO VISUALIZACIÓN CONSOLIDADA (6 Gráficas en 1 Figura) ---');
disp(['Bloque 2: Analizando de ', num2str(segundo_inicio_base), 's a ', num2str(segundo_fin_base), 's.']);
disp(['Bloque 10: Analizando de 1000s a 1120s.']);
disp(['Bloque 20: Analizando de 3000s a 3120s. <--- RANGO FINAL APLICADO']);

% =========================================================================
% 2. 🎶 PREPARACIÓN DE LA FIGURA ÚNICA
% =========================================================================

figure(10); 
clf;
set(gcf, 'Position', [50, 50, 1000, 1000]); 

% Título general
sgtitle('Comparativa de Señal y Espectrograma (2 Minutos)');

% =========================================================================
% 3. 📈 BUCLE PRINCIPAL DE PROCESAMIENTO
% =========================================================================

for n = 1:length(bloques_a_analizar)
    
    id_bloque_archivo = bloques_a_analizar(n); 
    nombre_display = nombre_partes_display{n};

    nombre_archivo_mat = fullfile(ruta_bloques, ['Bloque_', num2str(id_bloque_archivo), '.mat']);
    
    if ~exist(nombre_archivo_mat, 'file')
        warning(['❌ Archivo de bloque no encontrado: ', nombre_archivo_mat, '. Saltando.']);
        continue; 
    end

    % Determinar el rango de tiempo
    if id_bloque_archivo == 10
        segundo_inicio = 1000; 
        segundo_fin = 1120;   
    elseif id_bloque_archivo == 20
        segundo_inicio = 3000; % <-- ¡NUEVO RANGO!
        segundo_fin = 3120;   
    else % Bloque 2
        segundo_inicio = segundo_inicio_base;
        segundo_fin = segundo_fin_base;
    end
    
    rango_tiempo_titulo_bloque = [num2str(segundo_inicio), 's a ', num2str(segundo_fin), 's'];
    disp(['\n=== PROCESANDO ARCHIVO ', num2str(id_bloque_archivo), ' (', nombre_display, ') - T: ', rango_tiempo_titulo_bloque, ' ===']);
    
    % Carga y Segmentación
    datos = load(nombre_archivo_mat, 'senal_bloque', 'Fs'); 
    Fs = datos.Fs;
    muestras_inicio = Fs * segundo_inicio + 1;
    muestras_fin = Fs * segundo_fin;
    longitud_bloque = length(datos.senal_bloque);
    
    if muestras_inicio > longitud_bloque
        warning(['⚠️ Bloque ', num2str(id_bloque_archivo), ' es demasiado corto para iniciar en ', num2str(segundo_inicio), 's. Saltando.']);
        clear datos;
        continue;
    end
    muestras_fin = min(muestras_fin, longitud_bloque);
    
    senal_muestra = datos.senal_bloque(muestras_inicio:muestras_fin); 
    t_signal = linspace(0, duracion_muestra_s, length(senal_muestra)); 
    clear datos; 
    
    % ---------------------------------------------------------------------
    % A. CÁLCULO DEL ESPECTROGRAMA
    % ---------------------------------------------------------------------
    num_muestras_fft = 2048; 
    solapamiento = 0.8;    
    senal_filtrada = filter([1, -0.97], 1, senal_muestra); 
    
    [S, F, T] = spectrogram(senal_filtrada, num_muestras_fft, round(num_muestras_fft * solapamiento), num_muestras_fft, Fs);
                            
    Sdb = 20*log10(abs(S)); 
    indice_max_f = find(F <= frecuencia_max, 1, 'last');
    F_mel = F(1:indice_max_f);
    Sdb_mel = Sdb(1:indice_max_f, :);
    
    % ---------------------------------------------------------------------
    % B. DIBUJO DE LAS GRÁFICAS (3 filas, 2 columnas)
    % ---------------------------------------------------------------------
    
    % Columna 1 (Señal): Posiciones 1, 3, 5
    subplot(3, 2, 2*n - 1); 
    plot(t_signal, senal_muestra, 'b', 'LineWidth', 0.5);
    title([nombre_display, ' - Señal']); 
    ylabel('Amplitud (dBFS)');
    ylim([-amplitud_max, amplitud_max]);
    grid on;
    if n == length(bloques_a_analizar)
        xlabel('Tiempo (segundos)');
    end
    
    % Columna 2 (Espectrograma): Posiciones 2, 4, 6
    subplot(3, 2, 2*n); 
    imagesc(T, F_mel/1000, Sdb_mel);
    axis xy; 
    colormap(jet); 
    
    title([nombre_display, ' - Espectrograma (0 - 15 kHz)']); 
    ylabel('Frecuencia (kHz)');
    ylim([0, frecuencia_max/1000]); 
    
    if n == length(bloques_a_analizar)
        xlabel('Tiempo (segundos)');
    end

    % Añadir la única colorbar
    if n == length(bloques_a_analizar)
        pos = get(gca, 'Position');
        c = colorbar;
        c.Label.String = 'Potencia/Densidad (dB)';
        set(gca, 'Position', pos);
    end
    
    % ❗ Liberar RAM
    clear senal_muestra senal_filtrada S Sdb Sdb_mel;
    disp(['[Procesando Bloque ', num2str(id_bloque_archivo), '] Gráficos consolidados y memoria liberada.']);
end

disp('--- VISUALIZACIÓN CONSOLIDADA COMPLETADA (1 Figura con 6 Gráficas de Bloques 2, 10, y 20) ---');