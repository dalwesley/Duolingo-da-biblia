# Correções: Rute, Ester, Esdras e Neemias

Revisamos as 37 cenas. O resultado ficou bom, mas tem dois tipos de correção, e as duas se fazem no JSON de `admin/v3/<trilha>/manual/respostas/<cena>.json`.

**Parte A, erros que o conferidor aponta.** Ele agora barra mais três coisas:
- dica de Ordenar que diz onde começa e onde termina ("Siga do X até Y");
- resposta do Completar que aparece em outro ponto da frase ou da pergunta;
- opção certa da Escolha bem mais longa que as outras.

Para cada arquivo em `admin/v3/<trilha>/manual/correcoes/`, corrija a cena indicada. Depois rode `node admin/scripts/v3_manual.mjs conferir --trail <trilha>` até a trilha ficar sem erros.

**Parte B, defeitos que só a leitura pega.** A lista está abaixo. Corrija cada item na mesma resposta.

## Regras novas, que valem também para as próximas trilhas

1. **Dica de Ordenar:** aponte a lógica ou o versículo, nunca as pontas. Exemplo: "Pense no que precisa vir antes da oferta", e não "Siga da volta até a oferta".
2. **Dica de Completar:** nada de sinônimo ou definição da resposta. "Pense num tempo curto" entrega "breve". Aponte o contexto: "Compare com 'um pouco de vida' no fim do verso".
3. **Dica de Toque e Escolha:** não pode apontar a única opção de uma categoria. "Procure um metal" entrega "prata", e "pense em algo que se come" entrega a única comida.
4. **Escolha:** as quatro opções com tamanho parecido. Os distratores precisam ser frases tão completas quanto a certa.
5. **Completar:** a palavra escondida não pode aparecer de novo na frase, e as opções erradas não podem caber com o mesmo sentido.
6. **Ordenar:** tudo o que as peças citam precisa estar no versículo mostrado (`verseRef`). Se não estiver, aumente o `verseRef`, até 2 versos.
7. **Número que não bate com outro livro:** use o número do versículo mostrado, ou não use número nenhum (veja Esdras 2:65 abaixo).

## Parte B — por cena

As posições citadas são do modo e do gesto (ex.: "Interpretação, Completar").

### neemias-cap
- **nec-07-pacto-por-escrito**
  - *Observação, V/F:* o versículo 10:29 diz que foram "os nobres", e não "o povo". Reescreva: "Em Neemias 10:29, os nobres fizeram voto e juramento de seguir a Lei de Deus." A resposta continua Verdadeiro.
  - *Observação, Conectar:* a opção certa "O compromisso foi assumido por todos" não está em 10:29. Troque por "Os líderes se comprometem com juramento a seguir a Lei".
- **nec-09-guardar-o-sabado**
  - *Interpretação, V/F:* a resposta é discutível, porque "Também nisto… lembra-te de mim" pede, sim, que Deus lembre o que Neemias fez. Reescreva: "Em Neemias 13:22, Neemias apoia o pedido de perdão na misericórdia de Deus." A resposta passa a ser Verdadeiro.
  - *Estudo:* a leitura errada "Neemias se apresenta como merecedor" vira "Neemias confia só no que fez".
- **nec-05-deus-poe-no-coracao**
  - *Interpretação, Ordenar:* do jeito que está, "As famílias ficam registradas" pode vir em dois lugares. Use estas peças:
    1. "Os exilados voltam, cada um à sua cidade"
    2. "Deus põe no coração de Neemias reunir o povo"
    3. "Neemias encontra o livro dos que subiram primeiro"
- **nec-06-tu-so-es-senhor**
  - *Compreensão, Ordenar:* a ordem das peças está certa, mas o feedbackWrong "A coluna de nuvem vem depois da travessia" erra a história, porque em Êxodo a nuvem guia antes do mar. Troque por: "Em 9:9–12, a nuvem e o fogo vêm depois do mar."
- **nec-03-basta-de-usura**
  - *Estudo, contexto:* o imposto era o tributo do rei (5:4), e não uma dívida com os irmãos. Use: "Muitos judeus hipotecaram terras, tomaram empréstimos para pagar o tributo do rei e entregaram filhos como servos aos próprios irmãos credores."
- **nec-08-dedicacao-com-alegria**
  - *Compreensão, Completar:* Faraó e Golias são absurdos, e a dica entrega Davi. Use como opções erradas "Salomão" e "Asafe", com feedbacks próprios, e escreva uma dica que não aponte o rei.
