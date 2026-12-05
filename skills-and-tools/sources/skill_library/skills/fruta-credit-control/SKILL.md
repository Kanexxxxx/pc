---
name: fruta-credit-control
description: Controla créditos e tentativas de geração (Grok Imagine, Flow, Higgsfield) do projeto de novelinhas de frutas — orçamento antes do lote, registro de cada tentativa com causa de falha e resumo de retrabalho. Use antes de qualquer geração paga e ao receber resultado ("quanto vai gastar", "registrar tentativa", "orçamento", "créditos", "limite do Grok").
---

# fruta-credit-control

O desperdício do projeto não vem do preço por geração (o Grok é plano fixo com franquia semanal),
vem de **retrabalho**: imagem fora de 9:16 animada, prompt com nome em vez de aparência, fala longa
demais, cena muda. Esta skill mede isso.

## Antes de gerar (gate obrigatório)
1. Roteiro aprovado → imagens com QA APROVADO → linter de prompts sem ERRO.
2. `python ferramentas/fruta_creditos.py orcamento --ep V02 --imagens 16 --clipes 16 --duracao 10`
3. Anotar o % de uso em Grok → Configurações → Uso (franquia semanal). Se o lote passar do teto
   aprovado pelo Kainã, **parar e pedir aprovação**. Nunca comprar crédito/assinatura sem ordem dele.
4. Gerar **1 clipe-teste** (a cena mais difícil) antes do lote.

## Depois de cada tentativa
```
python ferramentas/fruta_creditos.py registrar --ep V02 --cena 7 --tipo video --ferramenta grok \
  --modo "720p 10s" --duracao 10 --resultado REPROVADO --causa "boca de dois personagens mexendo"
```
`--custo` e saldos são opcionais; se não houver número real, não inventar.

## Revisão semanal
`python ferramentas/fruta_creditos.py resumo` → tentativas por cena aprovada e causas mais comuns.
Cada causa repetida vira regra no Manual Mestre (§6) ou no linter.

## Contas e saldos conhecidos (18/11/2026)
| Serviço | Situação | Uso no projeto |
|---|---|---|
| Grok Imagine (Plus/SuperGrok) | plano pago do Kainã; franquia semanal | imagem + vídeo (principal) |
| Higgsfield | plano free, **0 créditos** | upscale/voz/virality indisponíveis sem compra |
| xAI API (grok-mcp) | chave própria, cobrança por uso | só texto (ask_grok); vídeo via API custa US$ 0,14/s (720p) |
| ElevenLabs (skills TTS/STT da biblioteca) | sem chave configurada | não usar sem aprovação |
| Local (ffmpeg, Python, RTX 4060 8 GB) | grátis | QA, montagem, transcrição (com modelo), upscale/lipsync opcionais |

Arquivo: `controle/creditos.csv` (só acrescenta; nunca apagar linhas).
