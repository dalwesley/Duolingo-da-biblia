# Correções, rodada 10: opções erradas de Escolha e Conectar

A rodada 9 trocou os distratores das 66 trilhas -cap. Depois dela, eu mesmo corrigi duas coisas:

- os 266 contextos do Conectar que repetiam a resposta (`passageB` com `"ref": "Contexto"`);
- as 4.092 perguntas de Completar.

Falta a mesma limpeza nas perguntas de **Escolha** (`"type": "choice"`) e de **Conectar** (`"type": "connect"`). São 4.092 de cada tipo. Numa amostra lida por dois revisores, entre 20% e 40% delas tinham pelo menos uma opção errada com defeito.

## O que fazer

Em cada cena, leia todas as perguntas de Escolha e de Conectar, junto com o versículo de cada uma. Leia o versículo em `study.passageText` e, no Conectar, também em `passageA` e `passageB`. Para cada **opção errada**, faça três perguntas:

1. Alguém que **não leu** o versículo descartaria esta opção só pela forma ou pelo absurdo?
2. Alguém que **leu** o versículo e o capítulo poderia defender esta opção como certa?
3. A opção tem algum dos defeitos da lista abaixo?

Se a resposta for sim para qualquer uma, troque a opção. Se não, **deixe como está**. Não reescreva opção boa só para variar a redação. Espero que mude uma parte das perguntas, não todas.

## Defeitos (todos já apareceram no banco)

1. **Frase sem sentido ou abstrata demais.** Exemplos de Conectar: "O nome incendia o santuário", "O reino se abre no leite", "Angústia aperta o livramento". Exemplos de molde críptico: "A coluna guarda outro recado", "O piscar troca a trombeta".
2. **Absurdo ou contra a fé.** "Deus teme os reis", "O azeite para porque Deus se cansa", "Os reis vencem Deus".
3. **A errada também está certa, ou o versículo a sustenta.** Exemplos:
   - "juízo" em Amós 5:14, porque em Amós juízo é justiça;
   - "origem do poder" em 2 Coríntios 4:7;
   - "Avareza" entre 1 Timóteo 6 e Hebreus 13:5, já que os dois textos falam dela.

   Antes de fechar cada opção, procure se o próprio versículo, o outro texto do Conectar ou o contexto dizem aquilo.
4. **Uma opção contém a certa, ou é pedaço de outra opção.** O publish barra isto, e o conferidor agora também. Exemplos:
   - "Cânticos no lugar do juízo" com a certa "O juízo";
   - "Muitos mediadores" ao lado de "Muitos mediadores entre Deus e homens";
   - "Ter mais traz contentamento" com a certa "Contentamento".
5. **De outra história ou de outro assunto.** "Coluna de fogo" e "Maná no deserto" num Conectar entre Êxodo 20 e Romanos 13, que é sobre os mandamentos.
6. **Marcador que entrega a errada.** Não use "só", "sem", "apenas", "nunca", "Talvez", nem exageros como "Sem roupa nenhuma" ou "O maná ainda cai hoje".
7. **Forma diferente das outras.** A errada não pode ser a única com ponto final, nem muito mais curta ou mais longa que as outras. No Conectar, a certa também não pode ser bem mais longa que as erradas. O conferidor barra isso.
8. **Frase cortada.** Não termine uma opção em "para", "de", "que" ou "e". Exemplo ruim: "Zorobabel lança o fundamento e ali ele para". O conferidor barra.
9. **Palavras copiadas do contexto ou da pergunta.** No Conectar com "Contexto", a errada não pode repetir o contexto para parecer certa. Ela tem que errar o que o versículo diz.

## Como é uma boa opção errada

Uma boa opção errada é um erro que um leitor desatento cometeria de verdade:

- **Troca quem fez o quê.** "Ana pede desculpas por ter bebido vinho", quando foi Eli quem a acusou.
- **Confunde com outro detalhe do mesmo trecho.** "rio" no lugar de "prado": as vacas sobem do rio, mas pastam no prado.
- **Inverte causa e efeito, ou tira a conclusão errada da parte certa.** "A vida dos irmãos depende de os apóstolos não sofrerem".
- **Fica no assunto, mas não é o que liga os dois textos.** "Coração mau do homem" no Conectar entre Gênesis 8:21 e Efésios 5:2: a frase está em Gênesis, mas não é a ligação.

