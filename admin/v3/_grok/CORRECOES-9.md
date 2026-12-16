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

## Resultado de Gênesis: aprovada e juntada

Você seguiu as regras: só mudaram opções erradas e o `feedbackWrong` delas. Foram 320 distratores trocados em 223 das 459 perguntas, e a maioria ficou boa. Exemplos:

- "rio" no lugar de "prado": as vacas sobem do rio, mas pastam no prado;
- "Hamor, o heveu, pai daquele príncipe" para quem era Siquém;
- "Coração mau do homem" no Conectar entre Gênesis 8:21 e Efésios 5:2: está em Gênesis, mas não é o que liga os dois.

**O problema novo é o contrário do antigo: distrator que o versículo também sustenta ou que é sinônimo da certa.** Assim, a pergunta fica com duas respostas certas. Corrigi 16 à mão. Exemplos:

- "Mar ___" com Salgado certa e **Morto** errada: é o mesmo mar.
- "vai a ___" com Padã-Arã certa e **Harã** errada: Labão morava em Harã.
- "serão ___ em uma terra que não lhes pertence" com peregrinos certa e **escravos** errada: Gênesis 15:13 também diz que serão escravizados.
- "ouviu seu ___" com clamor certa e **gemido** e **pranto** erradas: são sinônimos.
- "cuidar de seus ___" com afazeres certa e **negócios** errada: sinônimo.
- "lavará as suas vestes no ___" com vinho certa e **sangue** errada: o mesmo verso diz "sangue das uvas".
- "Para a casa de quem Jacó partiu?" com **"De Betuel, pai de sua mãe"** errada: Gênesis 28:2 manda ir justamente "à casa de Betuel".

Antes de fechar cada distrator, pergunte: **alguém que leu o versículo e o capítulo poderia defender esta opção?** Se puder, troque.

Também apareceram 12 distratores só alongados com palavras a mais ("Sábios sabem tudo" → "Os sábios já sabem tudo"). Na Parte A, o distrator novo tem que ser outro erro, não o mesmo erro alongado.

## Resultado de Êxodo a 1 Reis: aprovadas e juntadas

As 10 trilhas seguiram as regras: nenhuma mudança fora do permitido. Foram cerca de 1.090 distratores trocados (301 de Escolha, 365 de Completar, 427 de Conectar), e os 12 encurtamentos da certa no Conectar de Levítico mantiveram o sentido. A regra do "alguém poderia defender?" pegou: os sinônimos quase sumiram. Corrigi 20 opções em 17 perguntas. Os tipos de problema:

- **Outra parte do mesmo texto também sustenta a opção.** Exemplos:
  - Êxodo 24:6: "metade do sangue sobre o ___" com **povo**. Êxodo 24:8 asperge a outra metade sobre o povo.
  - Êxodo 29:42: "o ___ contínuo" com **incenso**. Êxodo 30:8 diz "incenso contínuo".
  - Levítico 8:20 com **cauda**. Levítico 8:25 queima a cauda.
  - Números 34:7 com **Zifrom**. Números 34:9 leva o mesmo limite até Zifrom.
  - Josué 3:11 com **os valentes das tribos do leste**. Josué 4:12 diz que eles passaram adiante.
  - Números 6:25 com **"Te guarda no caminho"**. Números 6:24 diz "te guarde".
  - Provérbios 17:15 no Conectar com **"Ímpio tratado como justo"**. É o próprio versículo.
- **A opção já aparece no modelo, ao lado da lacuna:**
  - "Meribá e ___" com **Meribá**.
  - "com a tua ___ falaste e com a tua mão" com **mão**.
- **Gênero errado:** "deixaram viver os ___" com **hebreias** e **filhas**. Elas se descartam pela gramática.
- **Duas erradas sinônimas entre si:** em 4 Completar de 1 Samuel, as opções eram **porém** e **contudo** juntas. Se uma fosse certa, a outra também seria, então as duas se descartam e sobra a certa. Troquei **contudo** por **logo**.
- **Opção sem sentido:** "Ficaria três dias", "Seria expulso só".

**Para as próximas trilhas, há um aviso novo: não use "só", "sem", "apenas", "nunca" como atalho para criar a opção errada.** No banco juntado, 19 a 22% das opções erradas de Escolha e Conectar têm uma dessas palavras, contra 4 a 5% das certas. O jogador aprende a descartar a opção com "só". Na Parte B, prefira o erro concreto (outro nome, outro número, outro lugar, a ordem invertida) ao "X sem Y" e ao "só X".

