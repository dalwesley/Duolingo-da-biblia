# Changelog

Todas as mudanças notáveis do STWAY (app Flutter + admin).

Formato inspirado em [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/).
Versionamento do app: `trilha_app/pubspec.yaml` (`1.0.x+build`).

---

## [Unreleased]

### Fixed
- Webhook RevenueCat: quem tem o mensal e compra o Pioneiro não perde mais o Plus no servidor quando o mensal vence ou é cancelado, nem o selo de Pioneiro. Antes de gravar um estado desligado ou com data de fim, consulta o entitlement da conta no RevenueCat (só mantém ou liga). Publicado em 26/11
- Admin › Funil: compras do `plus_pioneer_lifetime` contam como Pioneiro (antes só o anual antigo). Publicado em 26/11
- Conteúdo Gênesis 1–11 (publicado no Firestore em 26/11, sem versão do app): feedback de "as estrelas" na gen-02 não contradiz mais Gn 1:17–18 / Sl 136:9; "colheu" (quase sinônimo de "tomou") vira "guardou"; 29 dicas que entregavam a resposta passam a só indicar onde olhar; 13 versículos de abertura em JFAAL, incluindo a gen-06, onde "Disse a mulher" fazia a mulher falar primeiro; 10 frases-resumo dos estudos iguais às da trilha. EN/ES (`questions_en/es.json`) e `assets/data/trails.json` atualizados, entram na próxima versão

- Revisão editorial de 138 trilhas (publicada no Firestore em 27/11, sem versão do app): 741 perguntas e 246 estudos corrigidos (121 gabaritos de toque errados em 2 Samuel, 2 Reis, 1 Reis e 1 Crônicas; dicas que entregavam a resposta; opções erradas que também respondiam; ordens que não seguiam o texto ou a ordem dos livros) e 1.674 campos de entrada das cenas (versículo de abertura em JFAAL; Travessias com referência bíblica no lugar do título). Gravado pergunta a pergunta, preservando a ordem embaralhada das opções no Firestore. Gerador (`v3_plan_trail.mjs`) passa a exigir abertura JFAAL de até 2 versos; `check_hooks.mjs` confere

### Changed
- Docs de monetização conferidas contra o código (26/11): `MONETIZATION.md`, `ROADMAP.md`, `README.md`, `docs/PRODUTO.md`, `docs/TECNICA.md`, `docs/MEDALHAS_CALIBRATION.md`, `docs/PITCH_NOS_VS_ELES.md`, `trilha_app/README.md`

### Banco (admin, nada publicado no Firestore)
- Trilhas `-cap` refeitas (rodadas até 5), conferidas, embaralhadas e validadas; `questions_v3`/`studies_v3` juntados para Rute, Ester, Esdras, Neemias, Gênesis, Números, Deuteronômio, Jeremias, 1 Samuel e Levítico
- `admin/scripts/_v3_junk.mjs`: novas checagens de qualidade (dica genérica com palavra entre aspas, dica de Ordenar que lista as peças ou diz a última, dica que repete a pergunta, V/F que copia o versículo). Notas de correção para o Grok em `admin/v3/_grok`

## [1.1.4] — não publicada (build 10104, Android e iOS)

### Changed
- Card da estação na Home: com o Advento encerrado, mostra "Nova trilha especial a caminho" em vez de contar quase um ano até o Advento seguinte. Nome e contagem regressiva voltam 21 dias antes da abertura
- Campo de código (convite, passe de trilha e Plus): letras sempre em maiúsculas, digitadas ou coladas; link colado fica como veio
- Novidades da versão: folha da 1.1.4 com "Tenho um código" (só Android) e Companhia (+5 passos por dia, só com `companion_enabled` ligado). Quem não viu a da 1.1.2 recebe as novidades dela logo abaixo. As chaves da 1.1.1 saíram. Sem nada para mostrar, a folha não abre

### Admin e site
- Página Códigos: caixa de "enviado" mais clara
- Site: mensagem de Natal para a família em `/natal`

## [1.1.3] — não publicada (build 10103, Android e iOS)

### Added
- "Tenho um código" (Perfil e tela do Plus, só Android): além do passe de trilha, aceita código de Peregrino+ (`PLUS-XXXXXX`), sem cartão e sem renovação. Função `redeemPlusCode` e página Códigos no painel (criar lote, copiar mensagem, marcar enviado, ver resgates, cancelar). Servidor e painel no ar desde 25/12

### Changed
- Convite de Companhia aparece uma vez já na saída da 1ª cena (com conta), depois do lembrete; antes só com 2 dias seguidos. Quem cria o convite não vê a oferta do Plus nessa mesma saída: ela fica para a próxima. Evento `companion_prompt` (`invited`, `scenes`)

## [1.1.2] — 2026-12-23 (build 10102; Android na Play Store)

O servidor desta versão já está no ar (funções e regras publicadas entre 17 e 23/12). Depois da adoção, `minBuild` vai para 10102; daí em diante, `PUBLIC_KEY=false` em `functions/fornalha.js` e a lista de `users` só para admin (ver memória do projeto).

### Added
- Memorizar refeito ("Monte o versículo"): escada por versículo (ler com Ouvir, montar com um terço e dois terços das palavras escondidas, só iniciais, cartão de lembrar), revisão espaçada (1/3/7/14/30 dias, firme volta em 60) e tela final do Anan. Cada versículo paga ao fechar: novo 30 (firmou) ou 10 (aprendendo), revisão 15 ou 5, +50 na primeira vez que fica firme; teto de 160 passos e 16 versículos por dia. Conta no ranking e segura a sequência, mas não é dia caminhado (não conta para Companhia, Cordão, baú do grupo, Desafio nem medalhas)
- Ponte de palavras (cenas) e Ligar pares (Travessias, selos carimbados em pergaminhos), novos gestos do Conectar. Remote Config `word_bridge_enabled` (padrão ligado); desligado, volta às fichas
- Fim de mês da Caravana contado como história: procissão, calendário da meta, pódio que sobe, títulos carimbados (Constante, Guardião de {livro}), rostos, Anan em cada página e compartilhar por página
- Placares da Caravana ao vivo: Passos, Dias, Leitura, Companhia e Desafio. Leitura conta só capítulos lidos com atenção
- Folha "Trilha nova" na Home quando sai trilha com `announceAt` (sem versão do app por trilha); com várias, pergunta "Por qual você começa?"
- Bíblia: gancho para a cena no leitor e leitura mais calma por padrão
- Home: carrossel no topo e cartões por dia em "Ainda pelo caminho"
- Atlas na aba Bíblia: 784 pessoas e 411 lugares (TIPNR, CC BY 4.0) com nome no hebraico ou grego, transliteração, significado, minimapa (Natural Earth), "Por onde passou" e artigo longo nos 409 com 10+ versículos, referências tocáveis
- Leitor da Bíblia: toque num versículo abre uma folha só com Guardar/Anotar/Copiar/Compartilhar, Ouvir, Comparar, card para enviar, "Pessoas e lugares" (Atlas), "No original" (palavras com Strong) e referências ligadas
- Aba Lidos na Bíblia: mapa dos capítulos lidos com contagem e próximo marco
- Jornada em tela cheia: o lugar de agora pintado no topo; cada parada tem o capítulo onde aconteceu ("Ler {ref}"), que acende na aba Lidos

### Changed
- Passos sem meta e sem limite: toda cena nova vale 100%; a primeira cena do dia soma +10 × dias seguidos com cena nova no mês. Tarefas do dia e da semana saíram
- Cena jogada pela Caminhada, grupo ou link conta só lá, nunca na trilha de origem
- Meta da sequência passa para o próximo marco quando é alcançada
- Abas segmentadas com 44 de altura (antes 52)
- Onboarding em 3 tempos: prólogo "Haja luz" passa sozinho (sem toque) e termina no Anan se apresentando; "Continuar" no rodapé só depois da fala; a demonstração abre a 1ª cena ("Começar minha 1ª cena"); "Seu caminho" (dia 1 de 7, horário, lembrete) vem antes da oferta do Plus. Ansiedade começa pelo Sl 23
- Leitor da Bíblia sempre limpo: saíram o ajuste "Palavras do original" e os sublinhados nas palavras (o original fica na folha do versículo)
- Placares da Caravana: "N passos (dias, capítulos...) até {nome}", "Você vai na frente" e empate explicado; placar vazio chama para a ação (Companhia, Desafio, Bíblia)
- Cartão do convite: "Ninguém caminha sozinho", quantas pessoas chegaram, quanto falta para a medalha e "1 mês grátis se a pessoa assinar"
- Palco da cena: texto longo começa pelos primeiros versículos
- "Em breve" do Explorar: Atlas já chegou; a lista de espera passa a ser linha do tempo e mapas
- Novidades da versão: folha da 1.1.2 com Memorizar (até +160 passos por dia), Toda cena nova vale 100%, Ponte de palavras e Ligar pares (só com `word_bridge_enabled` ligado), Caravana (placares e fim de mês), Atlas, leitor da Bíblia mais limpo e Jornada com capítulos; quem não viu a da 1.1.1 recebe Planos de leitura e Lâmpadas logo abaixo. As chaves da 1.1.0 saíram.

