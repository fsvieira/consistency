# Plano: Jogabilidade — Consistency (zebra/Einstein) + correcção das imagens

**Base:** plano `1798334441495-consistency-visual-redesign.md` já implementado (tema, scaffold, ItemTile, board com imagens, clue chips, confetti). Este plano fecha as **mecânicas de jogo** que faltam e repara as **imagens `set_0`** que não aparecem (só fallback numérico).

**Confirmado com o utilizador:** interacção = **barra de acções ao seleccionar** (fiel ao jogo antigo): tocar numa célula/item selecciona e abre uma barra com os candidatos da célula + botões Colocar ✓ / Eliminar − / Repor + .

**Fonte de verdade para o comportamento:** `www-dev/js/controllers/puzzle.js` (funções `select`, `setItem`, `hideItem`, `showItem`, `toA`, `toB`, `toggleTryMode`, `checkBoard`) e `www-dev/templates/puzzle.html` (barra de acções do item seleccionado, linhas 160–243; gestão `trymode`/`tryHigthligth`).

---

## Diagnósticos confirmados

1. **Imagens não aparecem:** `flutter build web` não empacotou `set_0`. `build/web/assets/assets/res/sets/` só tem `none.png`; `set_0/` não existe no bundle. As PNGs existem em `assets/res/sets/set_0/var_0…var_5/` e o `pubspec.yaml` declara `- assets/res/sets/` e `- assets/res/sets/set_0/`. Suspeita: bundle de assets obsoleto/incremental no build anterior (as fonts, declaradas no mesmo edit, foram empacotadas).
2. **Mecânicas em falta** (comparação `puzzle_screen.dart` actual vs `puzzle.js`):
   - Não existe eliminação individual de candidatos (`hideItem`) nem reposição (`showItem`); o toque coloca directamente (`_setItem`) — impossível jogar eliminação.
   - `_tryMode` é só visual (ícone); não altera o tabuleiro.
   - `cluesB` é sempre vazio; não há mover pistas A↔B (`toA`/`toB`).
   - Tocar em célula vazia não faz nada (o antigo abre a lista de candidatos da célula).
   - Scroll horizontal das pistas não reage à roda do rato (web).

---

## Fase 1 — Corrigir bundle das imagens `set_0` + decode robusto

- `rm -rf build/web build/0e13f0aa6b6d900f40aa08548e7cf23a` (limpar bundle anterior; `flutter clean` se necessário) e `flutter build web`.
- Verificar `ls build/web/assets/assets/res/sets/set_0/var_0/` — os 6 directórios têm de lá estar.
- Se ainda faltarem: declarar explicitamente no `pubspec.yaml` (fallback à prova de qualquer falha incremental):
  ```yaml
  - assets/res/sets/set_0/var_0/
  - assets/res/sets/set_0/var_1/
  - assets/res/sets/set_0/var_2/
  - assets/res/sets/set_0/var_3/
  - assets/res/sets/set_0/var_4/
  - assets/res/sets/set_0/var_5/
  ```
  (manter as 2 entradas actuais + esta lista; não duplica em runtime, apenas no manifest).
- Tornar o decode do `ItemImageCache` (`lib/widgets/item_tile.dart`) agnóstico de plataforma: substituir `ui.ImmutableBuffer`+`ui.ImageDescriptor.encoded` por **`decodeImageFromList(data.buffer.asUint8List())`** (de `dart:ui`/painting), mantendo cache/`_pending`/fallback `null` em erro. Pré-carregar no arranque do puzzle todos os `Chave` (`ItemImageCache.instance.preload(v)` para os `w*h` candidatos visíveis, já feito via `_ensureImages()`).
- `ItemTile` (chips de pistas, barra de acções) continua a usar `Image.asset` — passa a renderizar assim que o bundle tiver as PNGs.

Criterio: `flutter run -d chrome` mostra as imagens no tabuleiro e nos chips (não números).

## Fase 2 — Regras de acção de célula extraíveis (núcleo do jogo)