## Resultado de 2 Reis a Eclesiastes: 8 aprovadas, Provérbios e Eclesiastes voltam

Nenhuma mudança fora do permitido. O aviso do "só/sem" pegou: nas opções novas, só 0,2% têm essas palavras. As 8 trilhas de 2 Reis a Salmos foram aprovadas e juntadas, depois de 21 correções à mão. Os problemas foram os mesmos de antes:

- **Sinônimo da certa:**
  - pisadas e pegadas;
  - destra e mão;
  - floresta e selva;
  - fatigados e saturados;
  - santuário e tabernáculo;
  - dispersos e cativos.
- **Duas erradas sinônimas juntas:** honra e glória; Então e Depois.
- **Opção que o próprio versículo também diz:**
  - Salmos 144:9: "Com um cântico novo".
  - Salmos 126:6: "semeia".
  - Salmos 100:4: "Com hinos de louvor".
  - Salmos 132:10: "Do teu ungido".
- **Opção que outra tradução usa no lugar da certa:**
  - "excelência da sua grandeza" (Salmos 150:2);
  - "prêmio" no lugar de castigo (Salmos 91:8).

**Provérbios e Eclesiastes voltam para você.** Ao tirar o "só", você enfeitou a opção errada com palavras soltas. Exemplos:

- "O ouro do cofre";
- "A graça do espelho basta";
- "A ira do vizinho";
- "Votar para enfeitar a festa";
- "Esperança adiada alegra o mercado".

Isso aconteceu em 107 das 220 opções novas de Provérbios e em 25 das 61 de Eclesiastes. Essas opções continuam fáceis de descartar sem ler: o jogador vê que palácio, praça e ouro não têm nada a ver com o versículo. A lista está em `CORRECOES-9-pv-ecl.md`, mas ela é só um ponto de partida: releia todas as opções que você trocou nessas duas trilhas. A opção errada boa é um erro de leitura do próprio trecho: inverter quem faz o quê, trocar a causa pela consequência, usar uma palavra do versículo no lugar errado.

Também em Provérbios: o encurtamento da certa em `cam-pvc-26-nao-respondas-ao-tolo-06` mudou o sentido. "Não ser sábio a si mesmo" não é "aos próprios olhos". Use "Não ser sábio aos próprios olhos".

## Resultado de Cânticos a Obadias: 4 aprovadas, 8 voltam

Nenhuma mudança fora do permitido nas 12 trilhas. O "só/sem" sumiu. Os enfeites de Provérbios e Eclesiastes caíram de 132 para 7.

**Aprovadas e juntadas:** Cânticos, Lamentações, Joel e Obadias, depois de 3 correções à mão:

- Cânticos 4:6: a opção errada "Antes" é o que a ARA diz ("Antes que refresque o dia"). Agora é "Desde".
- Obadias 1:16: a opção errada "Até não existirem" é o que o versículo diz ("serão como se nunca tivessem sido"). Agora é "Com moderação".
- Joel 3: a opção certa tinha um erro de concordância, "Nações vizinhos desolam". Agora é "Nações vizinhas desolam".

Isaías também tinha "iníquidade" com acento. Já foi corrigido para "iniquidade".

### Regra nova no conferidor: no Completar, a opção errada não pode estar na frase

No Completar, a palavra certa **nunca** aparece em outro lugar da frase ou da pergunta. Isso vale para as 4.092 perguntas do banco. Então, se uma opção errada já aparece na frase, o jogador a descarta sem ler o versículo. Exemplos desta rodada:

- Ezequiel 16:8: "nudez" e "aba" como opções erradas, com a frase "estendi sobre você a aba do meu manto e cobri sua nudez".
- Ezequiel 11:19: "carne" como opção errada em "tirarei deles o coração de ___ e lhes darei um coração de carne".
- Amós 8:11: "sede" como opção errada, com "nem sede de água" na frase.

**Isso corrige um conselho meu.** Acima eu disse que um bom distrator é "usar uma palavra do versículo no lugar errado". Isso só vale para **Escolha** e **Conectar**. No **Completar**, a opção errada tem que ser uma palavra que **não está** na frase nem na pergunta. Também evite o singular ou plural de uma palavra que está na frase, como "ídolo" com "ídolos" ao lado. O conferidor não pega esse caso, mas ele também entrega a resposta.

O conferidor agora barra isso. Erros por trilha:

