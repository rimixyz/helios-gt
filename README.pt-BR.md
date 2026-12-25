# Helios GT 1.7

Shader para Minecraft Java com Iris e Sodium. O Helios GT foi criado para a GeForce GT 710, com luz de tochas em tons de âmbar, sombras próximas bem definidas e reflexos do céu na água.

[English](README.md) · [Versões](https://github.com/rimixyz/helios-gt/releases) · [Licença MIT](LICENSE)

## Primeiros passos

1. Com o Iris instalado, coloque **`Helios GT v1.7.zip`** na pasta `shaderpacks` da sua instância sem extrair o arquivo.
2. Em **Opções → Gráficos → Pacotes de shaders**, escolha o Helios GT e clique em **Aplicar**.
3. Abra as configurações do pacote e escolha o perfil. **Médio** é o padrão e mantém os efeitos do antigo **GT 710 Fluido**.

O pacote usa GLSL 3.30. A configuração de referência é Minecraft Java 26.4.1 com Iris 1.12.5 e Sodium 0.9.4.

## Perfis de qualidade

Cada nível acrescenta efeitos ao anterior. Você pode mudar de perfil sem perder seus ajustes de exposição, temperatura, cores, tochas ou intensidade dos reflexos.

| Perfil | Sombras | O que muda |
| --- | --- | --- |
| **Baixo** | Sem projeção | Mantém a luz ambiente, as tochas, as nuvens, as ondas e o reflexo do céu. Os reflexos de blocos e o halo ficam desligados. |
| **Médio** · padrão | 512 px · 32 blocos | Acrescenta sombras do terreno e do seu personagem. Recomendado para a GT 710. |
| **Alto** | 512 px · 32 blocos | Adiciona halo, raios de sol, luz nas folhas, chão molhado e iluminação detalhada. Equivale ao antigo Turbo. |
| **Muito alto** | 512 px · 32 blocos | Inclui reflexos de objetos visíveis na tela e desenhos de luz no fundo dos rios. Equivale ao antigo Otimizado. |
| **Ultra** | 1024 px · 96 blocos | Adiciona sombras de outras entidades e plantas baixas, vento, refração e filtros mais refinados. Equivale ao antigo Cinema. |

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

## O que mudou na 1.7

No Médio, o shader agora consulta a textura e a sombra das folhas em paralelo. No Baixo e no Médio, só os pixels visíveis da textura recebem a cor noturna, a luz da mão e a neblina. O cálculo da neblina também ficou mais simples nas copas que atravessam a faixa de 16 blocos.

As cinco predefinições, a distância das sombras e a transparência das folhas continuam iguais. Na GT 710, o Médio reproduziu os 80 quadros de teste da 1.6 pixel por pixel, incluindo mata densa, árvores distantes, chuva e cenas à noite. Os testes usaram cenas sintéticas e compararam a saída RGBA8.

## O que mudou na 1.6

O Médio continua com resolução nativa, sombras do personagem e os mesmos ajustes de cor, luz e água da 1.5. Os cinco perfis mantêm todos os seus efeitos.

- O céu evita calcular o disco solar nos pixels fora do sol. À noite, quando a luz solar já chegou a zero, o shader calcula diretamente as estrelas, a lua e as nuvens.
- No terreno, a leitura da textura e a consulta da sombra podem avançar em paralelo. Na água, o shader calcula as ondas e as sombras enquanto aguarda a profundidade do fundo.

Na GT 710, os 48 quadros de teste do Médio ficaram idênticos aos da 1.5 em cada pixel da saída RGBA8. A comparação usou cenas sintéticas, incluindo crepúsculo, chuva e visão subaquática.

## O que mudou na 1.5

Os cinco perfis agora seguem uma ordem de qualidade. Cada uma das 48 opções tem ajuda em português e inglês. A temperatura e a força dos reflexos começam em valores que preservam a aparência da versão anterior.

O renderizador reaproveita as cores do céu quando o tempo está limpo, evita calcular o halo do sol fora do campo iluminado e antecipa parte dos cálculos da água, da névoa e das sombras. O Médio mantém a resolução nativa da cena e o filtro de sombras da versão 1.4.

Para comparar a fluidez, percorra o mesmo caminho duas vezes, no mesmo horário e com a mesma distância de renderização. Espere os chunks carregarem antes de acompanhar o FPS e o tempo de quadro.

## Detalhes técnicos

- O Helios GT reúne o nome do deus grego do Sol, uma referência à leveza do hélio e o nome da placa usada no desenvolvimento.
- A projeção radial concentra os detalhes das sombras perto da câmera. O terreno opaco e as folhas usam caminhos de renderização separados.
- O céu tem estrelas cintilantes, nuvens animadas e um gradiente no horizonte. Há programas próprios para o Nether e o End.
- As ondas diminuem em detalhe com a distância. Os perfis com reflexos da cena ou refração leem uma cópia da imagem com metade da largura e da altura. O halo e os raios de sol usam um quarto de cada dimensão.
- Para testar o menu no repositório, execute `python -B tests/test_settings.py` com Python 3.9 ou mais recente.

<details>
<summary>Histórico de versões e medições anteriores</summary>

### Mudanças na v1.4

- O **GT 710 Fluido** mantém a sombra projetada com força total até 14 blocos. Entre 14 e 28 blocos, a sombra se mistura aos poucos com a iluminação do céu calculada pelo Minecraft. Telhados e copas ainda podem fazer sombra ao longe. O contorno exato de sombras compridas se perde à distância.
- A projeção de 32 blocos mantém o mapa de 512 × 512, o detalhe de perto, a filtragem em resolução nativa e a sombra do jogador. Se o jogo pesar em florestas densas, experimente **28** em **Sombras → Distância da Sombra**.
- O shader interpola a neblina em folhas e grama, mantém o cálculo por pixel no chão sólido e evita cálculos noturnos ao desenhar o céu diurno. O Iris calcula a oscilação das tochas uma vez por quadro. As configurações de cor e os efeitos da água continuam iguais.

### Mudanças na v1.3

- **Natural GT** é a curva de cor padrão. Ela suaviza o brilho das superfícies claras e recupera detalhes nas roupas escuras. As duas curvas AgX e a ACES continuam no menu de câmera.
- A luz das tochas tem centro claro, bordas quentes e menos influência ao ar livre durante o dia. O brilho da chama depende dos tons da textura para preservar a madeira do cabo e a armação das lanternas.
- O perfil **GT 710 Fluido** calcula a projeção das sombras nos vértices do terreno e filtra as bordas em resolução nativa. A luz dos blocos também usa os vértices quando as duas mãos estão sem fontes de luz. Ao segurar uma tocha, o shader calcula a distância e a direção da luz por pixel.
- A água reflete as formas maiores das nuvens perto do horizonte. Os detalhes finos ficam no céu. Na v1.3, o mapa de sombras padrão usava 512 × 512 com alcance de 24 m e incluía o jogador local. Para incluir outros jogadores e criaturas, ative as sombras de outras entidades.

### Mudanças na v1.2

O perfil **GT 710 Fluido** abre com luz do dia mais suave, céu azul mais profundo e vegetação menos amarelada. As bases das plantas escurecem gradualmente. As sombras reais do jogador e do terreno continuam ativas.

A luz difusa é calculada nos vértices do terreno. As sombras, a luz de itens na mão e os minérios luminosos continuam em resolução nativa. O céu é desenhado antes da geometria. Para usar o caminho anterior, desative **Céu Leve** e **Luz Leve no Terreno**.

Para recuperar os reflexos de árvores e construções na água, selecione **Otimizado GT 710 (Reflexos)**.

### Mudanças na v1.1

- O céu visto pela saída de uma caverna mantém a cor do horário. A luz local ainda controla a neblina subterrânea e a água.
- Os perfis GT 710 projetam a sombra do jogador com o sol e a lua. A opção de sombras de outras entidades controla criaturas e outros jogadores.
- O filtro de bloom e os raios solares usam um quarto da largura e da altura da tela. A imagem principal continua em resolução nativa.
- A luz ambiente nas cavernas ficou mais neutra. A mão e os itens ganharam iluminação mínima, e os raios solares perdem força perto das paredes.

### Medições no jogo com a v1.0

Registros históricos em uma GeForce GT 710 de 1 GB DDR3, resolução próxima de 720p e distância de renderização de 8 chunks. O teste usou o perfil `GT710_OTIMIZADO` no Minecraft Java 26.4.1 em um mundo local, com Fabric, Sodium 0.9.4 e Iris 1.12.5. A v1.7 ainda precisa de medições equivalentes no jogo.

| Cena | FPS registrados na v1.0 |
| --- | ---: |
| Caverna com tochas | 60 |
| Montanhas à noite | 40–44 |
| Rios e desfiladeiros | 34–36 |
| Selva densa em direção ao sol | 33–35 |

</details>

## Licença

Criado por **rimixyz** e distribuído sob a [licença MIT](LICENSE).
