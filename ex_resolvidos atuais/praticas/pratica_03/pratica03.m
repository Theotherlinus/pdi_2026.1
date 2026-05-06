% Pratica 03 - Solucao baseada nas resolucoes antigas
% Disciplina: Processamento Digital de Imagens

graphics_toolkit('gnuplot');
pkg load image;
close all;
clc;

% Função local de normalização (mat2gray equivalente)
mat2gray_local = @(in) ((double(in) - double(min(in(:)))) ./ max(eps, double(max(in(:))) - double(min(in(:)))));

base_dir = fileparts(mfilename('fullpath'));
medicas_dir = fullfile(base_dir, 'medicas', 'medicas');
saida_dir = fullfile(base_dir, 'resultados_pratica03');

if exist(saida_dir, 'dir') ~= 7
    mkdir(saida_dir);
end

imagens = {
    struct('arquivo', 'CT1012R.png', 'rotulo', 'CT1012R - limpa'),
    struct('arquivo', 'CT1012R_periodico.png', 'rotulo', 'CT1012R - ruido periodico'),
    struct('arquivo', 'CT1012R_gauss.png', 'rotulo', 'CT1012R - ruido gaussiano'),
    struct('arquivo', 'CT1012R_sp.png', 'rotulo', 'CT1012R - sal e pimenta'),
    struct('arquivo', 'mamografia1.png', 'rotulo', 'Mamografia 1 - limpa'),
    struct('arquivo', 'mamografia1_periodico.png', 'rotulo', 'Mamografia 1 - ruido periodico'),
    struct('arquivo', 'mamografia1_gauss.png', 'rotulo', 'Mamografia 1 - ruido gaussiano'),
    struct('arquivo', 'mamografia1_sp.png', 'rotulo', 'Mamografia 1 - sal e pimenta')
};

D_values = [3, 15, 45];
ordens_butterworth = [1, 2, 4];

resumo_linhas = {};
resumo_linhas{end + 1} = 'Pratica 03 - Respostas';
resumo_linhas{end + 1} = '=================================';
resumo_linhas{end + 1} = '';
resumo_linhas{end + 1} = 'Parte 1 - Espectro';
resumo_linhas{end + 1} = '- As baixas frequencias ficam concentradas no centro do espectro centralizado (fftshift).';
resumo_linhas{end + 1} = '- As altas frequencias aparecem nas bordas e nos cantos do espectro.';
resumo_linhas{end + 1} = '- Padroes periodicos de ruido aparecem como pontos brilhantes simetricos fora do centro.';
resumo_linhas{end + 1} = '- Baixas frequencias guardam a estrutura global e a iluminacao; altas frequencias guardam bordas, texturas finas e detalhes locais.';
resumo_linhas{end + 1} = '';
resumo_linhas{end + 1} = 'Parte 2 - Filtros';
resumo_linhas{end + 1} = '- Filtro ideal: corte mais agressivo, mas tende a gerar ringing.';
resumo_linhas{end + 1} = '- Butterworth: compromisso entre selecao e suavidade; a ordem maior deixa a transicao mais abrupta.';
resumo_linhas{end + 1} = '- Gaussiano: resposta mais suave, com menos artefatos visiveis.';
resumo_linhas{end + 1} = '- D pequeno reduz mais ruido e tambem apaga detalhes; D grande preserva mais detalhes e deixa passar mais ruido.';
resumo_linhas{end + 1} = '';
resumo_linhas{end + 1} = 'Parte 3 - Analise critica';
resumo_linhas{end + 1} = '- Para ruido periodico, a abordagem em frequencia e mais adequada; entre os passa-baixas testados, o Gaussiano costuma ser o melhor compromisso visual.';
resumo_linhas{end + 1} = '- O filtro ideal remove mais agressivamente, mas costuma introduzir anéis e perda maior de nitidez.';
resumo_linhas{end + 1} = '- Butterworth com ordem baixa/intermediaria costuma equilibrar reducao de ruido e preservacao de bordas.';
resumo_linhas{end + 1} = '';
resumo_linhas{end + 1} = 'Parte 4 - Tomada de decisao';
resumo_linhas{end + 1} = '- Se a imagem fosse diagnostica, a escolha padrao aqui seria o Gaussiano com D intermediario (por exemplo, D = 15), ou um Butterworth de baixa ordem quando for preciso preservar mais bordas.';
resumo_linhas{end + 1} = '- Se o ruido dominante fosse estritamente periodico, seria preferivel um filtro especifico de rejeicao/notch; como a pratica pede passa-baixa e passa-alta, o Gaussiano e o Butterworth sao os melhores compromissos.';
resumo_linhas{end + 1} = '';
resumo_linhas{end + 1} = 'Parte 5 - Frequencia x espacial';
resumo_linhas{end + 1} = '- O dominio espacial e mais simples para ruido impulsivo e realce de bordas (mediana, Sobel, Laplaciano).';
resumo_linhas{end + 1} = '- O dominio da frequencia e melhor para ruido periodico e para controlar globalmente o conteudo espectral.';
resumo_linhas{end + 1} = '';
resumo_linhas{end + 1} = 'Conclusao pratica:';
resumo_linhas{end + 1} = '- Para esta pratica, o Gaussiano com D intermediario foi a escolha mais equilibrada; o Butterworth de ordem baixa vem em seguida quando se quer mais controle sobre as bordas.';