| Trilha | Erros |
|---|---|
| Ezequiel | 58 |
| Provérbios | 16 |
| Isaías | 13 |
| Daniel | 8 |
| Oseias | 7 |
| Jeremias | 4 |
| Amós | 2 |
| Eclesiastes | 2 |

As trilhas já juntadas também têm esse erro, em perguntas que a rodada 9 não mudou. Corrija também estas:

| Trilha | Erros |
|---|---|
| Gênesis | 12 |
| 2 Crônicas | 9 |
| Êxodo | 6 |
| 1 Reis | 4 |
| 1 Samuel | 2 |
| 2 Reis | 2 |
| Josué | 2 |
| Juízes | 2 |
| 2 Samuel | 1 |
| Levítico | 1 |
| Rute | 1 |
| Salmos | 1 |

As próximas trilhas da ordem também têm. O conferidor vai mostrar quando você chegar nelas.

### Outros pontos

- **Enfeites que sobraram em Provérbios:**
  - "Para caminhar até a esquina dela";
  - "A insensatez é a coroa dos sábios";
  - "A indignação do rei";
  - "Prata e ouro medem a bênção";
  - "Prata no lugar da palavra";
  - "A prata já está achada".
- **O mesmo molde de conectivos em várias perguntas:**
  - Daniel repete [senão, antes] e [embora, quando] em vários Completar.
  - Amós repete [Portanto, Talvez, Então]. "Portanto" e "Então" são quase sinônimos.
  - Escolha conectivos que mudem o sentido da frase e varie de uma pergunta para outra.
- **Ezequiel 31:4:** a opção errada "Os ribeiros" é quase o que o versículo diz ("enviava os seus regatos"). Troque por algo que o versículo não diga.

## Resultado das 8 devolvidas, da varredura e de Jonas a Marcos: 30 aprovadas

Nenhuma mudança fora do permitido. Todas as 30 trilhas zeraram no conferidor e foram aprovadas e juntadas:

- as 8 que voltaram;
- as 12 trilhas já juntadas que você varreu;
- as 10 trilhas novas, de Jonas a Marcos.

Os enfeites de Provérbios sumiram e Ezequiel 31:4 foi corrigido.

Corrigi 58 opções à mão:

- **Sinônimo da certa, ou palavra que o versículo também aceita:**
  - "fidelidade" no lugar de justiça (Provérbios 10:2);
  - "paz" no lugar de justiça (Provérbios 16:8; em 17:1 o versículo diz "tranquilidade");
  - "invocardes" no lugar de buscardes (2 Crônicas 15:2);
  - "face" no lugar de testa (2 Crônicas 26:19);
  - "árdua" e "pesada" no lugar de servil (Levítico 23:21);
  - "fugitivo" no lugar de homicida (Josué 20:5);
  - "donos" no lugar de pastores (Gênesis 47:3);
  - "pulso" no lugar de fôlego (Habacuque 2:19);
  - "fundo" no lugar de interior (Mateus 23:26);
  - "depois" no lugar de novamente (Marcos 8:25);
  - "Doentio" no lugar de Enganoso (Jeremias 17:9);
  - "árvore" no lugar de erva (Jeremias 17:6);
  - "grandeza" no lugar de beleza (Ezequiel 31:8);
  - "pastor" no lugar de ungido para Ciro (Isaías 44:28 chama Ciro de pastor).
- **A palavra errada é a mesma palavra que já está na frase, só no singular:** em Provérbios 17:1, "iguaria" e "contenda", com "iguarias e contendas" na frase. Em Daniel 1:16, "vinhos" e "manjares", com "vinho" e "iguarias" na frase.
- **"Talvez" como conectivo:** apareceu em 5 perguntas de Miqueias e em 1 de Amós. Ninguém marca "Talvez" para começar uma frase da Bíblia. Troquei por conectivos que mudam o sentido.
- **Opção fora do assunto:**
  - "Entrega o dízimo às nações vizinhas" (Malaquias 3);
  - "Família vinda do sangue" e "Valor acima dos pardais" num Conectar entre Mateus 11:29 e Jeremias 6:16;
  - "Ao PEIXE pertence a salvação" (Jonas 2:9);
  - "esta água não vos será perdoada" (Isaías 22:14).

Na primeira troca, eu mesmo pus em 2 Crônicas 26:19 uma opção ("mão") que já estava na frase. O conferidor pegou.

Repare num molde que se repete em Escolha e Conectar: "por conta própria", "por um acaso", "à parte de". Ele não é proibido, mas varie.

O conferidor ainda aponta 57 erros "já aparece na frase" nas trilhas que faltam. Ao todo, 102 erros de qualidade, que incluem os da Parte A.

