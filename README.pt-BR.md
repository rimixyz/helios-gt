# ☀️ Helios GT

> **Visual realista e cinematográfico no Minecraft, construído do zero para voar em placas de entrada — desenvolvido e testado em uma GeForce GT 710 de 1 GB.**

*Read in [English](README.md).*

---

## ✨ Por que Helios GT?

O nome **Helios GT** tem triplo sentido:
- **Helios** — o deus grego do Sol, inspirando luz solar vibrante, sombras reais, godrays e pores do sol cinematográficos.
- **Hélio (He)** — um dos elementos mais leves do universo (batizado a partir de *Helios* por ter sido descoberto primeiro na luz do Sol), refletindo o foco obsessivo em leveza.
- **GT** — afinado diretamente em uma **NVIDIA GeForce GT 710 (1 GB DDR3)**, provando que não é preciso uma RTX para jogar com iluminação realista, água reflexiva e cores fílmicas.

**Código GLSL 3.30 100% autoral**, escrito do zero para **Iris + Sodium**, consumindo apenas ~10,5 MB de VRAM em render targets e validado com **0 erros e 0 avisos** em todas as 450 combinações de perfis e dimensões.

---

## 🌟 Principais Recursos

- **Sombras em Tempo Real com Distorção Radial:** Distorção não-linear concentra alta nitidez perto do jogador em um shadow map `512×512` Z-only (sem `shadowcolor`), com opções de 1-tap Hardware 2×2 PCF, 2-tap e 4-tap IGN.
- **Tonemapping AgX Fílmico & Bloom em Cache L2:** Curva **AgX Punchy** (além de **AgX Natural** e **ACES**) combinada com bloom HDR em 1/4 de resolução (`0.25×0.25`, `236 KB`) otimizado para caber no cache L2 de GPUs de entrada.
- **Céu Físico & Nuvens 2D Volumosas:** Espalhamento Rayleigh/Mie, disco solar HDR, lua com crateras procedurais, estrelas cintilantes, nuvens 2D iluminadas com bordas suaves e fusão no horizonte (além de suporte a nuvens vanilla e Skyboxify).
- **Raios de Sol (Godrays) com Early-Out:** Feixes dourados atravessando copas e montanhas — desligados automaticamente em cavernas (`eyeBrightnessSmooth`) e quando o sol está atrás da câmera.
- **Água Realista:** Ondas animadas com LOD de distância, absorção de cor por profundidade (Beer-Lambert), cáusticas projetadas no fundo sem esticar em paredes, brilho especular GGX, reflexos Screen-Space (SSR) em meia resolução, refração opcional e Janela de Snell debaixo d'água.
- **Noites e Cavernas Atmosféricas:** Meia-noite estrelada de verdade com **efeito Purkinje** sutil (luar frio natural longe de fogueiras), **gradiente térmico de fogo** em tochas/lanternas/lava (núcleo creme-dourado virando âmbar quente), luz dinâmica na mão 100% na GPU e minérios brilhantes.
- **Suporte Completo:** Overworld, **Nether**, **The End** (incluindo *End Flash*), chuva com chão molhado reflexivo, SSS em folhagem + vento opcional, compatibilidade com Cegueira/Escuridão e **44 opções traduzidas** em **Português (BR)** e **Inglês (US)**.

---

## ⚙️ Perfis Prontos

| Perfil | Ideal Para | Destaques |
|---|---|---|
| **Ultra Leve** (`ULTRA_LEVE`) | Intel HD / UHD, notebooks antigos, 60+ FPS | Sem sombras/godrays; mantém AgX, bloom L2, água com SSR, céu e nuvens |
| **Otimizado GT 710** (`GT710_OTIMIZADO`, *Padrão*) | GT 710 / 730 / 1030, Vega/Radeon/Iris integradas | Sombras reais `512px` 48m (1-tap HW PCF), godrays, SSR, cáusticas, SSS, chão molhado, AgX Punchy |
| **Cinema** (`CINEMA`) | GPUs GTX / RTX / RX e capturas | Sombras `1024px` 96m (4-tap PCF), sombra de grama/entidades, godrays 10 amostras, SSR 12 passos, refração e vento |

---

## 📊 Benchmarks Reais (GeForce GT 710 1 GB DDR3)

Medidos dentro do jogo em hardware real de entrada:
- **GPU de Referência:** **NVIDIA GeForce GT 710 (1 GB DDR3, 14 GB/s)** · CPU 4 núcleos · resolução classe 720p
- **Ambiente:** Minecraft Java **26.4.1** · Fabric · **Sodium 0.9.4** · **Iris 1.12.5** · Distância de Renderização **8** · Singleplayer · Perfil **`GT710_OTIMIZADO`** (com sombras reais ligadas)

| Cena | FPS Mediano (`p50`) | Observações |
|---|---:|---|
| Cavernas (com tocha e minérios brilhantes) | **60 FPS** | Zero vazamento de godrays de dia |
| Montanhas à noite e céu estrelado | **40–44 FPS** | Sombras da lua + bloom de lava |
| Rios e desfiladeiros com água SSR | **34–36 FPS** | Reflexos SSR + cáusticas + ondas |
| Selva densa (olhando pro sol + godrays) | **33–35 FPS** | Com `cutoutLeaves: false` no Sodium |

> **Dica:** Em servidores multiplayer e em **Tela Cheia (`F11`)**, o desempenho costuma subir mais **+3 a +8 FPS** com frame times ainda mais lisos.

---

## ⚡ Configurações Recomendadas no Minecraft / Sodium

1. **Folhas Recortadas → Não / Rápidas** (`cutoutLeaves: false`): Restaura o **Early-Z** da GPU nas árvores — quase **dobra o FPS em selvas e florestas** sem mexer no resto do visual.
2. **Distância de Simulação → `5` ou `6`** (Singleplayer): Evita sobrecarga no servidor integrado em CPUs de 4 núcleos.
3. **Desligue o LambDynamicLights** (se instalado): O Helios GT já faz luz dinâmica na mão 100% na GPU sem reconstruir chunks.
4. **EntityCulling → `solidLeaves: true`** e **Tela Cheia (`F11`)** para economizar ~90 MB de VRAM do DWM em placas de 1 GB.

---

## 🔧 Instalação

1. Baixe **`Helios GT v1.0.zip`** (requer **Iris Shaders** + OpenGL **3.30+**, Minecraft **1.21.4 – 26.4.1+**).
2. Coloque o arquivo `.zip` dentro da pasta `.minecraft/shaderpacks/` (sem extrair).
3. No jogo, acesse **Opções → Gráficos → Pacotes de Shaders**, escolha **`Helios GT v1.0.zip`** e clique em **Aplicar**.

---

## 📜 Licença

Criado por **rimixyz** e distribuído sob a **[Licença MIT](LICENSE)** — livre para usar, modificar, compartilhar e incluir em modpacks (incluindo Modrinth e CurseForge), mantendo os créditos.
