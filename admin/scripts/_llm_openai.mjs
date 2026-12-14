/**
 * Chamada à API da OpenAI (Chat Completions, JSON mode) para o pipeline V3.
 * Chave: OPENAI_API_KEY. O modelo vem sempre de quem chama (--model): nada de
 * id adivinhado aqui.
 */
const ENDPOINT = process.env.OPENAI_BASE_URL || 'https://api.openai.com/v1';

/**
 * Mesma API, outro endereço: o Grok (xAI) fala o formato da OpenAI.
 * Chave XAI_API_KEY; XAI_BASE_URL troca o endereço se precisar.
 */
export function completeXai(opts) {
  return completeOpenAI({
    ...opts,
    endpoint: process.env.XAI_BASE_URL || 'https://api.x.ai/v1',
    key: process.env.XAI_API_KEY,
    keyName: 'XAI_API_KEY',
    label: 'xAI',
    tokenField: 'max_tokens',
  });
}

export async function completeOpenAI({
  model,
  system,
  user,
  maxTokens,
  endpoint = ENDPOINT,
  key = process.env.OPENAI_API_KEY,
  keyName = 'OPENAI_API_KEY',
  label = 'OpenAI',
  tokenField = 'max_completion_tokens',
}) {
  if (!key) throw new Error(`${keyName} não definida.`);
  if (!model) throw new Error(`Informe o modelo da ${label} com --model.`);
  const body = {
    model,
    messages: [
      { role: 'system', content: system },
      { role: 'user', content: user },
    ],
    response_format: { type: 'json_object' },
    [tokenField]: maxTokens,
  };
  // Modelos de raciocínio aceitam esforço; os demais recusam o campo.
  if (process.env.V3_OPENAI_REASONING) body.reasoning_effort = process.env.V3_OPENAI_REASONING;

  let lastError;
  for (let attempt = 0; attempt < 4; attempt++) {
    const res = await fetch(`${endpoint}/chat/completions`, {
      method: 'POST',
      headers: { 'content-type': 'application/json', authorization: `Bearer ${key}` },
      body: JSON.stringify(body),
    });
    if (res.status === 429 || res.status >= 500) {
      lastError = new Error(`${label} ${res.status}: ${await res.text()}`);
      const wait = Number(res.headers.get('retry-after')) || 2 ** attempt * 5;
      await new Promise((r) => setTimeout(r, wait * 1000));
      continue;
    }
    if (!res.ok) throw new Error(`${label} ${res.status}: ${await res.text()}`);
    const data = await res.json();
    const choice = data.choices?.[0];
    return {
      text: choice?.message?.content || '',
      model: data.model,
      stop: choice?.finish_reason === 'length' ? 'max_tokens' : choice?.finish_reason || 'unknown',
      usage: {
        input: data.usage?.prompt_tokens ?? 0,
        output: data.usage?.completion_tokens ?? 0,
        cached: data.usage?.prompt_tokens_details?.cached_tokens ?? 0,
      },
    };
  }
  throw lastError;
}