for i = 1:numel(imagens)
    info = imagens{i};
    caminho = fullfile(medicas_dir, info.arquivo);

    if exist(caminho, 'file') ~= 2
        fprintf('Arquivo nao encontrado: %s\n', caminho);
        continue;
    end

    img = imread(caminho);
    if ndims(img) == 3
        img = rgb2gray(img);
    end
    img = im2double(img);

    [m, n] = size(img);
    [X, Y] = meshgrid(1:n, 1:m);
    centro_x = floor(n / 2) + 1;
    centro_y = floor(m / 2) + 1;
    D = sqrt((X - centro_x).^2 + (Y - centro_y).^2);

    F = fft2(img);
    F_shift = fftshift(F);
    magnitude = abs(F_shift);
    phase = angle(F_shift);

    % Salvar FFT diretamente como imagens (evita renderizacao de figuras)
    [~, nome_base, ~] = fileparts(info.arquivo);
    mag_img = mat2gray_local(log(1 + magnitude));
    phase_img = mat2gray_local(phase);
    imwrite(mat2gray_local(img), fullfile(saida_dir, sprintf('%02d_%s_01_original.png', i, nome_base)));
    imwrite(mag_img, fullfile(saida_dir, sprintf('%02d_%s_02_magnitude.png', i, nome_base)));
    imwrite(phase_img, fullfile(saida_dir, sprintf('%02d_%s_03_phase.png', i, nome_base)));

    % Filtros espaciais e salvamento direto
    filtro_media = fspecial('average', [3 3]);
    filtro_laplaciano = fspecial('laplacian', 0.2);
    filtro_sobel_x = fspecial('sobel');
    filtro_sobel_y = filtro_sobel_x';

    img_media = imfilter(img, filtro_media, 'replicate');
    img_mediana = medfilt2(img, [3 3]);
    lap = imfilter(img, filtro_laplaciano, 'replicate');
    img_lap = mat2gray_local(abs(lap));
    img_agucada = mat2gray_local(img - lap);
    gx = imfilter(img, filtro_sobel_x, 'replicate');
    gy = imfilter(img, filtro_sobel_y, 'replicate');
    img_sobel = mat2gray_local(sqrt(gx.^2 + gy.^2));

    imwrite(mat2gray_local(img), fullfile(saida_dir, sprintf('%02d_%s_04_original_gray.png', i, nome_base)));
    imwrite(mat2gray_local(img_media), fullfile(saida_dir, sprintf('%02d_%s_05_media3x3.png', i, nome_base)));
    imwrite(mat2gray_local(img_mediana), fullfile(saida_dir, sprintf('%02d_%s_06_mediana3x3.png', i, nome_base)));
    imwrite(mat2gray_local(img_lap), fullfile(saida_dir, sprintf('%02d_%s_07_laplaciano.png', i, nome_base)));
    imwrite(mat2gray_local(img_agucada), fullfile(saida_dir, sprintf('%02d_%s_08_agucamento.png', i, nome_base)));
    imwrite(mat2gray_local(img_sobel), fullfile(saida_dir, sprintf('%02d_%s_09_sobel.png', i, nome_base)));

    variancia_original = var(img(:));
    variancia_media = var(img_media(:));
    variancia_mediana = var(img_mediana(:));
    energia_bordas = mean(img_sobel(:));

    resumo_linhas{end + 1} = '';
    resumo_linhas{end + 1} = sprintf('=== %s ===', info.rotulo);
    resumo_linhas{end + 1} = sprintf('Arquivo: %s', info.arquivo);
    resumo_linhas{end + 1} = sprintf('Variancia original: %.6f', variancia_original);
    resumo_linhas{end + 1} = sprintf('Variancia media 3x3: %.6f', variancia_media);
    resumo_linhas{end + 1} = sprintf('Variancia mediana 3x3: %.6f', variancia_mediana);
    resumo_linhas{end + 1} = sprintf('Energia media de bordas (Sobel): %.6f', energia_bordas);

    % Variaveis para armazenar os filtros de frequencia de interesse (D=15)
    lp_ideal_D15 = [];
    lp_butter_n2_D15 = [];
    lp_gauss_D15 = [];

    for d_idx = 1:numel(D_values)
        d0 = D_values(d_idx);

        H_ideal_lp = double(D <= d0);
        H_ideal_hp = 1 - H_ideal_lp;
        H_gauss_lp = exp(-(D.^2) / (2 * (d0^2)));
        H_gauss_hp = 1 - H_gauss_lp;

        resultados_lp = cell(1, 5);
        resultados_hp = cell(1, 5);
        rotulos_coluna = {'Ideal', 'Butterworth n=1', 'Butterworth n=2', 'Butterworth n=4', 'Gaussiano'};

        for o_idx = 1:numel(ordens_butterworth)
            n_ord = ordens_butterworth(o_idx);
            H_butter_lp = 1 ./ (1 + (D ./ d0).^(2 * n_ord));
            H_butter_hp = 1 - H_butter_lp;

            G_butter_lp = F_shift .* H_butter_lp;
            G_butter_hp = F_shift .* H_butter_hp;

            resultados_lp{o_idx + 1} = real(ifft2(ifftshift(G_butter_lp)));
            resultados_hp{o_idx + 1} = real(ifft2(ifftshift(G_butter_hp)));
        end

        G_ideal_lp = F_shift .* H_ideal_lp;
        G_ideal_hp = F_shift .* H_ideal_hp;
        G_gauss_lp = F_shift .* H_gauss_lp;
        G_gauss_hp = F_shift .* H_gauss_hp;

        resultados_lp{1} = real(ifft2(ifftshift(G_ideal_lp)));
        resultados_lp{5} = real(ifft2(ifftshift(G_gauss_lp)));
        resultados_hp{1} = real(ifft2(ifftshift(G_ideal_hp)));
        resultados_hp{5} = real(ifft2(ifftshift(G_gauss_hp)));

        % Se for D = 15, salve amostras para compor a imagem final
        if d0 == 15
            lp_ideal_D15 = resultados_lp{1};
            lp_butter_n2_D15 = resultados_lp{3};
            lp_gauss_D15 = resultados_lp{5};
        end

        % Salvar resultados de filtros de frequencia individualmente
        for c = 1:5
            nome_lp = fullfile(saida_dir, sprintf('%02d_%s_D%02d_%s_PB.png', i, nome_base, d0, rotulos_coluna{c}));
            nome_hp = fullfile(saida_dir, sprintf('%02d_%s_D%02d_%s_PA.png', i, nome_base, d0, rotulos_coluna{c}));
            imwrite(mat2gray_local(resultados_lp{c}), nome_lp);
            imwrite(mat2gray_local(resultados_hp{c}), nome_hp);
        end

        linha_lp = mat2gray_local(resultados_lp{5});
        linha_hp = mat2gray_local(resultados_hp{5});
        resumo_linhas{end + 1} = sprintf('D = %d | Gauss PB -> min %.4f / max %.4f / desvio %.4f', d0, min(linha_lp(:)), max(linha_lp(:)), std(linha_lp(:)));
        resumo_linhas{end + 1} = sprintf('D = %d | Gauss PA -> min %.4f / max %.4f / desvio %.4f', d0, min(linha_hp(:)), max(linha_hp(:)), std(linha_hp(:)));
    end

    % --- Criar imagem final composta (4x3) para esta imagem de entrada ---
    % Se os filtros D=15 foram calculados, use-os; caso contrario preencha com zeros
    if isempty(lp_ideal_D15)
        lp_ideal_D15 = zeros(size(img));
    end
    if isempty(lp_butter_n2_D15)
        lp_butter_n2_D15 = zeros(size(img));
    end
    if isempty(lp_gauss_D15)
        lp_gauss_D15 = zeros(size(img));
    end

    % Lista ordenada de subimagens (cada item normalizado entre 0-1)
    subimgs = {
        mat2gray_local(img), ...             % 1 original
        mat2gray_local(log(1 + magnitude)), ... % 2 magnitude
        mat2gray_local(phase), ...           % 3 fase
        mat2gray_local(img_media), ...       % 4 media
        mat2gray_local(img_mediana), ...     % 5 mediana
        mat2gray_local(img_lap), ...         % 6 laplaciano
        mat2gray_local(img_agucada), ...     % 7 agucamento
        mat2gray_local(img_sobel), ...       % 8 sobel
        mat2gray_local(lp_ideal_D15), ...    % 9 ideal PB (D=15)
        mat2gray_local(lp_butter_n2_D15), ...% 10 butterworth n=2 PB (D=15)
        mat2gray_local(lp_gauss_D15) ...     % 11 gauss PB (D=15)
    };

    % pad com imagem preta para total 12 slots (4x3)
    black = zeros(size(img));
    subimgs{12} = black;

    % grid 4 linhas x 3 colunas
    rows = 4; cols = 3;
    [h, w] = size(img);
    canvas = zeros(h * rows, w * cols);
    idx = 1;
    for r = 1:rows
        for c = 1:cols
            tile = subimgs{idx};
            if ~isequal(size(tile), [h w])
                tile = imresize(tile, [h w]);
            end
            r1 = (r-1)*h + 1; r2 = r*h;
            c1 = (c-1)*w + 1; c2 = c*w;
            canvas(r1:r2, c1:c2) = tile;
            idx = idx + 1;
        end
    end

    nome_final = fullfile(saida_dir, sprintf('%02d_%s_final.png', i, nome_base));
    imwrite(mat2gray_local(canvas), nome_final);
end

resumo_txt = fullfile(saida_dir, 'respostas_pratica03.txt');
fid = fopen(resumo_txt, 'w');
for k = 1:numel(resumo_linhas)
    fprintf(fid, '%s\n', resumo_linhas{k});
end
fclose(fid);

% '*_final.png'
files = dir(saida_dir);
for k = 1:numel(files)
    if files(k).isdir
        continue;
    end
    name = files(k).name;
    if isempty(regexpi(name, '_final\.png$'))
        try
            delete(fullfile(saida_dir, name));
        catch
        end
    end
end