### Fixed
- Sequência ao vivo, congelamento da semana e "descongelar"; nada de corrente de congelamentos
- Fornalha: passos só depois que o servidor aceita, sem se perder com envio lento; chegada da Fornalha e "Não conferido"; conferência da chave
- Desafio: aposta paga só com `verifiedAt`; nada de W.O. da Fornalha depois de cancelar
- Grupo: liderança passa adiante quando quem lidera sai; remover membro; sala trocada em outro aparelho não deixa membro fantasma
- Conta apagada ou trocada leva ao login e não mistura estado; cena guardada por conta
- Entrar por "Já tenho conta" com conta que não terminou a introdução continua na escolha da dor
- "Apagar progresso" também limpa o mês na Caravana e a cena parada
- Placares mostram o nome real; capítulo marcado rápido explica por que não conta
- Memorizar em dois aparelhos: chaves e níveis não se sobrepõem
- Plus continua ativo quando o RevenueCat cai

## [1.1.1] — 2026-12-14 (build 10101, Android e iOS)

Só app, sem deploy do servidor. Se a 1.1.0 não chegou às lojas, a 1.1.1 leva tudo dela (deploy do servidor e `backfill_brought_people.mjs` continuam valendo); depois da publicação, `minBuild` vai para 10101.

### Added
- Planos de leitura (aba Bíblia › Planos): escolha por um porquê (cartões pintados, Bíblia inteira grátis primeiro, Peregrino+ marcado), folha do porquê só com os planos dele ("3 dias grátis" nos guiados) e prévia do plano (duração, por dia, dias grátis, primeiros dias). Um plano por vez
- Hoje do plano: cartão nas cores da aba com "Ler <capítulo>", que abre o capítulo no leitor e marca o dia quando a porção inteira é lida
- Sua Bíblia: mapa dos 1.189 capítulos. "Ler junto" chama alguém com o link pessoal
- Tela do plano ativo: pintura do dia com a introdução do livro, dias que revelam a arte e ganham check, botão "Encerrar plano"
- Cena parada: ao voltar ao app, a folha do Anan lembra onde a cena parou e leva de volta (1× por abertura); card no Explorar com a cena do meio. Quem começou uma cena antes de a trilha virar Peregrino+ termina a cena
- Ajustes › Ajuda: rever a introdução, rever o guia da cena e relatar um problema
- Bíblia: cartão "Continuar" no topo da aba

### Changed
- Cena: lâmpadas numa oval no topo (uma por pergunta + as de folga; o número cai a cada erro e fica vermelho na última). Todo erro apaga uma lâmpada, inclusive tentar de novo e a volta no fim. Barra de atos fina (acerto verde, erro vermelho, atual laranja); acerto depois do erro também pinta verde
- Cena: passos da cena logo abaixo da barra do topo; o texto da cena e a dica ficam no balão do Anan; etiqueta única no topo do palco para versículo, Ouvir e Original
- Pergunta bônus paga na celebração, junto com o resto (10 × acertos de primeira; um erro, metade)
- Painel de resposta e folha de feedback refeitos
- Intros da Fornalha e do Juntos numa página só
- Lembretes: um por dia na hora da pessoa (a Fornalha vai junto); se o app não abrir, mais dois dias só com a próxima cena e um último aviso no 3º dia, depois silêncio. Saíram os lembretes de 15h, 19h, 20h30, sábado e D+1/D+2 e todo número ou contagem regressiva nos pushes; os antigos agendados são cancelados
- Voz do Anan e do Esh: nunca no lugar de Deus (intros reescritas); convites da Fornalha viram chamado ("Entra comigo na de hoje")
- Volta depois de dias fora: "Que bom te ver de volta", sem ameaça de perder a sequência
- "Fiel" vira "Constante" (selo do grupo, retrospectiva)
- Planos do grupo em cartões novos
- Abertura mais rápida em aparelho fraco: Explorar e Bíblia só montam depois que a Home pinta
- Novidades da versão: folha da 1.1.1 com Planos de leitura e Lâmpadas (+5 passos cada); quem não viu a folha da 1.1.0 recebe as dela logo abaixo. Fornalha, Desafio e Companhia só aparecem com a flag do Remote Config ligada. Título sem "!" e sem a fala de abertura do Anan; "pra" vira "para"

### Removed
- Chama de acertos seguidos no topo da cena (a da 1.1.0)

## [1.1.0] — 2026-12-10 (build 10100, Android e iOS)

Pede deploy do servidor junto (functions + rules + hosting:app): economia de passos v2, Fornalha com multiplicador, Cordão, Convite e link pessoal dependem dele. Depois da publicação: subir `minBuild` para 10100 e rodar `admin/scripts/backfill_brought_people.mjs`.

### Added
- Fornalha: Esh, a coluna de fogo, traz 3 perguntas por dia (+10 por acerto) e 6 no domingo (+20 cada), mais a pergunta de fogo, que vale 20 × o multiplicador da semana (até 7×, +140; errou, metade). Folha do dia, faixa da semana com os dias jogados, cartão para compartilhar e medalha rara "Sem cheiro de fumaça" (7 domingos seguidos a 7×)
- Desafio na Fornalha: desafia alguém da Caravana para a Fornalha de amanhã valendo os passos do dia. Ganhou, dobra; perdeu, fica com a metade e pode pedir Revanche. Um Desafio de cenas por semana mais um da Fornalha aberto por vez; cartão "sua vez" e placar entre os dois
- Companhia: Cordão (Ec 4:12) entre os dois. Cada dia juntos +5 para cada um, bônus no começo de cada mês juntos (10 × o mês, até +100), marcos de 7/30/100/365 dias (+30/+100/+300/+1.000), reatar uma vez por mês, lembrete às 20h. Passos só na Jornada, não na Caravana
- Convite: link pessoal (`stway.com.br/i/CODE`), lido também pelo Install Referrer no Android. Card "Quem você trouxe" no Perfil e medalha Convite (1, 10, 100 pessoas). +150 passos quando o convidado faz a primeira cena (Remote Config)
- Jornada: os passos da vida toda andam por 26 paradas, do Éden à Nova Jerusalém. Faixa no Perfil, folha com todas as paradas e "Nova parada da jornada" na celebração
- Cena guardada: sair no meio guarda as respostas e a cena continua de onde parou
- Original: palavras com hebraico ou grego por trás aparecem sublinhadas na leitura
- Cena com cara de jogo: chama de acertos seguidos no topo, pedras na cor do modo no mapa no lugar das bolinhas, chegada animada na próxima cena
- Onboarding pela dor; o pedido de notificação vem logo depois do compromisso
- Avisos de moderação numa folha do Anan; login desativado diz que a conta está suspensa

### Changed
- Economia de passos v2 (`functions/steps_rules.json` como fonte única, `steps_rules.g.dart` gerado): acerto de primeira +10, acerto depois do erro +5, lâmpada acesa +5, pergunta bônus 10 × acertos de primeira; Compreensão ×1,5 e Interpretação ×2. Cena perfeita: 125 a 250 passos. Meta do dia escalona (100% até a meta, 50% até o dobro, 10% depois)
- Mapa da trilha: "N de 3 leituras" por cena e folha para refazer num modo mais fundo; barra e borda na cor do modo mais fundo lido
- Panorama passa para o Peregrino+
- Retrospectiva: fecha 15 dias depois da primeira abertura (até 31/01); todos os slides grátis, só o vídeo é Peregrino+
- Caravana: top 10, você e os 10 logo abaixo. Ranking, dias no topo e acerto no Perfil não podem mais ser escondidos
- Novidades da versão: folha da 1.1.0 com Fornalha, Desafio, Cenas, Companhia, Convite, Jornada, Cena guardada e Original, cada uma com os passos que dá
- Versão 1.1.0 (10100, Android e iOS no mesmo número). Build passa a ser a versão com dois dígitos por parte (1.1.0 → 10100, 1.2.0 → 10200, 1.1.10 → 10110), sempre crescente; extensão do widget iOS com `MARKETING_VERSION` 1.1.0 (era 1.0.51 no código, nunca publicada)

### Fixed
- Trilhas `-cap` (só no banco publicado) não gravavam o modo da cena e ficavam sempre em "1 de 3"
- Celebração dizia "Refeita · 35%" numa leitura nova que pagou cheio
- Cena guardada: mantém acertos tardios, não paga de novo pergunta já respondida, 0 lâmpadas continua cena perdida; toque duplo em Continuar não pula mais a revisão
- Desafio na Fornalha: aposta usa os passos reais do dia (com a pergunta de fogo no domingo), limitada ao máximo do dia; convite nunca aceito é cancelado sem W.O.
- Grupos: quando a contagem de membros do servidor fica atrás, o app pede recontagem e tenta de novo (propósito, estudo, leitura e fechamentos não são mais recusados com 3+ pessoas)
- Fornalha: folha vira à meia-noite; leitura que falhou não conta como dia perdido

## [1.0.50] — 2026-11-25 (build 51, iOS 1051)

