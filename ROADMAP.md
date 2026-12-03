# Roadmap STWAY — hábito de ler e estudar a Bíblia

**Atualizado:** 3 dez/2026 · loja Android **1.0.50 (build 51)** · próxima build **1.0.51** (pronta no código, sem commit) · iOS fora da loja (congelado até a troca de conta) · banco **V3** em 152 trilhas + 66 trilhas capítulo a capítulo · palco JFAAL.

**Norte:** missões diárias em português para **criar hábito de ler e estudar a Bíblia** — sessões curtas + estudo offline quando o versículo pede.
Não somos YouVersion (ler), nem Hallow (orar), nem Ascend/Bible Way (jogo com pet/heróis sem estudo), nem Bibliando (missão sem os 6 gestos), nem Bíblia Fácil (oração+quiz), nem trivia vazia.
**Sensação:** Duolingo no loop · **ler e estudar a Palavra** (não formação teológica — hábito + estudo no texto).
**Frase competitiva:** *“Enquanto outros te fazem jogar a Bíblia, o STWAY te põe em missão nela.”*
**Frase do tester:** *“app de missões pra criar hábito de ler a Bíblia.”*

**Posicionamento vs mercado:** [`docs/PITCH_NOS_VS_ELES.md`](docs/PITCH_NOS_VS_ELES.md) · [`docs/PRODUTO.md`](docs/PRODUTO.md) · canvas `stway-concorrencia-direta-indireta`

### Estado (3 dez) — o que o app *é* vs o que ainda falta

| Camada | Situação |
|--------|----------|
| **Shell** | Pronto — cena com 6 atos (Travessia 8), 6 gestos, guia do Anan, avanço automático no acerto, modos Observação / Compreensão / Interpretação |
| **Conteúdo** | Banco **V3** publicado em 152 trilhas (revisão editorial de 138 trilhas em 27/11) + 66 trilhas capítulo a capítulo. EN/ES das perguntas na V3 só em 17 trilhas; o resto mostra texto V2, e as capítulo a capítulo não têm tradução |
| **Bíblia** | JFAAL (palco e leitura pt), TB 1917, BSB (en), BES (es); léxico, hebraico/grego e referências com crédito. Risco aberto: licença da JFAAL (texto parece a ARA) |
| **Hábito / social** | Sequência, baú, Fornalha diária (quiz do servidor, Esh), Companhia, Caravana com pódio do mês por cena e modo, Desafio (Cenas e Fornalha, Revanche), Grupos grátis até ~10/02/2027, widget, postais e retrospectiva do ano (28/12–31/01) |
| **Medalhas** | v3.2 — faísca + cofres, sazonal Advento, medalha rara da Fornalha |
| **IAP** | Android: Peregrino+ mensal R$ 9,90 / anual R$ 89,90, Pioneiro vitalício R$ 149,90 (200 vagas, alerta por e-mail a partir de 180), Casal/Família, bolsa pastoral. iOS sem chave. Plano: [`MONETIZATION.md`](MONETIZATION.md) |
| **Convite** | Passe de trilha, link pessoal `stway.com.br/i/CODIGO` com Install Referrer no Android (1.0.51), indicação dá 1 mês de Plus |
| **Moderação** | Painel com aviso, troca de nome, suspensão e inativação; na 1.0.51 o app mostra avisos e respeita a troca de nome |
| **Operação** | Alertas por e-mail (webhook, Fornalha, Pioneiro, erro de function); minBuild 51 obriga a 1.0.49 a atualizar |
| **`lifeChallenge`** | Player pronto, sem conteúdo |

### Próximos passos (dez/2026)

1. Commit + build **1.0.51** (Desafio Fornalha, retrospectiva que fecha 15 dias depois de aberta, avisos de moderação, link pessoal, Install Referrer) e teste de instalação real no Android
2. Conferir o fechamento do pódio de dezembro da Caravana (2/jan, 00:05)
3. Conteúdo: EN/ES das perguntas V3 nas trilhas restantes e das Travessias; títulos sem acento
4. Decisões: licença da JFAAL; gabarito da Fornalha (checar no servidor antes de prêmio real); fim dos grupos grátis (manter o grupo de quem já é dono, avisar lista de espera, plano Líder/Igreja); preço do Família e checkout web
5. Textos do servidor (notificações, liga) no idioma de cada pessoa
6. iOS (congelado): troca de conta, chave APNs, chave RevenueCat, reenvio

## Critério de pronto para crescer

