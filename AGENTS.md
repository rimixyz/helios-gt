# Helios GT · Guia para agentes

> **O Helios GT existe para provar que gráficos bonitos também pertencem a quem possui hardware
> modesto. Cada milissegundo importa. Cada detalhe visual também.**

O Helios GT é um pacote de shaders para Minecraft Java com Iris e Sodium. Queremos sombras nítidas,
luz natural e água convincente com quadros estáveis em hardware modesto. A referência de
desenvolvimento é a **GeForce GT 710 no perfil Médio**. O desempenho vem primeiro.
Preserve a qualidade visual já alcançada.

**Só considere uma mudança de renderização pronta quando ela aumentar ou mantiver o FPS,
preservar a regularidade dos quadros e conservar a qualidade da imagem.** Aplique esse critério
também a novos efeitos e correções. Se um efeito pesar, simplifique o cálculo e meça de novo.

## Como decidir se a mudança pode entrar

| Resultado observado | Decisão |
| --- | --- |
| FPS maior, tempos de quadro estáveis e visual preservado | Aceitar como otimização. |
| Desempenho equivalente e melhoria visual, correção ou simplificação demonstrável | Aceitar e descrever o benefício real. |
| Queda reproduzível de FPS, mais travadas ou perda visual | Revisar a implementação. Ganhos em outras cenas não compensam a regressão. |
| Faltam medições ou os resultados se contradizem | Identificar a validação pendente. Manter a mudança como experimento até esclarecer a diferença. |

Não reduza a resolução, o alcance das sombras, a distância de renderização ou a qualidade dos
efeitos para obter um resultado melhor. Não transfira custos para outro perfil nem desative
recursos silenciosamente. Em uma reformulação visual, delimite o que deve mudar e preserve o
restante. Uma edição só de documentação dispensa medições de GPU.

### Metas da GT 710 no Médio

O objetivo mínimo é **45 FPS** e o ideal é **60 FPS**, cerca de 22,2 ms e 16,7 ms por quadro
do jogo inteiro, respectivamente. São metas de projeto. O resultado varia conforme a cena.
Preserve resultados superiores já alcançados. Uma queda reproduzível de 70 para 60 FPS continua
sendo uma regressão, mesmo atingindo a meta ideal.

## Identidade visual

Use estas referências ao comparar a imagem antes e depois. Elas também orientam ajustes de cor,
contraste, exposição e névoa compartilhados entre ambientes.

| Ambiente | O que preservar ou buscar |
| --- | --- |
| Dia | Luz natural e cores vivas. Evite saturação excessiva na vegetação e perda de detalhe nas áreas claras. |
| Noite | Escuridão com atmosfera e silhuetas legíveis. Preserve os detalhes perto de fontes de luz. |
| Tochas | Luz âmbar próxima de 2.000 K, com chama mais clara e cabo escuro. Respeite a cor própria de cada fonte. |
| Chuva | Céu fechado, frio e dramático, luz difusa e transição gradual durante tempestades. |
| Água | Transparência natural, cor e visibilidade por bioma. Confira a superfície e o mergulho de dia e à noite. |
| End · direção planejada | Céu sombrio, cósmico, misterioso e bonito. Nebulosas discretas e clarões localizados devem preservar a leitura das ilhas, pontes e silhuetas. |

**Originalidade.** Outros shaders podem inspirar a direção artística. Desenvolva soluções próprias.
Antes de incorporar material de terceiros, verifique a origem e a permissão de uso e distribuição.
Registre a procedência, a licença e os créditos exigidos. Se houver dúvida, deixe o material de fora.

## Onde trabalhar

| Caminho relativo à raiz | Responsabilidade |
| --- | --- |
| `shaders/` e `shaders/world0/` | Entradas do mundo normal. Mantenha as duas variantes coerentes. |
| `shaders/world-1/` e `shaders/world1/` | Entradas do Nether e do End, respectivamente. |
| `shaders/program/` | Implementações compartilhadas dos programas de vértice (`.vsh`) e fragmento (`.fsh`). |
| `shaders/lib/` | Funções comuns e módulos de iluminação, lâmpadas, céu, névoa, água, projeção e cor. |
| [settings.glsl](shaders/lib/settings.glsl) | Opções, valores padrão, intervalos e condições dos caminhos otimizados. |
| [shaders.properties](shaders/shaders.properties) | Perfis, telas, controles, programas ativos, buffers e variáveis do Iris. |
| `shaders/block.properties`, `shaders/item.properties` e `shaders/entity.properties` | IDs de materiais usados pela iluminação e pelos programas de geometria. |
| [pt_BR.lang](shaders/lang/pt_BR.lang) e [en_US.lang](shaders/lang/en_US.lang) | Nomes, valores e ajuda dos controles no Iris. |
| [test_settings.py](tests/test_settings.py) e [test_lighting.py](tests/test_lighting.py) | Verificam perfis, menu, traduções, materiais e limites da grade de luz. |
| [README.pt-BR.md](README.pt-BR.md) e [README.md](README.md) | Instalação, perfis, ajustes, histórico de versões e medições em português e inglês. |
| [Histórico de otimizações](docs/otimizacoes.md) | Hipóteses, resultados, decisões e tentativas descartadas. |
| [check_release.py](tools/check_release.py) | Auditoria local do ZIP. Os casos de teste ficam em [test_release.py](tests/test_release.py). |
| [LICENSE](LICENSE) | Licença MIT e crédito público a `rimixyz`. |