Criar `lib/game/cell_actions.dart` (puro, sem widgets — testável):
- `bool canPlace(board, x, y, v)` → falso se a célula já tem exactamente esse item como único visível; verdadeiro caso contrário.
- `canHide(board, x, y, v)` → item visível **e** `cellTotals[y][x] > 1` (nunca eliminar o último candidato — evita becos sem saída; o antigo permitia, mas deixava a célula vazia).
- `canRestore(board, x, y, v)` → item `hidden`.
- `isBadChoice(board, x, y, v, {required bool placing})` → `placing`: item != solution (alerta actual). `hiding`: **item == solution** (eliminar a resposta certa — regra do antigo `hideItem`).
- `place/eliminate/restore` executam exactamente as mutações actuais (`_setItem`/`_removeItem`/inverso de `hide`), todas terminando em `_checkBoard()`.

Unidade: testes dart puros para cada regra (usar `boardFromPuzzle` com um puzzle pequeno de teste).

## Fase 3 — Barra de acções do item/célula seleccionado

- **`BoardWidget`**: mudar o callback para `onCellTap(int x, int y, String? v)` — `v == null` = toque no fundo da célula (selecciona a célula sem item); preservar a lógica "item mais próximo do toque". Célula vazia deixa de ser `return`.
- **Novo `lib/widgets/action_bar.dart`** (`ActionBar`): mostrado em `puzzle_screen.dart` entre o board e o ClueBar quando `_selected` != null.
  - Linha horizontal com os `w` candidatos da célula (reutilizar `ItemTile`; `grayscale` para `hidden`, `selected` para o escolhido) → toca para re-seleccionar (`selectItem`, como o antigo `selectItem($index)`).
  - Botões (visíveis/habilitados conforme Fase 2; estilo Material 3, ícones semantics-contextuais):
    - **Colocar** ✓ (habilitado se `canPlace`) → `place`; alerta "Bad Choice" se `isBadChoice(placing:true)` e setting `badchoice`.
    - **Eliminar** − (habilitado se `canHide`) → `eliminate`; alerta "Bad Choice" se eliminar a solução e `badchoice` on; som `remove`.
    - **Repor** + (habilitado se `canRestore`) → `restore`; som `add`.
    - (Try mode fica no AppBar, ver Fase 5; ou duplicá-lo na barra como no antigo — decisão do implementador, manter pelo menos no AppBar.)
  - Botão para limpar selecção (✕) — equivalente ao antigo toque fora / item-seleccionado-ao-tap.
- `puzzle_screen.dart`: substituir a lógica de `_onItemTap` actual (que coloca directamente) por **seleccionar** (definir `_selected`, highlights via `_computeHighlightedCells`, `_selectedCell = cell`). Se já estiver seleccionado o mesmo item → desseleccionar. **Remover** o `_setItem` automático do toque (movido para o botão Colocar).
- `checkSolution`/`progress`/save continuam a correr via `_checkBoard()` em `place/eliminate/restore`.

Criterio: tocar num item nunca altera o board; só a barra de acções altera (colocar/eliminar/repor). Bad-choice continua com 2 sentidos (colocar errado / eliminar solução).

## Fase 4 — Mover pistas A↔B + scroll por rato

- **`lib/widgets/clue_chip.dart`/`clue_bar.dart`**: `ClueBar` ganha `onClueTap(Clue, String fromList)`; chips em modo A/B tornam-se tocáveis (`InkWell`/`Wrap`), com `Tooltip` "Mover para B/A".
- `puzzle_screen.dart`: `_moveClue(Clue c)`:
  - se `show == 'A'`: remover de `cluesA`, adicionar a `cluesB`; se `cluesA` ficou vazia → `clueShow = 'B'` (regra antiga, `toB`).
  - se `show == 'B'`: inverso; se `cluesB` vazia → `clueShow = 'A'`.
  - em `'F'`: sem movimento (o antigo só operava nas listas A/B).
  - som `click`; `setState`.
- **Scroll**: `ClueBar` mantém `ListView` horizontal mas adiciona: `Scrollbar(thumbVisibility:true/else compact)` + conversão de scroll vertical da roda do rato em deslocamento horizontal (padrão `ScrollConfiguration` com `PointerScrollEvent`→`ScrollPosition`) para a web; chevrons ‹ › quando há overflow (opcional se o implementador preferir via `Scrollbar`+`ScrollController`).
- Em F: mensagem actual "Selecciona um item do tabuleiro" mantém-se; filtro por item já funciona.

