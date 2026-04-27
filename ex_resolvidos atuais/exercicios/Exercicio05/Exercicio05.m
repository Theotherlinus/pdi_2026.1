% livia_maia_claudio 222050030
% Exercicio 05 - Analise no dominio da frequencia

pkg load image;
close all; clear all; clc;

baseDir = fileparts(mfilename('fullpath'));

disp('==============================================================');
disp('EXERCICIO 05 - PROCESSAMENTO DIGITAL DE IMAGENS');
disp('==============================================================');

%% MISSAO 1 - PADROES BASICOS
disp(' ');
disp('MISSAO 1 - PADROES BASICOS');

% Exemplo 1: matriz constante
a1 = ones(8);
f1 = fft2(a1);

figure('name', 'Missao 1 - Matriz constante');
subplot(1,2,1), imshow(a1, []), title('a1 = ones(8)');
subplot(1,2,2), imshow(mat2gray(log(1 + abs(fftshift(f1))))), title('Espectro (log)');

disp('a1 = ones(8):');
disp(f1);

% Exemplo 2: matriz com oscilacao
valores = [50 150; 100 200; 20 220];

for i = 1:size(valores, 1)
    v1 = valores(i,1);
    v2 = valores(i,2);

    a2 = [v1 v2; v1 v2];
    a2 = repmat(a2, 4, 4);
    f2 = fft2(a2);

    figure('name', sprintf('Missao 1 - Oscilacao %d', i));
    subplot(1,2,1), imshow(a2, []), title(sprintf('a2 = [%d %d; %d %d]', v1, v2, v1, v2));
    subplot(1,2,2), imshow(mat2gray(log(1 + abs(fftshift(f2))))), title('Espectro (log)');

    fprintf('a2 = [%d %d; %d %d] -> DC = %.2f\n', v1, v2, v1, v2, abs(f2(1,1)));
endfor

disp('Respostas - Missao 1:');
disp('1) O coeficiente DC esta em F(1,1) na FFT sem shift, e no centro apos fftshift.');
disp('2) Quando a imagem e constante, praticamente so existe energia em baixa frequencia (DC).');
disp('3) Com variacao de valores aparecem componentes de frequencia adicionais no espectro.');

%% MISSAO 2 - FORMAS E ESPECTRO
disp(' ');
disp('MISSAO 2 - FORMAS E ESPECTRO');

% Exemplo A: degrau vertical
a = [zeros(256,128) ones(256,128)];
af = fftshift(fft2(a));
figure('name', 'Missao 2 - Exemplo A');
subplot(1,2,1), imshow(a), title('Degrau vertical');
subplot(1,2,2), imshow(mat2gray(log(1 + abs(af)))), title('Espectro do degrau');

% Exemplo B: quadrado central
b = zeros(256,256);
b(78:178,78:178) = 1;
bf = fftshift(fft2(b));
figure('name', 'Missao 2 - Exemplo B');
subplot(1,2,1), imshow(b), title('Quadrado central');
subplot(1,2,2), imshow(mat2gray(log(1 + abs(bf)))), title('Espectro do quadrado');

% Modificacao: muda posicao e tamanho do quadrado
b2 = zeros(256,256);
b2(30:120,150:240) = 1;
b2f = fftshift(fft2(b2));
figure('name', 'Missao 2 - Exemplo B modificado');
subplot(1,2,1), imshow(b2), title('Quadrado deslocado e menor');
subplot(1,2,2), imshow(mat2gray(log(1 + abs(b2f)))), title('Espectro modificado');

% Exemplo C: forma inclinada
[x1,y1] = meshgrid(1:256,1:256);
c = (x1 + y1 < 329) & (x1 + y1 > 182) & (x1 - y1 > -67) & (x1 - y1 < 73);
cf = fftshift(fft2(c));
figure('name', 'Missao 2 - Exemplo C');
subplot(1,2,1), imshow(c), title('Faixa inclinada');
subplot(1,2,2), imshow(mat2gray(log(1 + abs(cf)))), title('Espectro da faixa');

% Modificacao: altera inclinacao
c2 = (2*x1 + y1 < 480) & (2*x1 + y1 > 320) & (x1 - y1 > -90) & (x1 - y1 < 40);
c2f = fftshift(fft2(c2));
figure('name', 'Missao 2 - Exemplo C modificado');
subplot(1,2,1), imshow(c2), title('Faixa com nova inclinacao');
subplot(1,2,2), imshow(mat2gray(log(1 + abs(c2f)))), title('Espectro modificado');