Primeira versão nas lojas desde a 1.0.49. Junta o corte de 24/11 (build 50, não publicado) com planos novos e uma rodada de correções e desempenho.

### Added
- Planos novos: Pioneiro vitalício (compra única, 200 vagas), Casal / Família 3 / Família 4 (convite por código e link `stway://familia/…`, `FamilyService` + `functions/family.js`) e Pastor/Missionário; preços de 25/11 no app, site e `MONETIZATION.md`

### Changed
- Novidades da versão: folha da 1.0.50 leva tudo desde a 1.0.49: itens do corte de 24/11 + planos Casal/Família e Pioneiro vitalício + app mais firme
- Versão 1.0.50 (51), iOS 1051; extensão do widget iOS com `MARKETING_VERSION` 1.0.50 (estava 1.0.49)

### Fixed
- Planos: Pioneiro sem período na loja era lido como assinatura ("Assinar", "cancele quando quiser"); agora é vitalício. Sair da família tira o Plus na hora, mesmo com o card já fechado
- Cena: missões diárias de ontem não aparecem mais como feitas depois da meia-noite com o app aberto (nem liberam o Baú); ao voltar do segundo plano o app vira dia, semana e mês na hora (missões semanais, meta do dia, gelo da sequência), sem esperar a próxima cena (`ProgressService.rolloverIfNeeded`); toque duplo na memória não conta o cartão duas vezes; toque duplo na celebração não abre duas folhas
- Bíblia: leitura em voz alta não trava em versículo vazio (BSB), "parar" vale mesmo durante a busca da voz, trocar de tradução para a leitura antiga; busca não fica girando para sempre em erro nem devolve resultado velho; falha ao abrir texto/índice/banco de estudo não fica presa até reiniciar; fechar o estudo do versículo não para a leitura do capítulo
- Grupos: trocar de grupo durante o carregamento não mistura membros; reconhecimentos voltam a ouvir depois de erro no stream; dias da Companhia, do plano do grupo e da última caminhada certos no dia de horário de verão; "faltam N dias" (propósito do grupo, Caminhada da estação, fechamento da semana) não erra mais em 1 nesse dia
- Lembretes: avançar dias por calendário (não +24h), sem disparar uma hora antes/depois na troca de horário de verão
- Lista de espera: falha ao gravar não marca como inscrito

### Performance
- Folha "chamar pessoas" do grupo só baixa a Caravana (até ~1000 leituras) quando alguém busca
- Onboarding: céu com `RepaintBoundary` e sensor de inclinação só com animação ligada; retrospectiva e confete isolados em `RepaintBoundary`; chama da sequência para de animar quando apaga
- Prática e memória não reconstroem a tela inteira a cada mudança de progresso (`context.select`)

### Corte de 24/11 (build 50, iOS 1050 — não publicado)

#### Added
- Perfil: "Como a caravana te vê" — prévia do perfil como os outros veem, com olho para mostrar/esconder cada seção na hora. Meu estudo (acerto por modo e gesto, barras das últimas 8 semanas, próximo passo) e Na Palavra (livros e trilhas concluídos) só publicam um resumo de números no doc público, e só com o olho aberto; notas, favoritos e erros nunca saem do privado (`lib/models/caravan_profile_extras.dart`)
- Bíblia em EN/ES (BSB/BES) pelo idioma do app, com escolha por idioma e folha de comparar versículos; o palco segue na JFAAL
- Aba Bíblia e planos de leitura refeitos; busca na barra do topo; `AppNavRow`/`AppNavDivider` compartilhados entre Ajustes e Perfil
- Pedido de avaliação na loja: folha neutra do Anan depois de uma cena boa (sem filtrar opinião)
- Ajustes de voz da leitura em voz alta (TTS)
- Aviso de atualização lê a versão da loja (`upgrader`); o painel fica só com minBuild/enabled/mensagem
- Retrospectiva do ano abre sozinha de 28/12 a 31/01, com card na Home (noite + dourado, três últimos postais como selos); retrospectiva rica (palco, Bíblia acesa, marcos, caminhar junto, vídeo do ano no Peregrino+)
- Livro concluído: selo com festa, data na Bíblia e selos no Perfil; Caravana com meta coletiva do mês e postal
- Advento: véspera de Natal vira "A pequena Belém" (Mq 5:2)
- Passe de trilha: quem deu é avisado quando o passe é resgatado
- Painel: Plus manual por conta e para um grupo inteiro (piloto de igreja); Suporte com dias ativos, acerto, social e novos filtros

#### Changed
- Juntos: um só padrão de palco para Companhia, Desafio, Caravana e Grupos; grupo fechado guarda os dados (`closedAt`) e pode reabrir
- Perfil redesenhado (capa, seções, calendário da chama, cofre); Juntos e Ajustes em 3 abas
- Arte das cenas recomprimida (APK arm64 109,3 → 97,4 MB)
- Conteúdo: EN/ES em V3 para Rute, Joel, João, Mateus, Salmos, Romanos, Lucas, Marcos, Hebreus, Isaías, Apocalipse e Efésios; 62 trilhas de livro na coleção Panorama

#### Fixed
- Sincronização: favoritos e erros juntam item a item (`listEdits`); itens apagados e progresso zerado não voltam da nuvem; falha ao ler o doc privado não grava listas vazias
- Privacidade: perfil público sem dado pessoal; grupos não se listam
- Advento: cena feita sem internet fica pendente e fecha depois

## [1.0.49] — 2026-11-17

### Added
- Presente do Advento: quem caminha os 26 dias (29/11 a 24/12) ganha Peregrino+ — 1 mês sozinho, 2 meses com a dupla da Companhia, 3 meses com 3+ do grupo concluindo. Dupla e grupo valem se formados até o fim do 1º dia; dia perdido pode ser feito depois, até 24/12. Card na tela do Advento, celebração quando o presente sobe e linha no texto de compartilhar
- Propósito do grupo pode seguir o Advento (aba Estação): cada dia traz a cena do dia da estação, nas datas da estação. Cena feita pelo propósito conta para o presente
- Propósito do grupo: capa com dia atual, quem já foi hoje e quando começa/termina; passos Leitura e Cena; respostas de cada pessoa (o líder vê todas, o membro vê os dias que também respondeu); aviso ao trocar a fonte (duração nova, recomeço ou troca a partir de amanhã)
- Estudar o versículo: modo Interlinear ao lado de Versículo; "Ouvir o original" (voz hebraica/grega do aparelho, ou a transliteração); "Como a TB traduz" a mesma palavra; morfologia com explicação de cada termo ao tocar
- Hoje: compartilhar a frase e o postal direto da tela, com convite a levar a Palavra a alguém
- Trilhas capítulo a capítulo usam a pintura da trilha do livro
- Novidades da versão: folha com Anan na primeira abertura depois de atualizar (uma vez por versão; quem acabou de instalar não vê). Ajustes › Sobre › Novidades reabre a folha. Itens em `lib/widgets/whats_new_sheet.dart` + `l10n/parts/whats_new.json`
- Novidades da 1.0.49 também contam o que veio desde a 1.0.45 (última nas lojas): Explorar com coleções e os 66 livros capítulo a capítulo, convite que vira 1 mês de Peregrino+ e o que saiu do Plus (revisão da semana, erros explicados, linha de crescimento)
- Propósito do grupo: o líder abre ou fecha as respostas pelo menu. Abertas (padrão): cada um vê as do grupo depois de responder. Fechadas: cada membro vê só a própria, o líder vê todas
- Convite na aba Juntos: folha com Anan até 2× por semana (2 dias entre uma e outra). Até a foto do 1º dia do Advento, fala do presente (1/2/3 meses) e o botão abre o compartilhar da estação; depois, convite que vira 1 mês de Plus e o botão abre o convite da Companhia (ou do grupo, para quem já tem dupla), os únicos que contam para o mês; sem convite possível, a folha não aparece. Cada folha para quando a pessoa compartilha (Advento: também com dupla/grupo formado; indicação: também ao compartilhar/copiar um convite de Companhia ou grupo) ou após 3 "Agora não". Testável no Laboratório (`lib/utils/juntos_invite_pace.dart`)
- Painel: lista de contas com Plus (origem, teste, renovação), aparelho, versão e filtros rápidos (ativos em 7 dias etc.); linha do tempo de cada conta na ficha; Hoje mostra a saúde do webhook RevenueCat e quem caminha o Advento (provas, dupla/grupo, meses)
- Functions: leituras do painel (`ops`, `advent`, `timeline`) pelo callable `moderateUser` (`functions/admin_insights.js`); o webhook RevenueCat carimba cada entrega em `ops/revenuecat`

### Changed
- Grupo só começa com 3 pessoas, em todo o app. Abaixo disso, a aba do grupo mostra o grupo se formando: chamar pessoas ou caminhar em Companhia; propósito, semana e presentes esperam
- Menu do grupo para todos: o líder conduz, qualquer um sai por ele
- Integrantes mostram "caminhou ontem / há N dias" em vez de "dias sem caminhar"
- Ocorrências da palavra em ordem canônica (neste livro e a primeira em cada livro)
- Postal: nova composição — pintura em cima, frase e referência embaixo, Anan só quando não fala acima
- Copy e componentes alinhados ao design language (voz, presença da Caravana, spinners, haptics, CTA, tokens); site e marketing falam cena/Stway/Caravana, com Cormorant + Nunito
- Versão 1.0.49 (49), iOS 1049
- Convite da indicação: "você ganha 1 mês de Peregrino+ grátis"

