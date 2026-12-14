# Correções, rodada 4: dicas em molde + Completar de Gênesis

## 1. Ester, Esdras, Neemias, Rute, Zacarias: dicas em molde

Na rodada 3, as dicas repetidas viraram um molde com uma palavra trocada entre aspas. Continuam servindo para qualquer pergunta:

- "Pense em quem ou no que se liga a “Mardoqueu”."
- "O sentido de “filhos” ajuda a escolher a palavra."
- "A palavra “Segundo” ajuda a entender o sentido."
- "Ligue a pergunta à ideia de “colocado” no versículo."
- "Pense no que combina com “Esdras” nesta frase."
- "Veja como “dispersas” se liga às outras ações."

O conferidor agora ignora a palavra entre aspas e barra o molde. Ficaram 362 dicas para reescrever:

| Trilha | Dicas | Cenas |
|---|---|---|
| ester-cap | 102 | 10 |
| esdras-cap | 121 | 11 |
| neemias-cap | 116 | 11 |
| zacarias-cap | 19 | 17 |
| rute-cap | 4 | 4 |

A lista de cada cena está em `admin/v3/<trilha>/manual/correcoes/<cena>.txt`.

Escreva cada dica à mão, olhando a pergunta e o versículo, como nas cenas de Gênesis:

- "Veja que tipo de animais Noé tomou."
- "Compare o que Deus diz do homem com o que ele promete."
- "Veja o que Estevão diz que Abraão não recebeu."

Não use script nem modelo de frase. Duas dicas não podem ter a mesma estrutura com só uma palavra trocada.

## 2. Gênesis: dica do Completar que define a palavra

Gênesis passou no conferidor e já está no banco, muito bom. Mas a regra 2 escapou em boa parte das dicas do Completar. A dica descreve a resposta, e com três opções isso entrega a palavra:

| Resposta | Dica de agora |
|---|---|
| harpa | "Pense num instrumento de cordas." |
| tenra | "Pense numa carne macia." |
| clamor | "Pense num grito de queixa." |
| Salgado | "Pense no mar de água muito salgada." |
| colheita | "Pense no que vem depois de plantar." |
| honestos | "Pense em sinceridade." |
| dureza | "Pense num tom áspero." |
| fome | "Pense na falta de comida." |
| príncipe | "Pense num título de nobreza." |

Revise a dica de todos os Completar de Gênesis, em `genesis-cap/manual/respostas/`. Se a dica define, descreve ou dá um sinônimo da palavra escondida, reescreva. A dica deve apontar o contexto, sem dizer o que a palavra significa: quem fala, o que vem antes, o contraste na frase. Exemplos:

- Em vez de "Pense numa carne macia", use "Veja como Abraão escolhe o bezerro para os visitantes."
- Em vez de "Pense num grito de queixa", use "Veja o que sobe de Sodoma até o Senhor."

As dicas que já apontam o contexto ficam como estão, por exemplo "Pense em quem rasteja sobre o ventre" para "pó". Mude só o campo `hint`.

## Ao terminar

Rode `node admin/scripts/v3_manual.mjs conferir --trail <trilha>` nas seis trilhas (com o `-cap` no nome) até zerar, e avise.
