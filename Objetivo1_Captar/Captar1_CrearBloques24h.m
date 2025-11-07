% =========================================================================
% 1. ⚙️ CONFIGURACIÓN DE PARÁMETROS (AJUSTA SOLO LAS RUTAS AQUÍ)
% =========================================================================

% ❗ RUTAS CRÍTICAS: Define las rutas de las tres carpetas.
carpetas_audios = {
    'C:\Users\JiMacQ\Documents\TESIS\10MO TESIS\AUDIOS\flstudio\parte baja\',   
    'C:\Users\JiMacQ\Documents\TESIS\10MO TESIS\AUDIOS\flstudio\parte media\',  
    'C:\Users\JiMacQ\Documents\TESIS\10MO TESIS\AUDIOS\flstudio\parte alta\'    
}; 

% 🔑 PREFIJOS DE ARCHIVO: ASIGNACIÓN CORREGIDA
nombres_base = {
    'PBaja',  % Prefijo para la carpeta 'parte baja'
    'PMedia', % Prefijo para la carpeta 'parte media'
    'PAlta'   % Prefijo para la carpeta 'parte alta'
}; 

% PARÁMETROS GENERALES
extension = '.wav'; 
num_audios_por_carpeta = 48;
tamano_bloque = 6;       % Audios por grupo (3 horas)
num_bloques_por_carpeta = num_audios_por_carpeta / tamano_bloque; % 8 bloques por carpeta
num_carpetas = length(carpetas_audios); 
canal_a_usar = 1;        % Usar solo el primer canal (mono)
Fs = 0;                  % Frecuencia de Muestreo (se detectará)

disp('--- INICIANDO PROCESAMIENTO POR BLOQUES (144 Audios / 24 Bloques de 3h) ---');

% Contador global para la numeración de los archivos de bloque
contador_bloques_global = 0;

% =========================================================================
% 2. 🧩 BUCLE PRINCIPAL: Procesamiento por Carpeta y por Bloque (Modificado)
% =========================================================================

for n_carpeta = 1:num_carpetas
    
    ruta_actual = carpetas_audios{n_carpeta};
    prefijo_actual = nombres_base{n_carpeta}; % CLAVE: Obtener el prefijo correcto
    
    disp(['\n=== INICIANDO CARPETA ', num2str(n_carpeta), ' - Prefijo: ', prefijo_actual, ' ===']);
    disp(['Ruta: ', ruta_actual]);

    % Bucle interno para crear los 8 bloques dentro de esta carpeta
    for n_bloque_local = 1:num_bloques_por_carpeta
        
        contador_bloques_global = contador_bloques_global + 1;
        disp(['\n>>> INICIANDO BLOQUE GLOBAL ', num2str(contador_bloques_global), ' (3h - Audio ', num2str((n_bloque_local-1)*tamano_bloque + 1), ' a ', num2str(n_bloque_local*tamano_bloque), ') <<<']);
        
        senal_bloque = []; 
        
        % Definir los índices de los audios dentro de esta carpeta 
        inicio_audio = (n_bloque_local - 1) * tamano_bloque + 1;
        fin_audio = n_bloque_local * tamano_bloque;
        
        for i = inicio_audio:fin_audio
            % CLAVE: Usar el prefijo correcto (prefijo_actual)
            nombre_archivo = fullfile(ruta_actual, [prefijo_actual, num2str(i), extension]); 
            
            if exist(nombre_archivo, 'file')
                [y_audio, Fs_actual] = audioread(nombre_archivo);
                
                if Fs == 0
                    Fs = Fs_actual;
                end
                
                % Forzar a un solo canal
                if size(y_audio, 2) > 1
                     y_audio = y_audio(:, canal_a_usar);
                end
                
                % Concatenación del bloque
                senal_bloque = [senal_bloque; y_audio]; 
                disp(['  [Bloque ', num2str(contador_bloques_global), '] ✅ Archivo ', num2str(i), ' leído y concatenado.']);
            else
                % Muestra la ruta completa donde falló para que puedas verificar
                warning(['❌ Archivo no encontrado. Saltando: ', nombre_archivo]); 
            end
        end
        
        % Guardar la matriz temporal en un archivo .mat grande
        nombre_archivo_mat = ['Bloque_', num2str(contador_bloques_global), '.mat'];
        
        if ~isempty(senal_bloque)
            % Usar -v7.3
            save(nombre_archivo_mat, 'senal_bloque', 'Fs', '-v7.3'); 
            disp(['💾 Bloque ', num2str(contador_bloques_global), ' guardado como ', nombre_archivo_mat]);
        end
        
        % ❗ Liberar la RAM 
        clear senal_bloque; 
    end
end

disp('--- PROCESAMIENTO POR BLOQUES COMPLETO ---');
disp(['Se han creado ', num2str(contador_bloques_global), ' archivos de bloque (.mat) de 3 horas cada uno.']);