### Fixed
- Advento: cena recusada por chegar fora de ordem ao servidor; dupla formada depois do 1º dia entrava na foto; cena feita pela A Promessa não contava; cena feita sem internet era recusada e apagada (agora espera o começo chegar ao servidor)
- Advento: recuperar dias perdidos vale até 7 cenas por dia (de Brasília), configurável em `campaigns/{id}.maxPerDay`; o card avisa que cada cena vale a partir do dia dela
- Grupo: regra das 3 pessoas também no servidor (`rooms/{code}.memberCount`, mantido pelas functions); com menos de 3 o menu não oferece propósito/semana/meta e fechar a semana não sai
- Propósito que começa hoje e troca a fonte ganha id novo (o dia 1 antigo não fica marcado)
- Respostas do propósito: rules só deixam o membro ler depois de responder (e nunca quando o líder fechou); o contador "N responderam" vem do progresso
- Estudar o versículo: "este/como/para/casa" não se ligam mais a verbos; contagem do "Como a TB traduz" considera o livro; imperfeito hebraico com a explicação certa em en/es; áudio para ao fechar e não toca transliteração antiga
- Compartilhar no Hoje não abre duas folhas; `lifeChallengesDone` vai para o doc privado
- Painel: ficha de suporte fecha durante o carregamento e mostra "conta não encontrada"
- "Ouvir o original" ficava mudo no Android quando a voz hebraica/grega não estava baixada: agora exige a voz instalada e, se falhar, lê a transliteração
- Indicação só liga com chave `sk_` do RevenueCat
- Propósito trocado guardava chaves do anterior (gravação com merge fundia `plan.gen`): um propósito de Gênesis feito depois de um do Advento mostrava a pintura do Advento. Grupo agora grava com update (cada campo inteiro); o que já ficou misturado segue os dias (`RoomPlan.seasonId`)
- Menu (…) na capa do propósito maior, sobre placa escura
- Compartilhar da estação: o card rico fica pintado fora da tela (com Opacity 0 o `toImage` falhava)

### Infra
- Functions: `onAdventSceneDone` (confere a cena pelos horários do Firestore: dia liberado, mínimo de 60s por cena e entre provas, dentro do prazo) e `adventTick` (a cada 30 min: foto da dupla/grupo do dia 1 e varredura de quem concluiu). Meses entram em `referralRewards.banked` (fora do teto de 12/ano). Config em `campaigns/advento-2026`
- `firestore.rules`: `seasonWalks/{c}/scenes|proof|rewards|roster`, `campaigns/{id}`
- Painel: Usuários com aparelho e versão do app, ficha rápida (copiar uid, comandos de Plus, abrir no Console, relatos)
- Functions `onRoomMemberCreate`/`onRoomMemberDelete` mantêm `rooms/{code}.memberCount`; rodar `node admin/scripts/backfill_room_member_count.mjs --apply` depois do deploy
- Companhia grava `guestJoinedAt` (hora do servidor) ao entrar o par; a foto do Advento usa
- Deploy de functions + rules antes de 29/11 23:59 BRT (foto do dia 1)

## [1.0.47] — 2026-11-13

### Added
- Convide e ganhe 1 mês: quem entra pelo seu convite (companhia, grupo ou passe de trilha) e paga o Peregrino+ te dá 1 mês de Plus. Sem Plus, o mês entra na hora; com Plus, fica guardado e entra quando a assinatura acabar. Vale o primeiro convite, uma vez por pessoa, até 12 meses por ano; o teste grátis sozinho não conta. Aviso no app ao ganhar, linha da regra no convite, no passe de trilha e no paywall, saldo de meses guardados em Ajustes
- Site: a regra do convite em `/planos` (card do Peregrino+ e Perguntas) e nos Termos
- Grupos: Propósito do grupo — o líder define início e fim, e cada dia traz capítulo, cena e pergunta, a partir do estudo e da leitura do grupo. Corrente do grupo, respostas visíveis depois de responder (com denúncia), lembretes às 7h e 19h
- Grupos: leitura da semana, fechamento da semana com revelação (Fiéis, Mais constante, Quem mais cresceu) e selo de Fiel no perfil
- Na festa da cena, "Você encontrou N coisas no texto": o que você acertou de primeira e o que vale rever, com o versículo
- Perfil: "Meu estudo" para todos, com a linha de crescimento por semana
- Coleção Panorama no Explorar, ao lado de AT, NT e Temas; trilhas capítulo a capítulo dos 66 livros no catálogo
- Leitura da Bíblia conta para o grupo só com o capítulo lido de verdade (tempo de leitura ou áudio)

### Changed
- Revisão da semana, erros explicados, histórico de sequência e a linha de crescimento saem do Plus e ficam grátis
- Estudos da cena carregam por trilha (antes vinha tudo a cada versão do catálogo)
- No grupo, "caminhou" (qualquer cena) e "fez o estudo" (a cena do grupo) são coisas diferentes
- Cor do lugar nas barras de seção de cada aba
- Versão 1.0.47 (47), iOS 1047

### Infra
- Functions: `onCompanionJoinReferral`, `onTrailGiftReferral`, `releaseReferralMonths` (de hora em hora); `revenueCatWebhook` conta o mês de quem convidou e solta meses guardados; atribuição também em `onRoomMemberCreate`. Segredo novo `REVENUECAT_SECRET_KEY` (API REST do RevenueCat). Exclusão de conta apaga `referralRewards/{uid}`
- `firestore.rules`: `referralRewards/{uid}` (só o dono lê; só a Function grava); propósito, fechamentos, respostas e piloto dos grupos

## [1.0.46] — 2026-11-11

### Added
- Página do Advento no site (`stway.com.br/advento`): os 26 postais, de 29 de novembro a 24 de dezembro. O dia de hoje fica marcado; os que ainda não chegaram ficam velados
- Explorar monta as portas e os cards a partir do painel (linhas e cards) e guarda essa cópia no aparelho, para reabrir sem rede
- Na entrada da cena, o endereço: coleção, trilha e número da cena
- Painel: moderar uma conta (aviso, nome neutro, tirar a foto, suspender por prazo, inativar e reativar). Cada ação pede motivo e fica no histórico. A suspensão vencida reativa o login sozinha, de hora em hora
- Painel: Funil, Flags (Remote Config), Suporte da conta, e o Explorar num lugar só (trilhas, cenas, cards e linhas)

### Changed
- A aba Trilhas passa a se chamar Explorar
- "Explorar a Bíblia" vira Atlas da Bíblia (linha do tempo, lugares e personagens)
- Trilhas de entrada (Ansiedade, Conhecer a Deus, Entender a Bíblia) e A Promessa saem do código do app e vêm do catálogo, como as outras. A cena emprestada continua contando na trilha de origem
- Sugestão de trilha pede a coleção
- Widget iOS em 1.0.46 (1046)

### Infra
- `firestore.rules`: `moderation` e `moderation_log` (só o admin lê; só a Function grava); `content_cards` e `content_shelves` (leitura aberta, escrita de editor)
- Functions: `moderateUser` e `liftSuspensions`

## [1.0.45] — 2026-11-09

### Added
- Primeira cena sem conta: instalação nova vai da abertura ao onboarding e à 1ª cena sem login. Depois dela, "Salve sua caminhada" (Google/Apple) guarda o que foi feito na conta nova; "Agora não" volta para onde a pessoa estava e o app segue como visitante (progresso no aparelho, também offline)
- Visitante pede a conta só quando precisa: cena nova, assinar, restaurar, apoiar, resgatar compra do site, convites, Juntos (card "Caminhe junto"), relatos e sugestões, lista de espera. Refazer cena feita e prática seguem livres. A tela de salvar abre sozinha no máximo 1×/dia
- "Já tenho conta" no 1º passo do onboarding, para quem reinstalou
- Advento 2026 grátis para todos, como presente de lançamento: todos os dias e as revisões de cada semana, com o selo "Presente de lançamento" no card e na folha da Estação. O paywall tira "Trilhas da estação" enquanto a campanha da vez for presente
- Paywall do Pioneiro mostra o prazo e o teto sempre: "Só até {data} ou até acabarem as 200 vagas" (sem `pioneer_until`: "Só para as primeiras 200 pessoas"). Contador sempre à vista: vagas que restam ("187 de 200 vagas restantes"), dias até o prazo ("faltam 63 dias") e a barra esvaziando. Remote Config `pioneer_reserved` (int, padrão 0) reserva vagas fora da loja: saem das que restam e contam para esgotar
- Postal revelado na própria placa Hoje: o carimbo do dia pousa na pintura e "Novo postal guardado" aparece no alto
- Nome provisório ("Aprendiz"): a saudação da Home convida a pôr um nome (nova folha), e o nome provisório não aparece para outras pessoas
- Funil: `retention_pulse` em toda abertura (com ou sem conta), `reminder_prompt`, `notification_permission`, `notification_open`, `guest_start`, `guest_gate`, `guest_save_view`, `guest_save_dismiss`, `guest_saved`, `onboarding_have_account`