disp('Respostas - Missao 2:');
disp('1) Bordas e direcoes da forma aparecem como linhas/direcoes no espectro.');
disp('2) Rotacao espacial tende a rotacionar o padrao no dominio da frequencia.');
disp('3) Para imagens reais, ha simetria conjugada no espectro em torno do centro.');

%% MISSAO 3 - FILTROS IDEAIS
disp(' ');
disp('MISSAO 3 - FILTROS IDEAIS');

imgPath = fullfile(baseDir, 'cameraman.tif');
cm = imread(imgPath);
[m, n] = size(cm);

u = -floor(n/2):ceil(n/2)-1;
v = -floor(m/2):ceil(m/2)-1;
[x,y] = meshgrid(u,v);
z = sqrt(x.^2 + y.^2);

cf0 = fftshift(fft2(cm));

figure('name', 'Missao 3 - Original e espectro');
subplot(1,2,1), imshow(cm), title('Original - cameraman');
subplot(1,2,2), imshow(mat2gray(log(1 + abs(cf0)))), title('Espectro da imagem');

% Passa-baixa ideal com D0 = 5, 15, 30
d0_list = [5 15 30];

for i = 1:length(d0_list)
    d0 = d0_list(i);
    c_low = (z < d0);
    cfl = cf0 .* c_low;
    cfli = ifft2(ifftshift(cfl));

    figure('name', sprintf('Missao 3 - Passa-baixa ideal D0=%d', d0));
    subplot(1,3,1), imshow(cm), title('Original');
    subplot(1,3,2), imshow(mat2gray(log(1 + abs(cfl)))), title(sprintf('Espectro LP ideal D0=%d', d0));
    subplot(1,3,3), imshow(mat2gray(abs(cfli))), title('Imagem filtrada');
endfor

% Passa-alta ideal com D0 = 15
c_high = (z > 15);
cfh = cf0 .* c_high;
cfhi = ifft2(ifftshift(cfh));

figure('name', 'Missao 3 - Passa-alta ideal D0=15');
subplot(1,3,1), imshow(cm), title('Original');
subplot(1,3,2), imshow(mat2gray(log(1 + abs(cfh)))), title('Espectro HP ideal');
subplot(1,3,3), imshow(mat2gray(abs(cfhi))), title('Imagem passa-alta');

disp('Respostas - Missao 3:');
disp('1) Diminuir D0 remove mais altas frequencias e aumenta o borramento.');
disp('2) Aumentar D0 deixa passar mais detalhes e reduz o borramento.');
disp('3) O filtro que mais borra e o passa-baixa com menor D0 (ex: D0=5).');

%% MISSAO 4 - COMPARACAO DE FILTROS
disp(' ');
disp('MISSAO 4 - COMPARACAO DE FILTROS');

ordem = 2;

for i = 1:length(d0_list)
    d0 = d0_list(i);

    % Ideal passa-baixa
    h_ideal = (z < d0);
    cf_ideal = cf0 .* h_ideal;
    img_ideal = abs(ifft2(ifftshift(cf_ideal)));

    % Butterworth passa-baixa
    h_butter = 1 ./ (1 + (z./d0).^(2*ordem));
    cf_butter = cf0 .* h_butter;
    img_butter = abs(ifft2(ifftshift(cf_butter)));

    % Gaussiano passa-baixa
    h_gauss = exp(-(z.^2) ./ (2*(d0^2)));
    cf_gauss = cf0 .* h_gauss;
    img_gauss = abs(ifft2(ifftshift(cf_gauss)));

    figure('name', sprintf('Missao 4 - Comparacao D0=%d', d0));
    subplot(3,2,1), imshow(mat2gray(log(1 + abs(cf_ideal)))), title(sprintf('Ideal - espectro D0=%d', d0));
    subplot(3,2,2), imshow(mat2gray(img_ideal)), title('Ideal - imagem');
    subplot(3,2,3), imshow(mat2gray(log(1 + abs(cf_butter)))), title('Butterworth - espectro');
    subplot(3,2,4), imshow(mat2gray(img_butter)), title('Butterworth - imagem');
    subplot(3,2,5), imshow(mat2gray(log(1 + abs(cf_gauss)))), title('Gaussiano - espectro');
    subplot(3,2,6), imshow(mat2gray(img_gauss)), title('Gaussiano - imagem');
endfor

disp('Respostas - Missao 4:');
disp('1) Em geral, D0=5 suaviza mais que D0=15 e D0=30.');
disp('2) O gaussiano costuma preservar melhor transicoes sem artefatos de corte abrupto.');
disp('3) Escolha sugerida: gaussiano, por ter resultado mais natural e menos ringing.');

disp(' ');
disp('Fim da execucao do Exercicio 05.');