Criterio: tocar num chip A move para B (e vice-versa) com troca automática de view quando uma lista fica vazia; scroll horizontal com rato e drag.

## Fase 5 — Try mode funcional

- Estado: `_tryMode` (já existe) + `Set<String> _triedKeys` (formato `"x:y:v"`, em memória — **não** persistido, fiel ao antigo `tryHigthligth` transitório).
- `BoardPainter` ganha `tryMode: bool` e `triedKeys: Set<String>`:
  - `tryMode == true`: todos os itens desenhados com `Paint.colorFilter` de dessaturação (matriz sepia/washed, estilo antigo `filter: sepia(1)`); itens em `triedKeys` desenhados **sem** filtro + anel de identificação (ex. teal/laranja) — o "item em teste" mantém cor.
  - `tryMode == false`: normal, `triedKeys` esquecido.
  - Actualizar `shouldRepaint`.
- Na selecção: se `_tryMode` on e o toque escolheu um item → fazer toggle de `_triedKeys` para esse `"x:y:v"` e limpar os outros da mesma célula (apenas 1 por célula, como `select()` do antigo).
- Toggle mantém-se no AppBar (ícone já existe; tooltip "Try mode").
- `ItemTile`/barra de acções: sem alterações de persistência.

Criterio: ligar try mode dessatura todo o board excepto o item marcado; tocar em itens alterna a marca; desligar repõe tudo.

## Fase 6 — Validação final

- `flutter analyze` limpo; `flutter test` verde (testes existentes + novos da Fase 2 e, se viável, widget test do `ClueBar.onClueTap` e do `ActionBar` enable/disable).
- `flutter build web`: confirmar `set_0`/`var_0..5` no bundle; `flutter build apk --debug`.
- Manual (`flutter run -d chrome`):
  1. Tabuleiro com imagens (sem números).
  2. Tocar item/célula vazia → selecciona + barra de acções com candidatos (grayscale = ocultos).
  3. Colocar ✓ (bad-choice se errado), Eliminar − (bad-choice se for a solução), Repor + (grayscale volta ao normal).
  4. Eliminar nunca remove o último candidato da célula.
  5. Empinar um item numa célula → item some das outras células (auto-`checkBoard`); resolver → confete + cartão → volta.
  6. Try mode: board dessaturado, marca por item, desliga volta ao normal.
  7. Chip A→B→A move e troca a lista quando vazia; scroll horizontal com roda/drag.
  8. F filtra por item seleccionado.
- Regressão: progresso % e packs menu continuam correctos.

---

## Riscos

- Bundle de assets pode continuar a falhar incrementalmente → fallback declarar os 6 directórios (Fase 1). Nunca mexer nos `pack_*.json`.
- `_setItem`/`_checkBoard` actuais são assíncronos e aninhados (recursão em `forEach`) — a Fase 2 deve manter exactamente a mesma semântica de mutação; só mover as chamadas para os botões.
- `ActionBar` reduz espaço vertical: manter `Column(flex 3 board, actions nativo ~64px, flex 2 clues)`; barra só ocupa espaço quando há selecção (ou reservar o espaço com `AnimatedContainer` suave).
- Try mode no painter: garantir `shouldRepaint` compara `tryMode`/`triedKeys` senão a dessaturação não redesenha.

## Ficheiros alterados

| Ficheiro | Acção |
|---|---|
| `pubspec.yaml` | (condicional) entradas `var_0..5` |
| `lib/widgets/item_tile.dart` | decode via `decodeImageFromList` |
| `lib/widgets/board_widget.dart` | `onCellTap` nullable, try mode no painter |
| `lib/game/cell_actions.dart` | novo (regras puras) |
| `lib/widgets/action_bar.dart` | novo |
| `lib/screens/puzzle_screen.dart` | selecção+barra, mover pistas, try mode |
| `lib/widgets/clue_bar.dart`/`clue_chip.dart` | onClueTap, tooltip, scroll rato |
| `test/` | testes das regras + widget tests |