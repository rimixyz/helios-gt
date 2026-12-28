# Experimentos de desempenho do Helios GT

Consulte este registro antes de repetir uma tentativa. Acrescente as medições mais recentes
no início. Mantenha o histórico mesmo se uma atualização posterior substituir a técnica.

## Como registrar

- **Pergunta e mudança** — o que custava tempo, qual hipótese foi testada e em qual revisão.
- **Referências** — revisão anterior e última versão pública. Identifique comparações pendentes.
- **Condições** — GPU, perfil, cena, método, amostras, repetições e controles visuais.
- **Resultado** — resuma por cena. Separe tempo de GPU sintético, fluidez no jogo e impacto visual.
  Informe quais dados faltam. Evite atribuir a um único efeito o resultado de várias alterações.
- **Decisão** — adotada, descartada ou inconclusiva. Explique o motivo e quando valeria repetir.

## 1.2.0 em desenvolvimento · Quadrados e listras nas sombras do terreno

**Causa e correção.** O mapa de sombras distorcia as posições nos vértices. O terreno aplicava
a distorção depois de interpolar as posições. A diferença bastava para o centro das faces planas
fazer sombra sobre si mesmo. Aplicar a mesma projeção nos vértices removeu as manchas maiores.
Restavam listras do filtro. A margem agora acompanha a inclinação da face no mapa, o tamanho
do texel e o raio de filtragem. O Médio conserva uma consulta com filtragem por hardware,
512 × 512, 32 blocos e a sombra do jogador.

**Imagem.** Na GeForce GT 710, comparei quadros completos com e sem o próprio plano no mapa,
mantendo os outros objetos. Antes havia diferenças nas 67 vistas de chão e parede do Médio.
Com a correção, as 67 coincidiram byte a byte em RGBA8. Em dois testes com obstáculos, o chão
também coincidiu com as sombras projetadas presentes. Ao exibir os obstáculos, a retirada
do chão altera alguns pixels nas faces deles junto ao contato. A sombra de um volume com
altura de jogador continuou visível. O Baixo manteve cinco cenas idênticas, e o End e o
Nether mantiveram dez cada, incluindo a cor antes do mapeamento de tons.

**Método.** OpenGL, driver 456.71, 1360 × 697, perfil Médio. Mesma câmera sintética em movimento,
ordem alternada, cinco quadros de aquecimento e 101 amostras por cena e versão. Valores em ms de GPU
na ordem **1.1.2 pública / 1.2.0 inicial / 1.2.0 corrigida**. Prefixos SHA-256 dos pacotes
`a80b0c82cf14`, `2373ce166f97` e `544dedf6ab30`. As duas primeiras correspondem a
`3529916` e `44ef41b`. A árvore de shaders corrigida é `ed0fd249cb`.

| Cena | Mediana | P95 | P99 |
| --- | ---: | ---: | ---: |
| Piso ao sol | 2,42 / 2,48 / 2,29 | 2,72 / 2,74 / 2,51 | 2,82 / 2,84 / 2,90 |
| Sombra aos pés | 2,15 / 2,24 / 2,15 | 2,29 / 2,43 / 2,35 | 2,34 / 2,49 / 2,45 |
| Blocos e poste | 2,59 / 2,65 / 2,54 | 2,72 / 2,75 / 2,66 | 2,74 / 2,84 / 2,72 |
| Dia | 2,77 / 2,78 / 2,75 | 2,92 / 2,96 / 2,90 | 2,98 / 3,04 / 2,98 |
| Mata | 4,09 / 4,06 / 4,04 | 4,30 / 4,19 / 4,25 | 4,36 / 4,31 / 4,27 |
| Copa na chuva | 5,70 / 5,19 / 5,16 | 5,86 / 5,43 / 5,33 | 5,96 / 5,49 / 5,48 |
| Rio | 5,27 / 5,15 / 5,13 | 5,88 / 5,70 / 5,71 | 6,11 / 5,95 / 5,90 |
| Noite | 3,09 / 2,88 / 2,87 | 3,26 / 3,00 / 3,04 | 3,32 / 3,10 / 3,08 |
| Tempestade | 3,73 / 3,71 / 3,70 | 3,91 / 3,84 / 3,80 | 3,98 / 3,91 / 3,83 |