- [ ] Retenção D7 ok no loop de missão
- [ ] **1 caminho Criação → NT terminável** — estrutura e qualidade mínima prontas (ver abaixo); falta **prova com tester**
- [ ] Usuário explica o app numa frase alinhada ao norte (*"app de missões pra criar hábito de ler a Bíblia"*)

**Caminho canônico (unlock):**
`genesis-1-11` → `genesis-12-50` → `exodo` → `evangelhos` → `atos` → `cartas-paulo` → `apocalipse`

| Elo | Estado |
|-----|--------|
| **Gênesis 1–11 / 12–50** | V3 publicado (Gênesis 1–11 foi o piloto da V3) |
| **Êxodo / Sermão** | V3 publicado, palco JFAAL |
| **Catálogo completo** | V3 em 152 trilhas + 66 capítulo a capítulo (Firestore `content_trails`) |
| Atos | **10 missões** (2 módulos) + studies + banco 3 níveis |
| Cartas de Paulo (entrada) | panorama 3 passos + studies enriquecidos |
| Apocalipse | **8 missões** (2 módulos) + studies + banco 3 níveis |

Regra: nenhuma feature nova sem responder *"aumenta conclusão de missão ou retorno em 7 dias?"*

Histórico de releases: [`CHANGELOG.md`](CHANGELOG.md).

---

## Feito (base)

- [x] Congelar frase-mãe / filtro de features (este doc)
- [x] **Publicar conteúdo no Firebase** — seed V2 **8.370** atos (**24 ago**, `catalog.version` `1787584947461`)
- [x] Instrumentar loop: abertura → missão iniciada → concluída → D1/D7 (+ analytics de pergunta)
- [x] Currículo amplo no catálogo (AT panorâmico + Evangelhos + Epístolas + Atos/Apocalipse densos)
- [x] **Gênesis 12–50** jogável (Abraão → José) — **V2 editorial** (146 perguntas, ago/2026)
- [x] **Atos** arco jogável (Jerusalém → confins) · **Apocalipse** arco jogável (cartas/trono → nova criação)
- [x] Unlock narrativo Êxodo ← Gênesis 12–50; Apocalipse ← Cartas de Paulo
- [x] Strong / estudo no caminho da missão (referência do ato → estudo; não só aba Bíblia)
- [x] Onboarding → Gênesis 1–11 (deep-link pós-login)
- [x] Home: um trabalho dominante = próxima missão (+ card da Palavra)
- [x] Identidade visual + loop missão (estudo → quiz → reflexão opcional)
- [x] Social base: Companhia · Caravana · Grupos · Desafio (+ convite deep link `stway://companhia`)
- [x] **Simplificação UX 28 set** — Companhia primeiro; Desafio fora do ranking; Travessia = boss; jarros sob Histórico; gelo/lâmpadas teach 1× ([`docs/PLANO_SIMPLIFICACAO.md`](docs/PLANO_SIMPLIFICACAO.md) Fases 0–4)
- [x] Calendário litúrgico (quests sazonais)
- [x] Feedback pedagógico no erro + modo boss real
- [x] Sync por conta endurecido (sem misturar progresso entre usuários)
- [x] **Relato de pergunta** (feedback da lição → `content_question_reports` → admin Relatos)
- [x] Análise competitiva profunda (ago/2026) + recorte **20 set noite** (Bibliando, Bible Way PT, Bíblia Fácil, YouVersion slot, Hallow games)
- [x] Widget iOS/Android (App Group `group.ZS7LYV9Y7U.stway`)
- [x] Push de aceno na companhia (FCM + Cloud Function)
- [x] Remote Config no boot (liga / baú / bônus de convite)
- [x] TTS na aba Bíblia **e** áudio da missão (passagem + insight)
- [x] Medalhas v3.2 — cofres, sazonal Advento, proximidade no Hoje/mapa
- [x] Peregrino+ no app (paywall, revisão, constância, reforço, selo, apoio) — chave Android desde a 1.0.39; iOS sem chave

### Piloto Sermão do Monte — estrutura

- [x] **6 cenas / 31 missões** (25 passos + 6 bosses) cobrindo Mateus 5–7 — não o mapa antigo de 12 cenas
- [x] Banco 3 níveis (Observação / Compreensão / Interpretação · ids semente/caminhada/profundezas) nos passos
- [x] `MissionStudy` em **sm-01…sm-25** (25/25 passos de conteúdo; bosses = revisão)

Mapa real (fonte: `trails.json` / Firebase):