## Resultado de Lucas a Colossenses: 10 aprovadas

Nenhuma mudança fora do permitido. As 10 trilhas zeraram no conferidor e foram aprovadas e juntadas. O "Talvez" e o "só/sem" não voltaram.

Li todo Completar alterado e uma amostra de Escolha e Conectar. Corrigi 14 opções à mão:

- **Gênero errado:** as opções erradas estavam no feminino para falar de homens. Em Atos 5:32 e 22:15, "juízas", "juíza" e "mestra" para Paulo e os apóstolos. Em outra Travessia de Atos, "discípula" e "profetisa". O jogador as descarta pela concordância.
- **Sinônimo da certa:**
  - "honra" no lugar de glória (Lucas 17:15);
  - "letreiro" no lugar de título (João 19:19), palavra que outras traduções usam;
  - "peso" no lugar de jugo (Atos 15:10);
  - "Vingança" no lugar de Justiça (Atos 28:4);
  - "fim" no lugar de tempo (1 Coríntios 4:5).
- **Palavra que a doutrina também aceita:** "Igreja" em 1 Coríntios 12:12 ("assim também é Cristo"). A igreja é o corpo de Cristo.
- **Opção de outra classe ou de outra cena:**
  - "altares" num Completar cuja resposta é "ceifará pouco" (2 Coríntios 9:6);
  - "A igreja conclui a obra", copiada de Filipenses 1:6, num Conectar sobre Filipenses 2:15;
  - "O arado descreve uma aula de lavoura" (Lucas 9:62).

Na Escolha e no Conectar, muitas opções erradas só invertem a certa ("A lei produz a justiça", "Receber é maior bem-aventurança"). Isso é aceitável, mas prefira o erro de leitura do próprio trecho.

Faltam 15 trilhas. O conferidor aponta 38 erros nelas, 16 deles da regra "já aparece na frase".

## Resultado de 1 Tessalonicenses a Apocalipse: rodada 9 fechada

Nenhuma mudança fora do permitido. As 15 trilhas zeraram no conferidor e foram aprovadas e juntadas. Agora as 66 trilhas `-cap` estão em 0 no conferidor e passam no `validate --final`.

Corrigi 94 opções à mão. A maior parte é um molde novo das Pastorais: opções crípticas, abstratas, que não fazem sentido como frase. Exemplos:

- "A coluna guarda outro recado";
- "A casa guarda outro eixo";
- "O piscar troca a trombeta";
- "O ontem guarda o ensino";
- "A profecia troca as mãos";
- "O meio fica entre vários".

Foram 54 opções em 1 Timóteo, 18 em 2 Timóteo e 11 em 1 Tessalonicenses. O jogador descarta essas opções porque a frase não diz nada. Troquei por erros de leitura do trecho, como "Muitos mediadores entre Deus e homens", "Verbo com aparência de carne" e "Ressurreição sem trombeta".

Também corrigi:

- **Sinônimos da certa:**
  - "útil" e "reto" no lugar de bom (1 Tessalonicenses 5:21);
  - "bondade" no lugar de graça (2 Tessalonicenses 1:12);
  - "encargo" no lugar de ministério (2 Timóteo 4:5);
  - "garantia" no lugar de âncora (Hebreus 6:19);
  - "muralha" no lugar de porta (Hebreus 13:12);
  - "decretos" e "estatutos" no lugar de julgamentos (Apocalipse 16:7).
- **Opção que outro versículo também diz:**
  - "descer" (1 Tessalonicenses 4:16 diz que o Senhor descerá);
  - "noite" e "dor" em Apocalipse 22:3 (22:5 diz que não haverá noite, e 21:4 diz que não haverá dor).
- **Opção certa de Conectar que dizia o contrário do versículo:** em 2 Timóteo 2:4, "Foco em agradar o recruta". O soldado é que é o recruta: ele agrada a quem o alistou.

A rodada 9 está encerrada. Nada foi commitado nem publicado.

## Reanálise depois de fechar a rodada

**Checagens automáticas no banco todo:**

- Em 0 em todas as trilhas:
  - o merge bate com as respostas;
  - nenhuma pergunta, dica, versículo ou resposta certa mudou fora do permitido;
  - não há opções repetidas;
  - todo `feedbackWrong` cita a própria opção.
- Corrigido nas trilhas de rodadas anteriores:
  - 8 "Talvez" que ainda eram opção errada de conectivo;
  - 6 opções crípticas;
  - 1 Conectar encurtado que mudou o sentido: "oferta pobre" voltou a ser "oferta do pobre".

