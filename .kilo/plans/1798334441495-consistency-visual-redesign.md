# Plano: Redesign visual — Consistency "casual moderno claro"

**Objetivo:** Deixar o jogo visualmente mais próximo do original (imagens `set_0`, shades) mas com aspecto de jogo moderno claro, não de app. Sem mudanças de lógica de jogo, persistência ou dados.

**Decisões do utilizador:**
- Direcção visual: **casual moderno claro** (fundo com gradiente suave + fonte arredondada).
- Itens: **usar as imagens `set_0`** (`assets/res/sets/set_0/var_N_M.png`) no tabuleiro e nas pistas, com fallback para tile colorido+texto se faltar imagem.
- Game-feel: **animações de interacção**, **progresso visual**, **vitória celebratória + transições de ecrã**. Sem háptica.
- Pistas: **chips com imagens + ícones de regra** (→/↔/⋮/…) e A/B/F em segmented control.

**Fora de âmbito:** níveis progressivos/onboarding (plano separado `1798323666859-consistency-flutter-migration.md`), iOS, lógica do tabuleiro, persistência. Não adicionar dependências novas (sem `google_fonts`, sem `confetti` — usar animações/partículas próprias).

---

## Fase 1 — Assets e fonte

- Copiar `www-dev/res/sets/set_0/` (var_0…var_5, 6 PNG cada) e `none.png` para `assets/res/sets/set_0/`.
- `pubspec.yaml`:
  - adicionar `assets/res/sets/` a `flutter.assets`;
  - adicionar secção `flutter.fonts` com fonte arredondada bundled (ex. Nunito, regular 400 + bold 700) em `assets/fonts/`. Baixar os TTFs uma vez (offline; vários sites permitem uso comercial — manter License junto). Se o download não for possível, usar fallback de fonte do sistema (`fontFamilyFallback`).
- Verificar com `flutter pub get` e abrir a app.

Criterio: `flutter analyze` sem erros; app arranca.

## Fase 2 — Tema global e fundo

- Criar `lib/theme.dart`:
  - `ColorScheme.fromSeed` com seed adequado ao estilo claro (ex. laranja/pêssego quente para manter identidade das pistas laranja do antigo).
  - `ThemeData` Material 3: `scaffoldBackgroundColor` transparente (para gradiente), superfícies brancas quase opacas, `cardTheme` com bordas `Radius.circular(24)` e sombra suave, `fontFamily` arredondada.
- Criar `lib/widgets/game_scaffold.dart`:
  - `Scaffold` envolvido num `Container` com `LinearGradient` (ex. pêssego → creme → branco) + `SafeArea`, com opção de decoração subtil no topo (forma geométrica / círculos desfocados).
  - Parâmetro `appBar` opcional para as screens.
- Aplicar o tema em `lib/main.dart` (`MaterialApp.router(theme: buildLightTheme())`) e substituir os `Scaffold(...)` das 4 screens pelo `GameScaffold`.

Criterio: todas as screens têm fundo em gradiente claro e typografia nova.

## Fase 3 — Widget de item único e fallback

- Criar `lib/widgets/item_tile.dart` (`ItemImage`):
  - Dado `v` (`"var_N_M"`), mapear para `AssetImage('assets/res/sets/set_0/var_N_$M.png')` com `errorBuilder` → tile arredondado colorido (reutilizar paleta actual por família `N` do `BoardPainter._itemColor`, movida para helper) + etiqueta `NM` curta.
  - Estados: `scale` (para animação), `brightness/opacity` (oculto/desactivado), `filtro grayscale` para itens ocultos (no antigo era grayscale) e `ring` de selecção (laranja/dourado) opcional com `AnimatedContainer`/`DecoratedBox`.

## Fase 4 — Tabuleiro com imagens + animações

Reescrever `lib/widgets/board_widget.dart` mantendo a API actual (tap hit-testing já existente).

- `BoardPainter`:
  - Células de fundo com cores claras alternadas (substituir `Colors.blue.shade50`/`teal.shade50` para uma paleta pastel quente; manter destaques âmbar para células pistas e marcação para célula "set").
  - Desenhar itens via `ui.Image` carregado (cache com `ImageCache`/`precacheImage`) — usar `PictureRecorder`/`canvas.drawImageRect` no item único e no layout multi-candidato (3 colunas, como já existe).
  - Se imagem ainda não carregada, desenhar o fallback tile (reutilizar `ItemTile._drawFallback` ou desenhar directamente).
  - Melhorar selecção: anel laranja/dourado com cantos arredondados em vez de simples `stroke` preto.
- Animações por colocação/remoção:
  - `BoardWidget` passa a `StatefulWidget` com um `AnimationController` (pulse 0→1) e um contador `_version` incrementado em cada alteração do board (colocar/remover). O painter usa `curve(pulse)` para `scale + fade` nos itens recém-afectados (itens da célula tocada). Sem refactor da lógica: apenas recalcula rects e aplica transform.
  - Usar método `AnimatedSwitcher` entre frames: utilizar `TweenAnimationBuilder` no widget raiz para um subtle "board pop-in" ao abrir puzzle.
- Manter o `GestureDetector` de `onTapUp` actual intacto (lógica de escolha do item mais próximo).

Criterio: ao tocar num item este é colocado com animação visível; células pista destacadas; itens ocultos com grayscale.

## Fase 5 — Chips de pistas com ícones + segmented control

