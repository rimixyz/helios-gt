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
