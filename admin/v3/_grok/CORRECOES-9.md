# Correções, rodada 9: opções erradas que se descartam sem ler

As rodadas 7 e 8 deixaram as 66 trilhas -cap em zero no conferidor. Uma amostra lida à mão mostrou que nenhuma resposta certa está errada, mas que muitas **opções erradas** são tão absurdas que dá para acertar sem ler o versículo. Na amostra, metade das perguntas de Conectar e metade das de Escolha se resolvem só por eliminação.

Esta rodada tem duas partes:

- **Parte A, com lista:** 466 erros que o conferidor agora barra. Estão em `manual/correcoes/`.
- **Parte B, sem lista:** ler as opções erradas de Escolha, Conectar e Completar e trocar as que se descartam sem ler. O conferidor não consegue achar essas, então eu confiro por amostra.

## Parte A: o que o conferidor agora barra (466)

1. **No Conectar, a opção certa é bem mais longa que as outras (431).** Exemplo: "Levitas no serviço santo" contra duas opções curtas. Escreva distratores do mesmo tamanho. Se a certa estiver comprida demais, pode encurtá-la, sem mudar o sentido.
2. **No Completar, só a certa tem maiúscula (35).** Exemplo: "Espírito" contra "medo" e "anjo". Escreva os distratores com a mesma forma: "Espírito" com "Anjo" e "Medo", ou ache outra palavra.

## Parte B: opção errada que se descarta sem ler

Leia, em cada cena, as perguntas de **Escolha** (`choice`), **Conectar** (`connect`) e **Completar** (`complete`). Para cada opção errada, pergunte: alguém que **não leu** o versículo descartaria esta opção? Se sim, troque.

### O que é ruim

- **Absurdo ou contra a fé:** "O azeite para porque Deus se cansa", "Deus teme os reis", "Os reis vencem Deus".
- **De outra história ou de outro assunto:** "Coluna de fogo" e "Maná no deserto" num Conectar entre Êxodo 20 e Romanos 13, que é sobre os mandamentos; "Rio do templo" e "Porta fechada" num Conectar sobre Gogue.
- **Exagero que ninguém marcaria:** "Sem roupa nenhuma", "O maná ainda cai hoje", "Vender o justo é lícito", "Adorar o ferro".
- **Palavra que não cabe na frase do Completar:** "Pressa e descuido" para o que a obra do Senhor revela; "fiel Assassino".

### O que é bom

Um erro que um leitor desatento cometeria de verdade:

- **Troca quem fez o quê:** "Ana pede desculpas por ter bebido vinho", quando foi Eli quem a acusou.
- **Confunde com outro detalhe do mesmo trecho:** em Números 34:6–7, "É somente o limite norte da terra".
- **Inverte causa e efeito, ou tira a conclusão errada da parte certa:** "A vida dos irmãos depende de os apóstolos não sofrerem".
- **Fica no mesmo assunto, mas o versículo desmente:** "Pão que só enche a barriga" no Conectar entre o maná e João 6:35.

O distrator tem que estar **errado** para quem leu o versículo. Só uma opção pode ser a certa. Ele também precisa ter o mesmo tamanho e a mesma forma da certa: no Completar, mesmo gênero, mesmo número, mesma maiúscula e mesma classe de palavra.

Nem toda opção precisa mudar. Mantenha as que já são boas. Se mudar um distrator, reescreva o `feedbackWrong` dele: diga por que está errado, com o que o versículo diz.

## O que pode e o que não pode

- Pode mudar: o texto das opções **erradas** e o `feedbackWrong` delas. Na Parte A do Conectar, pode encurtar a opção certa sem mudar o sentido.
- Não pode mudar: `question`, `correctOptionId`, `hint`, `verseRef`, `evidence`, `evidenceSpan`, o `study`, nem as perguntas de Verdadeiro ou falso, Toque e Ordenar.
- Não mexa em `cenas/`, `questions_v3.json`, `studies_v3.json`, `respostas-molde/` nem `admin/scripts/`.
- Não faça commit e não publique.

