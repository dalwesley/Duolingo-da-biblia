# Tarefa: reescrever as cenas de molde do banco de perguntas

Você vai reescrever as perguntas de 541 cenas de um app de estudo bíblico (STWAY). O app mostra um versículo e faz perguntas sobre ele em três modos: Observação, Compreensão e Interpretação. Os ids desses modos nos arquivos são `semente`, `caminhada` e `profundezas`.

Essas cenas foram geradas por um molde automático e saíram ruins. Por isso cada uma precisa ser escrita de novo, do zero.

## O que estava errado (não repita)

1. **Pergunta que não diz o que procurar.** Exemplo: "Em Gênesis 6:13, toque quem ou o quê o versículo destaca." As opções eram "Deus", "disse" e "Noé", e as três servem.
2. **Opção feita do versículo picado.** Exemplo: "Há farás terá trezentos côvados no relato." São palavras do versículo sem os conectivos, e a frase não tem sentido.
3. **Distratores genéricos, que servem para qualquer cena.** Exemplos: "Nada acontece neste versículo", "Ausência completa do Senhor", "Silêncio sem Deus".
4. **Estudo de molde:** glosa "Palavra que carrega o sentido desta cena." e fatos sem frase, como "Deus disse noé decidi pôr fim."

Uma pergunta boa diz o que procurar usando o conteúdo da cena. Os erros dela são plausíveis para quem leu mal. Veja um exemplo de toque (Interpretação, 2 Samuel 24:13):

- **Pergunta:** "Em 2 Samuel 24:13, toque o castigo que duraria três dias."
- **Opções:** "fome", "peste", "inimigos". A certa é "peste".
- **feedbackWrong de "fome":** "A fome duraria sete anos, não três dias."

## Onde estão os pedidos

Cada cena tem um pedido pronto:

```
admin/v3/<trilha>/manual/refazer/<nn>-<cena>.txt
```

Cada arquivo traz tudo o que você precisa: as instruções, a especificação, um exemplo completo e, no fim, a cena em `<cena>…</cena>`, com os versículos. **Siga cada pedido à risca: a especificação dele é a regra.**

- Use só os versículos que vêm em `<cena>`. Não cite a Bíblia de memória, porque o texto precisa bater palavra por palavra.
- Respeite os limites listados no pedido: tamanho das opções, até 2 versos por pergunta, toque com 1 a 3 palavras copiadas do versículo, e assim por diante.

## Onde salvar

Uma resposta por cena, só o JSON, em:

```
admin/v3/<trilha>/manual/respostas/<cena>.json
```

O nome é o do pedido sem o número e sem `.txt`. Exemplo: `01-rtc-01-volta-de-moabe.txt` vira `admin/v3/rute-cap/manual/respostas/rtc-01-volta-de-moabe.json`.

**Não mexa em mais nada:**
- `cenas/`
- `questions_v3.json` e `studies_v3.json`
- `manual/respostas-molde/`
- `admin/scripts/`

Também não faça commit e não publique nada.

## Conferência (se você puder rodar comandos)

Depois de salvar as respostas de uma trilha, rode a partir da raiz do projeto:

```
node admin/scripts/v3_manual.mjs conferir --trail <trilha>
```

- **✓:** a cena passou.
- **✗:** leia `admin/v3/<trilha>/manual/correcoes/<cena>.txt`, corrija o JSON em `respostas/` e rode de novo.
- **No fim:** a linha "N de molde para refazer" mostra quantas cenas da trilha ainda faltam.

O conferidor também barra pergunta de molde, então passar nele é obrigatório. Ainda assim, passar não basta: a pergunta precisa ser boa de verdade.

## Ordem

**Comece só por `rute-cap` (5 cenas) e pare.** Essa é a amostra que vamos revisar antes de seguir.

Depois da aprovação, siga nesta ordem:

| # | Trilha | Cenas |
|---|---|---|
| 1 | rute-cap | 5 |
| 2 | ester-cap | 10 |
| 3 | esdras-cap | 11 |
| 4 | neemias-cap | 11 |
| 5 | zacarias-cap | 17 |
| 6 | genesis-cap | 51 |
| 7 | levitico-cap | 29 |
| 8 | numeros-cap | 35 |
| 9 | deuteronomio-cap | 40 |
| 10 | jeremias-cap | 60 |
| 11 | 1samuel-cap | 33 |
| 12 | salmos-cap | 163 |
| 13 | isaias-cap | 17 |
| 14 | oseias-cap | 15 |
| 15 | 1cronicas-cap | 13 |
| 16 | 1reis-cap | 12 |
| 17 | 2cronicas-cap | 12 |
| 18 | 2reis-cap | 7 |

## Regras aprendidas na revisão (valem para todas as trilhas)

1. **Dica de Ordenar:** aponte a lógica ou o versículo, nunca a primeira e a última peça ("Siga do X até Y" entrega a ordem).
2. **Dica de Completar:** nada de sinônimo ou definição da resposta ("Pense num tempo curto" entrega "breve").
3. **Dica de Toque e Escolha:** não pode apontar a única opção de uma categoria ("Procure um metal" quando só uma opção é metal).
4. **Escolha:** as quatro opções com tamanho parecido; a certa não pode ser a mais longa por folga.
5. **Completar:** a palavra escondida não aparece de novo na frase nem na pergunta; as opções erradas não cabem com o mesmo sentido.
6. **Toque:** só uma opção responde à pergunta.
7. **Ordenar:** tudo o que as peças citam está no versículo mostrado (`verseRef`).
8. **Números:** use o número do versículo mostrado; se ele diverge de outro livro, não faça pergunta sobre o número.

9. **Dica única e concreta:** fale de algo deste versículo; nada de frase que serve para qualquer pergunta ("Releia X com a pergunta em mente"), nem molde com uma palavra trocada ("Pense no que combina com “Ester” nesta frase").

10. **V/F:** a afirmação exige ler e entender; nunca só copia um pedaço do versículo ("Segundo Gênesis 8:15, então Deus disse a Noé.").

11. **Dica do Ordenar:** nada de lista, nem com sinônimos ou números de versículo ("Repare: sacerdotes, povo, rei", "Pense no trigo, na roupa e na vergonha", "Siga 17 → 18 → 22"), e nada de dizer qual peça fecha ("O perdão fecha"). Fale da relação entre as peças.

12. **Dica nova:** acrescente algo do versículo; não repita a pergunta em forma de pergunta ("Onde ele fica escondido?").

O conferidor barra 1, 4, 9, 10, 11, 12 e a primeira metade de 5. O resto fica para a revisão.

## Ao terminar cada lote

Responda com:
- as cenas que você salvou;
- as que não passaram no conferidor, com o motivo;
- qualquer dúvida sobre o texto bíblico ou sobre a especificação.