**Leitura independente:** dois revisores leram 220 perguntas sorteadas entre as que mudaram na rodada 9. Um apontou defeito em 21 de 110; o outro, mais rígido, em 42 de 110. Conferi tudo e corrigi 60 opções erradas e 4 respostas certas.

Os padrões que mais aparecem:

1. **No Completar, a opção errada contradiz o resto da frase:**
   - "Cantai ao Senhor, calai o seu nome";
   - "Bem-aventurado aquele que odeia ao Senhor e se alegra em seus mandamentos";
   - "Tu és o meu refúgio e a minha prisão";
   - "Eu te exaltarei porque me esqueceste".

   Dá para descartar sem ler o versículo, só lendo a frase. Aparece muito em Salmos.
2. **Frase sem sentido no Conectar:** "O nome incendia o santuário", "O reino se abre no leite", "Angústia aperta o livramento".
3. **Gênero ou classe errada:** "levaram à Egito"; "conforme a tua nome"; um substantivo onde a pergunta pede um verbo.
4. **Opção que também está certa ou é sinônimo:** "juízo" em Amós 5:14 (em Amós, juízo é justiça), "origem do poder" (2 Coríntios 4:7), "Avareza" entre 1 Timóteo 6 e Hebreus 13:5.

**Problemas de estrutura que vêm de antes da rodada 9 e não foram corrigidos:**

- Em 266 das 1.364 perguntas de Conectar contra um "Contexto", o texto do contexto repete a resposta certa. Exemplo: o contexto "A porta do oriente fica fechada" com a resposta "Porta permanece fechada". Corrigir exige mudar o `passageB.text`, que a rodada 9 não permitia.
- Em várias perguntas de Interpretação, a pergunta cobre um trecho, mas a passagem mostra um versículo só. A certa ou as erradas citam versículos que o jogador não leu.
- Em Ezequiel 36:22, o texto bíblico usado tem "vocês profanastes". O erro está no texto-fonte, não na pergunta.

## Passada 10: contextos e Completar

Esta passada foi feita sem o Grok. Nove revisores leram o banco e propuseram as trocas, e cada proposta foi conferida à mão antes de entrar.

**Contextos que entregavam a resposta.** Os 266 contextos foram reescritos. Cada um agora situa a cena (quem fala, onde, o que acontece) sem repetir a resposta certa.
- Exemplo: "A porta do oriente fica fechada" virou "Na visão do novo templo, o homem de bronze leva Ezequiel ao lado leste do santuário".
- Cinco contextos foram reescritos de novo à mão. Em Ezequiel 7:2 e Êxodo 19:10 o contexto ainda entregava a resposta; em Êxodo 3:15 a frase estava mal construída; Romanos 1:16 dizia que Paulo estava "a caminho de Roma"; 1 Crônicas 13:14 foi o quinto.
- A verificação automática encontra 0 de 1.364 contextos que repetem a resposta. Antes eram 266.

**Completar.** Foram lidas as 4.092 perguntas e trocadas 1.243 opções erradas em 65 trilhas.

| Defeito | Opções |
|---|---|
| A opção contradiz a própria frase | 816 |
| Gênero, número ou classe de palavra errada | 345 |
| Duas erradas com o mesmo sentido | 46 |
| A errada também está certa | 36 |

Exemplos de defeitos encontrados:
- "Este é o meu Filho aterrorizados"
- "Santo é o Desconhecido"
- "palavras da fumaça"
- "levaram à Egito"
- "esqueciu"

Cerca de 50 substitutas foram trocadas de novo porque ainda serviam de resposta. Exemplos:
- "sangue do Messias" no lugar de "Cordeiro";
- "abençoe de Jerusalém" no lugar de "Sião";
- "por culpa dos temores" no lugar de "por causa";
- "Então, homens" no lugar de "Portanto".

Outros acertos:
- Cinco cenas de Gênesis não têm arquivo em `manual/respostas` (gnc-01 a gnc-04 e boss-1). Nelas, a correção foi feita direto em `cenas/`.
- Em Marcos, três opções de Escolha eram as únicas da pergunta com ponto final. O ponto foi tirado.

**Resultado.** As 66 trilhas passam no conferir com 0 erros e no `validate --final`, e foram mescladas. O checker marca junk 0 e qualidade 0.

**O que ficou de fora:** a varredura completa de Escolha e Conectar, e as perguntas de Interpretação cuja passagem mostra um versículo só.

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