Para quem leu, a opção tem que estar **errada**. Só uma opção pode ser a certa. As três opções devem ter tamanho e forma parecidos.

Quando trocar uma opção, reescreva também o `feedbackWrong` dela. Ele diz por que a opção está errada e cita o que o versículo diz.

## O que pode e o que não pode

- **Pode mudar:** o texto das opções **erradas** de Escolha e de Conectar, e o `feedbackWrong` delas.
- **Não pode mudar:** a opção certa, `question`, `correctOptionId`, `passageA`, `passageB` (inclusive o texto do Contexto, que acabou de ser reescrito), `hint`, `verseRef`, `evidenceSpan`, `feedbackCorrect` e o `study`.
- **Não mexa em outros tipos:** Verdadeiro ou falso, Toque, Ordenar e Completar ficam como estão.
- **Arquivos:** mexa só em `manual/respostas/`, e mantenha o formato de cada arquivo (recuo, ordem das chaves, arquivo compacto continua compacto). Assim a diferença fica só no que você trocou.
- **Gênesis:** as cenas `gnc-01` a `gnc-04` e `gnc-boss-1` não têm arquivo em `manual/respostas/`. Pule essas cenas e **não crie** arquivo para elas.
- **Não mexa em:** `cenas/`, `questions_v3.json`, `studies_v3.json`, `respostas-molde/`, `refazer/` e `admin/scripts/`.
- Não faça commit e não publique.

## Ordem e paradas

Siga a ordem da Bíblia. **Pare para revisão** ao fim de cada grupo:

1. Gênesis (336 perguntas)
2. Êxodo a Rute (1.218)
3. 1 Samuel a Ester (1.272)
4. Jó e Salmos (1.260)
5. Provérbios a Lamentações (1.230)
6. Ezequiel a Malaquias (900)
7. Mateus a Atos (858)
8. Romanos a Apocalipse (1.110)

| # | Trilha | Escolha | Conectar | # | Trilha | Escolha | Conectar |
|---|---|---|---|---|---|---|---|
| 1 | genesis-cap | 168 | 168 | 34 | naum-cap | 12 | 12 |
| 2 | exodo-cap | 132 | 132 | 35 | habacuque-cap | 12 | 12 |
| 3 | levitico-cap | 90 | 90 | 36 | sofonias-cap | 12 | 12 |
| 4 | numeros-cap | 114 | 114 | 37 | ageu-cap | 9 | 9 |
| 5 | deuteronomio-cap | 120 | 120 | 38 | zacarias-cap | 51 | 51 |
| 6 | josue-cap | 66 | 66 | 39 | malaquias-cap | 15 | 15 |
| 7 | juizes-cap | 72 | 72 | 40 | mateus-cap | 102 | 102 |
| 8 | rute-cap | 15 | 15 | 41 | marcos-cap | 63 | 63 |
| 9 | 1samuel-cap | 111 | 111 | 42 | lucas-cap | 87 | 87 |
| 10 | 2samuel-cap | 84 | 84 | 43 | joao-cap | 75 | 75 |
| 11 | 1reis-cap | 75 | 75 | 44 | atos-cap | 102 | 102 |
| 12 | 2reis-cap | 90 | 90 | 45 | romanos-cap | 60 | 60 |
| 13 | 1cronicas-cap | 72 | 72 | 46 | 1corintios-cap | 60 | 60 |
| 14 | 2cronicas-cap | 108 | 108 | 47 | 2corintios-cap | 51 | 51 |
| 15 | esdras-cap | 33 | 33 | 48 | galatas-cap | 24 | 24 |
| 16 | neemias-cap | 33 | 33 | 49 | efesios-cap | 24 | 24 |
| 17 | ester-cap | 30 | 30 | 50 | filipenses-cap | 18 | 18 |
| 18 | jo-cap | 135 | 135 | 51 | colossenses-cap | 18 | 18 |
| 19 | salmos-cap | 495 | 495 | 52 | 1tessalonicenses-cap | 18 | 18 |
| 20 | proverbios-cap | 111 | 111 | 53 | 2tessalonicenses-cap | 12 | 12 |
| 21 | eclesiastes-cap | 42 | 42 | 54 | 1timoteo-cap | 24 | 24 |
| 22 | canticos-cap | 30 | 30 | 55 | 2timoteo-cap | 18 | 18 |
| 23 | isaias-cap | 231 | 231 | 56 | tito-cap | 12 | 12 |
| 24 | jeremias-cap | 183 | 183 | 57 | filemom-cap | 6 | 6 |
| 25 | lamentacoes-cap | 18 | 18 | 58 | hebreus-cap | 45 | 45 |
| 26 | ezequiel-cap | 153 | 153 | 59 | tiago-cap | 18 | 18 |
| 27 | daniel-cap | 45 | 45 | 60 | 1pedro-cap | 18 | 18 |
| 28 | oseias-cap | 48 | 48 | 61 | 2pedro-cap | 12 | 12 |
| 29 | joel-cap | 12 | 12 | 62 | 1joao-cap | 18 | 18 |
| 30 | amos-cap | 33 | 33 | 63 | 2joao-cap | 6 | 6 |
| 31 | obadias-cap | 6 | 6 | 64 | 3joao-cap | 6 | 6 |
| 32 | jonas-cap | 15 | 15 | 65 | judas-cap | 6 | 6 |
| 33 | miqueias-cap | 27 | 27 | 66 | apocalipse-cap | 81 | 81 |