- Criar `lib/widgets/clue_chip.dart`:
  - Mapear `type` → ícone da regra (como o antigo):
    - `immediately to the left of` → `Icons.arrow_forward` (→)
    - `next to` → par `Icons.arrow_back` + `Icons.arrow_forward` (↔)
    - `same position as` → `Icons.more_vert` (⋮)
    - `middle` → `Icons.more_horiz` antes e depois do item (… item …)
  - Layout do chip: `[ItemImage a] [ícone(s)] [ItemImage b?]`, fundo em chip branco com borda colorida suave (gradiente pastel por índice, remanescente do antigo) e sombra.
- Criar `lib/widgets/clue_bar.dart`:
  - Topo com `SegmentedButton` (ou `ToggleButtons` estilizados) A/B/F.
  - Em A/B: lista horizontal (scroll) de chips; em F: filtro por item seleccionado (se nada seleccionado, mensagem "Selecciona um item do tabuleiro").
  - Reproduzir comportamento actual (`_activeClues` de `puzzle_screen.dart`): A→`cluesA`, B→`cluesB`, F→filtro por `_selected` e `type != 'item'`.
- Em `lib/screens/puzzle_screen.dart`:
  - Substituir o `ListView` de `ListTile` + os `ChoiceChip` A/B/F por `ClueBar`.
  - Layout: manter estrutura `Column` (tabuleiro flex 3, pistas flex 2), com `Divider` fino.

Criterio: pistas em A/B/F visíveis como chips com ícones correctos; F filtra correctamente por item seleccionado.

## Fase 6 — Progresso visual

- Em `lib/screens/puzzle_screen.dart`:
  - Substituir o texto `Progress: X%` por um anel de progresso (`CircularProgressIndicator` estilizado com `strokeWidth` e cor primária) + percentagem, junto ao segmented control.
- Em `lib/services/progress_service.dart`: adicionar `getPackProgress(packIndex, gridIndex, puzzleIndex...)` helper que agrega `getProgress` por puzzle (já existe `getProgress`).
- Em `lib/screens/packs_screen.dart`:
  - Substituir `ListTile` por cartões `GameScaffold`-friendly: título, subtítulo "puzzles", `CircularProgressIndicator` de agregação de conclusão do pack (0/50/100%), `leading` com avatar/item decorativo.
- Em `lib/screens/pack_screen.dart`:
  - Cada grid → `ExpansionTile` estilizado; cada puzzle → `ListTile` com check verde quando 100% e ring pequeno quando parcial.

Criterio: menus mostram conclusão por pack/puzzle; puzzle mostra anel de progresso em tempo real.

## Fase 7 — Vitória celebratória + transições

- Criar `lib/widgets/confetti_overlay.dart`: overlay com `CustomPainter` + `AnimationController` (partículas/confete a cair — pincéis de cores da paleta, ~60 partículas, duração ~2.5s), dado por cima do ecrã quando `_checkSolution()` detecta vitória, substituindo o `AlertDialog` "Congratulations" por um cartão moderno (título, mensagem, botão). Manter a lógica `context.pop()`.
- Transições de ecrã em `lib/main.dart`: mudar `GoRoute.builder` para `GoRoute(pageBuilder:)` usando `PageRouteBuilder` com fade+slide (ex. `SlideTransition` bottom-up, 250ms) para `/packs`, `/pack/:packIndex`, `/puzzle/...`, `/settings`.

Criterio: resolver puzzle dispara confete e cartão de vitória moderno; navegar entre ecrãs com transição suave.

## Fase 8 — Settings + occam

- `lib/screens/settings_screen.dart`: manter funcionalidade; reestyling com cartões (`CardTheme` global) e `SwitchListTile`. 
- Oportunidade mínima (opcional): extrair o duplicado do diálogo "Bad Choice" em `puzzle_screen.dart` para um helper `showBadChoiceDialog(context)` para reduzir risco de tocar a mesma UI em duas partes (sem alterar lógica).

## Fases 9 — Validação final

- `flutter analyze` limpo; `flutter test` passa.
- `flutter build web` e `flutter build apk --debug` compilam.
- Manual: tabuleiro mostra imagens; pistas como chips com ícones; F filtra; anel de progresso actualiza; vitória confete; transições suaves; itens ocultos grayscale; fallback funciona se uma imagem for removida.

---

## Resumo de ficheiros

| Ficheiro | Acção |
|---|---|
| `assets/res/sets/set_0/**`, `none.png` | novo (copiado de www-dev) |
| `assets/fonts/` (+ licença) | novo |
| `pubspec.yaml` | assets + fonts |
| `lib/theme.dart` | novo |
| `lib/widgets/game_scaffold.dart` | novo |
| `lib/widgets/item_tile.dart` | novo |
| `lib/widgets/clue_chip.dart`, `lib/widgets/clue_bar.dart` | novo |
| `lib/widgets/confetti_overlay.dart` | novo |
| `lib/widgets/board_widget.dart` | reescrita (painter + animações) |
| `lib/main.dart`, `lib/screens/{packs,pack,puzzle,settings}_screen.dart` | alterados (tema, layout, progresso, transições) |
| `lib/services/progress_service.dart` | helper de agregação |

## Riscos

- Fonte bundled: requer download manual dos TTF (sem rede no CI falha) → fallback fontFamily.
- Imagens `set_0` são 128px e cartoon; em tema claro podem precisar de borda/plano de fundo por tile para contraste — mitigado pelo tile de fundo pastel.
- Animações no painter: manter `shouldRepaint` correcto (comparar contador/estado) ou animações ficam paradas.
- `SegmentedButton` requer Flutter estável recente (SDK ^3.14.4 inclui).