**Repetições.** Com 121 amostras em ordem inversa, as medianas continuaram menores nas nove
cenas contra ambas as referências. Frente à 1.2.0 inicial, o P95 noturno subiu 0,43 ms e o P99
na mata subiu 0,30 ms nessa rodada. Em 301 amostras, as diferenças correspondentes foram
+0,003 ms e −0,022 ms. Na mesma repetição, a mediana do piso passou de 2,47 para 2,30 ms
e a da sombra aos pés de 2,24 para 2,14 ms. Repeti o ZIP em duas cenas com 501 amostras,
incluindo duas cópias da referência local. Na mata, o P95 passou de 4,40 para 4,27 ms,
com P99 de 4,75 ms em ambas as versões. Na copa, o P95 passou de 5,48 para 5,43 ms.
O ZIP também teve medianas menores em quatro cenas de controle com 35 amostras no Alto,
Muito alto, Ultra e Médio com bordas pixeladas. As diferenças pequenas e os picos variáveis
não demonstram ganho de fluidez no jogo.

**Decisão.** Manter a projeção nos vértices. Descartar o aumento uniforme da margem, que
ainda deixava marcas, e o cálculo da grade pixelada com derivadas em três eixos, que aumentou
a mediana de GPU em até 6% na primeira comparação. A opção usa os dois eixos da face e
só calcula derivadas quando ligada. Reavaliar se a projeção ou os filtros mudarem.
Falta confirmar em movimento no Iris com o mundo do jogador.

## 1.2.0 em desenvolvimento · Céu, ilhas e criaturas do End

**Hipótese.** A 1.1.3 amostrava o ruído seis vezes em cada pixel do céu e somava o clarão à
imagem inteira, à névoa e ao terreno. O novo céu usa três leituras RGB apenas na faixa da
nebulosa e uma busca para as estrelas. O vazio pula a nebulosa e o eclipse. O céu e seu
reflexo usam a mesma direção de clarão. A luz ambiente e direcional do terreno e das entidades
passa para os vértices. Não houve redução de resolução ou alteração de perfil.

**Ensaio.** GeForce GT 710, driver 456.71, OpenGL, 1360 × 697. Cenas sintéticas com
geometria e ruído determinísticos. Cinco quadros de aquecimento por cena e versão, seguidos
de 151 quadros com a câmera em movimento no mesmo percurso. A ordem das versões varia a cada quadro.
A tabela mostra tempos de GPU em ms no perfil Médio. Cada célula segue a ordem
**1.1.2 pública / 1.1.3 local / 1.2.0**. Prefixos SHA-256 dos pacotes, na mesma ordem,
`a80b0c82cf14`, `ab65ab2d2c8f` e `2373ce166f97`. As referências correspondem a
`3529916` e `56d2145` no código dos shaders.

