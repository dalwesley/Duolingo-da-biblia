# Conectar redesenhado: Ponte de palavras (cenas) + Pares (Travessias)

Status: proposta, 2026-12-22. Decidido pelo usuário: Ponte de palavras nas cenas e Pares nas Travessias. O Espelho ("A Bíblia termina onde começou", Plus) espera este gesto.

## Por que mudar

- Acerto de primeira em produção: Conectar 92% (Compreensão 94%, Interpretação 100%), contra 83–86% dos outros gestos. É o gesto mais fácil do app.
- Em 47% das perguntas, a opção certa é a que mais repete palavras dos textos. Os distratores costumam ser absurdos, e a pessoa só elimina.
- 95% das 5.526 perguntas usam o mesmo enunciado ("O que liga A a B?").
- Na Observação, o lado B é "Contexto", não um texto. Não há ponte.
- No app, a corda é enfeite: a pessoa toca um chip e Verificar. O trecho que prova a resposta não aparece.

## 1. Ponte de palavras (cenas normais)

### Tela

```
┌ Ponte ─────────────────────────────────┐
│ Toque a palavra que liga os dois textos │
│                                         │
│ Gênesis 3:8                             │
│ …ouviram a voz do Senhor Deus, que      │
│ [andava] no [jardim]… e se [esconderam] │
│              ╲                          │
│               ╲  (corda)                │
│ Levítico 26:12 ╲                        │
│ [Andarei] entre vocês, serei o vosso    │
│ [Deus], e vocês serão o meu [povo].     │
│                                         │
│            [ Verificar ]                │
└─────────────────────────────────────────┘
```

- Cada texto tem 3 palavras marcadas, com o mesmo traço do Toque no texto. A pessoa toca uma em cada texto, e tocar outra troca a escolha. Verificar acende quando há uma de cada lado.
- O acaso cai de 1 em 3 para 1 em 9.
- **Certo:** a corda se estica entre as duas palavras, e a tábua mostra o porquê (`why`, até 110 caracteres).
- **Errado:** segue o fluxo dos outros gestos ("Quase", tentar de novo, pular para o fim). O app não diz qual lado estava certo: as duas escolhas se soltam. Na revelação, o par certo acende com o porquê.

### Por modo

| Modo | O que liga | Exemplo |
|---|---|---|
| Observação | A mesma palavra ou a mesma raiz | andava ↔ Andarei |
| Compreensão | A mesma imagem com outras palavras | água ↔ fonte |
| Interpretação | Promessa ↔ cumprimento, sombra ↔ realidade, contraste | maldição ↔ "não haverá mais maldição" |

Na Interpretação, depois da ponte certa, vem um passo 2 no mesmo ato: "O que essa ponte mostra?", com 3 chips. São as opções que o banco já tem. O passo 2 só aparece quando o passo 1 sai certo; se a ponte erra, o ato já conta como errado. O ato conta como certo só se os dois passos saírem certos. Numa nova tentativa em que só o passo 2 errou, a ponte fica feita e a pessoa refaz só a escolha. *(Decidido em 2026-12-22.)*

Na Observação, o lado B vira um versículo de verdade e o "Contexto" sai.

### Dados

O tipo continua `connect`, e os campos atuais ficam para o app antigo. O bloco novo é opcional:

```json
"link": {
  "a": ["andava", "jardim", "esconderam"],
  "b": ["Andarei", "Deus", "povo"],
  "answer": [0, 0],
  "why": "O Deus que andava no jardim promete andar no meio do seu povo.",
  "ask": true
}
```

- `ask: true` liga o passo 2 (só na Interpretação). O passo 2 usa as `options` e o `correctOptionId` que a pergunta já tem.
- A resposta gravada é `"i:j"` (índice em `a`, índice em `b`), ou `"i:j/idDaOpção"` com o passo 2.
- A tradução do porquê vem do overlay no campo `linkWhy`.

- O app novo usa `link` quando todas as palavras estão no texto que está na tela. Se não estão, ou se não há `link`, volta aos chips de hoje.
- O app antigo ignora o campo e mostra o Conectar atual.
- Por isso a migração pode ser trilha por trilha, sem forçar atualização.

### Regras do validador

- 3 alvos de cada lado, de 1 a 3 palavras cada, presentes no texto com limite de palavra, distintos e sem sobreposição.
- Nenhum alvo é palavra vazia (e, de, o, que…).
- **Observação:** o par certo tem a mesma raiz, e a checagem é automática. Nenhum outro par pode ter a mesma raiz, para haver uma resposta só.
- **Compreensão e Interpretação:** nenhum par errado pode ter a mesma raiz, porque um eco literal viraria uma segunda resposta.
- `why` tem até 110 caracteres e não é só a repetição das duas palavras.
- O lado B é uma referência real, diferente do lado A, com até 2 versículos.

## 2. Pares (Travessias)

### Tela

