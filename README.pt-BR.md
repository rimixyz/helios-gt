# ☀️ Helios GT

> **Visual realista e cinematográfico no Minecraft, construído do zero para voar em placas de entrada — desenvolvido e testado em uma GeForce GT 710 de 1 GB.**

*Read in [English](README.md).*

---

## ✨ Por que Helios GT?

O nome **Helios GT** tem triplo sentido:
- **Helios** — o deus grego do Sol, inspirando luz solar vibrante, sombras reais, godrays e pores do sol cinematográficos.
- **Hélio (He)** — um dos elementos mais leves do universo (batizado a partir de *Helios* por ter sido descoberto primeiro na luz do Sol), refletindo o foco obsessivo em leveza.
- **GT** — afinado diretamente em uma **NVIDIA GeForce GT 710 (1 GB DDR3)**, provando que não é preciso uma RTX para jogar com iluminação realista, água reflexiva e cores fílmicas.

O pacote usa GLSL 3.30 com Iris e Sodium.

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

---

## 🌟 Principais Recursos

- **Sombras em Tempo Real com Distorção Radial:** Distorção não-linear concentra alta nitidez perto do jogador em um shadow map `512×512` Z-only (sem `shadowcolor`), com opções de 1-tap Hardware 2×2 PCF, 2-tap e 4-tap IGN.
- **Curvas de cor e bloom:** **Natural GT**, **AgX Punchy**, **AgX Natural** e **ACES**, com bloom HDR opcional em 1/4 de resolução (`0.25×0.25`, `236 KB`) otimizado para caber no cache L2 de GPUs de entrada.
- **Céu Físico & Nuvens 2D Volumosas:** Espalhamento Rayleigh/Mie, disco solar HDR, lua com crateras procedurais, estrelas cintilantes, nuvens 2D iluminadas com bordas suaves e fusão no horizonte (além de suporte a nuvens vanilla e Skyboxify).
- **Raios de Sol (Godrays) com Early-Out:** Feixes dourados atravessando copas e montanhas — desligados automaticamente em cavernas (`eyeBrightnessSmooth`) e quando o sol está atrás da câmera.
- **Água Realista:** Ondas animadas com LOD de distância, absorção de cor por profundidade (Beer-Lambert), cáusticas projetadas no fundo sem esticar em paredes, brilho especular GGX, reflexos Screen-Space (SSR) em meia resolução, refração opcional e Janela de Snell debaixo d'água.
- **Noites e Cavernas Atmosféricas:** Meia-noite estrelada de verdade com **efeito Purkinje** sutil (luar frio natural longe de fogueiras), **gradiente térmico de fogo** em tochas/lanternas/lava (núcleo creme-dourado virando âmbar quente), luz dinâmica na mão 100% na GPU e minérios brilhantes.
- **Suporte Completo:** Overworld, **Nether**, **The End** (incluindo *End Flash*), chuva com chão molhado reflexivo, SSS em folhagem + vento opcional, compatibilidade com Cegueira/Escuridão e **opções traduzidas** em **Português (BR)** e **Inglês (US)**.

---

## ⚙️ Perfis Prontos

| Perfil | Ideal Para | Destaques |
|---|---|---|
| **Ultra Leve** (`ULTRA_LEVE`) | Intel HD / UHD, notebooks antigos | Sem sombras/godrays; mantém Natural GT, bloom, água com SSR, céu e nuvens |
| **GT 710 Fluido** (`GT710_FLUIDO`, *Padrão*) | Prioridade para fluidez | Projeção de 32 m, transição gradual das sombras, luz por vértice, ondas e reflexo do céu. Bloom, raios solares, SSR e cáusticas desligados |
| **Otimizado GT 710** (`GT710_OTIMIZADO`) | GT 710 / 730 / 1030, Vega/Radeon/Iris integradas | Sombras reais `512px` 32 m (1-tap HW PCF), godrays, SSR, cáusticas, SSS, chão molhado, Natural GT |
| **GT 710 Turbo** (`GT710_TURBO`) | Prioridade para fluidez perto de água | Mantém as sombras de 32 m, o céu refletido e as ondas. Desativa reflexos de objetos na água (SSR) e cáusticas |
| **Cinema** (`CINEMA`) | GPUs GTX / RTX / RX e capturas | Sombras `1024px` 96m (4-tap PCF), sombra de grama/entidades, godrays 10 amostras, SSR 12 passos, refração e vento |

---

## 📊 Medições no jogo com a v1.0 (GeForce GT 710 1 GB DDR3)

Os números abaixo são registros da v1.0. O desempenho da v1.4 no jogo ainda precisa ser medido nas mesmas condições.
- **GPU de Referência:** **NVIDIA GeForce GT 710 (1 GB DDR3, 14 GB/s)** · CPU 4 núcleos · resolução classe 720p
- **Ambiente:** Minecraft Java **26.4.1** · Fabric · **Sodium 0.9.4** · **Iris 1.12.5** · Distância de Renderização **8** · Singleplayer · Perfil **`GT710_OTIMIZADO`** (com sombras reais ligadas)

| Cena | FPS Mediano (`p50`) | Observações |
|---|---:|---|
| Cavernas (com tocha e minérios brilhantes) | **60 FPS** | Zero vazamento de godrays de dia |
| Montanhas à noite e céu estrelado | **40–44 FPS** | Sombras da lua + bloom de lava |
| Rios e desfiladeiros com água SSR | **34–36 FPS** | Reflexos SSR + cáusticas + ondas |
| Selva densa (olhando pro sol + godrays) | **33–35 FPS** | Com `cutoutLeaves: false` no Sodium |


---

## ⚡ Configurações Recomendadas no Minecraft / Sodium

1. Experimente desligar **Folhas Recortadas** em áreas de vegetação densa.
2. **Distância de Simulação → `5` ou `6`** (Singleplayer): Evita sobrecarga no servidor integrado em CPUs de 4 núcleos.
3. **Desligue o LambDynamicLights** (se instalado): O Helios GT já faz luz dinâmica na mão 100% na GPU sem reconstruir chunks.
4. Ao usar folhas opacas, experimente `solidLeaves: true` no EntityCulling.

---

## 🔧 Instalação

1. Baixe **`Helios GT v1.4.zip`** (requer **Iris Shaders** + OpenGL **3.30+**, Minecraft **1.21.4 – 26.4.1+**).
2. Coloque o arquivo `.zip` dentro da pasta `.minecraft/shaderpacks/` (sem extrair).
3. No jogo, acesse **Opções → Gráficos → Pacotes de Shaders**, escolha **`Helios GT v1.4.zip`** e clique em **Aplicar**.

---

## 📜 Licença

Criado por **rimixyz** e distribuído sob a **[Licença MIT](LICENSE)** — livre para usar, modificar, compartilhar e incluir em modpacks (incluindo Modrinth e CurseForge), mantendo os créditos.