| Cena | Foco | Passos |
|------|------|--------|
| 1 | As Bem-aventuranças | sm-01…05 + boss |
| 2 | O Caráter do Reino | sm-06…09 + boss |
| 3 | Identidade e Missão | sm-10…13 + boss |
| 4 | Relações do Reino | sm-14…17 + boss |
| 5 | Vida diante do Pai | sm-18…21 + boss |
| 6 | Decisões do discípulo | sm-22…25 + boss final |

---

## Agora — provar o loop (1–4 semanas)

Foco: **usuários reais no arco Criação e no Sermão**. Banco **V3 na nuvem** — falta prova D7 com dado.

- [x] **Motor V2:** validador pedagógico + pipeline (`npm run pipeline:v2`) — purge clones, Gênesis 1–11 + 12–50 reescritos
- [x] Sessão **6 atos** (8 boss) — pools do banco batem com o app
- [x] **Seed V2** completo no Firebase (**24 ago** — 8.370 atos · cache app por trilha)
- [x] **Catálogo expandido:** 6 perguntas/missão×modo (lição) · 8 (boss)
- [x] **Catálogo:** default fechado (loja); teste com `--dart-define=OPEN_ALL_TRAILS=true`
- [x] Protocolo D7 + eventos `retention_pulse` / `first_lesson_complete` — [`docs/D7_TESTER_PROTOCOLO.md`](docs/D7_TESTER_PROTOCOLO.md)
- [x] **Profundezas cena 1** (sm-01…05) reescritas como interpretar/conectar — não clone de Semente
- [x] Widget iOS: App Group `group.ZS7LYV9Y7U.stway` no Runner + extensão
- [x] FCM de aceno na companhia · Remote Config · TTS na Bíblia · medalhas v3.2
- [ ] Medir time-to-value: onboarding → 1ª missão concluída em &lt;2 min
- [ ] **Rodar D7:** 10–20 testers — [`docs/D7_CONVITE.md`](docs/D7_CONVITE.md) + `make d7_run` · vitrine Sermão e/ou Gênesis 1–11 V2
- [ ] Pipeline semanal no admin: ajustes via Relatos sem release (a fila existe; a rotina não)
- [ ] Strong como momento “uau” na 1ª semana do Sermão (provar com tester)
- [ ] Caminhar o arco Criação→NT com 1–2 testers (caçar buraco residual de copy/quiz)
- [ ] Não expandir plano de leitura / paridade YouVersion — plano leve na aba Bíblia já existe; não virar YouVersion

Critério de sucesso desta fase = conclusão de missão e retorno D7 **no Sermão** (e/ou Gênesis V2).

Protocolo: [`docs/D7_TESTER_PROTOCOLO.md`](docs/D7_TESTER_PROTOCOLO.md) · convite: [`docs/D7_CONVITE.md`](docs/D7_CONVITE.md) · planilha: [`docs/D7_TESTERS.csv`](docs/D7_TESTERS.csv).

---

## Depois — fosso visível (4–8 semanas)

Só avançar o que melhora D7. Roubar do mercado **melhorado**, sem virar clone.

**Ordem pós-D7 (não inverter o que ainda falta):**
1. `lifeChallenge` — viver o texto (piloto nas bem-aventuranças)

Já no app (28 set): trilhas por dor, áudio da cena, selos, Desafio sob Companhia, retrato, intro dos livros, pedido de trilha, simplificação UX Fases 0–4. Estação = Advento/Quaresma (sem 40 dias genéricos agora).

### Currículo e hábito
- [ ] Prova do caminho Criação → NT com testers (critério de pronto — conteúdo mínimo já no asset)
- [ ] Densificar Romanos / Tiago se abandono aparecer na entrada das Epístolas
- [x] Trilhas de entrada por dor (3–5 missões: ansiedade, recomeço) que desembocam no currículo canônico
- [ ] Sermão vitrine: testers terminam as 6 cenas (studies já 100% nos passos)

### Anatomia da missão (núcleo enxuto — não 9 telas)

Evitar funil tipo curso (Intro→Contexto→Estudo→Curiosidade→Conexões→Quiz→Desafio→Reflexão→XP). Sessão alvo: **3–5 min**.

Núcleo:
1. **Preparo** — passagem + 1 insight de contexto (`MissionStudy` curto)
2. **Fixação** — quiz (já existe)
3. **Conexão** — 1 verso relacionado *ou* 1 curiosidade (não os dois sempre)
4. **Prática** — desafio da vida real (abaixo)
5. **[Opcional]** — reflexão escrita (já existe)

