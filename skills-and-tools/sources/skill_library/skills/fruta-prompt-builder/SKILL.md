---
name: fruta-prompt-builder
description: Cria fichas e prancha de personagens de frutas consistentes e escreve os prompts de imagem (inglês, 9:16) e de animação (Grok Vídeo, 4 blocos) de cada cena, conferindo com o linter antes de gastar crédito. Use para "prancha", "personagens", "ficha", "prompt de imagem", "prompt de animação", "manda os prompts", "consistência de personagem", "o cabelo mudou".
---

# fruta-prompt-builder

Junta personagem + prompt porque a consistência **nasce do prompt**: o Grok só vê a imagem
e o texto. Toda divergência entre ficha, imagem e prompt vira retrabalho pago.

Fonte de verdade: `docs/MANUAL_MESTRE_v2.md` §4–6.

## 1. Fichas de personagem (antes da prancha)
Arquivo `03 — Personagens/<EP ou universo>/fichas.json` + `.md`. Por personagem:
```json
{"Max gordo": {"papel": "traído", "fruta": "abacate",
  "marcas": ["abacate", "cacheado", "oculos"],
  "roupa": ["moletom amarelo manchado", "bermuda cargo cinza", "crocs verdes"],
  "proibido": ["camiseta cinza", "calca"],
  "voz": "masculina, 30 anos, grave, insegura, fala rápida quando nervoso"}}
```
`marcas` = palavras que identificam o personagem no prompt; `proibido` = o que **não** pode aparecer
(o linter acusa). Mudança de figurino por história = nova entrada ("Max fitness").

## 2. Prancha 16:9 (referência para o Grok)
Fundo branco/cinza liso, todos de corpo inteiro lado a lado, nome embaixo, luz uniforme.
Estilo obrigatório (Regras v003 + Faturando): **cabeça = a fruta em proporção humana (1/7–1/8 da altura)**,
corpo humano realista com **pele inteira na cor e textura da fruta** (mãos, pescoço, braços), 5 dedos,
roupa de tecido real, cabelo marcante, acessório de identidade. Nada de cabeção em corpinho, corpo cor de pele,
Minecraft/Roblox, fantasia, poderes.
Ajustes pequenos = edição da imagem no Grok; mudança grande = refazer. **Aprovar antes de qualquer cena.**
Rodar `python ferramentas/fruta_qa.py imagem prancha.png` (precisa dar 16:9).

## 3. Prompt de imagem por cena (inglês, título e personagens FORA do bloco)
```
Cena NN: <título>
Personagens: <lista> (subir a prancha em + → Enviar mídia, Qualidade 2.0, x2, 9:16)
Vertical 9:16, 3D Pixar/Disney animation style, glossy cinematic render. <CENÁRIO + luz>.
<NOME> (use the reference character exactly: <pele, cabelo, traço>) wearing <ROUPA DA FICHA>,
<ação concreta com objeto>, <expressão inicial = a da 1ª fala>. <outros: on the left / on the right>.
<enquadramento>, warm golden light, vibrant saturated colors.
```
- A roupa vem **copiada da ficha**, palavra por palavra, em todas as cenas da mesma fase.
- Objeto da trama: mesma descrição em todas as cenas.
- Primeiro frame já com a ação prestes a acontecer e o falante visível.
- Depois de gerar: `python ferramentas/fruta_qa.py imagem <pasta_cenas>` → **só animar APROVADO**.
  Achado real: Betinha cenas 08–10 saíram 1052×1495 (2:3) e 15 em 916×1717 — teriam virado clipes tortos.
- Comparar cada cena com a prancha (cabelo, roupa, cor da pele). Achado real: Max gordo da prancha usa
  moletom amarelo + bermuda, nas cenas virou camiseta cinza + calça; durian de regata preta virou laranja.

## 4. Prompt de animação (Grok Vídeo) — 4 blocos, em português
```
Animação realista 3D cinematográfica a partir desta imagem, mantendo personagens, rostos, roupas, cenário e iluminação idênticos à imagem.
Personagens: <descrição VISUAL + posição na tela de cada um — nunca o nome>.
Ação: <0 → 10 s, com objeto>.
Expressão: <emoção inicial → final de quem fala; reação de quem escuta>.
Câmera: <dolly-in / push-in / fixo / acompanha / contra-plongée / tremor de celular>.
Som: <ambiente/ação, opcional>.
Fala: SÓ <descrição visual> fala, com voz <gênero + tom>, em português do Brasil: "<fala>"
<quem não fala>: não fala, só reage <como>.
Sem texto na tela, sem legenda, sem música.
```
- A descrição do personagem tem de bater com **a imagem da cena** (não com a prancha, se a imagem divergiu).
  Achado real: prompts 14–16 do Betinha dizem "polo" e a imagem mostra regata preta.
- Duração: 10 s para 18–23 palavras; **6 s** para falas de 11–16 palavras (evita 2–4 s mudos).
- Voz off: "a boca dele NÃO se mexe".

## 5. Linter obrigatório antes de colar no Grok
```
python ferramentas/fruta_prompt_lint.py <prompts_animacao.txt> --nomes "Max,Lara,Ben,Nina" --duracao 10 --ficha fichas.json
```
ERRO = não gerar. AVISO = decidir conscientemente. Guardar só **uma** versão vigente do arquivo de prompts
na pasta do episódio; versões antigas vão para `_antigo/` com sufixo `_v001`.
Achado real: a cópia em Downloads/betinha_cenas é a v1 com 140 erros (nomes no prompt); a do Drive está certa.

## Critérios de aprovação
- [ ] Prancha aprovada pelo Kainã e QA 16:9
- [ ] Todas as imagens de cena APROVADO no fruta_qa (9:16) e conferidas contra a prancha
- [ ] Linter sem ERRO; palavras na faixa da duração
- [ ] Um arquivo de prompts vigente, numerado igual às imagens (cenaNN ↔ prompt NN ↔ animNN)

Próximo passo: gerar 1 clipe-teste → `fruta-video-audit`.