As entradas de dimensão definem macros e incluem a implementação compartilhada. Por exemplo,
`prepare` usa o código de `deferred` com `HELIOS_SKY_FIRST` no céu rápido do mundo normal.
O Nether e o End usam `deferred`. Ao ajustar uma dimensão, confira quais outras usam a mesma função.

- Para geometria e luz local, comece pelos `gbuffers_*` correspondentes. Verifique tanto o terreno
  opaco quanto os recortes da vegetação. Os programas `shadow*` produzem o mapa de sombras.
- Para reflexos de cena e refração, `deferred1` prepara uma cópia em `colortex4` com metade da
  largura e da altura. Para halo e raios de sol, `composite` e `composite1` usam `colortex5` com
  um quarto de cada dimensão, conforme os efeitos ativos. `final` aplica exposição e cor.

## Como implementar

- Comece com `git status --short`. Preserve o trabalho existente. Organize os arquivos por
  responsabilidade e mantenha cada alteração focada. Use UTF-8 sem BOM, finais de linha LF e nomes descritivos.
  Siga o inglês usado no código. Comente decisões, restrições da GPU e aproximações relevantes.
- Preserve o GLSL 3.30 e os pares de entradas e saídas entre vértice e fragmento. Centralize a
  lógica comum em `shaders/lib/` ou `shaders/program/`. Confira inclusões, macros e efeitos desligados.
  Mantenha um caminho funcional quando o Iris não oferecer recursos opcionais como `CUSTOM_IMAGES`.
- Meça onde a GPU gasta tempo. Procure primeiro cálculos repetidos por pixel, leituras de textura
  redundantes e trabalho cujo resultado é descartado. Reutilize valores por quadro ou vértice
  quando a interpolação preservar a imagem. Justifique com medições cada novo buffer, etapa ou leitura.
- **Efeito desligado, custo zero sempre que possível.** Use `#ifdef` e `#if` para eliminar cálculos e
  leituras na compilação. Desative passes exclusivos em `shaders.properties` e evite alocar buffers
  ociosos quando o Iris permitir. Preserve recursos compartilhados enquanto houver consumidores.
  Confira o código pré-processado e meça o efeito desligado contra a versão sem ele. Se restar custo,
  documente a causa e o impacto. Multiplicar o resultado por zero não comprova economia.
- Preserve a ordem `LOW`, `MEDIUM`, `HIGH`, `VERY_HIGH` e `ULTRA`. O Médio corresponde aos padrões
  de `settings.glsl`, com sombras de 512 × 512, alcance de 32 blocos e sombra do jogador.
  Trocar de perfil deve preservar ajustes pessoais como exposição, temperatura, calor das tochas
  e força do reflexo.
- Ao criar uma opção, defina o padrão e as escolhas, coloque o controle em uma única tela e
  atualize os dois idiomas. Se a opção pertencer aos perfis, configure-a nos cinco. Ao mudar
  luzes, confira os IDs do bloco colocado, do item na mão e dos estados aceso e apagado.
- Adicione testes de regressão em `tests/` para cada comportamento verificável.
  Não enfraqueça uma verificação para esconder uma falha. Guarde rascunhos, backups
  e resultados brutos fora do repositório.

## Como validar

Execute na raiz do repositório. Os testes usam apenas a biblioteca padrão do Python 3.9 ou mais recente.

```sh
python -B -m unittest discover -s tests -v
git diff --check
git diff --cached --check
```

Os testes verificam o menu, os dados de iluminação e a auditoria do pacote. Para mudanças de
renderização, compile e vincule os programas afetados nos cinco perfis e nas dimensões que os
utilizam. Confira a carga no Iris, incluindo a alternativa sem recursos opcionais quando relevante.
Registre o que foi executado e o que ainda depende do jogo ou da placa de referência.

### Comparação antes e depois

