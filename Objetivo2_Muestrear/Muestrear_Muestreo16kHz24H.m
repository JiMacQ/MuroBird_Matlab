% -------------------------------------------------------------------------
% SCRIPT MATLAB: PROCESAMIENTO MULTIBLOQUE (Baja, Media, Alta)
% -------------------------------------------------------------------------

clc;        % Limpia la ventana de comandos
clear all;  % Borra todas las variables
close all;  % Cierra todas las figuras abiertas

% 1. CONFIGURACIÓN DE RUTAS Y PARÁMETROS GLOBALES
% ===================================================
ruta_base = 'C:\Users\JiMacQ\Documents\MATLAB\Examples\R2024b\dsp\TimeScopeMeasurementsExample\tesis';
duracion_segmento_s = 10; % 10 segundos por imagen
muestreo_actual_global = 0; % Contador global que rastrea el total de imágenes guardadas (para nombres secuenciales)

disp('--- Iniciando procesamiento de las tres partes del bosque (Bloques 1 a 24) ---');

% 2. DEFINICIÓN DE RANGOS Y CARPETAS
% ===================================
% Define los rangos de bloques y sus carpetas de destino
% Se debe realizar parte por parte si no se crashea MATLAB!
procesos = [
    %struct('inicio', 1, 'fin', 8, 'nombre', 'ParteBajaMuestreo');
    %estruct('inicio', 9, 'fin', 16, 'nombre', 'ParteMediaMuestreo');
    struct('inicio', 17, 'fin', 24, 'nombre', 'ParteAltaMuestreo')
];

% 3. BUCLE PRINCIPAL QUE ITERA SOBRE LOS RANGOS (BAJA, MEDIA, ALTA)
% =================================================================
for k = 1:length(procesos)
    rango = procesos(k);
    
    carpeta_destino = fullfile(ruta_base, rango.nombre);
    
    % Verifica y crea la carpeta de destino
    if ~isfolder(carpeta_destino)
        mkdir(carpeta_destino);
        disp(['Carpeta de destino creada: ' carpeta_destino]);
    else
        disp(['Carpeta de destino ya existe: ' carpeta_destino]);
    end
    
    disp(['>>> Procesando bloques ' num2str(rango.inicio) ' a ' num2str(rango.fin) ' en: ' rango.nombre ' <<<']);
    
    % Llama a la función auxiliar para procesar el rango
    muestreo_actual_global = procesar_bloques_audio( ...
        rango.inicio, rango.fin, ruta_base, carpeta_destino, ...
        duracion_segmento_s, muestreo_actual_global, rango.nombre);
end

disp('--- Proceso completo para las tres partes del bosque (Bloques 1-24) completado exitosamente ---');

% =================================================================
% FUNCIÓN AUXILIAR PARA EL PROCESAMIENTO DE UN RANGO DE BLOQUES
% =================================================================

function muestreo_actual = procesar_bloques_audio(inicio, fin, ruta_base, carpeta_destino, duracion_segmento_s, muestreo_inicial, prefijo_titulo)
    muestreo_actual = muestreo_inicial; % Inicia el contador global
    
    for i = inicio:fin
        nombre_archivo = ['Bloque_' num2str(i) '.mat'];
        ruta_archivo = fullfile(ruta_base, nombre_archivo);
        
        if ~isfile(ruta_archivo)
            warning(['El archivo ' nombre_archivo ' no fue encontrado. Saltando.']);
            continue;
        end
        
        disp(['  Cargando: ' nombre_archivo '...']);
        
        datos_cargados = load(ruta_archivo);
        
        % *** CORRECCIÓN CRÍTICA: USAR LOS NOMBRES REALES DE LOS CAMPOS ***
        try
            y = datos_cargados.senal_bloque; % La señal es 'senal_bloque'
            Fs = datos_cargados.Fs;          % La frecuencia es 'Fs'
        catch ME
            error(['Error al acceder a las variables internas de ' nombre_archivo '. '...
                  'Asegúrese de que la señal se llame "senal_bloque" y la Fs se llame "Fs" dentro del archivo.']);
        end
        
        % Convertir a mono si es estéreo
        if size(y, 2) > 1
            y = y(:, 1); 
        end
        
        % CÁLCULOS ESPECÍFICOS DEL BLOQUE
        muestras_por_segmento = Fs * duracion_segmento_s;
        num_segmentos = floor(length(y) / muestras_por_segmento);

        % BUCLE INTERNO: SEGMENTACIÓN, GRÁFICO Y GUARDADO
        for j = 1:num_segmentos
            muestreo_actual = muestreo_actual + 1; % Incrementa el contador global
            
            % Determina los índices
            indice_inicio = (j - 1) * muestras_por_segmento + 1;
            indice_fin = j * muestras_por_segmento;
            
            % Extrae el segmento de 10 segundos
            segmento_audio = y(indice_inicio:indice_fin);
            
            % Crea el vector de tiempo (para el gráfico)
            tiempo = (0:length(segmento_audio)-1) / Fs;
            
            % Cálculo de tiempo global para el título
            tiempo_inicio_global = (muestreo_actual - 1) * duracion_segmento_s;
            
            % -----------------------------------------------------
            % A. CREACIÓN DEL GRÁFICO
            % -----------------------------------------------------
            figura = figure('Visible', 'off');
            plot(tiempo, segmento_audio);
            title([prefijo_titulo ' - Bloque ' num2str(i) ' | Tiempo Global: ' num2str(tiempo_inicio_global) 's']);
            xlabel('Tiempo (s)');
            ylabel('Amplitud');
            grid on;
            
            % -----------------------------------------------------
            % B. GUARDAR EL GRÁFICO
            % -----------------------------------------------------
            nombre_imagen = fullfile(carpeta_destino, ['muestreo_' num2str(muestreo_actual, '%05d') '.png']);
            saveas(figura, nombre_imagen);
            close(figura);
        end
        
        disp(['  Bloque ' num2str(i) ' procesado.']);
    end
end