- O widget de Pares já existe no app (exercise_panel.dart, por volta da linha 1038). Ele precisa de:
  - desfazer um par tocando nele (hoje não dá);
  - uma cor ou número por par;
  - no erro, os pares certos ficam travados e os errados se soltam para tentar de novo.
- Tamanho: 3 pares na Observação e na Compreensão, 4 na Interpretação.
- **Esquerda:** pessoas, palavras ou referências das cenas da trilha.
- **Direita:** frases de até 6 palavras, embaralhadas.
- Exemplo, Gente falha: Jacó ↔ "recebe um nome novo", Moisés ↔ "pede outro no lugar", Pedro ↔ "nega três vezes".
- Em O Espelho: árvore da vida ↔ "aberta às nações", jardim ↔ "cidade", maldição ↔ "não haverá mais".

### Dados

O tipo continua `connect`, e os campos atuais ficam para o app antigo:

```json
"pairs": [
  { "left": "Jacó", "right": "Recebe um nome novo", "ref": "Gênesis 32:28" },
  { "left": "Moisés", "right": "Pede outro no lugar", "ref": "Êxodo 4:13" },
  { "left": "Pedro", "right": "Nega três vezes", "ref": "Lucas 22:61" }
]
```

O tipo não pode virar `match`, porque o app antigo leria um `match` sem pares e quebraria.

### Regras do validador

- 3 ou 4 pares; à esquerda até 3 palavras, à direita até 6; todos distintos; `ref` válida.
- Nenhuma frase da direita pode servir a dois itens da esquerda. Isso fica na revisão, porque não há checagem automática.

## 3. App (um release)

- **Modelos:** `exercise.dart` e `difficulty.dart` leem `link` e `pairs`.
- **exercise_panel.dart:**
  - Ponte nova: alvos em cada texto (com `buildTapSpans`) e a corda desenhada entre as duas palavras escolhidas.
  - Pares: desfazer, cores e travar os pares certos.
- **Composição da cena:** nada muda, o tipo continua `connect`. Na Travessia, o espaço do Conectar mostra os Pares quando o dado existe.
- **Métricas:** o ato manda o tipo `link` ou `pairs` (em vez de `connect`) para `recordAnswer` e para o analytics, e a página Aprendizado mostra "Ponte de palavras" e "Ligar pares" ao lado do Conectar antigo.
- **Liga e desliga:** a chave `word_bridge_enabled` no Remote Config (padrão ligada). Desligada, o app volta aos chips sem release novo.
- **Fornalha fica de fora:** o servidor confere a resposta pelo id da opção, então a Fornalha continua com os chips.
- **Laboratório:** Plus lab › Gestos mostra cada gesto sozinho por modo, com exemplos fixos e com perguntas reais do banco.
- Textos em `lib/l10n/parts` e testes de widget para as duas telas.

## 4. Conteúdo e migração

| Parte | Quantidade | Trabalho |
|---|---|---|
| Cenas, Compreensão e Interpretação | cerca de 3.000 | Já têm 2 textos: acrescentar `link`. As opções atuais viram o passo 2 da Interpretação. |
| Cenas, Observação | cerca de 1.500 | Escolher um versículo B real (a referência cruzada) e refazer a pergunta. |
| Travessias | 335 Travessias × 3 modos = 1.005 | Escrever `pairs` com itens das cenas da trilha. |

- **Rota:** varredura em lote por trilha com Sonnet (como a rodada 10 das trilhas -cap). Um script grava `link`/`pairs` nas cenas, o validador barra os erros e a publicação segue pelo publish_pilot_v3.
- **Ordem:**
  1. piloto em 2 trilhas;
  2. trilhas novas (O Espelho já nasce assim);
  3. trilhas mais jogadas;
  4. o resto.
- Como o app volta aos chips sozinho, o conteúdo pode chegar depois do release, em partes.

## 5. Como medir

- **Alvo:** acerto de primeira na Ponte entre 70% e 85% (hoje 92%), sem subir a saída no meio da cena no ato da Ponte (`sceneExits`).
- **Comparar:** acerto e tempo por ato, chips × link × pairs, na página Aprendizado.

## Decisões (2026-12-22)

1. Passo 2 na Interpretação: sim.
2. No erro, o app não diz qual lado estava certo. Nos Pares, os pares certos ficam travados.
3. Piloto: Gênesis 1–11 e Gente falha que Deus usou (com as cenas emprestadas das trilhas -cap, que passam a mostrar a Ponte também nas trilhas de origem).

### Ferramentas do piloto

- `admin/scripts/_word_bridge_rules.mjs`: regras do validador, chamadas pelo `_v3_rules.mjs`.
- `admin/scripts/apply_word_bridge.mjs <patch> [--write]`: grava `link`/`pairs` (e, na Observação, a pergunta refeita) a partir de um arquivo em `admin/v3/_bridge/`.
- Depois: `validate_pilot_v3.mjs --trail X --final` e a publicação de sempre.