## Ao terminar cada trilha

Rode `node admin/scripts/v3_manual.mjs conferir --trail <trilha>-cap` até zerar. O nome da trilha tem sempre `-cap`.

Em cada parada, diga quantas opções você trocou por trilha, separadas em Escolha e Conectar.

## Resultado da parada 1 (Gênesis)

Você trocou 96 opções (60 de Escolha, 36 de Conectar) e respeitou todas as regras de arquivo. Mas quase todas as trocas foram só tirar "só" ou "sem" da frase, e isso criou dois problemas. Revisei e refiz 18 opções à mão.

**1. Tirar o "só" deixou a errada meio certa.** "Só X" era errada porque X é apenas um pedaço da certa. Sem o "só", sobra o pedaço, e o pedaço é verdade:

- Gn 9:3, certa "Tudo o que se move e vive, além das ervas": "Só as ervas verdes" virou "As ervas verdes, como era antes do dilúvio". As ervas também são dadas, então a errada ficou certa.
- Gn 44:16, certa "Diz que não podem se justificar": "Diz que só quem tinha o copo fica escravo" virou "Diz que quem tinha o copo fica escravo". Judá diz isso no versículo.
- Gn 46:4, certa "Deus reúne a família": "A família se reúne só pela força de José" virou "A família se reúne pelo braço de José". José de fato reúne a família.
- Gn 17:12, certa "Os nascidos em casa e os comprados": "Só os primogênitos" virou "Os primogênitos da casa da família de Abraão". Os primogênitos também recebem o sinal.
- Gn 37:4: "A rivalidade fica só entre as mães" virou "A rivalidade fica entre as mães". Isso também é verdade na história.

Quando a errada com "só" é um pedaço da certa, não basta apagar o "só". Troque a ideia: diga o contrário ("Os primogênitos, e não os outros meninos"), ou use outro detalhe do trecho que esteja errado.

**2. Frases curtas viraram enigma.** "A posse de um único chão", "Prisão que não prova", "Pecado que fica entre gente", "Viagem de ida e basta", "O Deus fechado em Isaque", "A vigia fica com as pedras do monte". Quem lê não entende o que a opção afirma. Uma errada precisa dizer uma coisa clara e falsa.

**3. Faltou caçar os outros defeitos.** O documento lista nove defeitos, e "só/sem" é apenas um deles. Achei por amostra uma errada que também está certa e que ficou sem troca: Gn 48:16, "quem livrou Jacó de todo o mal?", tinha a opção "O Deus dos pais Abraão e Isaque". O versículo 15 fala exatamente desse Deus. Leia cada opção contra o versículo e pergunte se ela também pode ser verdade. Esse é o defeito mais grave.

Daqui em diante:

- "Só/sem/apenas/nunca" numa opção que está clara e errada pode ficar. Troque apenas quando a palavra é o que denuncia a errada ou quando a frase fica forçada.
- Antes de gravar cada troca, leia a nova opção sozinha e confira: ela é falsa segundo o texto? Ela se entende sem o resto?

## Resultado da parada 2 (Êxodo a Rute)

Você trocou 58 opções em 1.218 perguntas. A maioria das trocas está boa, mas foram poucas: numa amostra de 45 perguntas que você não tocou, achei 6 com defeito. Refiz 16 opções à mão, entre as suas e as que ficaram para trás.

