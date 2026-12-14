# Correções, rodada 6: dica do Ordenar em lista

Levítico passou e já está no banco. Zacarias, Oseias, 1 Crônicas, 1 Reis e 2 Crônicas melhoraram, mas o defeito principal voltou com outro formato.

**Salmos, Isaías e 2 Reis ficaram sem correção.** As cenas com erro na rodada 5 estão iguais. Termine essas três.

## O defeito

A dica do Ordenar continua listando as peças em sequência, só que agora com sinônimos ou rótulos:

- "Pense no trigo, na roupa e na vergonha."
  - Peças: trigo, depois lã e linho, depois deslealdade.
- "Repare: convite, motivo, cura."
- "Siga 17 → 18 → 22." (os números dos versículos em ordem)
- "Siga a ordem: profeta, eco, consumação."
- "Pense nos grãos, nas frutas e no azeite."

Uma lista de três itens na ordem certa é a resposta, mesmo com outras palavras.

Também entrega a resposta dizer qual peça fecha: "O sacrifício fecha o trecho.", "O perdão fecha.", "Davi fecha a oração."

O conferidor agora barra qualquer dica de Ordenar em forma de lista ou que diga qual peça fecha. Ficaram 398 dicas:

| Trilha | Erros | Cenas |
|---|---|---|
| salmos-cap | 123 | 52 |
| isaias-cap | 96 | 50 |
| 2reis-cap | 57 | 19 |
| 2cronicas-cap | 50 | 27 |
| 1reis-cap | 26 | 15 |
| 1cronicas-cap | 23 | 16 |
| oseias-cap | 10 | 8 |
| numeros-cap | 6 | 5 |
| 1samuel-cap | 4 | 4 |
| rute-cap | 1 | 1 |
| deuteronomio-cap | 1 | 1 |
| zacarias-cap | 1 | 1 |

A lista de cada cena está em `admin/v3/<trilha>/manual/correcoes/<cena>.txt`. Isaías e 2 Reis têm também a "dica que só repete a pergunta", da rodada 5.

## Como escrever a dica do Ordenar

Uma frase só, sobre **a relação** entre as peças: causa, consequência, contraste, pedido e resposta. Ela não nomeia as peças nem diz qual vem primeiro ou por último. Exemplos:

- "Veja o que provoca a reação de Deus."
- "Pense no que Davi pede antes de confiar."
- "Note o que muda quando o povo se humilha."
- No Ordenar de versículo, na Observação: "Siga o sujeito da frase até o que ele faz."

## Ao terminar

Mude só o campo `hint`. Rode `node admin/scripts/v3_manual.mjs conferir --trail <trilha>-cap` nas 12 trilhas até zerar e avise. Diga também se alguma trilha ficou sem terminar.