- [x] Fechar studies do Sermão (sm-01…05) antes de inventar motor de steps
- [ ] Curiosidade / conexões = campos opcionais no conteúdo, não fases obrigatórias
- [ ] Desafio cognitivo extra (match, completar verso) só se provar retenção de memória

### Desafio da vida real (diferencial de transformação)

Tese: apps ensinam conhecimento; STWAY fecha com **obediência concreta** (Sermão do Monte *é* ética do Reino).

- [ ] Campo `lifeChallenge` / `dailyChallenge` no fim da missão (título + 1 frase acionável) — **dado:** 1 study (`sm-08`); **app:** `MissionStudy` ignora o campo
- [ ] Check-in leve: Fiz / Ainda não / Refleti — **sem punição**, sem prova/foto
- [ ] XP pequeno ou só via reflexão existente — não segundo sistema de reward paralelo
- [ ] Follow-up no dia seguinte: “Como foi o desafio de ontem?” (1 prompt)
- [ ] Pilotar nas bem-aventuranças (misericórdia, pureza, paz, ansiedade…) antes de generalizar

**Cuidado teológico:** não gamificar pecado/perdão com XP alto; convite pastoral > mecânica de clique.

### Diferenciais (roubar melhorado)
- [x] **Áudio da missão** (MVP): passagem narrada + 1 insight do preparo — commute BR; não hub de oração. (TTS da aba Bíblia **não** conta)
- [x] **Selos de personagem da trilha** (Abrão, Moisés…): 1 fato teológico + versículo âncora — heróis Bible Way sem skin shop
- [x] **Living Seed elevado**: reações à streak / risco / missão perfeita — companion Ascend com metáfora bíblica (já existe base)
- [x] **Campanha litúrgica piloto** (Advento): cofre + banner + calendário compartilhado na janela. Sem Caminhada de 40 dias fora de tempo litúrgico.
- [x] **Pulso semanal nos Grupos**: quem caminhou + baú de grupo (+15 passos, calibrável via Remote Config)
- [x] **Micro-modo cognitivo** na missão: completar verso (~20s) após o quiz
- [x] **Home/onboarding game-first**: HUD + missão pronta; estudo (Palavra) depois do loop
- [x] **Celebração placar**: combo / rank Caravana / quase promove

### Identidade
- [ ] Ícone/mascote com mais energia de jogo (iteração visual) — sem battle pass cosmético
- [x] Posicionamento nítido na superfície: *missão · lâmpadas · streak · Bíblia* (onboarding/home)

---

## Em seguida — monetizar + célula (após D7 ok)

Ver `MONETIZATION.md`. Não travar gelo, lâmpada ou Strong. (26 nov: a chave Android já está no app desde a 1.0.39; o D7 com testadores ainda não tem dado.)

- [x] **Caminhada no app** — Advento 2026. Dias 1–3 grátis; do dia 4 em diante, Peregrino+ (aberto enquanto não há loja). A cena segue na aba Trilhas.
- [x] **Peregrino+** — Caminhada (dia 4+), revisão da semana, constância, reforço, selo e apoio avulso.
- [x] Chave Android do RevenueCat (1.0.39). [ ] Chave iOS (espera a conta da Apple)
- [x] Pioneiro vitalício (R$ 149,90, 200 vagas), Casal / Família 3 / Família 4 e bolsa pastoral no código (1.0.50, 25 nov)
- [x] Webhook: mensal + Pioneiro não desliga mais o Plus (26 nov)
- [x] Proteger o vitalício da 1.0.49: `minBuild` 51 (3 dez)
- [ ] Configurar ofertas no RevenueCat (padrão, `familia`, `apoio`). Checklist em `MONETIZATION.md` › Fase 0 e `app-review-notes-iap.md` (fora do repositório)
- [ ] Sandbox ponta a ponta, incluindo mensal + Pioneiro na mesma conta
- [x] Pioneiro: alerta por e-mail a partir de 180 vagas e acima de 200 (3 dez)
- [ ] Site lendo `stats/pioneer` (hoje `PIONEER_ON_SALE` fixo)
- [ ] Site: checkout web (vazio) e meta description que diz "Assine pelo site"; campos de pastor/igreja no formulário
- [ ] Plano Igreja piloto (1–3 líderes): contrato + Pix ([`docs/ACORDO_IGREJA_PILOTO.md`](docs/ACORDO_IGREJA_PILOTO.md)) · billing Stripe/Pix na web depois
- [ ] Radar (após Igreja): **playlist da sala** (missões do catálogo na ordem da semana) → depois trilha privada MCQ, fora de `content_trails`; **não** UGC aberto
- [ ] Radar: mais *salas* de ~12 (não uma sala de 50). Encontro da célula sem cronômetro — **não** Kahoot/PvP
- [ ] Opcional: 1 minuto de oração pós-celebração (não aba Hallow)

