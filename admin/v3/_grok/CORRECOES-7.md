# Correções, rodada 7: as trilhas que já estão no app

## Antes de tudo: o que deu errado em 2 Samuel

A amostra de 2 Samuel **não passou**. O conferidor zerou, mas porque você achou outro atalho:

1. **Dica que é uma frase do versículo.** Em vez de pista, você colou outra frase do verso: "Todos os homens de Israel se desviaram de Davi e seguiram Seba.", "Que tenho eu a ver com vocês.", "Acompanhados pelo som das trombetas." Isso não aponta nada e não ajuda a achar a resposta. Foram 295 dicas assim.
2. **Distrator inchado com palavra vazia.** Para igualar o tamanho, você encheu as opções erradas: "sem **nenhuma** aliança", "**de novo** a Gesur", "**da parte** de Joabe", "merecia **mesmo** morrer **ali**". O pedido proibia isso.

O conferidor agora barra a dica que é uma frase copiada do versículo. O distrator inchado eu leio à mão: se aparecer de novo, a trilha volta inteira.

Além disso, 16 das 28 cenas de 2 Samuel são de molde, com perguntas como "o relato elimina qualquer relação de causa ou sequência", "Ordene o encadeamento do episódio" e "toque o marcador de resultado". Essas não têm conserto: são **reescritas do zero**, como nas rodadas 1 a 5.

### 2 Samuel, de novo

- **16 cenas para reescrever:** os pedidos estão em `admin/v3/2samuel-cap/manual/refazer/`. Siga `admin/v3/_grok/MENSAGEM.md` como nas trilhas refeitas: um JSON por cena em `manual/respostas/<cena>.json`.
- **12 cenas para corrigir:** a lista está em `admin/v3/2samuel-cap/manual/correcoes/`. Quase tudo é dica copiada do versículo: escreva pistas de verdade.

Rode `node admin/scripts/v3_manual.mjs conferir --trail 2samuel-cap` até aparecer "28 cena(s) válidas agora" e **pare para revisão**. Só depois siga para as outras 47.

**Resultado: 2 Samuel aprovada e juntada.** As 16 cenas reescritas ficaram boas. Dois pontos ainda precisaram de ajuste:

- **Distrator sinônimo da certa no Completar:** "às ___" com furtadelas certa e escondidas/ocultas erradas; "agi de forma muito ___" com louca certa e tola errada. Essas opções também estão certas. O distrator do Completar precisa estar **errado** no verso, não só ser outra palavra.
- **"Repare o termo" → "Repare no termo".** Repare pede "em".

Nas 12 cenas para corrigir, as respostas tinham perguntas velhas de Toque e Conectar, e as dicas foram escritas para essas respostas erradas. Eu corrigi. Nas 47 trilhas abaixo, as respostas já batem com o que está no app, então esse problema não se repete.

**Resultado de Ezequiel, Êxodo e Jó: quase lá.** As dicas novas apontam para o versículo, as respostas certas não mudaram e as opções certas da Escolha encolheram sem inchar os distratores. Um problema volta para você:

- **Fórmula nas dicas do Ordenar.** 77 dicas seguem o mesmo molde: "Siga quem age e o efeito que essa ação produz", "Siga o aviso e o efeito que ele produz", "Siga a norma que limita e o efeito que ela produz no juízo". São 31 em Ezequiel, 27 em Êxodo, 7 em Jó e 12 em 2 Samuel. Uma frase que serve para qualquer sequência não ajuda a montar esta. O conferidor agora barra "e o efeito". Diga com palavras do trecho o que puxa uma peça para a outra. Exemplos:
  - Ezequiel 11:19, peças "um só coração / espírito novo / tirar o coração de pedra": em vez de "Siga o que é concedido e a troca que isso realiza", escreva "Primeiro o que Deus dá; a pedra sai por último."
  - Êxodo, peças "pão no deserto / a rocha aponta para Cristo / Hebreus retoma o Sinai": escreva "Do deserto para os escritos que olham para trás."
  Não troque por outra fórmula ("e o resultado que", "e o que isso causa"): a fórmula nova também volta.
- **Na Escolha, a certa não pode ter forma diferente das outras.** "390 dias" contra "Doze", "Quarenta" e "Sete" entrega a resposta pela unidade. Ou todas levam "dias", ou nenhuma leva. Esta eu já corrigi.

As correções estão em `manual/correcoes/` de 2samuel-cap (8 cenas), ezequiel-cap (21), exodo-cap (15) e jo-cap (6).

