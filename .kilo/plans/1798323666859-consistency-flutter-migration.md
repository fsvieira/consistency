# Plano: Consistency — migração para Flutter (por fases)

**Objetivo:** Ressuscitar o projecto Consistency (jogo de puzzles lógicos tipo Zebra) em Flutter, sem login, sem monetização, sem web como alvo principal, com suporte a mobile (prioridade), web (desejável) e desktop Linux/Windows (secundário).

**Stack decidida:** Flutter puro (sem Flame), Dart, JSON para puzzles, `shared_preferences`/`Hive` para progresso local.

---

## Fase 1 — Scaffolding e modelo de dados

Criar projeto Flutter limpo e definir as classes de modelo baseadas nos puzzles JSON existentes.

Tarefas:
- `flutter create consistency` (ou renomear projeto existente)
- `pubspec.yaml`: dependências mínimas — `shared_preferences` (ou `hive`), `audioplayers`, `go_router` (navegação)
- Diretório `assets/puzzles/` com ficheiros JSON existentes convertidos/validados
- Modelos Dart: `PuzzlePack`, `Puzzle`, `Clue`, `CellItem`, `Board`
- JSON serialização manual (ou `json_annotation` se preferir) para ler packs
- AssetManifest incluído no `pubspec.yaml`

Critério de aceitação: app compila, vazio, e lê um JSON de puzzle de `assets/` para um objeto Dart.

---

## Fase 2 — Serviço de carregamento de puzzles

Serviço puro Dart para carregar packs de `assets/puzzles/pack_N.json`.

Tarefas:
- `PuzzlePackService` com método `loadPack(int index)` e `listPacks()`
- Fallback para pack padrão se JSON estiver mal formado
- Cache em memória simples (não usar SQLite)

Critério de aceitação: carregar pack_0 (tutorial) e pack_1 sem erros.

---

## Fase 3 — Onboarding contextual (substitui tutorial separado)

Remover ecrã de tutorial estático. Substituir por puzzles iniciais que ensinam cada tipo de pista no contexto de jogo.

Tarefas:
- Definir 3-5 puzzles de introdução (grid pequeno, 1-2 tipos de pista cada)
- Ecrã de seleção de pack com indicação visual de "introdução"
- Tooltip/painel lateral no puzzle: "Esta pista significa..." com destaque na célula relevante
- Avanço automático para o próximo tipo de pista após resolução
- Desativar onboarding após conclusão dos puzzles introdutórios

Critério de aceitação: novo utilizador completa um puzzle introdutório com dica contextual visível.

---

## Fase 4 — Tabuleiro e lógica do puzzle

Recriar a lógica do Consistency original (grid, pistas, seleção, marcar/remover, deteção de vitória).

Tarefas:
- Widget `Board` com `CustomPaint` para desenhar células e itens
- `GestureDetector` para toque em células/itens
- Lógica: `checkSolution()`, `setItem()`, `removeItem()`, `checkBoard()`
- Gestão de pistas A/B/F (duas listas + modo filtrado)
- Modo "try mode" (destaque temporário)
- Ecrã de vitória, reinício, alerta de escolha errada
- Definições: sons on/off, aviso de escolha errada on/off

Critério de aceitação: resolver um puzzle completo do início ao fim, incluindo deteção de vitória.

---

## Fase 5 — Progresso local (sem SQLite, sem encriptação)

Guardar progresso do utilizador localmente.

Tarefas:
- `shared_preferences` (ou `hive`) para:
  - Percentagem de conclusão por puzzle
  - Estado do tabuleiro (JSON string)
  - Definições (sons, bad choice)
- Carregar estado guardado ao abrir um puzzle
- Sincronizar progresso com UI (barra de progresso, ícones de conclusão)

Critério de aceitação: fechar e reabrir app mantém progresso de um puzzle em curso.

---

## Fase 6 — Áudio e assets visuais

Tarefas:
- `audioplayers` para sons (click, alert, remove, add, flip, win) e música de fundo
- Carregar imagens de `assets/res/img/` e sons de `assets/res/sounds/`
- Controlo de volume mutável pelas definições

Critério de aceitação: sons tocam ao clicar, colocar item e vencer.

---

## Fase 7 — Navegação e ecrãs principais

Tarefas:
- `go_router` para rotas: `/`, `/packs`, `/pack/:packIndex`, `/puzzle/:packIndex/:gridIndex/:puzzleIndex`, `/settings`
- Ecrã inicial com lista de packs
- Ecrã de pack com lista de puzzles e estado de conclusão
- Ecrã de definições

Critério de aceitação: navegar entre ecrãs sem perda de estado.

---

## Fase 8 — Build e exportação (mobile + desktop)

Tarefas:
- Android: `flutter build apk` / `flutter build appbundle` (Play Store)
- Desktop Linux: `flutter build linux`
- Desktop Windows: `flutter build windows` (requer Windows para build nativo; Linux pode cross-compilar com limitações)
- Ícones e splash screen adaptativos

Critério de aceitação: gerar APK funcional para Android e executável desktop para Linux.

---

## Fase 9 — Web (build opcional, não alvo principal)

Tarefas:
- `flutter build web` (CanvasKit ou HTML)
- Verificar que tabuleiro e toque funcionam com clique do rato

Critério de aceitação: build web compila e é navegável no navegador.

---

## Decisões tomadas (resumo)

| Decisão | Detalhe |
|---|---|
| Framework | Flutter (Dart) |
| Engine de jogo | Não usar Flame |
| Puzzles | JSON em `assets/puzzles/`, sem encriptação |
| Progresso local | `shared_preferences` (ou Hive) |
| Navegação | `go_router` |
| Áudio | `audioplayers` |
| Tutorial | Onboarding contextual nos primeiros puzzles |
| Plataformas | Android (prioridade), Web (desejável), Linux/Windows (secundário) |

## Perguntas em aberto (resolver antes da implementação)

1. State management: usar `provider`, `riverpod` ou `bloc`? Recomendação: `provider` (simples, suficiente para este escopo).
2. iOS: suportar ou só Android? Recomendação: só Android nesta fase (foco mobile prioridade).
3. `shared_preferences` vs `Hive` para progresso? Recomendação: `shared_preferences` (menos dependências, suficiente para key-value).

---

Quando estiver pronto para implementar, mude para um agente com permissão de escrita e siga a ordem das fases acima.