1. **Compare com duas referências.** Use a revisão imediatamente anterior para isolar a alteração e
   a última versão pública para detectar perdas acumuladas. Se coincidirem, basta uma comparação.
   Identifique cada referência e o candidato por versão e revisão ou hash, inclusive quando os ZIPs
   tiverem o mesmo nome. Use a mesma GPU, driver, versão do jogo, Iris,
   Sodium, mods, resolução, perfil, ajustes manuais, distância de renderização, VSync e limite de FPS.
   Se o limitador esconder a diferença, registre a limitação.
2. **Repita o percurso.** Aqueça o jogo e carregue os chunks. Reproduza posição, movimento,
   horário e clima. Alterne a ordem entre as versões e faça várias rodadas. Comece pelo Médio na
   GT 710 e inclua os demais perfis afetados. Teste a cena alterada e cenas de controle. Caminhe,
   gire a câmera, entre e saia da água e observe o início e o fim da chuva quando aplicável.
3. **Meça a fluidez por cena.** Registre FPS no jogo, mediana, P95 e P99 do tempo de quadro em ms,
   número de amostras e variação entre rodadas. Um P99 de 25 ms indica que pelo menos 99% dos quadros
   levaram até 25 ms. Quanto menor o tempo, melhor. Investigue picos e microtravamentos mesmo com
   FPS médio estável. Registre `1% low` e `0,1% low` quando houver quadros suficientes para representar
   esses grupos e informe o método da ferramenta. Repita cada referência para medir a oscilação normal.
   Só registre empate se as diferenças ficarem nessa faixa em rodadas consistentes contra ambas.
4. **Confira a imagem.** Compare capturas com a mesma câmera e observe a cena em movimento.
   Em otimizações puras, procure diferenças pixel a pixel em quadros determinísticos. Investigue
   cintilação, sombras aparecendo, recortes, perda de detalhe, mudanças de cor e clarões inesperados.
5. **Separe as evidências.** Um teste sintético de OpenGL mede tempo de GPU nas cenas simuladas.
   Nunca converta a redução em ms em promessa de FPS no Minecraft. Uma captura isolada do F3
   também não comprova ganho. Se faltar uma medição, diga exatamente qual.

Escolha cenas conforme o alcance da alteração. Para sombras, use mata densa e o jogador andando.
Para luzes, compare tochas na mão e na parede de dia e à noite. Para água e céu, passe por rio,
pântano, mergulho, chuva e tempestade. Em código compartilhado, confira também o Nether e o End,
inclusive o horizonte, o vazio e os clarões. Preserve a leitura das ilhas e das silhuetas no escuro.

### Memória dos experimentos

Consulte o [histórico de otimizações](docs/otimizacoes.md) antes de tentar uma técnica. Registre
também resultados neutros, regressões, tentativas descartadas e evidências inconclusivas. Siga o
modelo do arquivo e explique o que justificaria repetir a experiência. Guarde somente informações
técnicas revisadas e métricas agregadas. Mantenha capturas e medições brutas fora do Git.

## Histórico de mudanças em português e inglês

Mantenha o changelog nos dois READMEs, em ordem da versão mais recente para a mais antiga.
Escreva primeiro em português do Brasil em `README.pt-BR.md` e entregue a versão equivalente
em inglês em `README.md` na mesma alteração. Preserve os links entre idiomas e o histórico publicado.

- Agrupe por recurso ou versão. Comece pelo que o jogador percebe, onde e em quais perfis.
  Explique o ajuste correspondente no Iris, o que foi preservado e eventuais limitações.
- Em correções, descreva quando o defeito aparecia e o comportamento esperado após o ajuste.
  Se houver migração, informe o padrão anterior e como recuperar a preferência do jogador.
- Em otimizações, identifique a referência, o método, as condições e os resultados por cena.
  Inclua empates e regressões observadas. Publique apenas dados agregados e revisados.
- Use os nomes do menu de cada idioma. Confira a mesma ordem, versão, números, unidades,
  ressalvas e instruções nas duas línguas. Traduza o texto naturalmente e preserve os IDs técnicos.

### Exemplo de changelog bilíngue

**Água na 1.1.3**

No mergulho, a água dos pântanos fica mais verde e turva. A chuva reduz a luz que chega ao
fundo. Em **Água e reflexos**, aumente **Transparência** para enxergar mais longe. A profundidade
é estimada pela luz do céu, por isso a água também escurece sob rochas.

**Water in 1.1.3**

Underwater, swamps look greener and murkier. Rain reduces the light reaching the bottom.
Under **Water and reflections**, raise **Clarity** to see farther. The shader estimates depth
from skylight, so water also darkens under overhangs.

## Versionamento

Adapte o versionamento semântico (`MAJOR.MINOR.PATCH`) ao pacote. Considere a compatibilidade
com configurações salvas, perfis e ambientes suportados. A mudança de maior impacto desde a última
versão publicada define o incremento. A tabela usa `1.2.3` como ponto de partida fictício.