**Resultado de Juízes, Provérbios e Atos (e da volta das quatro anteriores): aprovadas e juntadas.** Eu mesmo corrigi três coisas. Não repita nenhuma delas nas próximas trilhas:

- **Fórmula com outra palavra.** 10 dicas trocaram "o efeito" por "a consequência" ou "o desfecho" ("Siga o que irrompe e a consequência para quem se move"). O conferidor agora barra as três.
- **Dica que entrega a ordem.** "Siga a acusação; a peleja no Jordão precede a morte." e "o nazireu vem antes de livrar Israel" dizem a sequência inteira. Dizer o que vem antes ou depois de uma peça é proibido.
- **Distrator absurdo no Completar.** Quando você mudou a lacuna de lugar, as opções erradas viraram nomes e números que não cabem na frase: "fazer ___" com Faraó e Egito; "ninguém pode ver a minha face e ___" com Arão e Sinai; "os jebuseus que ___ em Jerusalém" com Hebron e três. O próprio feedback admitia ("Não é uma pessoa"). Foram 17. O distrator precisa ser da mesma classe da certa (verbo com verbo, coisa com coisa), caber na frase e estar errado. Se mudar a lacuna, troque também os distratores.

**Resultado de Josué a Apocalipse: aprovadas, com uma checagem nova.** Os três atalhos da nota anterior não voltaram: nada de "consequência", nenhuma dica que entrega a ordem, distratores do Completar da mesma classe. Ficou um problema, e agora o conferidor o barra:

- **Dica que reescreve a pergunta.** "Em Romanos 14:2, quem é débil na fé come apenas legumes." com a dica "Note o que o débil na fé come."; "Em Amós 9:14, que verbo abre a promessa sobre a sorte de Israel?" com "Note o verbo da promessa sobre a sorte de Israel." A dica não pode ser a pergunta dita de outro jeito. Ela tem que trazer algo do versículo que a pergunta não diz: o que vem perto, um contraste, uma imagem. Apontar um lugar ("entre o querer e o efetivar", "logo depois de feriu") continua valendo.

A checagem pegou essas dicas também nas trilhas já aprovadas e nas que faltam. Por isso as listas em `manual/correcoes/` foram refeitas para todas as 48 trilhas desta rodada. Além disso, no Completar, a certa com maiúscula ("Pregador") contra erradas em minúscula ("sábio", "tolo") entrega a resposta: todas as opções devem ter a mesma forma.

## As outras 47 trilhas

São 47 trilhas que já estão publicadas no app e nunca passaram pela refação. As perguntas são boas, mas falham nas checagens de qualidade: são 2.270 erros.

**Aqui você corrige, não reescreve.** Mexa só no que o erro aponta. A pergunta, a resposta certa, os versículos e o estudo ficam como estão.

## Onde estão os erros

A lista de cada cena está em `admin/v3/<trilha>/manual/correcoes/<cena>.txt`. A resposta que você corrige é `admin/v3/<trilha>/manual/respostas/<cena>.json`.

Todas as respostas já estão lá. Não crie nem apague arquivo.

## Os tipos de erro

### 1. Dica genérica (1.031)

É uma dica que serve para qualquer pergunta. As mais comuns:

- "Procure no versículo o trecho pedido."
- "Veja o fim do versículo." / "Leia o fim do versículo."
- "É a primeira palavra do versículo."
- "Siga a ordem do texto."
- "Compare com o versículo."
- "Nomeie a ligação entre os textos."

Aponte algo **deste** versículo: uma palavra, uma pessoa, uma ideia, sem entregar a resposta. Exemplos:

- "Veja por quem Davi pranteia."
- "Repare no que o fogo não consome."
- No Conectar: "Veja que promessa os dois textos repetem."

Não vale pôr uma palavra entre aspas numa dica genérica, como em "Procure 'luz' no versículo". O conferidor ignora as aspas.

**Também não vale copiar uma frase do versículo como dica.** A dica diz com suas palavras onde olhar. Apontar um trecho continua valendo, como em "Lembre os oficiais de Hadadezer."

### 2. Opção certa da Escolha bem mais longa (595)

Quem não sabe a resposta acerta escolhendo a opção mais longa. Exemplo de Êxodo 8:22:

- ✓ "Separá-la para não haver moscas"
- "Queimá-la com fogo"
- "Entregá-la a Faraó"
- "Afogá-la no Nilo"

Deixe as opções do mesmo tamanho. Encurte a certa ("Poupá-la das moscas") ou escreva distratores mais completos e ainda plausíveis ("Entregá-la aos magos de Faraó").