| Cena | Mediana | P95 | P99 |
| --- | ---: | ---: | ---: |
| Arena | 4,17 / 4,08 / 3,42 | 4,94 / 4,76 / 4,36 | 5,21 / 5,10 / 4,79 |
| Arena com clarão | 4,10 / 4,07 / 3,47 | 4,80 / 4,88 / 4,10 | 5,22 / 5,20 / 4,47 |
| Ilhas externas | 3,52 / 3,49 / 2,98 | 4,21 / 4,26 / 3,72 | 4,45 / 4,47 / 3,93 |
| Ponte | 3,52 / 3,49 / 2,92 | 4,16 / 4,03 / 3,54 | 4,63 / 4,45 / 4,33 |
| Ilha | 3,51 / 3,49 / 3,06 | 3,82 / 3,81 / 3,67 | 4,37 / 4,44 / 3,87 |
| Horizonte | 2,71 / 2,70 / 2,23 | 2,96 / 2,97 / 2,39 | 3,52 / 3,42 / 2,51 |
| Céu com clarão | 2,61 / 2,61 / 2,30 | 2,67 / 2,63 / 2,52 | 2,85 / 2,82 / 2,59 |
| Céu lateral | 2,70 / 2,70 / 2,13 | 2,82 / 2,73 / 2,31 | 2,96 / 2,96 / 2,41 |
| Céu oposto | 2,70 / 2,69 / 2,20 | 2,73 / 2,87 / 2,33 | 2,96 / 2,95 / 2,45 |
| Zênite | 2,63 / 2,63 / 1,92 | 2,81 / 2,75 / 2,01 | 2,86 / 2,87 / 2,16 |
| Vazio | 2,65 / 2,65 / 1,58 | 2,67 / 2,67 / 1,69 | 2,86 / 2,85 / 1,75 |
| Solo | 3,70 / 3,63 / 3,18 | 3,94 / 3,92 / 3,48 | 4,02 / 3,94 / 3,54 |
| Parede | 3,04 / 2,97 / 2,60 | 3,31 / 3,24 / 2,87 | 3,34 / 3,27 / 2,89 |
| Tocha na mão | 3,21 / 3,19 / 2,60 | 3,48 / 3,45 / 2,87 | 3,50 / 3,48 / 2,90 |
| Solo com tocha | 3,94 / 3,91 / 3,20 | 4,20 / 4,12 / 3,48 | 4,25 / 4,19 / 3,53 |
| Reflexo na água | 6,57 / 6,39 / 5,74 | 6,91 / 6,73 / 6,03 | 7,03 / 6,86 / 6,13 |
| Grupo de entidades | 4,21 / 4,13 / 3,50 | 4,43 / 4,35 / 3,77 | 4,51 / 4,49 / 3,79 |
| Grupo com clarão | 4,16 / 4,09 / 3,53 | 4,40 / 4,34 / 3,76 | 4,44 / 4,43 / 3,82 |
| Entidades próximas | 3,20 / 3,18 / 3,02 | 3,40 / 3,38 / 3,21 | 3,47 / 3,46 / 3,26 |
| Entidades e tocha | 3,46 / 3,53 / 3,23 | 3,63 / 3,73 / 3,42 | 3,76 / 3,85 / 3,51 |
| Entidades emissivas | 2,94 / 2,94 / 2,75 | 3,11 / 3,15 / 3,02 | 3,15 / 3,20 / 3,06 |

**Resultado.** Nesta rodada, as três métricas caíram nas 21 cenas contra as duas referências.
A mediana caiu de 5,2% a 40,1% em relação à 1.1.3. A rodada de desenvolvimento dos READMEs
usou 101 amostras. Os aumentos de P95 com entidades próximas e emissivas não se repetiram
com 301 amostras. Na parede, o P95 subiu 0,40 ms nessa repetição e voltou a cair com o ZIP.
No horizonte sem terreno, o clarão máximo elevou a luma média amostrada em cerca de 7 níveis
de 8 bits, ante 87 na 1.1.3. Os quadros de controle do mundo normal e do Nether permaneceram
idênticos à 1.1.3 em 95 comparações nos cinco perfis, inclusive antes da conversão final de cor.

**Outros perfis.** Em 16 cenas por perfil com 67 amostras, a mediana caiu contra as duas
referências no Baixo, Alto, Muito alto e Ultra. Nessas rodadas curtas, o P99 é o maior
tempo da série. No Muito alto, o clarão no céu aumentou o P99 em 1,30 ms contra a 1.1.3.
A diferença caiu para +0,13 ms com 181 amostras e −0,004 ms com 601 amostras. A mediana
caiu de 3,10 para 2,88 ms na última comparação. No Baixo, o P95 com entidades próximas
subiu 0,04 ms frente à 1.1.2 em uma repetição de 181 amostras e caiu 0,24 ms com 401.
Os demais picos observados com tocha, entidades ou água também não se repetiram nos
ensaios mais longos.