### Changed
- Depois da cena, duas telas em vez de três: Hoje (com o postal) e a festa. A festa não abre mais a tela do postal
- Um aviso por cena: o lembrete da 1ª cena abre no toque de sair (não cobre a festa), com o horário sugerido pelo período do dia e o rótulo "Até amanhã". Oferta do Plus, baú, gelo e medalhas esperam a próxima abertura
- Trilha de entrada (o motivo do onboarding) anda fora da vaga do grátis, como a recebida por passe
- Abertura e login: só "Um passo. Uma jornada. Uma comunidade." (sai "A Bíblia, cena a cena"); o aviso de aceite fica só com termos e privacidade (a cláusula de conteúdo ofensivo segue nos Termos)
- Fatos da placa Hoje numa placa sólida, legível sobre o céu

### Fixed
- Primeira sessão sem métrica: depois do login não saía `app_open` nem `retention_pulse`, e o tempo até a 1ª cena vinha ≈ 0
- Importar backup sem conta perdia o progresso ao reiniciar
- Convite aberto sem conta era consumido e perdido; agora espera o login

## [1.0.44] — 2026-11-06

### Fixed
- Catálogo: os estudos das cenas não eram salvos no aparelho (o `updatedAt` do publish V3 chega como `Timestamp` e quebrava o JSON). O app baixava trilhas, estudos e versículos a cada abertura (~550 leituras no Firestore) e, sem rede, as cenas ficavam sem contexto e sem "Para aprofundar". Agora a cópia é salva e a reabertura pula a rede
- Saudação da Home ("Bom dia", "Boa tarde", "Boa noite") traduzida em inglês e espanhol

### Removed
- Código sem uso no app: 3 widgets, 12 classes e ~50 métodos/constantes que nada chamava; 116 textos de tradução sem uso
- Plataformas que o app não suporta: `linux/`, `macos/`, `windows/`, `web/` (só iOS e Android)
- Pipeline V2 de perguntas: `generate_v2_*.py`, `validate_v2.py`, scripts V2 em `admin/scripts` e `trilha_app/tool`, `perguntas-v2/*` (ficam Conhecer e Entender), `assets/data/*_questions.json`, `admin/exports/*`
- `seed_content*.mjs`, `make seed` / `seed_full` e os npm scripts V2 (republicavam o V2 por cima do V3); migrações já aplicadas (`apply_hoje`, `weak_scenes`) e `extract_mission_studies` (quebrado)
- `site/icon.png` sem uso, `app_icon_foreground.png` duplicado, `DESIGN_SYSTEM.md`, `docs/pilots/`, `art_prompts_cenas.md`

### Changed
- Docs e `CLAUDE.md` apontam para o pipeline V3 (`npm run v3:publish`); `validate_bank.mjs` exige o arquivo como argumento
- Widget iOS em 1.0.44 (1044)

## [1.0.43] — 2026-11-04

### Added
- Companhia: chamar alguém da Caravana pelo nome (`companionInvites`), com push; uma vaga só — chamar outra pessoa troca o destinatário
- Convites recebidos em Juntos (aceitar/recusar); sair encerra a dupla para os dois (`endedAt`/`endedBy`)
- Aceno escrito (Peregrino+), com filtro de conteúdo no app e na function; bloqueado não recebe push
- Desafio: folha para escolher quem desafiar na Caravana; CTAs da aba Desafio fora do card (como Grupo/Companhia)
- Grupo: folha da pessoa (perfil, aceno, passar liderança); seletor de estudo com busca e abas; menu “Trocar estudo”
- `CardHeader` unificado (Bíblia, Ajustes, Juntos, perfil); `CtaEdgeRow` para CTAs largos embaixo do card

### Changed
- Juntos (Companhia, Grupo, Caravana) redesenhado: herói do grupo, semana do grupo, lista de integrantes e QR/código no compartilhar
- Perfil: selos quebram linha abaixo do nome; sequência mostra risco e gelo
- Nav: cada aba com tom próprio (chrome do shell acompanha); Bíblia/Trilhas deixam de usar azul (fundo do app)
- Carrossel da Home: com 2 trilhas não faz loop infinito (não parece haver 3)
- Onboarding: quem já anda trilha pula a pergunta de motivo
- Remote Config: `ensureLoaded` antes de flags no arranque frio (ex.: convite pela câmera)
- Sai o tile “Desafio da estação” da Home (a Estação cobre a temporada)

### Fixed
- Sair da companhia: se a nuvem falhar, a dupla não some só de um lado
- Folha do QR da companhia fecha e celebra quando alguém entra pelo código
- Convites ao vivo (companhia e grupo): escuta que morre em erro (ex.: `PERMISSION_DENIED`) reabre no próximo retorno ao app

### Infra
- `firestore.rules`: `companionInvites`, encerramento imutável da companhia, limite do aceno escrito
- Functions: `onCompanionInvite`, filtro de aceno + bloqueio em `onCompanionNudge`
- Sem republicar banco de perguntas (V3 já no Firestore)

## [1.0.42] — 2026-11-03

### Added
- Estação (Advento) na Home o ano todo: antes do início, cadeado translúcido e contagem regressiva ao vivo (dias, horas, min, seg); depois do Natal conta até o Advento do ano seguinte (cena atrasada do que acabou ainda conta o dia por 7 dias)
- Folha da Estação em tela quase cheia: pintura viva (aproximação lenta e estrelas), título sobre a arte com datas e tema, contagem em placas e "Quem vai caminhar junto" com uma bolinha (retrato do perfil) por inscrito; a sua no centro, com halo
- Tocar numa bolinha abre o perfil (o seu ou a vitrine da Caravana); o "+N" abre a lista de todos os inscritos, carregada aos poucos
- Laboratório (debug): fingir 0/8/30/300 peregrinos na folha da Estação
- Faixa de apoio no pé da Home: 1×/semana; quem apoiou volta a ver depois de 8 semanas, com "Volte a apoiar"
- Caravana: contagem até o fechamento do ranking do mês (azul → amarelo → vermelho; a última semana pisca)

### Changed
- Card da Estação sem o botão amarelo; durante a temporada mostra o dia e uma seta translúcida
- Sai o chip "dia X de Y" da Home (o card da Estação cobre a temporada)
- "Seu próximo passo" só ocupa espaço quando há sugestão (some o vão duplo entre o herói e o card seguinte)
- Medalhas v3.3: faísca da jornada pede 3 (capítulos, cenas perfeitas, compartilhamentos, versículos) e 7 dias seguidos, e acende sem folha; celebração começa na prata. Ids antigos (celebrados e reconhecimentos) migram para os novos degraus
- `discovery:founder` vira Desbravador (marca do servidor); Pioneiro fica como selo do plano de lançamento

## [1.0.41] — 2026-11-02

### Fixed
- Vaga do grátis: voltar no seletor de modo não reserva a trilha nem apaga o motivo; trilha concluída abre o mapa sem a folha "uma trilha por vez", mas jogar cena nova nela conta a vaga; "Sair" da principal confere de novo a vaga antes de seguir
- "Próxima cena", gancho de amanhã, lembrete e widget só prometem cena que a vaga deixa jogar; sem cena, a promessa antiga é apagada
- Aprofundar confere Plus e vaga antes de zerar o progresso; "Quase lá" respeita as travas
- Passe de trilha: o direito à trilha mora em `users/{uid}/giftedTrails/{slug}` e só nasce no resgate (o cliente não grava mais `giftedTrails`); teste grátis não cria passe (`plusInTrial` no webhook); resgate espera a loja responder e não gasta passe de quem já assina
- Android: links `stway://passe/…` e `stway://hoje` abrem o app
- Aviso de fim do teste só para quem vai renovar; promo e Pioneiro atualizam na virada do dia; cache de Plus sem dono não passa para outra conta
- Login: mensagem de erro do Google sem jargão de desenvolvedor

### Added
- Aba Trilhas: "Sair de todas as trilhas" no fim da folha das trilhas abertas, com a mesma confirmação de 10 s

### Changed
- Com Plus, a folha "Suas trilhas abertas" e o carrossel da Home mostram só Minhas trilhas; sem nenhuma, uma sugestão só
- Sem trilha, última cena nem motivo, a sugestão é Gênesis 1–11 (antes, Ansiedade, a 1ª do catálogo); o card mostra "Sugestão para começar"
- Android: remove `ACCESS_ADSERVICES_AD_ID` e `ACCESS_ADSERVICES_ATTRIBUTION` (o app não usa publicidade)

## [1.0.39] — 2026-10-27

### Added
- `quiz_layout_smoke_test`: os 6 gestos (aberto/certo/errado), o retorno e o Bônus em tela pequena, Redmi e texto 140% — falha em qualquer erro de layout

