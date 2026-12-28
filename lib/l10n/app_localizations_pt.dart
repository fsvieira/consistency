// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Consistency';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancelar';

  @override
  String get restart => 'Recomeçar';

  @override
  String get restartPuzzle => 'Recomeçar o puzzle?';

  @override
  String get highlightItem => 'Destacar';

  @override
  String get clearHighlights => 'Limpar destaques';

  @override
  String puzzleTitle(Object n) {
    return 'Puzzle $n';
  }

  @override
  String get errorLoadingPuzzle => 'Erro ao carregar o puzzle';

  @override
  String get errorPrefix => 'Erro: ';

  @override
  String get victoryTitle => 'Parabéns!';

  @override
  String get victoryMessage => 'Puzzle resolvido!';

  @override
  String get continue_ => 'Continuar';

  @override
  String get badChoicePlaceTitle => 'Escolha errada';

  @override
  String get badChoicePlaceMessage => 'Este item não pertence a esta célula.';

  @override
  String get badChoiceEliminateTitle => 'Escolha errada';

  @override
  String get badChoiceEliminateMessage =>
      'Este é o item correto desta célula. Eliminá-lo é uma escolha errada.';

  @override
  String get settings => 'Definições';

  @override
  String get sounds => 'Sons';

  @override
  String get badChoiceAlert => 'Aviso de escolha errada';

  @override
  String get badChoiceAlertSubtitle =>
      'Avisar ao colocar ou eliminar um item errado';

  @override
  String get badChoiceDisableAlert => 'Não voltar a mostrar este aviso';

  @override
  String get badChoiceReenableInSettings =>
      'Podes voltar a activá-lo nas Definições.';

  @override
  String get backgroundMusic => 'Música de fundo';

  @override
  String get language => 'Idioma';

  @override
  String get languageSubtitle => 'Segue a língua do dispositivo';

  @override
  String get languageAuto => 'Automático';

  @override
  String get languagePortugues => 'Português';

  @override
  String get languageEnglish => 'Inglês';

  @override
  String get packsTitle => 'Consistency';

  @override
  String get packTitle => 'Pacote';

  @override
  String packNumber(Object n) {
    return 'Pacote $n';
  }

  @override
  String gridSizeTitle(Object h, Object w) {
    return 'Grelha $w×$h';
  }

  @override
  String puzzlesCount(Object total) {
    return '$total puzzles';
  }

  @override
  String puzzleNumber(Object n) {
    return 'Puzzle $n';
  }

  @override
  String get clueListATitle => 'Para verificar';

  @override
  String get clueListBTitle => 'Verificadas';

  @override
  String get clueListAEmpty =>
      'Todas as pistas verificadas! Move uma de volta se ainda precisares dela.';

  @override
  String get clueListBEmpty =>
      'Ainda não há pistas verificadas. Toca numa pista da outra lista para a moveres para cá.';

  @override
  String get clueCheckMove => 'Marcar como verificada';

  @override
  String get clueUncheckMove => 'Mover de volta para Para verificar';

  @override
  String get clueSelect => 'Selecionar pista';

  @override
  String get introBoardTitle => 'O objetivo';

  @override
  String get introBoardMessage =>
      'Descobre onde fica cada item. Cada célula leva um só item, sem repetições. Segue as pistas: só há uma solução.';

  @override
  String get introListsTitle => 'Listas de pistas';

  @override
  String get introListsMessage =>
      'As pistas estão divididas entre Para verificar e Verificadas. Toca numa pista para a moveres para a outra lista.';

  @override
  String get introHelpTitle => 'Ajuda';

  @override
  String get introHelpMessage =>
      'Toca no ? na barra de pistas e depois numa pista para veres o que significa.';

  @override
  String get helpModeTitle => 'Modo ajuda';

  @override
  String get clueMeaningTitle => 'O que significa esta pista?';

  @override
  String get clueMeaningHint => 'Toca para veres o que significa';

  @override
  String get clueLegendTitle => 'O que significam as pistas?';

  @override
  String get clueLeftOf => 'está imediatamente à esquerda de';

  @override
  String get clueNextTo => 'está ao lado de';

  @override
  String get clueSamePosition => 'está na mesma coluna que';

  @override
  String get clueMiddle => 'está numa das colunas centrais do seu grupo';

  @override
  String get placeItem => 'Colocar';

  @override
  String get eliminateItem => 'Eliminar';

  @override
  String get restoreItem => 'Repor';

  @override
  String get hiddenItem => 'Item oculto';

  @override
  String get credits => 'Créditos';

  @override
  String get creditsAuthor => 'Autor';

  @override
  String get creditsGame => 'Jogo';

  @override
  String get creditsAppIcon => 'Ícone da app';

  @override
  String get creditsMusic => 'Música';

  @override
  String get creditsSetImages => 'Imagens do set';

  @override
  String get creditsSetImagesNote => 'Geradas pelo Google Gemini';

  @override
  String get creditsSplash => 'Ecrã inicial e design';

  @override
  String get creditsLegacy => 'Legado';

  @override
  String get creditsGameItemGraphics => 'Gráficos de itens do jogo';

  @override
  String get creditsCandy => 'Gráficos de itens do jogo (Chocolates)';

  @override
  String get creditsOldMusic => 'Música antiga';

  @override
  String get creditsLoadingIcon => 'Ícone de carregamento';

  @override
  String get creditsNoneItemIcon => 'Ícone do item vazio';

  @override
  String get creditsSounds => 'Efeitos sonoros';

  @override
  String get creditsSoundClick => 'Efeitos sonoros – Clique';

  @override
  String get creditsSoundShowHide => 'Efeitos sonoros – Mostrar/Ocultar item';

  @override
  String get creditsSoundAlerts => 'Efeitos sonoros – Alertas';

  @override
  String get creditsSoundFlip => 'Efeitos sonoros – Virar';

  @override
  String get creditsSoundWin => 'Efeitos sonoros – Vitória';
}