## Ordem

Siga a ordem da Bíblia, que é a ordem em que o app mostra as trilhas. **Pare para revisão depois de Gênesis.** Depois, pare a cada 10 trilhas.

| # | Trilha | Lista | Perguntas para ler | # | Trilha | Lista | Perguntas para ler |
|---|---|---|---|---|---|---|---|
| 1 | genesis-cap | 17 | 504 | 34 | naum-cap | 0 | 36 |
| 2 | exodo-cap | 17 | 396 | 35 | habacuque-cap | 0 | 36 |
| 3 | levitico-cap | 13 | 270 | 36 | sofonias-cap | 0 | 36 |
| 4 | numeros-cap | 9 | 342 | 37 | ageu-cap | 0 | 27 |
| 5 | deuteronomio-cap | 13 | 360 | 38 | zacarias-cap | 14 | 153 |
| 6 | josue-cap | 2 | 198 | 39 | malaquias-cap | 0 | 45 |
| 7 | juizes-cap | 12 | 216 | 40 | mateus-cap | 6 | 306 |
| 8 | rute-cap | 1 | 45 | 41 | marcos-cap | 2 | 189 |
| 9 | 1samuel-cap | 7 | 333 | 42 | lucas-cap | 1 | 261 |
| 10 | 2samuel-cap | 4 | 252 | 43 | joao-cap | 2 | 225 |
| 11 | 1reis-cap | 12 | 225 | 44 | atos-cap | 3 | 306 |
| 12 | 2reis-cap | 5 | 270 | 45 | romanos-cap | 3 | 180 |
| 13 | 1cronicas-cap | 14 | 216 | 46 | 1corintios-cap | 1 | 180 |
| 14 | 2cronicas-cap | 11 | 324 | 47 | 2corintios-cap | 1 | 153 |
| 15 | esdras-cap | 6 | 99 | 48 | galatas-cap | 2 | 72 |
| 16 | neemias-cap | 4 | 99 | 49 | efesios-cap | 6 | 72 |
| 17 | ester-cap | 3 | 90 | 50 | filipenses-cap | 2 | 54 |
| 18 | jo-cap | 17 | 405 | 51 | colossenses-cap | 2 | 54 |
| 19 | salmos-cap | 117 | 1485 | 52 | 1tessalonicenses-cap | 3 | 54 |
| 20 | proverbios-cap | 13 | 333 | 53 | 2tessalonicenses-cap | 2 | 36 |
| 21 | eclesiastes-cap | 0 | 126 | 54 | 1timoteo-cap | 2 | 72 |
| 22 | canticos-cap | 0 | 90 | 55 | 2timoteo-cap | 0 | 54 |
| 23 | isaias-cap | 37 | 693 | 56 | tito-cap | 0 | 36 |
| 24 | jeremias-cap | 21 | 549 | 57 | filemom-cap | 0 | 18 |
| 25 | lamentacoes-cap | 1 | 54 | 58 | hebreus-cap | 0 | 135 |
| 26 | ezequiel-cap | 23 | 459 | 59 | tiago-cap | 0 | 54 |
| 27 | daniel-cap | 4 | 135 | 60 | 1pedro-cap | 3 | 54 |
| 28 | oseias-cap | 11 | 144 | 61 | 2pedro-cap | 0 | 36 |
| 29 | joel-cap | 0 | 36 | 62 | 1joao-cap | 3 | 54 |
| 30 | amos-cap | 2 | 99 | 63 | 2joao-cap | 0 | 18 |
| 31 | obadias-cap | 0 | 18 | 64 | 3joao-cap | 1 | 18 |
| 32 | jonas-cap | 1 | 45 | 65 | judas-cap | 0 | 18 |
| 33 | miqueias-cap | 2 | 81 | 66 | apocalipse-cap | 8 | 243 |

## Ao terminar cada trilha

Rode `node admin/scripts/v3_manual.mjs conferir --trail <trilha>-cap` até zerar. O nome tem sempre `-cap`. No fim, avise quantas opções você trocou na Parte B.