**Decisão.** Manter o candidato local para teste no Iris. Os ensaios isolam o custo de GPU e
não medem FPS, carregamento de chunks, comportamento dos mods ou fluidez do jogo. Conferir
o combate, as travessias e a transição entre dimensões no Minecraft.

### Alternativas avaliadas

- Uma quarta amostra de ruído para grãos finos aumentou a mediana na vista do horizonte no
  Ultra de 3,28 para 3,43 ms em 23 amostras. A versão de três leituras preservou a textura
  da faixa sem esse custo. Só retomar com uma técnica que reutilize os canais existentes.
- Interpolar a névoa nos vértices do terreno ajudou em alguns ângulos, mas o custo de frente
  para uma parede passou de 3,42 para 3,49 ms na rodada curta de 27 amostras no Médio.
  Mantida a névoa por pixel para evitar gradientes imprecisos em faces grandes.
- A luz de contorno por vértice sobre entidades próximas custou 3,04 ms contra 3,07 ms por
  pixel em 39 amostras no Médio. A versão sem contorno marcou 2,90 ms, mas perdia o recorte
  de formas escuras diante dos pilares. A 1.1.3 marcou 3,21 ms. A luz de tochas sobre as
  entidades continua por pixel para preservar a queda de intensidade em modelos grandes.

## 1.1.3 em desenvolvimento · Renderização submersa

**Hipótese.** Ao olhar para a superfície por baixo, o shader pode dispensar a leitura de
profundidade do leito e os cálculos de reflexo e refração usados na vista externa.

**Ensaio.** Revisões `0a8771c` e `56d2145` na GT 710, perfil Médio. Teste sintético OpenGL,
com a mesma trajetória, ordem alternada e 101 amostras por revisão e cena após aquecimento.
A revisão também alterou a névoa, a cor e a iluminação submersa.

**Resultado.** No mergulho à noite, a mediana de GPU caiu de 5,70 para 4,54 ms. O P95 caiu
de 6,54 para 5,67 ms. Na vista externa do pântano, o P95 aumentou 0,21 ms na primeira rodada
e diminuiu 0,22 ms na repetição com 251 amostras. A variação do P95 nessa vista foi inconclusiva.
Os sete quadros de controle do Médio fora da água permaneceram idênticos.

**Decisão.** Caminho submerso adotado na revisão de trabalho. Falta comparar diretamente com a
versão pública 1.1.2 no mesmo percurso e medir a fluidez no Minecraft. As medições sintéticas
não estabelecem o FPS do jogo.

### Tentativa descartada · Restringir as ondas pelo ângulo de visão

Foi testada uma condição extra para pular o cálculo da normal das ondas longe da borda da
janela de luz vista de baixo. Na comparação curta de 17 amostras por cena e variante, com
câmera fixa na GT 710 no Médio, a vantagem oscilou com a direção da câmera e o horário.
A condição ficou fora de `56d2145`. Só retomar com um teste mais longo em movimento,
isolando o custo do desvio e procurando descontinuidades na borda. Não houve comparação
dessa variante com a versão pública.

## 1.1.3 em desenvolvimento · Luz portátil

**Hipótese.** Calcular a iluminação local nos vértices e interpolá-la alivia o custo da luz na mão.
A revisão `0a8771c` também mudou as cores e a iluminação dos blocos próximos.

**Ensaio.** Versão pública 1.1.2 (`3529916`), também a revisão anterior, e `0a8771c`.
GT 710, perfil Médio, OpenGL sintético em movimento, 151 amostras por versão e cena após aquecimento.

**Resultado e decisão.** Com tocha na mão à noite, a mediana de GPU caiu de 3,58 para
2,97 ms e o P95 de 3,82 para 3,37 ms. O rio com chuva ficou 0,75% mais lento na primeira
rodada e 0,58% e 0,10% mais rápido em duas repetições com 301 amostras. Trate esse caso como
empate. A técnica foi adotada na revisão de trabalho. Ao rever a interpolação, inspecione
gradientes em faces grandes. A fluidez no jogo ainda requer medição própria.
