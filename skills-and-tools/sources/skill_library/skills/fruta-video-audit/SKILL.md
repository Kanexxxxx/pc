---
name: fruta-video-audit
description: Audita imagens de cena, clipes do Grok e episódios com o script fruta_qa.py (proporção, duração, fps, silêncio no início/fim, fala cortada, pausas longas, imagem congelada, corte inesperado de cenário, quadros pretos/duplicados, volume, arquivo corrompido, fala literal) e faz a revisão visual de identidade pela folha de contato. Use para "conferir clipe", "QA", "auditar episódio", "a fala cortou", "silêncio", "mudou o cenário", "antes de montar".
---

# fruta-video-audit

Objetivo: achar o defeito **antes** de gastar mais crédito ou montar. Roda local, grátis,
sem internet (ffmpeg 9 + Python). Cobre também a validação de áudio.

## Comandos
```
python ferramentas/fruta_qa.py imagem  <cena.jpg | pasta>                       # antes de animar
python ferramentas/fruta_qa.py clip    <animNN.mp4> --imagem <cenaNN.jpg> --fala "texto"   # 1 clipe
python ferramentas/fruta_qa.py episodio <pasta_clipes> --imagens <pasta_cenas> --prompts <prompts_animacao.txt>
python ferramentas/fruta_qa.py master  <EP_MASTER_vNNN.mp4> --alvo 65-85        # depois de montar
```
Saída em `qa_relatorios/<nome>_<data>/QA.md` + `qa.json` + `*_contato.jpg` (5 quadros: 0, 25, 50, 75 %, fim).

## O que é automático (limites no topo do script)
| Checagem | Regra | Nível |
|---|---|---|
| Proporção | >8 % fora de 9:16 | REPROVADO (imagem) |
| | 2–8 % | CORRIGIR |
| | Grok 720×1264 (1,3 %) | AVISO — a montagem recorta sem distorcer |
| Arquivo | erro de decodificação, sem vídeo/áudio | REPROVADO |
| Silêncio inicial | 1º som > 0,8 s | CORRIGIR (gancho atrasado) |
| Silêncio final | cauda > 1 s | AVISO (o master apara sozinho) |
| Pausa interna | buraco > 0,9 s | AVISO |
| Fala cortada | som forte nos últimos 60 ms | CORRIGIR |
| Congelado | imagem parada ≥ 1,5 s | CORRIGIR |
| Corte inesperado | mudança brusca de cena dentro do clipe | CORRIGIR |
| Primeiro frame ≠ imagem da cena | índice > 0,22 | CORRIGIR |
| Quadros duplicados | > 20 % | AVISO |
| Volume | clipe fora de −16…−9 LUFS | AVISO; master fora de −14±1,5 = CORRIGIR |
| Fala literal | > 30 % das palavras do roteiro não ouvidas | CORRIGIR (precisa modelo whisper) |
| Duração do master | < 60 s | REPROVADO; fora de 65–85 = AVISO |

Transcrição: o ffmpeg 9.0.2 do PC já tem o filtro `whisper`. Falta só o modelo
(`ggml-small.bin`, ~466 MB, ou `ggml-base.bin`, ~142 MB, de huggingface.co/ggerganov/whisper.cpp)
em `ferramentas/modelos/`. **Baixar só com aprovação do Kainã.**

## O que é revisão humana/visual (o script não decide)
Abrir a folha de contato e comparar com a prancha e a imagem da cena:
- rosto, cabelo, cor da pele da fruta, roupa e acessórios iguais à ficha;
- mãos (5 dedos), olhos, braços extras, objeto da trama igual;
- quem mexe a boca é quem deveria falar; os outros de boca fechada;
- ouvir com fone: pronúncia, voz trocada entre cenas, palavra inventada.
Claude pode fazer essa leitura abrindo os `.jpg` (Read) — custo zero.

## Classificação final por clipe
`APROVADO` · `CORRIGIR` (aproveitável com corte na montagem ou ajuste de prompt) · `REPROVADO` (refazer).
Sempre com timestamp e causa. Registrar cada tentativa:
`python ferramentas/fruta_creditos.py registrar --ep V01 --cena 3 --tipo video --duracao 10 --resultado REPROVADO --causa "fala trocada"`.

## Regras
- Imagem REPROVADO/CORRIGIR **não** vai para o Grok.
- Testar 1 clipe antes do lote; se as 2 primeiras falas falharem, parar e corrigir o prompt.
- Áudio ruim com imagem perfeita → considerar dublagem (ver Manual §8), não refazer o clipe.
- Nunca declarar "perfeito": o veredito final é do Kainã.