### Changed
- **CTA sem Peregrino+ nunca abre o paywall**: Home, faixa da aba Trilhas e o “amanhã” da celebração pulam a trilha Plus cuja próxima cena pede assinatura (a amostra segue oferecida)

### Fixed
- **Tela “Hoje” vazia no fim da cena**: com fatos (banco V3), a placa do insight esticava dentro da rolagem e o layout quebrava — em release sumiam frase, fatos e versículo; agora usa `StagePlate` direto

## [1.0.38] — 2026-10-27

### Added
- **Sair da trilha**: CTA no fim do mapa zera cenas, modos e baús daquela trilha (passos e sequência do app ficam); sheet com checkbox e contagem, pt/en/es

### Changed
- Peregrino+: chave pública Android do RevenueCat no app (compras no teste interno da Play)
- Home: assina só o que muda o layout — sync de streak/nuvem não reconstrói a lista inteira
- Imagens do herói e do fundo da marca com `cacheWidth`/`cacheHeight` na resolução da tela
- Scrim de sheets e diálogos mais escuro (e alinhado no tema Material)

### Fixed
- Animações do herói, strip “agora” e card de temporada respeitam redução de movimento e `TickerMode`

## [1.0.37] — 2026-10-26

### Added
- **Prévia do caminho** (`PathPreviewSheet`): folha com arte, chips e roteiro ao abrir tema, trilha ou estação
- **Cena Plus liberada por quem paga**: estudo da semana no grupo (líder Plus) e Travessia (par Plus) abrem uma cena por vez; a seguinte volta a pedir assinatura
- Banco **V3 da trilha Ansiedade** (entrada): 5 cenas, perguntas e estudos, com piloto EN/ES
- Analytics de abertura e uso do **estudo do versículo**
- Regras Firestore e limpeza na exclusão de conta para **seasonWalks**

### Changed
- **Poéticos no Antigo Testamento** (Jó, Salmos, Provérbios, Eclesiastes, Cantares): saem do card Sabedoria (Plus) e ficam grátis com o cânon; trilhas de entrada (Ansiedade, Recomeço…) continuam grátis inteiras
- Home: CTA com a cena, caminhada coletiva (juntar-se antes do 1º dia), Travessia e perfil alinhados ao humor do dia
- Caminhada de temporada: card e fluxo “juntos” mais claros
- Monetização: documentação das exceções de liberação e da regra “livro = território, tema = rota”

### Fixed
- Gate do Peregrino+ vale em mapa, Home, deep link, grupo e Travessia (exceto as liberações acima e cena já concluída)

## [1.0.36] — 2026-10-24

### Added
- **Anan**, a nuvem companheira: o corpo é imagem e o rosto é desenhado. Ele reage ao aparecer, pisca, faz um gesto parado e responde ao toque. Entra em avisos, sheets, diálogos, travessia, vazios de Juntos, erros de tela e no começo da jornada
- **Arte das cenas e das jornadas** em `assets/art` — pintura própria no mapa, nas estações e nos hubs de Trilhas
- **Widget de sequência** (Android/iOS) ao lado do widget da home, com a semana e o Anan
- **Anotações na Bíblia** com tags coloridas (promessa, Jesus, oração…) no leitor
- **Relatar o app** (erro, conta, assinatura, sugestão): sheet no app e fila no painel admin (`app_reports`)
- Onboarding grava o **motivo** (conhecer, hábito, entender, paz) e abre a trilha de entrada correspondente
- Banco **V3** completo: 84 trilhas, 459 cenas, 8.856 perguntas; piloto EN/ES (Gênesis 1–11, Filipenses, Oração)

### Changed
- **Aparência** passa a mudar céu e cards juntos, na família azul da logo. Antes só o fundo andava; o papel continuava o mesmo navy
- **Claro / Médio / Escuro:** céu e papel andam juntos; chip selecionado no azul da marca; ícones de status escuros no Claro
- Trilha de fundo, placas da cena, barra e tema Material seguem o papel de cada aparência
- **Caravana** vira um ranking só (o do mês); nível sobe no app por semanas firmes. Salas semanais e settle no servidor ficam em pausa
- Ajustes reorganizados (tema, idioma, relatos e conta em sheets próprios)
- Baú do dia vira sheet; medalhas e selos com arte dedicada
- Trilhas: hubs com pintura, progresso e portas alinhadas ao motivo do onboarding
- Cena V3: dica, trecho aceso e fatos no palco
- Webhook RevenueCat ignora evento atrasado (EXPIRATION antiga não desliga quem já renovou)

### Fixed
- Placares mensais aceitam `weekXp` espelhado dos passos da semana
- Relatos de pergunta e denúncias compartilham o mesmo padrão de sheet

## [1.0.35] — 2026-10-05

### Changed
- Trilha STWAY velada sobre o céu escolhido no fundo de todas as abas (Hoje, Trilhas, Bíblia, Juntos, Ajustes). Antes só o Juntos tinha; as outras mostravam só o céu. Pintada uma vez no shell, sem piscar na troca de aba

## [1.0.34] — 2026-10-05

Ajustes pedidos pela revisão da App Store.

### Changed
- iOS: removido `audio` de `UIBackgroundModes`. A narração da Bíblia já parava ao sair do app (Guideline 2.5.4)

### Fixed
- Falha de rede não faz mais o app esquecer o grupo ou a companhia; Juntos mostra aviso com "tentar de novo"
- Bíblia: erro ao carregar mostra tela com "tentar de novo" em vez de spinner infinito

## [1.0.33] — 2026-10-01

Ajustes pedidos pela revisão da App Store.

### Added
- **Excluir conta** (Ajustes → Conta): confirmação com espera e aviso. Pede login de novo só quando precisa (Apple sempre, para revogar o token; Google só com sessão antiga). A Cloud Function `onAuthUserDelete` apaga o rastro no Firestore: perfil, placares, grupos (passa a liderança), companhias, convites, desafios e reconhecimentos
- **Denunciar e bloquear**: bandeira no perfil do ranking, no convite de grupo, no convite de desafio e nos reconhecimentos. Bloqueio em `users/{uid}/blocks`; quem foi bloqueado some do placar e da caixa, e as regras recusam convite, desafio, reconhecimento e chamado vindos dele. Ajustes → Conta → Pessoas bloqueadas para desbloquear
- Denúncias em `user_reports`, com fila no painel admin (Relatos → Denúncias de pessoas, selo +24h)
- **Filtro de palavras** (pt/en/es) no nome do usuário, no nome de grupo e no recado do grupo; também barra nomes que imitam a equipe
- **Termos de uso** (`/termos`) aceitos na tela de login; links para termos e privacidade em Ajustes → Sobre
- Política de **privacidade** do app (`/privacidade`), que antes cobria só o site
- Ícone próprio do iOS

### Changed
- App gratuito por enquanto: Peregrino+ fica oculto enquanto a RevenueCat não estiver configurada
- Nome em Ajustes ganhou um lápis — antes parecia texto fixo

## [1.0.32] — 2026-09-30

### Added
- **SetPiece**: palco único para grandes momentos (Travessia, marco de sequência, nova estação, trilha concluída) — uma vez cada, com luz, emblema e juice só na recompensa
- Linguagem de cinema: `AppMotion` (tempos/curvas), `AppLight` (luz/sombra/gradação) e transição de câmera entre telas

### Changed
- Animações de UI passam pelos degraus de `AppMotion`; quique (`pop`/`spring`) só quando algo é ganho
- Tipografia de voz: títulos/palco em Cormorant; interface em Nunito

### Fixed
- Menos jank na cena, no leitor e no shell: isolates no banco/Bíblia/overlays, `select` em vez de `watch` amplo e batch de notify no progresso

## [1.0.31] — 2026-09-30

### Added
- Página **Sobre** no site (`/sobre`): nome (St = step/street · Way = caminho), como funciona, missão, visão, valores e contribuição — com animações próprias
- Ajustes → Sobre: atalho “Conheça o Stway” abre a página no navegador

### Changed
- Cena: HUD só com progresso e lâmpadas; sequência `×N` só no veredito (sem medidor no topo)
- Site: nav/rodapé e sitemap com Sobre; intro da home não roda nas páginas internas

## [1.0.30] — 2026-09-28

### Added
- Caravana no mesmo padrão da Companhia: stage com descrição e passos, ranking abaixo e CTAs “Chamar para a caravana” / “Ou chamar um companheiro”
- Fechamento semanal da liga no servidor (`functions/league.js`): cohort por divisão e settle na virada da semana

### Changed
- **Simplificação UX (Fases 0–4):** Juntos abre em Companhia; Desafio sob Companhia; boss na UI = Travessia; jarros do perfil sob “Histórico das semanas”; sheet 1× do gelo; toast 1× das lâmpadas; quests semanais só se abertas; Coleções agrupadas no perfil
- Caravana: abas **Toda a jornada** / **Esta semana** no stage; online abaixo; lista no mesmo card
- Companhia: sem contorno amarelo nos cards de Amizade e Desafio inativo/cancelado — glow só no desafio **ativo**
- Glossário alinhado: cena (UI), Desafio (peer), Travessia (boss), Grupos — ver `docs/PLANO_SIMPLIFICACAO.md` e `trilha_app/docs/design_language.md`