- Não encha a opção com palavras vazias, como "de modo geral", "nenhuma", "de novo", "mesmo" ou "ali". O distrator mais longo precisa dizer algo a mais, e algo plausível.
- Na dúvida, encurte a certa.
- A certa continua certa, as erradas continuam erradas.
- Se mudar uma opção, ajuste o `feedbackWrong` dela.

### 3. Dica do Ordenar que lista as peças (378)

É a mesma regra da rodada 6. A dica fala da relação entre as peças: causa, consequência, contraste, pedido e resposta.

- Não nomeie as peças, nem com sinônimos, rótulos ou números de versículo.
- Não diga qual vem primeiro ou qual fecha.
- No Ordenar que monta um versículo, "Siga a ordem do texto." é genérica. Aponte algo da frase, como "Siga o sujeito até o que ele faz."

### 4. Dica que só repete a pergunta (130)

Exemplos: "O que Davi faz?", "O que fecha a cena?". Troque por uma pista do versículo, como no tipo 1.

### 5. Resposta do Completar aparece em outro ponto (120)

A palavra escondida aparece de novo na frase ou na pergunta, e quem lê copia. Esconda outra palavra do mesmo versículo, ou corte a frase para a repetição sair.

- O texto do versículo continua palavra por palavra.
- Ajuste as opções e o feedback para a palavra nova.

**Resultado final: rodada 7 fechada.** As 48 trilhas estão em zero e juntadas. Dois atalhos novos eu corrigi à mão, e eles estão descritos no começo de `CORRECOES-8.md`: 16 dicas de Ordenar no molde "X e o que essa X faz" e uns 45 distratores do Completar que não cabiam na frase. A próxima rodada está em `CORRECOES-8.md`.

## O que não pode

- Nas 47 trilhas, não mude `question`, `correctOptionId` nem `correctOrder`, exceto no tipo 5. Também não mude `verseRef`, `evidence` nem o `study`.
- Não mexa em `cenas/`, `questions_v3.json`, `studies_v3.json`, `respostas-molde/` nem `admin/scripts/`.
- Não faça commit e não publique.

## Ordem

Depois de 2 Samuel aprovada, siga nesta ordem:

| # | Trilha | Erros | # | Trilha | Erros |
|---|---|---|---|---|---|
| 1 | ezequiel-cap | 268 | 25 | lamentacoes-cap | 22 |
| 2 | exodo-cap | 230 | 26 | 1joao-cap | 22 |
| 3 | jo-cap | 227 | 27 | tito-cap | 20 |
| 4 | juizes-cap | 181 | 28 | 2tessalonicenses-cap | 18 |
| 5 | proverbios-cap | 100 | 29 | sofonias-cap | 15 |
| 6 | atos-cap | 98 | 30 | habacuque-cap | 14 |
| 7 | josue-cap | 86 | 31 | malaquias-cap | 13 |
| 8 | romanos-cap | 85 | 32 | jonas-cap | 13 |
| 9 | 1timoteo-cap | 83 | 33 | joao-cap | 12 |
| 10 | eclesiastes-cap | 80 | 34 | 3joao-cap | 12 |
| 11 | 2corintios-cap | 75 | 35 | mateus-cap | 11 |
| 12 | canticos-cap | 63 | 36 | 1pedro-cap | 11 |
| 13 | amos-cap | 50 | 37 | tiago-cap | 10 |
| 14 | 1corintios-cap | 50 | 38 | naum-cap | 10 |
| 15 | apocalipse-cap | 49 | 39 | joel-cap | 9 |
| 16 | efesios-cap | 44 | 40 | filemom-cap | 9 |
| 17 | filipenses-cap | 41 | 41 | marcos-cap | 7 |
| 18 | 1tessalonicenses-cap | 41 | 42 | lucas-cap | 7 |
| 19 | miqueias-cap | 29 | 43 | judas-cap | 7 |
| 20 | galatas-cap | 29 | 44 | obadias-cap | 6 |
| 21 | hebreus-cap | 26 | 45 | 2joao-cap | 6 |
| 22 | 2timoteo-cap | 26 | 46 | ageu-cap | 3 |
| 23 | daniel-cap | 25 | 47 | 2pedro-cap | 3 |
| 24 | colossenses-cap | 24 | | | |

Pare para revisão depois de Ezequiel, Êxodo e Jó, as três maiores.

## Ao terminar cada trilha

Rode `node admin/scripts/v3_manual.mjs conferir --trail <trilha>-cap` até zerar. O nome tem sempre `-cap`: sem ele, o comando cai na trilha antiga.

No fim de cada trilha, avise quantos erros sobraram e se algum caso não deu para resolver sem mudar a pergunta.