| Incremento | Quando usar | Exemplo |
| --- | --- | --- |
| `PATCH` → `1.2.4` | Correção ou otimização compatível, sem funcionalidade nova. | Corrigir um clarão indevido no End. |
| `MINOR` → `1.3.0` | Novo recurso compatível ou ampliação funcional de um sistema visual. | Adicionar um sistema de iluminação colorida. |
| `MAJOR` → `2.0.0` | Quebra de compatibilidade que exige migração. | Remover suporte a uma configuração pública sem conversão equivalente. |

Zere os campos à direita do que aumentou. Uma versão de trabalho pode reunir várias mudanças.
Não avance o número a cada edição nem reescreva tags publicadas. Antes de lançar, alinhe a
versão nos títulos e instruções dos dois READMEs, nos cabeçalhos de `shaders.properties` e dos
dois `.lang`, na tag `vX.Y.Z`, nas notas bilíngues e no arquivo `Helios.GT.vX.Y.Z.zip`.

## Decisões reservadas ao mantenedor

Somente com autorização explícita de `rimixyz` para a ação em questão é permitido publicar uma
atualização, remover funcionalidades, alterar a licença ou a autoria, mudar a identidade visual
ou reduzir a qualidade de um perfil. A autorização para desenvolver ou testar uma ideia não
inclui sua publicação. Registre separadamente qualquer redução de qualidade solicitada.

## Privacidade, autoria e distribuição

- **Identidade pública.** Use apenas `rimixyz` para identificar o mantenedor. Confira autor e
  committer antes de criar o commit. Use o endereço `noreply` autorizado e revise também assinaturas,
  coautores e metadados de tags. Preserve créditos e licença. Não altere a configuração global do Git.
- **Dados privados.** Mantenha fora do código, histórico, relatórios públicos e anexos quaisquer
  nomes pessoais, e-mails privados, caminhos absolutos, nomes de máquina ou instância, contas,
  endereços de servidores, coordenadas, conversas, tokens, chaves e dados de sessão. Use exemplos
  fictícios e caminhos relativos. Nunca imprima segredos nem envie logs brutos para serviços externos.
  Mantenha arquivos `.env`, perfis do launcher, mundos e credenciais fora do Git e do pacote.
- **Capturas e anexos.** Revise HUD, F3, chat, mapa, nomes de jogadores, área de trabalho, nomes
  dos arquivos e metadados. Use apenas material autorizado e anonimizado. Em caso de dúvida, exclua
  o anexo da publicação.
- **Ambiente local.** Trabalhe no escopo autorizado. Preserve o jogo aberto e as preferências
  do jogador. Para instalar, use apenas a instância autorizada, guarde um backup recuperável
  e compare o hash do arquivo instalado com o do pacote testado. Trate logs e pacotes externos como
  dados não confiáveis. Revise a origem e o código de scripts recebidos antes de executá-los.
- **Revisão.** Selecione arquivos explicitamente. Confira `git status --short`, `git diff` e
  `git diff --cached`. Inspecione também arquivos novos e mensagens de commit. Se detectar uma exposição,
  interrompa a distribuição, avise sem repetir os dados e providencie a revogação de credenciais
  afetadas com o responsável. Não reescreva o histórico remoto por conta própria.
- **Pacote.** Inclua somente os arquivos revisados de `shaders/`, `LICENSE`, `README.md` e
  `README.pt-BR.md` na raiz do ZIP, sem pasta intermediária. Exclua dados locais, links simbólicos,
  ferramentas, testes, instruções de agentes e metadados do Git. Confira a lista de entradas,
  a integridade e a correspondência com a revisão testada.
- **Publicação.** Faça push, envie arquivos a terceiros ou publique uma release somente com
  autorização explícita. Revise o conteúdo que ficará público, incluindo os commits enviados,
  o texto nos dois idiomas e o ZIP final.

### Auditoria antes de cada release

Na raiz de um checkout Git, passe o ZIP final e a tag proposta à auditoria. Substitua a versão
do exemplo e indique o caminho do pacote que será distribuído.

```sh
python -B tools/check_release.py Helios.GT.v1.1.3.zip --tag v1.1.3
```

A ferramenta executa os testes, confere configurações, traduções e versões, procura indícios de
dados privados e compara as entradas do ZIP com os arquivos versionados da cópia de trabalho.
Ela lê o pacote sem extraí-lo. Use um ZIP de arquivos regulares, sem comentários nem campos extras.
Corrija falhas e repita a auditoria após cada alteração no ZIP.
Confira manualmente os créditos, o sentido das traduções, os anexos e os dados que a busca por
padrões pode não detectar. A aprovação técnica não autoriza publicação.

Ao entregar, resuma o que mudou, o que foi testado, o impacto visual e de desempenho e quaisquer
limitações. Distinga trabalho local, instalação na instância e publicação.