### Fixed
- Regras e sync da caravana alinhados ao fechamento semanal no Cloud Functions

## [1.0.29] — 2026-09-25

### Added
- Doação voluntária: página `/doar` no site (PIX) e atalhos no app — Trilhas, Ajustes → Sobre, tradução em breve na Bíblia e link discreto no fim de jornada
- Leitor bíblico imersivo: capítulo por deslize, chrome que some ao rolar, áudio versículo a versículo e painel Aa (tamanho, papel, versão)
- Sugestão de autor nas Trilhas (além de sugerir trilha) e fila no admin
- Fontes da marca embutidas no app (offline na 1ª abertura, sem troca de tipografia no versículo)
- Grupos: chamado (nudge) com push; teto de 20 membros reforçado no backend

### Changed
- Ajustes e perfil: linguagem visual alinhada (tipografia, sheets, identidade)
- Celebração: fim de modo/trilha marca a jornada concluída mesmo no último modo
- Esquina, salas e caravana: painéis e fluxo mais claros
- Site: link Doar no nav e no rodapé

### Fixed
- Regras do ranking da liga: `PERMISSION_DENIED` por escopo do `uid` nas funções de placar
- Entrada simultânea em grupo cheio: quem passou do 20º é removido pela Cloud Function

## [1.0.28] — 2026-09-23

### Added
- Eco na celebração: quando a próxima missão tem `echoQuestion`, o fechamento planta a pergunta de amanhã (Gênesis e Recomeço com ecos escritos à mão)
- Reconhecimento entre peregrinos: um toque na caminhada ou na medalha — card na Home, histórico no perfil, push e regras no Firestore
- Companhia: semana juntos (Seg–Dom), marcos com barra e card “Como funciona” no card da dupla
- Site de divulgação: hero, gestos, privacidade, sitemap e deep link `/abrir/juntos`

### Changed
- Companhia fala de presença, não de placar de passos; avatar maior e insight sem ranking
- Grupos (Salas): copy clara — código, lista de quem estudou na semana, baú e meta
- Trilhas por dor (Recomeço/Ansiedade) sempre sobrescrevem stub remoto do mesmo slug
- Celebração: Eco no lugar do placar; gancho clássico só quando não há pergunta plantada
- Site: abertura mais rápida sem o bloco de Gênesis no hero; Juntos alinhado ao app

### Fixed
- Eco apontava para a trilha de entrada errada depois de terminar Recomeço

## [1.0.27] — 2026-09-22

### Changed
- Onboarding em cinco atos: cartelas, corte entre cenas e o mundo da Criação em movimento
- O hábito pede o retorno de amanhã, não uma escolha entre 7, 14 ou 30 dias
- O fechamento fala a língua da trilha: o primeiro passo já está no caminho

## [1.0.26] — 2026-09-22

### Added
- Folha de retrato: foto, letra ou peregrino ilustrado — toque no avatar do perfil
- Card de identidade no perfil: retrato editável, posição na caravana e precisão
- Ajustes em capítulos — O ritmo, O olhar, O céu, Lembretes, Privacidade
- Palco da missão na Home (cerca de metade da tela): verso, atmosfera e CTA

### Changed
- Ajustes: subtítulo “Como você caminha”; céu manhã/tarde/noite com painéis distintos; ritmo em trilha (Leve / Firme / Intenso)
- Perfil da caravana: trilha em foco é a da última cena, senão a mais avançada
- Jornada: estações editoriais, chips mais leves e subtítulo do reino
- Header da Home mais compacto para o palco respirar

## [1.0.25] — 2026-09-21

### Added
- Emblemas de modo na jornada, no mapa e no seletor: Observação, Compreensão e Interpretação — o selo marca o modo concluído
- Gancho de amanhã na celebração (próxima cena + verso) e faixa de compromisso nos primeiros 7 dias
- Palco das perguntas em Almeida (JFAAL), hidratado na sessão
- Encontro na celebração: carta verso-first + share em imagem (carimbo pequeno)
- Combo ×N na missão; placar de desafios fechados no perfil (não volta para a Home)

### Changed
- Cartão, ícone e trilho da jornada seguem a cor do modo (ouro / coral / orquídea)
- Observação selada abre Compreensão no mapa; Mudar modo grava a escolha e as perguntas acompanham
- Celebração: um CTA ouro; compartilhar e voltar como texto; gancho da próxima cena no lugar do placar da liga
- Connect de Gênesis 1 liga dois trechos do texto, não um “contexto” genérico
- Selos e Medalhas no perfil: cera recortada e moeda gravada — não mais ícone em círculo
- Perfil: painéis de relíquia, discos gravados e filamento de ouro — cards e ícones deixam o poço de HUD
- Jornada: Bronze → Prata → Ouro em todas as famílias; platina/diamante ficam para marcos futuros
- Flash de acerto/erro mais curto; haptic forte no combo

### Fixed
- Lição puxava Compreensão mesmo depois de voltar para Observação
- Esquina ativa abre a cena combinada mesmo se o passo da trilha ainda está bloqueado

## [1.0.24] — 2026-09-20

### Added
- Esquina da Caravana: um desafio de cena por semana, até domingo, +10 ao fechar
- Card do desafio na Home e CTA no perfil do peregrino
- Retrato na caravana, home e perfil: foto, letra ou avatar ilustrado
- Quem está online hoje no ranking da liga
- Intro histórica de cada livro no seletor de capítulos
- Pedido de trilha no mapa (card “em breve” → Firestore) e fila no admin em Relatos
- Firestore: `corners/` e `content_trail_suggestions/`

### Changed
- Gelo da sequência cobre ontem ao virar o dia — não espera a próxima missão
- Card de continuar congela só enquanto o gelo cobre o buraco; caminhou hoje volta vivo
- Login mostra “Preparando sua jornada” no hydrate e ignora toque duplo
- Ranking grava foto e estilo de retrato; o geral completa nome/foto a partir de `users/`
- Leitura bíblica: CTA “Marcar como lido”

### Fixed
- Gelo da semana não volta a “disponível” quando o dia congelado já está no calendário

## [1.0.23] — 2026-09-09

### Added
- Push de aceno na companhia (FCM + Cloud Function), mesmo com o app fechado
- Pedido de lembrete depois da 1ª missão — não no primeiro boot
- Convite de um par no pico da 1ª celebração
- Desafio da temporada na Home (depois da meta do dia)
- Paywall / RevenueCat ligado no app
- TTS para leitura em voz alta
- Remote Config no boot

### Changed
- Ranking da caravana: posição à esquerda, pódio ouro/prata/bronze, distância para quem está na frente — sem a barra que ia enchendo
- Semana da caravana só promove/desce com campo real (você + 2 pares)
- Home: desafio, risco da liga e missões do dia só depois da meta diária
- Permissão de notificação só após o prompt (ou o toggle em Ajustes)
- Save de ranking isolado: um documento recusado não derruba os outros
- Docs alinhadas ao app 1.0.23: sessão **6/8**, IAP casca (chaves vazias), medalhas v3.2, FCM, TTS só na Bíblia, `lifeChallenge` ainda fora do player.

### Fixed
- Firestore aceita o mesmo placar como int ou float — o ranking inteiro deixava de gravar com `PERMISSION_DENIED`
- Celebração não mostra “momento da caravana” quando o ranking ainda é vazio

## [1.0.22] — 2026-08-26

### Added
- **Motor curricular V2:** validador pedagógico (`validate:bank`), purge de clones, pipeline (`pipeline:v2`)
- **Gênesis 1–11 / 12–50 V2:** editorial handcrafted + fill para 6/8 atos por modo
- **Catálogo completo V2:** **8.370** perguntas · 84 trilhas · 432 missões — 6 gestos equilibrados · validador verde · palco TB
- Piloto documentado: [`docs/pilots/genesis-v2.md`](docs/pilots/genesis-v2.md)
- Question Studio no admin (cadastro com preview do verso e copilot)
- Gloss contextual no estudo: chip mostra a palavra da TB, não o homônimo do dicionário

### Changed
- Seed CLI **24 ago**: catálogo local + Firestore alinhados (`catalog.version` 1787584947461)
- **App:** `ContentCatalogService` — limpa cache ao mudar versão; baixa atos por trilha (`ensureTrailBank`); sem pull de 8k no boot (fix crash Firestore OOM)
- Lookup TB: livros de 1 cap (`Obadias 21`), refs compostas, 0 palcos com reticências
- Import admin bloqueia banco com erros pedagógicos; clones `-xch`/`-xfill` ignorados
- Seed CLI: limpeza paginada de órfãos (`SEED_ORPHANS_ONLY`, throttle)
- Toque no palco do Complete: palavra com lacuna + A/B/C, igual Complete
- Chips e choice tiles unificados (`AppSelectChip` / `AppChoiceTile`)
- Estudo Strong: alinha token ↔ versículo (sinônimos TB, sentidos ranqueados, `inVerse`); overlays H8193 / H1961

