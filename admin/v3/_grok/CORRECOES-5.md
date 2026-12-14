# Correções, rodada 5: dicas que entregam a resposta

A rodada 4 ficou boa. As dicas em molde sumiram, e as do Completar de Gênesis agora apontam o contexto.

Já estão no banco 9 trilhas:

- rute
- ester
- esdras
- neemias
- genesis
- numeros
- deuteronomio
- jeremias
- 1samuel

Nas outras 9, o conferidor ganhou duas verificações e barrou 236 dicas:

| Trilha | Erros | Cenas |
|---|---|---|
| salmos-cap | 55 | 36 |
| isaias-cap | 47 | 31 |
| 2reis-cap | 38 | 14 |
| 1reis-cap | 32 | 19 |
| oseias-cap | 29 | 13 |
| 1cronicas-cap | 21 | 13 |
| 2cronicas-cap | 12 | 9 |
| zacarias-cap | 1 | 1 |
| levitico-cap | 1 | 1 |

A lista de cada cena está em `admin/v3/<trilha>/manual/correcoes/<cena>.txt`.

## 1. Dica do Ordenar que lista as peças na ordem

Este é um molde novo, e a dica vira a resposta:

- "Repare: sacerdotes, povo, rei."
- "Pense na mão, na fornalha e no fogo."
- "Siga pedra → citação → santificar."
- "Siga a ordem: Isaías, Amós, Jeremias."
- "Os anciãos vêm antes dos levitas."

A dica aponta a lógica que liga as peças, sem nomear as peças em sequência. Exemplos:

- "Veja quem Deus chama a ouvir e a quem o juízo se dirige."
- "Pense no que o silêncio de Davi causou."

## 2. Dica que só repete a pergunta

Exemplos (a maioria em 2 Reis, 1 Reis e Isaías):

- "Onde ele fica escondido?"
- "O que acompanha a coroa?"
- "Para quem é o banquete?"

A dica precisa acrescentar algo do versículo: uma pessoa, um contraste, o que vem antes.

## 3. Revise junto (o conferidor não pega)

Nas cenas que você abrir, corrija também:

- **Dica que aponta a única opção de uma categoria (regra 3).** Exemplos:
  - "Pense num animal teimoso", quando as opções são freio, cabresto e mula.
  - "Pense na parte do corpo de Deus que pesa", com verão, mão e ânimo.
- **Dica do Toque que diz a posição.** Por exemplo, "Qual palavra abre o verso?" para "Entretanto".
- **Dica que é sinônimo da resposta.** Por exemplo, "Pense na estação mais seca" para "secura do verão", ou "Pense em canções de vitória" para "cânticos".

Mude só o campo `hint`. Depois rode `node admin/scripts/v3_manual.mjs conferir --trail <trilha>-cap` nas 9 trilhas até zerar e avise.
