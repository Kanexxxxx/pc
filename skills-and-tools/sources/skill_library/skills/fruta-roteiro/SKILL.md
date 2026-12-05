---
name: fruta-roteiro
description: Escreve ou remodela roteiros de novelinhas de frutas (TikTok 9:16, BR ou DE) com gancho, escalada, bordão e virada, já dividido em cenas de 6/10 s com falas que cabem no tempo. Inclui a análise de vídeos de referência (virais) antes de remodelar. Use para "roteiro", "nova história", "remodelar viral", "analisar referência", "escaleta", "diálogos", "parte 2".
---

# fruta-roteiro

Roteiro é o que mais decide retenção e o que mais desperdiça crédito quando sai errado:
uma fala longa demais vira clipe refeito; uma cena muda vira 10 s mortos. Esta skill
entrega roteiro **pronto para virar prompt**, não um texto solto.

Fonte de verdade: `docs/MANUAL_MESTRE_v2.md` (seções 3–5). Regras do dono têm prioridade
sobre o Método Faturando quando divergirem.

## Entradas
- Ideia do Kainã **ou** vídeo(s) de referência (.mp4/URL) **ou** premissa da fila (`04 — Roteiros/plano_10_videos.md`).
- País: BR (padrão) ou DE. BR e DE são **produções independentes** (Regras v003): nunca traduzir um no outro.

## Passo 1 — Análise de referência (quando houver vídeo)
1. Medir: `ffprobe` (duração, fps, resolução). Contar takes com
   `ffmpeg -i ref.mp4 -vf "scdet=threshold=12" -an -f null -` (cada `lavfi.scd.time` = corte).
2. Transcrever (se houver modelo whisper em `ferramentas/modelos/`) ou ouvir e anotar.
3. Preencher a ficha de beats: tempo · quem fala · ação · emoção · câmera · motivo de retenção.
4. Extrair só o **esqueleto**: premissa, papéis (golpista, traído, comprador 1/2/3...), nº de takes,
   onde está o gancho, a escalada e a virada. **Nunca** copiar falas, nomes, objeto da trama ou cenário.
5. Registrar a referência em `02 — Referências/A1_referencias.csv` (URL, autor, views públicas, data da coleta).

## Passo 2 — Escaleta
Estrutura obrigatória: **gancho (0–3 s) → pergunta → escaladas → recompensa intermediária → virada → conclusão**.
- Gancho visual **e** falado no 1º segundo; conflito entendível até 3 s. Nunca abrir com apresentação.
- Bordão: uma frase/apelido que se repete (ex.: "betinha").
- Final: virada; "continua…" só se a história pedir parte 2 (não forçar).
- Trocar o objeto da trama e mantê-lo **idêntico** em todas as cenas (descrição fixa).

## Passo 3 — Cenas e falas (tabela obrigatória)
| Cena | Duração | Local | Personagens (posição) | Ação | Quem fala | Fala literal | Voz/tom | Reação de quem cala | Motivo de retenção |

Regras de fala (medidas, não opinião):
- **Uma fala por clipe.** Os outros reagem com a boca fechada.
- PT-BR: **11–16 palavras em 6 s, 18–23 em 10 s**. DE: cronometrar à parte.
  Menos que isso = tempo morto (achado real: clipes do Betinha com 10–11 palavras em 10 s → 2 s mudos no fim).
  Mais que isso = fala cortada. Se não couber, **divida o clipe**, não acelere.
- Nada de cena muda: toda cena tem fala **ou** ação forte com reação visível.
- Pensamento = "voz off" (boca não se mexe).
- Gírias (betinha, aura, mogou, 67...) só onde o conflito pede; o vídeo deve ser entendido sem conhecer o meme.

## Duração do episódio
Alvo vigente (Regras v003, decisão do dono): **65–85 s de arquivo final**, >60 s obrigatório para o Creator Rewards.
O Faturando recomenda >2 min para BR — é **hipótese de teste**, não regra, até o dono decidir (ver Manual §3).
Conta: nº de cenas × duração útil (≈ duração pedida − 1 s de folga).

## Saída
`04 — Roteiros/<EP>_roteiro_vNNN.md` com: premissa (1 linha), elenco com papel, escaleta, tabela de cenas,
contagem de palavras por cena, duração prevista, diferenças em relação à referência (originalidade).

## Critérios de aprovação (o auditor confere)
- [ ] Gancho em ≤3 s, sem apresentação
- [ ] Toda cena com fala ou ação forte; uma fala por clipe
- [ ] Palavras dentro da faixa da duração escolhida
- [ ] Duração total no alvo (65–85 s) com conta mostrada
- [ ] Nada copiado da referência além do esqueleto; diferenças listadas
- [ ] BR e DE com elenco, falas, cenários e virada diferentes (se houver as duas)
- [ ] Kainã aprovou antes de qualquer imagem ser gerada

Próximo passo: `fruta-prompt-builder`.
