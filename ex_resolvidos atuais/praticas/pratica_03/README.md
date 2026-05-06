## Prática 03 - Processamento Digital de Imagens

### Como executar:

1. Abra o Octave ou MATLAB
2. Navegue até a pasta `pratica_03`
3. Execute o comando:
   ```
   pratica03
   ```

### Estrutura de saída:

Após a execução, a pasta `resultados_pratica03/` será criada contendo:

#### Imagens FFT (Parte 1 - Investigação do Espectro):
- `01_CT1012R_fft.png` - Imagem original, espectro de magnitude e fase
- `02_CT1012R_periodico_fft.png` - Idem com ruído periódico
- etc...

#### Imagens do domínio espacial (Parte 2):
- `01_CT1012R_espacial.png` - Filtros: média, mediana, Laplaciano, aguçamento, Sobel
- etc...

#### Imagens com filtros de frequência (Parte 3):
- `01_CT1012R_D03_filtros.png` - Filtros (Ideal, Butterworth n=1,2,4, Gaussiano) PB e PA para D=3
- `01_CT1012R_D15_filtros.png` - Idem para D=15
- `01_CT1012R_D45_filtros.png` - Idem para D=45
- etc...

#### Documento de respostas:
- `respostas_pratica03.txt` - Respostas sintetizadas para todas as partes da prática

### Para entregar:

1. Zipe a pasta inteira `pratica_03` (que contém `pratica03.m` + `resultados_pratica03/`)
2. Envie via portal

### Requisitos:

- Octave ou MATLAB com Image Processing Toolbox/pkg
- As imagens devem estar em `pratica_03/medicas/medicas/`