### Motor de etapas configuráveis (só se retenção pedir)

Não começar por aqui. Schema de steps (contexto, curiosidade, match…) + admin + `LessonScreen` data-driven **depois** de Sermão polido + `lifeChallenge` validados.

- [ ] Spec de steps versionados (cliente antigo ignora tipos desconhecidos)
- [ ] Editor admin por módulo/cena (hoje o UI simples colapsa em `modules[0]`)

---

## Segurar (até D7 ok — e depois, com filtro)

### Até D7 ok
- [ ] Novas mecânicas de liga/social **além** de Desafio / pulso de Grupos (o Desafio já entrou sob Companhia — não empilhar clube/PvP)
- [ ] Paridade com YouVersion (traduções em massa, **planos infinitos**, feed) — plano de leitura leve ok; não virar produto de leitura
- [ ] Oração/meditação estilo Hallow (hub de sono/rosário) — nem o *game* que a Home do Hallow ganhou em 2026
- [ ] Polimento cinematográfico sem missão nova / sem study faltante
- [ ] **9 etapas obrigatórias por missão** (pipeline de curso, mata micro-sessão)
- [ ] Motor multi-step / “clone Duolingo” antes de Sermão 100% + prática IRL
- [ ] XP alto em atos de vida real não verificáveis
- [ ] Mais trilhas “em breve” / volume NT sem studies e sem testers no Sermão
- [ ] Paridade de copy com Bibliando / Bíblia Fácil (missão/trilha/XP) sem aprofundar gestos — o slogan já está ocupado; o fosso é a sessão

### Nunca (ou só com prova forte)
- [ ] Battle pass / den / relics / ads de energia estilo Ascend
- [ ] PvP trivia tempo real estilo Desafio Bíblico
- [ ] IA solta “explica o versículo” sem ancoragem Strong/texto
- [ ] Expandir feature surface social antes do caminho Criação→NT estar sólido
- [ ] Exigir prova pública de desafio espiritual (foto, testemunho obrigatório)

---

## Inventário de conteúdo

V3 publicado em 152 trilhas (livros, temas e entradas por dor) + 66 trilhas capítulo a capítulo. Contagem por trilha: painel admin ou `admin/v3/`. Lacunas: EN/ES V3 só em 17 trilhas; Travessias sem EN/ES; títulos sem acento.

### Ordem de execução (resumo)

1. ~~**Seed Firebase**~~ — **feito** (V2 em 24 ago; V3 em 152 trilhas em nov/2026)
2. **Prova** — D7 com usuários reais no Sermão e no caminho Criação→NT ← **estamos aqui** (app na loja Android desde a 1.0.39)
3. **Prática** — `lifeChallenge` leve + check-in + follow-up (ligar o campo que já está no study)
4. **Motor** — steps configuráveis só se D7 / conclusão pedirem

## Fosso vs mercado (lembrete · 20 set)

| Nós | Eles |
|-----|------|
| Strong + Bíblia offline na missão + intro do livro | Ascend/Bible Way: quiz + pet/heróis; Bibliando: missão sem palco TB; Bíblia Fácil: oração+quiz |
| Dificuldade pedagógica (Semente→Profundezas) · 6 gestos | Hearts/energy genéricos · MCQ |
| Desafio (mesma cena até domingo) + Companhia | YouVersion: plano com 300 amigos; Ascend: Showdown PvP |
| Reflexão + preparo + **desafio de vida real** (próximo) | Trivia, IA “explica o verso”, ou devocional raso |
| Granularidade tipo Duolingo no currículo (Sermão 31 passos) | Capítulos “resumidos” em poucas missões |
| Relatos de pergunta + pedido de trilha → admin | Conteúdo engessado em release |
| pt-BR first + liturgia | EN-first com locale (Bible Way) ou copy nativa rasa (Bibliando) |
| Célula/Grupos → Igreja | Leaderboard global vazio |

Janela: Bible Way **já** localiza (PT na lista). Bibliando **já** fala missão/trilha em PT-BR. Bíblia Fácil **já** vende “missão prática” + oração. Ser o padrão **academia bíblica pt-BR** agora — treino + compreensão + prática que sai do app. Diferenciar na sessão, não no slogan.