- **nec-boss-2**
  - *Observação, Completar:* a dica "número do descanso" entrega "sétimo". Use: "Pense no ciclo que a Lei dava à terra."

### esdras-cap
- **esc-01-o-povo-que-voltou** e **esc-boss-1**
  - O texto mostrado de Esdras 2:65 traz "duzentos e quarenta e cinco" cantores, mas o hebraico diz 200 (o número 245 é de Neemias 7:67). Tire o número dos fatos, dos feedbacks e dos `evidenceSpan`: use só "cantores e cantoras". Nenhuma pergunta pode depender desse número.
- **esc-03-o-povo-da-terra**
  - *Estudo, glosa de "povo da terra":* troque por "Os habitantes da região, em parte trazidos pela Assíria (4:2), que se opuseram aos que voltaram."
- **esc-04-profetas-animam**
  - *Estudo, centralInsight:* em 5:5 são "os olhos de Deus" sobre os anciãos, e não "a boa mão" (essa expressão é de 7:9).
- **esc-08-oracao-de-vergonha**
  - *Estudo, centralInsight:* "somos menos que as misericórdias" é fala de Jacó (Gn 32:10), não de Esdras. Use uma frase de Esdras 9:6–8.
- **esc-09-pacto-de-reforma**
  - *Interpretação, V/F:* o versículo não diz que a oração causou o ajuntamento. Reescreva: "Em Esdras 10:1, enquanto Esdras orava e chorava, uma grande congregação se ajuntou a ele."
  - *Interpretação, Ordenar:* "Esdras confessa" e "o povo se junta" acontecem ao mesmo tempo. Troque uma das duas peças por "Secanias propõe uma aliança" (10:2–3).
- **esc-boss-1**
  - *Interpretação, Ordenar (5:5):* "os olhos de Deus estão sobre os anciãos" é um estado, e não um passo da sequência. Troque essa peça por "Pedem os nomes dos construtores" (5:4).
- **esc-boss-2**
  - *Observação, Completar (8:24):* a dica "número das tribos" entrega "doze". Use uma dica que mande contar os nomes do versículo.
- **esc-06-mao-do-rei-e**
  - *Interpretação, Completar:* "tributo" é a única opção que é imposto. Use outras cobranças como opções erradas (ex.: "dízimo" e "multa").

### ester-cap
- **etc-05-honra-a-mardoqueu**
  - *Interpretação, Completar (6:9):* "honrar" aparece no fim da mesma frase. Esconda outra palavra, ou corte a frase antes da proclamação.
- **etc-boss-1**
  - *Interpretação, Completar (3:2):* "prostravam" aparece antes na mesma frase.
  - *Compreensão, Ordenar (4:9–10):* "Ester responde a Hataque" e "manda falar com Mardoqueu" são um ato só. Troque uma peça por um passo diferente.
  - *Compreensão, Conectar (3:1 ↔ Pv 16:18):* 3:1 mostra o rei exaltando Hamã, e não a soberba dele. Use Ester 6:6 como passageA.
- **etc-boss-2**
  - *Observação, Completar (8:9):* a dica "terra ao sul, na África" entrega a única opção africana.
  - *Interpretação, Completar (8:16):* a dica "contrário da escuridão" entrega "luz".
  - *Compreensão, Ordenar (6:1–3):* o versículo mostrado só tem 6:1. Aumente o `verseRef` para que todas as peças estejam na tela.
- **etc-07-novo-decreto**
  - *Interpretação, Toque (8:16):* a dica "ligada ao dia" entrega "luz".
  - *Interpretação, V/F (8:11):* metade da afirmação ("não anula") depende de 8:8, que não está na tela. Use `verseRef` "Ester 8:8" ou reescreva a afirmação só com 8:11.
- **etc-08-dias-de-festa**
  - *Observação, Completar (9:19):* a dica "algo que se come" entrega a única comida.
- **etc-03-para-esta-ocasiao**
  - *Observação, Toque (4:7):* a dica "metal de valor" entrega "prata".
- **etc-06-hama-exposto**
  - *Estudo, contexto:* a honra a Mardoqueu aconteceu na manhã seguinte, e não na véspera.

### rute-cap
- Siga só o arquivo de `correcoes/`.

## Ao terminar

Rode o `conferir` nas 4 trilhas até ficarem sem erros e avise. Eu releio os itens da Parte B.