### Removed
- Código morto do app: `StudyPanel`, `CinematicLessonPanel`, `SequenciaCard`, `StreakRiskBanner`, stack de relato (re-ligado depois), `question_feedback`
- Assets não usados: `brand_logo.png`, `brand_sheet.png`
- Scripts legado (sermao one-shot, python buracos/epístolas, expand/rebuild genesis pré-V2, `seed:refresh` / `prepare` / `migrate` / `enrich`)
- Pasta vazia `public/` e root `scripts/` pré-V2
- API morta `CinematicResolver.forQuestion` + beats explícitos; `ScenePanel`
- `marketing/` movido para `~/dev/stway-marketing` (fora do monorepo)

### Fixed
- **Relato de pergunta** religado no feedback da lição → `content_question_reports`
- Homônimos TBESH e partículas STEP deixam de poluir o chip de estudo

### Content (Firestore)
- Seed V2 **24 ago 2026:** **8.370** atos · 84 trilhas · 432 missões · `catalog.version` **1787584947461**
- (Histórico) Seed V2 **20 ago 2026:** `catalog.version` **1787231875201** · **5.997** órfãos legados removidos
- (Histórico) Seed P0–P6 **18 ago 2026:** 10.368 atos · version `1787096847621`

## [1.0.21] — 2026-08-14

### Added
- Widget iOS ligado (App Group `group.ZS7LYV9Y7U.stway`) — streak e meta na tela inicial; toque abre `stway://hoje`
- Protocolo D7 com planilha `docs/D7_TESTERS.csv` (Sermão do Monte)
- Onboarding em 5 beats: origem → hábito → caminhada → ritmo → primeira trilha

### Changed
- Sermão do Monte e trilhas do Novo Testamento abertos sem exigir o caminho do AT (vitrine D7 / teste interno)
- Copy de produto: unidade curta é **missão** (não “treino”)
- Profundezas da vitrine do Sermão (cena 1, sm-01…05): operações de interpretar / conectar, não clone de Semente
- Settings: conta Apple ou Google (splash e sync não tratam só Google)
- Docs de seed: contas Google-only não usam `SEED_PASSWORD`; fluxo em `admin/README.md` (CLI / Email-Password admin / Importar)

### Fixed
- Extensão do widget voltou a ser embutida no Runner após troca de Development Team
- Deep link do widget (`stway://hoje`) não é tratado como convite de Companhia

---

## [1.0.20] — 2026-08-13

### Added
- Companhia: Animar parceiro com card empoeirado + mensagem por faixa de atraso (1–3 / 4–6 / 7+ dias)
- Link https `…/abrir/juntos/` (WhatsApp-clicável) que redireciona para `stway://juntos`
- Presença na companhia: dias fora, passos semanais à frente/atrás, sync de `lastSeen`
- Prompt de atualização forçado em debug (`FORCE_UPDATE_PROMPT` também em release de teste)
- Grupos canônicos da Bíblia + melhorias na tela da Bíblia / progresso de trilhas

### Changed
- Copy do Animar mais próxima (tom de amigo) e card de share em formato story
- Sheet de update e fluxo de deep link Juntos → Companhia
- Ajustes de UI em celebração, settings, mapa de trilha e journey path

### Fixed
- Share do Animar falhava em silêncio (capture/Opacity 0 + modal no Android)

---

## [1.0.17] — 2026-08-04

### Added
- Game juice: HUD na home (meta/sequência/lâmpadas/gelo), Living Seed reativo, micro-modo “completar verso”, pulso semanal + baú nas Salas
- Celebração com placar (combo, rank na Caravana, “quase sobe”)
- Card **Sequência** na home — dias seguidos, status (risco/gelo/em dia), próximo marco e compartilhar

### Changed
- Ícones: lâmpada do HUD unificada com a lanterna das perguntas; glifos (check, gelo, trilha, elos, voltar, config) no mesmo peso sólido
- Micro-modo “completar verso” cinematográfico: tipografia de verso, cena em glass, slots com pulso, flash de revelação e word bank staggered
- Resultado da caravana (subir/descer/ficar) coleta na Home; promoção abre celebração com confete ao tocar Coletar
- Card “continuar” da home com 3 faces cinematográficas animadas: em risco = empoeirado; congelado só após o gelo cobrir 1 dia; em dia = luz viva; CTAs “Continuar caminhada” / “Retomar caminhada”
- CTA da missão pronta: **Entrar** (em vez de “Começar run”); badges da trilha e das lâmpadas empilhados (sem misturar streak)
- Lembretes de atraso no tom “comendo poeira / ficando pra trás” (slots diários + D+1/D+2 + reforço noturno)
- Onboarding game-first: missão · lâmpadas · streak · Bíblia

### Fixed
- Caravana: lista de pessoas inconsistente entre logins — mescla `tiers/` + board legado; ranking geral prioriza `overallPlayers` com `orderBy`; reload ao abrir a aba e pull-to-refresh

### Removed
- `RunStatusStrip` (substituído pelo header unificado da home)

---

## [1.0.16] — 2026-08-03

### Added
- Plano de leitura bíblica (tela + serviço + modelo)
- Relato de pergunta incorreta/dúvida (sheet no app + página Relatos no admin)
- Sermão do Monte completo: 6 cenas · 31 missões · banco 3 níveis · studies sm-01…25
- Expansão de currículo: Epístolas, Atos/Apocalipse densos, trilhas “buracos” (OT/NT/teologia/vida cristã)
- Caminho canônico Criação→NT jogável com unlock narrativo
- Cronologia bíblica (`bible_chronology.dart`)
- Regras Firestore para reports / conteúdo admin

### Changed
- Estudo na missão (`MissionStudy` / `study_panel`) mais presente no fluxo da lição
- Catálogo e progresso alinhados ao currículo Firebase-first (conteúdo publicado na nuvem)
- `prepare:content` preserva studies do Sermão/`cp-*` e não zera o banco NT sem embutidas
- Ranking da Caravana só com pessoas reais do Firebase (sem bots)
- Ranking geral montado a partir de `users/` (progresso sincronizado), com `overallPlayers` como complemento
- Rules Firestore: autenticados podem ler `users/` para a classificação geral

---

## [1.0.13] — 2026-08-02

### Added
- Feedback pedagógico em resposta errada (ensino, não só “errou”)
- Analytics de perguntas (instrumentação do loop de lição)
- Modo boss real nas missões

### Changed
- Painel cinemático da lição e banco de perguntas ajustados ao fluxo de ensino

---

## [1.0.12] — 2026-07-31

Inclui commits pós-1.0.7 até este bump (UI, sync, companhia).

### Added
- Deep links de convite da Companhia (`stway://companhia`)
- Card da Palavra na home (âncora do dia)
- Celebração cinemática pós-missão

### Changed
- Sync na nuvem por conta: evita misturar cache entre usuários e saves concorrentes apagando progresso
- Splash e branding de abertura mais claros
- Memorizar / flashcards e foco do roadmap na home
- Ajustes sóbrios de UI (home, liga, lição, chrome) sem perder hierarquia de acento
- Persistência de hashes de signing Play para Google Sign-In

### Fixed
- Estabilidade do sync de progresso e salvos em corrida

---

## [1.0.7] — 2026-07-29

### Fixed
- Perguntas da trilha ficam no escopo da missão (sem fallback que misturava capítulos/repetições)

### Changed
- Auto-seleção de Semente quando é o único modo disponível
- Remoção de `AD_ID` do manifest Android

---

## [1.0.6] — 2026-07-28

### Changed
- Arte de splash
- Copy de login mais clara

---

## [1.0.5] — 2026-07-25

Primeiro bump de release para testes Play / distribuição.

### Added
- Documentação do modelo freemium (STWAY Pro + Igreja) em `MONETIZATION.md`
- Preparação Android Play (branding STWAY + docs de signing)

### Changed
- Identidade visual Academia da Palavra (palette, HUD, ImmersiveScaffold)
- Chrome unificado no amarelo Continuar e tokens compartilhados
- Abas e leitura bíblica distintas do amarelo de jogo
- Memorizar: flashcards polidos; glyph de coração nas quests de memória
- Home/auth com aparência persistida entre boots
- Retenção estilo Duolingo: comeback, reparo de streak, lembretes recorrentes
- Widgets de home e cards unificados entre abas

### Fixed
- Overflow do seletor de dificuldade em Profundezas

---

## [1.0.0 – base] — 2026-07

Fundação do produto (pré-bumps de store).

### Added
- App Flutter de missões bíblicas + painel admin Firebase
- Conteúdo de trilhas no Firestore (`content_trails`), workflow Firebase-first
- Expansão curricular AT com modos Semente / Rota / Profundezas
- Liga semanal (ranking) e UI cinemática
- Estudo Strong / Bíblia offline no fluxo de estudo
- Social base: Caravana · Companhia · Salas
- Calendário litúrgico (quests sazonais)

### Changed
- Monorepo simplificado para `trilha_app/` + `admin/` (sem Next.js na raiz)

---

## Links

- Norte e próximos passos: [`ROADMAP.md`](ROADMAP.md)
- Monetização: [`MONETIZATION.md`](MONETIZATION.md)
- App: [`trilha_app/README.md`](trilha_app/README.md)
