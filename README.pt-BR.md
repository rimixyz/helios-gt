# Helios GT 1.2.0

Shader para Minecraft Java com Iris e Sodium. O Helios GT foi criado para a GeForce GT 710, com luz de tochas em tons de âmbar, sombras próximas bem definidas e reflexos do céu na água.

[English](README.md) · [Versões](https://github.com/rimixyz/helios-gt/releases) · [Licença MIT](LICENSE)

## Primeiros passos

1. Com o Iris instalado, coloque **`Helios.GT.v1.2.0.zip`** na pasta `shaderpacks` da sua instância sem extrair o arquivo.
2. Em **Opções → Gráficos → Pacotes de shaders**, escolha o Helios GT e clique em **Aplicar**.
3. Abra as configurações do pacote e escolha o perfil. **Médio** é o padrão recomendado para a GT 710.

O pacote usa GLSL 3.30. A configuração de referência é Minecraft Java 26.4.1 com Iris 1.12.5 e Sodium 0.9.4.

## Perfis de qualidade

Cada nível acrescenta efeitos ao anterior. Você pode mudar de perfil sem perder seus ajustes de exposição, temperatura, cores, tochas ou intensidade dos reflexos.

| Perfil | Sombras | O que muda |
| --- | --- | --- |
| **Baixo** | Sem projeção | Mantém a luz ambiente, as tochas, as nuvens, as ondas e o reflexo do céu. Os reflexos de blocos e o halo ficam desligados. |
| **Médio** · padrão | 512 px · 32 blocos | Acrescenta sombras do terreno e do seu personagem. Recomendado para a GT 710. |
| **Alto** | 512 px · 32 blocos | Adiciona halo, raios de sol, luz nas folhas, chão molhado e iluminação detalhada. |
| **Muito alto** | 512 px · 32 blocos | Inclui reflexos de objetos visíveis na tela e desenhos de luz no fundo dos rios. |
| **Ultra** | 1024 px · 96 blocos | Adiciona sombras de outras entidades e plantas baixas, vento, refração e filtros mais refinados. |

## Como ajustar a imagem

| Seção | Ajuste recomendado |
| --- | --- |
| **Cor e imagem** | Comece com **Natural GT**, temperatura **Neutra** e exposição de **112%**. A temperatura afeta toda a cena. A vivacidade reforça principalmente as cores suaves. |
| **Iluminação** | Se apenas as tochas parecem alaranjadas, reduza **Calor das tochas**. Use **Luz em cavernas** para enxergar melhor no subsolo sem clarear o dia. |
| **Sombras** | Com alcance de 32 blocos no Médio, a projeção se mistura à luz do céu entre 14 e 28 blocos. Para ganhar desempenho em florestas, tente 28 de alcance antes de reduzir o perfil. |
| **Céu e nuvens** | Selecione **Helios** para ajustar a cobertura. A trajetória solar muda a direção e o comprimento das sombras. |
| **Névoa e raios de sol** | Mantenha a névoa no horizonte com distâncias curtas de renderização. A intensidade dos raios controla o brilho, e o número de amostras controla a suavidade. |
| **Água e reflexos** | **Força do reflexo** afeta a superfície. A opção **Reflexos da cena** inclui os blocos visíveis na tela e custa mais perto de rios e lagos. |
| **Terreno e vegetação** | O chão molhado e a luz nas folhas exigem iluminação detalhada. Desative ambos para usar **Terreno rápido**. |

## O Nether na 1.2.0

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

## Sombras no mundo normal na 1.2.0

Com o sol em certos ângulos, a grama e outras superfícies planas exibiam quadrados escuros e listras finas em áreas abertas. O terreno agora usa a mesma projeção que o mapa de sombras em cada vértice. A margem para evitar que uma face faça sombra sobre si mesma acompanha a inclinação da luz, a resolução e o filtro.

A correção vale do **Médio** ao **Ultra** e também para **Sombras → Bordas pixeladas**. O Médio mantém a sombra do jogador, o mapa de 512 × 512, o alcance de 32 blocos e uma consulta ao mapa por ponto sombreado. Nenhum ajuste é necessário.

## O End na 1.2.0

Nos cinco perfis, o End tem um eclipse permanente, uma faixa de poeira violeta e estrelas que continuam abaixo do horizonte. Para encontrar o eclipse, olhe para o norte, vire um pouco para oeste e erga a câmera cerca de 27°. A água reflete o mesmo céu.

- **Clarões.** Antes, cada clarão tingia o céu inteiro de lilás. Agora a luz se concentra na direção indicada pelo Iris. A névoa e a pedra recebem apenas um brilho suave. Sem uma direção válida, permanece só esse brilho indireto.
- **Visibilidade.** As pontes recebem luz por cima. Um toque de violeta nas laterais das ilhas e nas bordas das criaturas ajuda a distinguir as silhuetas no escuro. Os cristais continuam com emissão própria.
- **Céu e nuvens → Brilho das estrelas** também controla o End. Em **0%**, oculta as estrelas e mantém o eclipse e a nebulosa. Nenhum perfil mudou de configuração.

### Desempenho no End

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

## Água na 1.1.3

Vista de cima, a água acompanha a cor local de cada bloco. No mergulho, a cor muda suavemente entre o verde turvo de pântanos e manguezais, o turquesa dos oceanos quentes e o azul das águas frias. Chuva e tempestades suavizam a luz. A quantidade de luz do céu que chega à câmera serve como estimativa de profundidade. Assim, a água escurece também sob rochas e em cavernas alagadas.

- **Transparência** controla a visibilidade de fora e de dentro da água. A poção de visão noturna aumenta o alcance durante o mergulho.
- **Ondas** anima a superfície e os desenhos da luz solar no fundo durante o mergulho. **Luz no fundo** controla a projeção extra vista de cima.
- Ao olhar para cima, você vê uma abertura mais clara na superfície. Os perfis Baixo e Médio aproveitam os cálculos de terreno e água já existentes. Os desenhos de luz podem ficar mais suaves em faces grandes.

## Iluminação na 1.1.3

Tochas e lanternas ganharam um centro âmbar e uma luz mais quente. O padrão de **Calor das tochas** simula uma chama próxima de 2.000 K. Para suavizar o efeito sem alterar a luz do dia, experimente **75%** no menu **Iluminação**.

- **Cores das lâmpadas** diferencia as luzes de alma, cobre, redstone, lanterna do mar, pedra luminosa, ametista e anfibrilho. Se você carregar uma fonte em cada mão, a mais forte define a cor da luz portátil.
- **Cor nos blocos próximos** dá cor à luz que já chega ao terreno e à água no mundo normal. O efeito aproveita o cálculo das sombras e uma grade de 16 KiB no Iris com suporte a imagens personalizadas. Luzes próximas podem compartilhar o tom, inclusive através de uma parede fina. Sem sombras ou sem esse recurso do Iris, as fontes mantêm suas cores e a iluminação dos blocos ao redor usa os tons quentes.
- **Baixo e Médio** calculam a luz local nos vértices do terreno e da água e interpolam o resultado pela superfície. Isso economiza trabalho com a tocha na mão e pode suavizar o gradiente em faces grandes. Os perfis mantêm a resolução e os ajustes de sombras.

## Desempenho na 1.1.2

- **Baixo e Médio** iniciam a leitura das texturas de nuvens antes de calcular a luz do sol ou da lua. Durante o dia, blocos comuns pulam os cálculos de luz noturna, emissão e iluminação da mão quando esses efeitos não contribuem para a cena.
- **Neblina e água** usam um caminho mais curto ao ar livre. A água próxima só pula o cálculo de neblina onde a névoa atmosférica e a de limite de visão têm peso zero. A visão subaquática e os efeitos de status mantêm os cálculos próprios.
- Os cinco perfis mantêm suas configurações, incluindo a distância das sombras, os detalhes das nuvens e a iluminação de chuva e tempestade da 1.1.1.

## Novidades da 1.1.1

- **Céu nublado e chuvoso real.** Durante chuva e tempo nublado, o céu fecha com uma camada densa de nuvens carregadas de base escura e frestas prateadas, escondendo o disco solar e o brilho direto do sol.
- **Tempestades mais dramáticas.** O shader agora usa `thunderStrength` do Iris para escurecer ainda mais as nuvens, a luz difusa e a névoa durante temporais com raios.
- **Iluminação difusa e névoa de chuva.** As sombras fortes de sol dão lugar à luz fria e difusa de céu encoberto, a névoa úmida começa mais próxima ao ar livre (sem afetar cavernas), superfícies expostas ao céu escurecem quando molhadas mesmo no Médio, a chuva responde melhor às tochas e a água fica mais agitada e escura refletindo o tempo fechado.
- **Clima limpo preservado e chuva ainda mais leve.** Nos testes sintéticos na GT 710, a chuva e a tempestade ficaram ~2–3% mais rápidas que na 1.1.0 ao pular o cálculo do disco solar quando o céu está fechado.

## Da 1.0 para a 1.1.0

**Médio** é o novo padrão para a GT 710. Ele mantém a resolução nativa, as sombras do terreno e do jogador, as ondas e o reflexo do céu. Para recuperar os efeitos do antigo **GT 710 Otimizado**, escolha **Muito alto** e ajuste a distância de sombras para **48 blocos**. Assim você recupera o bloom, os raios de sol, o brilho do chão molhado, a iluminação detalhada das folhas, os reflexos de objetos na tela e a luz projetada no fundo dos rios.

### Tempo de GPU na GeForce GT 710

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

### O que mudou no jogo

- **Sombras.** O jogador projeta sombra com o sol e a lua, independentemente da opção de sombras de outras entidades. No Médio, o mapa de 512 × 512 preserva o detalhe próximo. Entre 14 e 28 blocos, a sombra se mistura gradualmente à iluminação do mundo, suavizando o aparecimento das sombras ao caminhar.
- **Mata e terreno.** O shader calcula parte da iluminação nos vértices, sobrepõe as consultas de textura e de sombra e simplifica a neblina nas copas. O capim escurece na raiz. As folhas mantêm os recortes da textura. O filtro de sombras continua na resolução da cena.
- **Cores e tochas.** A curva Natural GT reduz a perda de detalhes nas áreas claras e nas roupas escuras. Na 1.1.0, a chama ganhou um centro mais claro com bordas âmbar. Os cabos das tochas e as armações das lanternas deixaram de brilhar. A luz das tochas pesa menos sob o sol. O Iris calcula a oscilação da chama uma vez por quadro.
- **Cavernas.** O céu visto pela saída acompanha o horário mesmo no fundo da caverna. A luz ambiente fica mais neutra, a mão e os itens recebem iluminação mínima e os raios de sol enfraquecem perto das paredes. Na 1.1.0, a tocha na mão ainda usava iluminação por pixel.
- **Céu e água.** O céu rápido evita cálculos de estrelas durante o dia e de sol à noite. O reflexo da água aproveita as formas principais das nuvens. O shader lê a profundidade do rio enquanto calcula as ondas e as sombras.
- **Efeitos e menu.** O bloom e os raios de sol compartilham uma etapa a um quarto da largura e da altura da imagem. O menu passou de 3 para 5 perfis e de 44 para 48 opções com ajuda em português e inglês, incluindo controles de temperatura de cor e intensidade dos reflexos.

## Detalhes técnicos

- O Helios GT reúne o nome do deus grego do Sol, uma referência à leveza do hélio e o nome da placa usada no desenvolvimento.
- A projeção radial concentra os detalhes das sombras perto da câmera. O terreno opaco e as folhas usam caminhos de renderização separados.
- O céu tem estrelas cintilantes, nuvens animadas e um gradiente no horizonte. Há programas próprios para o Nether e o End.
- As ondas diminuem em detalhe com a distância. Os perfis com reflexos da cena ou refração leem uma cópia da imagem com metade da largura e da altura. O halo e os raios de sol usam um quarto de cada dimensão.
- Para testar o menu no repositório, execute `python -B tests/test_settings.py` com Python 3.9 ou mais recente.

## Licença

Criado por **rimixyz** e distribuído sob a [licença MIT](LICENSE).
