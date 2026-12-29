# Helios GT 1.2.0

![Helios GT ao pôr do sol sobre o lago](docs/assets/helios-gt.jpg)

<p align="center">
  Shader para <b>Minecraft Java</b> feito numa <b>GeForce GT 710</b>.<br>
  Sombras aos seus pés, luz de tocha nas cavernas e o céu refletido na água.
</p>

<p align="center">
  <a href="https://github.com/rimixyz/helios-gt/releases/download/v1.2.0/Helios.GT.v1.2.0.zip"><img src="docs/assets/download-pt.svg" width="254" alt="Baixar Helios GT 1.2.0 em ZIP"></a>
  <a href="https://github.com/sponsors/rimixyz"><img src="docs/assets/sponsor-pt.svg" width="173" alt="Apoiar rimixyz no GitHub Sponsors"></a>
</p>

<p align="center">
  <a href="README.md">English</a> · <a href="#instalação">Instalação</a> · <a href="#perfis-de-qualidade">Perfis</a> · <a href="#desempenho-na-gt-710">Desempenho</a> · <a href="#histórico-de-versões">Histórico</a>
</p>

## Instalação

1. Inicie o **Minecraft Java** com [Iris](https://modrinth.com/mod/iris) e [Sodium](https://modrinth.com/mod/sodium).
2. Baixe [`Helios.GT.v1.2.0.zip`](https://github.com/rimixyz/helios-gt/releases/download/v1.2.0/Helios.GT.v1.2.0.zip) e coloque o ZIP **sem extrair** na pasta `shaderpacks` da instância que você abriu.
3. Em **Opções → Gráficos → Pacotes de shaders**, selecione **Helios GT** e clique em **Aplicar**.

**Configuração de referência** · Minecraft Java 26.4.1 · Iris 1.12.5 · Sodium 0.9.4 · GLSL 3.30

## Perfis de qualidade

**Comece no Médio.** É o padrão da GT 710. Ele mantém a resolução nativa, as sombras do terreno e do jogador e o reflexo do céu. Para comparar, fique à margem de um rio e alterne os perfis nas configurações do pacote.

| Perfil | Sombras | O que muda a cada nível |
| :--- | :--- | :--- |
| Baixo | Sem projeção | Mantém as tochas, as nuvens, as ondas e o reflexo do céu. |
| **Médio** | **512 × 512 · 32 blocos** | O terreno e o jogador projetam sombras sob o sol e a lua. |
| Alto | 512 × 512 · 32 blocos | A luz atravessa as folhas. Aparecem raios de sol, halo e brilho no chão molhado. |
| Muito alto | 512 × 512 · 32 blocos | A água reflete os blocos visíveis na tela. Da margem, dá para ver a luz se mover no leito do rio. |
| Ultra | 1024 × 1024 · 96 blocos | Estende as sombras a outras entidades e plantas baixas. Adiciona vento, refração e filtros mais suaves. |

Ao trocar de perfil, você mantém os ajustes de exposição, temperatura, cor, calor das tochas e força do reflexo.

## Três dimensões

![Ilustração em pixel art de uma cabana à beira do rio, das cascatas de lava do Nether e do eclipse do End](docs/assets/dimensions.jpg)

<sub>Arte conceitual das três dimensões. A aparência no jogo varia com o perfil e a cena.</sub>

- **Mundo normal** · Mergulhe em um pântano e depois em um oceano quente. O verde turvo dá lugar ao turquesa. Sob uma saliência, a água escurece com a falta de luz do céu.
- **Nether** · Atravesse a fronteira entre a Floresta Carmesim e a Floresta Distorcida. A névoa passa aos poucos do vinho ao verde-azulado. Perto da lava, as cinzas se movem sobre a superfície.
- **End** · Para encontrar o eclipse, olhe para o norte, vire um pouco para oeste e erga a câmera cerca de **27°**. Mesmo com o brilho das estrelas em zero, o eclipse e a nebulosa continuam visíveis.

## Desempenho na GT 710

Na segunda rodada, a versão **1.2.0** reduziu o tempo mediano de GPU em **29 das 30 cenas** frente à **1.1.2**. A maior queda percentual foi no lago de lava, de **2,83 para 1,63 ms**. No piso ao sol, o tempo mediano subiu cerca de **0,03 ms**.

![Variação do tempo mediano de GPU. Mundo normal de −21,4% a +1,4%, Nether de −42,3% a −33,5% e End de −40,2% a −5,9%.](docs/assets/gt710-pt.svg)

Cada barra representa uma cena na ordem da tabela abaixo. **Quanto mais abaixo de zero, menor o tempo de GPU.** O ensaio sintético em OpenGL isola o custo do shader. Ele não prevê o FPS no Minecraft.

**Médio** · 1360 × 697 · 151 amostras por cena e versão · [Baixar as duas rodadas em CSV](https://github.com/rimixyz/helios-gt/releases/download/v1.2.0/helios-gt-v1.2.0-gt710-benchmarks.csv)

<details>
<summary><b>Ver as 30 cenas, mediana, P95, P99 e método de teste</b></summary>

### Comparação consolidada nas três dimensões (GeForce GT 710)

Tempo de GPU em milissegundos no perfil **Médio**, 1360 × 697, driver NVIDIA 456.71, câmera em movimento, cinco quadros de aquecimento e ordem intercalada entre os pacotes **1.1.2 pública** (`a80b0c82cf14`) e **1.2.0** (`ffffdfc30cb5`). A tabela mostra a segunda rodada com **151 amostras** por versão e cena em ordem invertida (menor é melhor).

| Dimensão e cena | 1.1.2 mediana | 1.2.0 mediana | Variação | 1.1.2 P95 | 1.2.0 P95 | 1.1.2 P99 | 1.2.0 P99 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **Mundo normal** · Dia | 2,77 | 2,75 | −0,6% | 2,92 | 2,93 | 3,05 | 3,04 |
| **Mundo normal** · Noite | 3,13 | 2,88 | −8,0% | 3,53 | 3,20 | 3,62 | 3,33 |
| **Mundo normal** · Piso ao sol | 2,40 | 2,43 | +1,4% | 2,96 | 2,86 | 3,19 | 3,32 |
| **Mundo normal** · Sombra aos pés | 2,15 | 2,15 | −0,2% | 2,52 | 2,33 | 2,71 | 2,55 |
| **Mundo normal** · Mata densa | 4,11 | 4,04 | −1,8% | 4,45 | 4,36 | 4,51 | 4,49 |
| **Mundo normal** · Copa na chuva | 5,71 | 5,19 | −9,1% | 6,04 | 5,55 | 6,14 | 5,62 |
| **Mundo normal** · Tempestade | 3,75 | 3,72 | −0,9% | 4,05 | 4,00 | 4,18 | 4,08 |
| **Mundo normal** · Tocha na mão à noite | 3,59 | 2,96 | −17,4% | 3,93 | 3,31 | 3,97 | 3,34 |
| **Mundo normal** · Rio | 5,45 | 5,24 | −3,7% | 6,14 | 5,91 | 6,33 | 6,25 |
| **Mundo normal** · Superfície de pântano | 7,36 | 6,97 | −5,2% | 8,15 | 7,88 | 8,46 | 8,06 |
| **Mundo normal** · Mergulho de dia | 5,60 | 4,50 | −19,7% | 6,23 | 4,95 | 6,35 | 5,03 |
| **Mundo normal** · Mergulho à noite | 5,73 | 4,51 | −21,4% | 6,23 | 4,91 | 6,37 | 5,06 |
| **Mundo normal** · Mergulho em pântano | 5,61 | 4,49 | −19,9% | 6,25 | 4,96 | 6,34 | 5,06 |
| **Mundo normal** · Mergulho em tempestade | 6,27 | 5,08 | −19,0% | 7,20 | 5,64 | 7,49 | 6,18 |
| **Nether** · Desertos do Nether | 5,19 | 3,18 | −38,8% | 5,41 | 3,43 | 5,60 | 3,64 |
| **Nether** · Floresta Carmesim | 6,29 | 3,75 | −40,3% | 6,82 | 4,06 | 7,23 | 4,38 |
| **Nether** · Floresta Distorcida | 6,26 | 3,73 | −40,5% | 7,31 | 4,12 | 7,49 | 4,70 |
| **Nether** · Vale das Almas | 5,21 | 3,19 | −38,6% | 5,47 | 3,46 | 5,53 | 3,53 |
| **Nether** · Deltas de Basalto | 5,09 | 3,10 | −39,0% | 5,80 | 3,42 | 5,92 | 4,15 |
| **Nether** · Lago de lava | 2,83 | 1,63 | −42,3% | 3,09 | 1,82 | 3,62 | 1,88 |
| **Nether** · Cascata de lava | 3,00 | 1,76 | −41,3% | 3,32 | 1,99 | 3,38 | 2,06 |
| **Nether** · Criaturas no Nether | 3,87 | 2,57 | −33,5% | 4,88 | 2,93 | 5,14 | 4,37 |
| **End** · Arena | 4,14 | 3,43 | −17,1% | 4,82 | 4,13 | 5,22 | 4,46 |
| **End** · Arena com clarão | 4,11 | 3,47 | −15,7% | 5,07 | 4,28 | 5,24 | 4,73 |
| **End** · Ilhas externas | 3,50 | 2,98 | −14,9% | 3,78 | 3,41 | 3,92 | 3,96 |
| **End** · Ponte | 3,51 | 2,90 | −17,3% | 3,78 | 3,17 | 4,66 | 4,11 |
| **End** · Horizonte | 2,71 | 2,24 | −17,3% | 3,13 | 3,05 | 3,70 | 3,28 |
| **End** · Vazio | 2,65 | 1,58 | −40,2% | 2,85 | 1,66 | 3,53 | 1,73 |
| **End** · Reflexo na água | 6,57 | 5,74 | −12,7% | 6,89 | 5,98 | 7,37 | 6,17 |
| **End** · Entidades próximas | 3,21 | 3,02 | −5,9% | 3,44 | 3,23 | 4,14 | 4,08 |

Na primeira rodada (101 amostras, ordem direta), os resultados acompanharam a mesma faixa: **−34,0% a −40,9%** no Nether, **−4,9% a −40,3%** no End e **−22,7% a +1,1%** no mundo normal. Em **Piso ao sol**, a mediana subiu cerca de 0,03 ms (+1,1% na primeira rodada e +1,4% na segunda; o P95 caiu na segunda e o P99 subiu nas duas) com a correção das sombras quadradas e listras no terreno plano. Em **Ilhas externas**, o P99 teve um aumento pontual de 0,03 ms (+0,8%) na segunda rodada, após cair 17,5% na primeira.

**Ressalvas.** Esses valores vêm de cenas sintéticas OpenGL e isolam o tempo de renderização do shader na GPU; eles não preveem o FPS do Minecraft. Em uma leitura pontual do F3 dentro do jogo no Nether (Minecraft Java 26.4.1, Fabric, Iris 1.12.5, Sodium 0.9.4, ImmediatelyFast 1.18.0, GeForce GT 710, perfil **Médio** padrão sem ajustes, 1360 × 697, distância de 8 chunks), o contador marcou **62 FPS**. Uma leitura isolada do F3 serve apenas como referência visual e não substitui medições controladas de fluidez no jogo.

</details>

## Ajustes rápidos

| Se você quer… | Experimente |
| :--- | :--- |
| Ganhar fluidez na mata | No Médio, reduza **Sombras → Alcance** de 32 para **28 blocos** antes de passar para o Baixo. |
| Clarear só o subsolo | Aumente **Iluminação → Luz em cavernas**. A exposição também clarearia o dia. |
| Suavizar o laranja das tochas | Em **Iluminação → Calor das tochas**, teste **75%**. |
| Enxergar melhor debaixo d’água | Aumente **Água e reflexos → Transparência**. Para mudar o brilho da superfície, use **Força do reflexo**. |

<details>
<summary><b>Guia das sete seções do menu do Iris</b></summary>

| Seção | Ajuste recomendado |
| --- | --- |
| **Cor e imagem** | Comece com **Natural GT**, temperatura **Neutra** e exposição de **112%**. A temperatura afeta toda a cena. A vivacidade reforça principalmente as cores suaves. |
| **Iluminação** | Se apenas as tochas parecem alaranjadas, reduza **Calor das tochas**. Use **Luz em cavernas** para enxergar melhor no subsolo sem clarear o dia. |
| **Sombras** | Com alcance de 32 blocos no Médio, a projeção se mistura à luz do céu entre 14 e 28 blocos. Para ganhar desempenho em florestas, tente 28 de alcance antes de reduzir o perfil. |
| **Céu e nuvens** | Selecione **Helios** para ajustar a cobertura. A trajetória solar muda a direção e o comprimento das sombras. |
| **Névoa e raios de sol** | Mantenha a névoa no horizonte com distâncias curtas de renderização. A intensidade dos raios controla o brilho, e o número de amostras controla a suavidade. |
| **Água e reflexos** | **Força do reflexo** afeta a superfície. A opção **Reflexos da cena** inclui os blocos visíveis na tela e custa mais perto de rios e lagos. |
| **Terreno e vegetação** | O chão molhado e a luz nas folhas exigem iluminação detalhada. Desative ambos para usar **Terreno rápido**. |

</details>

## Histórico de versões

**1.2.0** · A névoa do Nether acompanha os cinco biomas, o End ganhou um eclipse permanente e as sombras em terreno plano perderam as listras. A versão também traz a água por bioma e a iluminação colorida da 1.1.3 local.

<details>
<summary><b>1.2.0 · Nether, sombras e End</b></summary>

### Resumo da 1.2.0 frente à 1.1.2

A 1.2.0 é a primeira versão pública após a 1.1.2 e reúne cinco etapas de desenvolvimento: a reformulação do Nether, a correção das sombras planas no mundo normal, o novo céu e iluminação do End e as mudanças de água e iluminação colorida iniciadas na 1.1.3 local. Os cinco perfis mantêm suas resoluções, distâncias de sombra e opções de compatibilidade.

### O Nether na 1.2.0

As cinco regiões ganharam cores próprias. A névoa passa aos poucos do âmbar dos desertos ao vinho da Floresta Carmesim, ao verde-azulado da Floresta Distorcida, ao azul do Vale das Almas ou ao cinza-violeta dos deltas. A luz é mais intensa junto ao horizonte e diminui em direção ao teto.

- **Lava e fogo.** A animação da textura revela as partes mais quentes entre as áreas escuras. A luz que o jogo calcula em cada bloco controla o reflexo quente sob saliências. Essa aproximação também responde a outras fontes de luz.
- **Névoa e raios de sol → Névoa distante** inclui uma camada de cinzas em movimento perto do nível da lava. Ajuste **Densidade** para controlar a visibilidade. A **Névoa no horizonte** continua independente. A imersão na lava e os efeitos de escuridão mantêm seus próprios limites de visão.
- **Desempenho.** O fundo é desenhado antes do terreno, evitando uma cópia da imagem inteira. O terreno e as criaturas calculam a névoa e a luz ambiente nos vértices. O Médio mantém a luz local interpolada. O Alto e os perfis superiores calculam a luz local por pixel. Nenhum perfil perdeu resolução ou alcance.

Tempo mediano de GPU em ms em cenas sintéticas OpenGL, GeForce GT 710, perfil **Médio**, 1360 × 697. Foram 101 amostras por versão e cena após aquecimento, com a mesma câmera em movimento e ordem alternada. Menor é melhor.

| Cena | 1.1.2 pública | 1.2.0 antes da revisão do Nether | 1.2.0 atual |
| --- | ---: | ---: | ---: |
| Desertos do Nether | 5,20 | 4,91 | 3,17 |
| Floresta Carmesim | 6,27 | 5,86 | 3,73 |
| Floresta Distorcida | 6,19 | 5,78 | 3,74 |
| Vale das Almas | 5,23 | 4,91 | 3,19 |
| Deltas de Basalto | 5,05 | 4,81 | 3,10 |
| Lago de lava | 2,80 | 3,06 | 1,63 |

O tempo mediano de GPU, o P95 e o P99 caíram nas 12 cenas simuladas em relação às duas referências nessa rodada. Os FPS e a regularidade dos quadros no Minecraft ainda precisam de medição no jogo.

### Sombras no mundo normal na 1.2.0

Com o sol em certos ângulos, a grama e outras superfícies planas exibiam quadrados escuros e listras finas em áreas abertas. O terreno agora usa a mesma projeção que o mapa de sombras em cada vértice. A margem para evitar que uma face faça sombra sobre si mesma acompanha a inclinação da luz, a resolução e o filtro.

A correção vale do **Médio** ao **Ultra** e também para **Sombras → Bordas pixeladas**. O Médio mantém a sombra do jogador, o mapa de 512 × 512, o alcance de 32 blocos e uma consulta ao mapa por ponto sombreado. Nenhum ajuste é necessário.

### O End na 1.2.0

Nos cinco perfis, o End tem um eclipse permanente, uma faixa de poeira violeta e estrelas que continuam abaixo do horizonte. Para encontrar o eclipse, olhe para o norte, vire um pouco para oeste e erga a câmera cerca de 27°. A água reflete o mesmo céu.

- **Clarões.** Antes, cada clarão tingia o céu inteiro de lilás. Agora a luz se concentra na direção indicada pelo Iris. A névoa e a pedra recebem apenas um brilho suave. Sem uma direção válida, permanece só esse brilho indireto.
- **Visibilidade.** As pontes recebem luz por cima. Um toque de violeta nas laterais das ilhas e nas bordas das criaturas ajuda a distinguir as silhuetas no escuro. Os cristais continuam com emissão própria.
- **Céu e nuvens → Brilho das estrelas** também controla o End. Em **0%**, oculta as estrelas e mantém o eclipse e a nebulosa. Nenhum perfil mudou de configuração.

#### Desempenho no End

A nebulosa reutiliza três leituras da textura de ruído do Iris apenas na faixa onde aparece. A iluminação do céu sobre o terreno e as criaturas é calculada nos vértices. O pacote mantém a resolução, a distância de visão e as etapas de renderização anteriores.

Tempo mediano de GPU em milissegundos na GeForce GT 710, perfil **Médio**, 1360 × 697. Ensaio sintético OpenGL com a mesma câmera em movimento, ordem alternada e 101 amostras por versão e cena após aquecimento. Menor é melhor.

| Cena | 1.1.2 pública | 1.1.3 local | 1.2.0 |
| --- | ---: | ---: | ---: |
| Arena | 4,16 | 4,08 | 3,43 |
| Arena com clarão | 4,10 | 4,05 | 3,47 |
| Ilhas externas | 3,52 | 3,50 | 3,00 |
| Ponte | 3,52 | 3,49 | 2,92 |
| Horizonte | 2,71 | 2,71 | 2,24 |
| Vazio | 2,66 | 2,66 | 1,59 |
| Reflexo na água | 6,62 | 6,48 | 5,79 |
| Entidades próximas | 3,24 | 3,21 | 3,05 |
| Entidades emissivas | 2,95 | 2,94 | 2,76 |

A mediana caiu nas 21 cenas frente às duas referências. Os quadros mais lentos variaram entre rodadas. Na primeira, o P95 com entidades próximas e emissivas subiu 0,36 e 0,27 ms em relação à 1.1.3. Na repetição com 301 amostras, ambos caíram, enquanto o P95 de frente para uma parede subiu 0,40 ms. O FPS e a regularidade dos quadros no Minecraft precisam de medição no jogo.

A 1.2.0 também inclui as mudanças de água e iluminação desenvolvidas na 1.1.3.

</details>

<details>
<summary><b>1.1.3 · Água e iluminação (incluídas na 1.2.0)</b></summary>

### Água na 1.1.3

Vista de cima, a água acompanha a cor local de cada bloco. No mergulho, a cor muda suavemente entre o verde turvo de pântanos e manguezais, o turquesa dos oceanos quentes e o azul das águas frias. Chuva e tempestades suavizam a luz. A quantidade de luz do céu que chega à câmera serve como estimativa de profundidade. Assim, a água escurece também sob rochas e em cavernas alagadas.

- **Transparência** controla a visibilidade de fora e de dentro da água. A poção de visão noturna aumenta o alcance durante o mergulho.
- **Ondas** anima a superfície e os desenhos da luz solar no fundo durante o mergulho. **Luz no fundo** controla a projeção extra vista de cima.
- Ao olhar para cima, você vê uma abertura mais clara na superfície. Os perfis Baixo e Médio aproveitam os cálculos de terreno e água já existentes. Os desenhos de luz podem ficar mais suaves em faces grandes.

### Iluminação na 1.1.3

Tochas e lanternas ganharam um centro âmbar e uma luz mais quente. O padrão de **Calor das tochas** simula uma chama próxima de 2.000 K. Para suavizar o efeito sem alterar a luz do dia, experimente **75%** no menu **Iluminação**.

- **Cores das lâmpadas** diferencia as luzes de alma, cobre, redstone, lanterna do mar, pedra luminosa, ametista e anfibrilho. Se você carregar uma fonte em cada mão, a mais forte define a cor da luz portátil.
- **Cor nos blocos próximos** dá cor à luz que já chega ao terreno e à água no mundo normal. O efeito aproveita o cálculo das sombras e uma grade de 16 KiB no Iris com suporte a imagens personalizadas. Luzes próximas podem compartilhar o tom, inclusive através de uma parede fina. Sem sombras ou sem esse recurso do Iris, as fontes mantêm suas cores e a iluminação dos blocos ao redor usa os tons quentes.
- **Baixo e Médio** calculam a luz local nos vértices do terreno e da água e interpolam o resultado pela superfície. Isso economiza trabalho com a tocha na mão e pode suavizar o gradiente em faces grandes. Os perfis mantêm a resolução e os ajustes de sombras.

</details>

<details>
<summary><b>1.1.2 e 1.1.1 · Otimizações e tempestades</b></summary>

### Desempenho na 1.1.2

- **Baixo e Médio** iniciam a leitura das texturas de nuvens antes de calcular a luz do sol ou da lua. Durante o dia, blocos comuns pulam os cálculos de luz noturna, emissão e iluminação da mão quando esses efeitos não contribuem para a cena.
- **Neblina e água** usam um caminho mais curto ao ar livre. A água próxima só pula o cálculo de neblina onde a névoa atmosférica e a de limite de visão têm peso zero. A visão subaquática e os efeitos de status mantêm os cálculos próprios.
- Os cinco perfis mantêm suas configurações, incluindo a distância das sombras, os detalhes das nuvens e a iluminação de chuva e tempestade da 1.1.1.

### Novidades da 1.1.1

- **Céu nublado e chuvoso real.** Durante chuva e tempo nublado, o céu fecha com uma camada densa de nuvens carregadas de base escura e frestas prateadas, escondendo o disco solar e o brilho direto do sol.
- **Tempestades mais dramáticas.** O shader agora usa `thunderStrength` do Iris para escurecer ainda mais as nuvens, a luz difusa e a névoa durante temporais com raios.
- **Iluminação difusa e névoa de chuva.** As sombras fortes de sol dão lugar à luz fria e difusa de céu encoberto, a névoa úmida começa mais próxima ao ar livre (sem afetar cavernas), superfícies expostas ao céu escurecem quando molhadas mesmo no Médio, a chuva responde melhor às tochas e a água fica mais agitada e escura refletindo o tempo fechado.
- **Clima limpo preservado e chuva ainda mais leve.** Nos testes sintéticos na GT 710, a chuva e a tempestade ficaram ~2–3% mais rápidas que na 1.1.0 ao pular o cálculo do disco solar quando o céu está fechado.

</details>

<details>
<summary><b>1.0 → 1.1.0 · Migração de perfis e medições</b></summary>

### Da 1.0 para a 1.1.0

**Médio** é o novo padrão para a GT 710. Ele mantém a resolução nativa, as sombras do terreno e do jogador, as ondas e o reflexo do céu. Para recuperar os efeitos do antigo **GT 710 Otimizado**, escolha **Muito alto** e ajuste a distância de sombras para **48 blocos**. Assim você recupera o bloom, os raios de sol, o brilho do chão molhado, a iluminação detalhada das folhas, os reflexos de objetos na tela e a luz projetada no fundo dos rios.

#### Tempo de GPU na GeForce GT 710

Mediana em milissegundos por quadro. Quanto menor, melhor. As duas reduções usam a 1.0 como referência.

| Cena | 1.0 padrão | Médio | Redução | Muito alto a 48 blocos | Redução |
| --- | ---: | ---: | ---: | ---: | ---: |
| Mata densa | 12,562 | 6,456 | 48,6% | 12,476 | 0,7% |
| Troncos e capim | 12,397 | 6,082 | 50,9% | 11,817 | 4,7% |
| Planície | 8,877 | 3,918 | 55,9% | 8,091 | 8,9% |
| Bosque | 9,107 | 2,721 | 70,1% | 6,851 | 24,8% |
| Rio | 14,370 | 4,335 | 69,8% | 10,861 | 24,4% |
| Noite | 7,163 | 3,076 | 57,1% | 6,593 | 8,0% |
| Caverna | 4,981 | 2,423 | 51,4% | 4,275 | 14,2% |
| Tocha na mão | 5,240 | 2,678 | 48,9% | 4,474 | 14,6% |

Foram 101 medições por cena e configuração após aquecimento, em ordem alternada aleatoriamente, com cerca de 0,95 megapixel por quadro. O teste usou os shaders reais com geometria sintética em OpenGL. Ele isola o trabalho de renderização e não mede o FPS do Minecraft, a geração de chunks ou o custo dos mods.

O Médio reduz o alcance das sombras de 48 para 32 blocos e deixa os efeitos mais caros nos níveis superiores. Isso explica parte importante do ganho. A última coluna aproxima os efeitos e o alcance antigos, com as novas cores e correções ativas. Na mata densa, a diferença de 0,7% nessa configuração é pequena demais para garantir vantagem.

#### O que mudou no jogo

- **Sombras.** O jogador projeta sombra com o sol e a lua, independentemente da opção de sombras de outras entidades. No Médio, o mapa de 512 × 512 preserva o detalhe próximo. Entre 14 e 28 blocos, a sombra se mistura gradualmente à iluminação do mundo, suavizando o aparecimento das sombras ao caminhar.
- **Mata e terreno.** O shader calcula parte da iluminação nos vértices, sobrepõe as consultas de textura e de sombra e simplifica a neblina nas copas. O capim escurece na raiz. As folhas mantêm os recortes da textura. O filtro de sombras continua na resolução da cena.
- **Cores e tochas.** A curva Natural GT reduz a perda de detalhes nas áreas claras e nas roupas escuras. Na 1.1.0, a chama ganhou um centro mais claro com bordas âmbar. Os cabos das tochas e as armações das lanternas deixaram de brilhar. A luz das tochas pesa menos sob o sol. O Iris calcula a oscilação da chama uma vez por quadro.
- **Cavernas.** O céu visto pela saída acompanha o horário mesmo no fundo da caverna. A luz ambiente fica mais neutra, a mão e os itens recebem iluminação mínima e os raios de sol enfraquecem perto das paredes. Na 1.1.0, a tocha na mão ainda usava iluminação por pixel.
- **Céu e água.** O céu rápido evita cálculos de estrelas durante o dia e de sol à noite. O reflexo da água aproveita as formas principais das nuvens. O shader lê a profundidade do rio enquanto calcula as ondas e as sombras.
- **Efeitos e menu.** O bloom e os raios de sol compartilham uma etapa a um quarto da largura e da altura da imagem. O menu passou de 3 para 5 perfis e de 44 para 48 opções com ajuda em português e inglês, incluindo controles de temperatura de cor e intensidade dos reflexos.

</details>

<details>
<summary><b>Detalhes técnicos e testes locais</b></summary>

- O Helios GT reúne o nome do deus grego do Sol, uma referência à leveza do hélio e o nome da placa usada no desenvolvimento.
- A projeção radial concentra os detalhes das sombras perto da câmera. O terreno opaco e as folhas usam caminhos de renderização separados.
- O céu tem estrelas cintilantes, nuvens animadas e um gradiente no horizonte. Há programas próprios para o Nether e o End.
- As ondas diminuem em detalhe com a distância. Os perfis com reflexos da cena ou refração leem uma cópia da imagem com metade da largura e da altura. O halo e os raios de sol usam um quarto de cada dimensão.
- Para testar o menu no repositório, execute `python -B tests/test_settings.py` com Python 3.9 ou mais recente.

Para executar todos os testes na raiz do repositório, use `python -B -m unittest discover -s tests`.

</details>

## Encontrou um problema?

[Abra uma issue](https://github.com/rimixyz/helios-gt/issues/new) com a versão do Helios GT, do Minecraft, do Iris e do Sodium, sua placa de vídeo, o perfil e os passos para reproduzir a cena. Se enviar uma captura, oculte o chat, as coordenadas e os dados do servidor.

---

Criado por **[rimixyz](https://github.com/rimixyz)** · [Licença MIT](LICENSE) · [Todas as versões](https://github.com/rimixyz/helios-gt/releases) · [Voltar ao topo](#helios-gt-120)