Trocas suas que eu refiz:

- "Faraó é quem escolhe o nome eterno" (Êx 3): absurda; ninguém escolhe essa.
- "O nome fica no palácio", "Israel mostra o poder" (Êx 9:16 com Rm 9:17), "A nuvem fica no Egito" (Êx 29:45 com Ap 21:3), "O beijo vence o apego" (Rt 1:14 com Pv 18:24): enigma.
- "O novilho fica fora da tenda" (Lv 4:5 com Hb 9:7): é verdade em Lv 4:12; a errada ficou certa.
- "Jefté luta por conta sua": português estranho.

Defeitos que ficaram sem troca:

- Jz 7:9: "Calem pois Pura manda", "Fuja pois nada foi dado". Enigma, e Pura aparece no versículo 10, quase certa.
- Jz 4:14: "Sísera sem medo", "Sem dia marcado". Não dizem nada.
- Js 23:3: "Descanso apaga a memória". Js 2 com Hb 11:31: "Raabe rejeita". Frases sem sentido completo.
- Êx 33:14: "Mandará só um anjo sem presença". Forçada.

O defeito que mais sobra é a frase curta que não afirma nada claro. Teste cada opção errada assim: se alguém lê só ela, entende o que ela diz? Ela é falsa segundo o texto? Se não passar nos dois, troque. Não tenha medo de trocar: numa trilha típica, uma em cada oito perguntas tem alguma opção assim.

## Resultado da parada 3 (1 Samuel a Ester)

Você trocou 50 opções, quase todas de Conectar. As trocas estão boas: viraram frases claras e falsas, e nenhuma ficou certa. Numa amostra de 50 perguntas que você não tocou, só uma tinha defeito, e pequeno. Essas trilhas já estavam em melhor estado, então trocar pouco aqui foi certo. Não refiz nada.

Um cuidado para as próximas: em Conectar, quando a certa é curta e sem verbo ("Fuga pela janela"), prefira uma errada no mesmo molde ("Fuga pelo telhado") a uma frase longa ("Mical entrega Davi aos guardas"). Se só a certa tem o molde curto, o jogador acerta pela forma.

## Resultado da parada 4 (Jó e Salmos)

Você trocou 32 opções, todas de Conectar. Na amostra das perguntas que você não tocou, só 2 em 50 tinham defeito; essas trilhas estavam em bom estado.

O problema desta parada veio do meu conselho anterior, e corrijo aqui. Para seguir o "molde curto", você encurtou frases que já estavam claras, e várias viraram enigma:

- "Jó explica o trovão de Deus" virou "Explicação do trovão".
- "Deus cala sobre o cavalo" virou "Silêncio sobre o cavalo".
- "Desistência total" virou "Medo além da pele".
- "Céu vazio" virou "O céu dá a ordem".
- Também ficaram enigma "Céus baixos como nós", "Justiça que acusa Deus" e "Ira santa de noite".

Refiz 10 opções à mão.

**Regra certa: clareza vem antes do molde.** Uma errada clara e falsa nunca deve ser trocada só para ficar no molde da certa. O molde curto só vale para uma errada que você já vai trocar por outro motivo; nesse caso, se der para escrever curta e clara, prefira curta. Se curta ela fica enigmática, escreva a frase inteira.

## Resultado da parada 5 (Provérbios a Lamentações)

Você trocou 10 opções em 1.230 perguntas, todas de Conectar, só em Provérbios e Isaías. Eclesiastes, Cânticos, Jeremias e Lamentações ficaram sem troca nenhuma. As 10 trocas estão boas. Mas numa amostra de 55 perguntas que você não tocou, achei 7 com defeito, e refiz 6:

- Pv 8:27 com Jo 1:3: "O abismo prepara os céus" (enigma).
- Pv 12:18 com Ef 4:29: "Cura que fere o ouvinte" (enigma).
- Is 11:1: "Espírito brota do tronco" (quase certa, porque o contexto fala do Espírito).
- Jr 7:2: "As portas fecham a casa do Senhor" (enigma).
- Jr 37:5 com Sl 146:3: "O filho do homem é salvação" (para um cristão, pode soar verdadeira).
- Ec 4:9: "São melhores dois porque ninguém cai" (o versículo 10 diz quase isso).
