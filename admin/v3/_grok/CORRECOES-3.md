# Correções, rodada 3: dicas

As correções da rodada 2 ficaram boas. Falta uma coisa: muitas dicas viraram frases genéricas, que servem para qualquer pergunta:

- "Releia Ester 4:7 com a pergunta em mente."
- "Volte a Esdras 3:11 e compare as três opções."
- "Releia Neemias 9:11–12 e pense na lógica que une as ideias."
- "Pense na lógica que une Esdras 9:6 e Esdras 10:3 e Esdras 10:12." (no Ordenar, as referências em ordem entregam a sequência)

O conferidor agora barra a dica que se repete pelo banco. São 349 dicas em Rute (1), Ester, Esdras e Neemias, e cada cena tem a lista em `admin/v3/<trilha>/manual/correcoes/<cena>.txt`.

## Como escrever a dica

- **Diga algo deste versículo:** uma palavra, uma pessoa, um contraste, um detalhe. Exemplos:
  - "Repare em quem fala depois que Hamã sai."
  - "O verso põe dois prazos lado a lado."
- **Não entregue a resposta:**
  - nada de sinônimo dela;
  - nada da posição ("logo depois de…");
  - nada da primeira e da última peça do Ordenar;
  - nada de apontar a única opção de uma categoria.
- **Cada dica é única.** Não repita a mesma frase em outra pergunta.
- **Tamanho:** até 90 caracteres.

Mude só o campo `hint` das perguntas listadas, em `manual/respostas/<cena>.json`. Depois rode `node admin/scripts/v3_manual.mjs conferir --trail <trilha>` nas 4 trilhas até zerar e avise.

A partir de agora, essa regra vale também para as próximas trilhas.
