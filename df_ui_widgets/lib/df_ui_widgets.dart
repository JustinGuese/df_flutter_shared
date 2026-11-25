/// Shared widgets, all built on df_theme tokens.
///
/// Nothing here names a colour, radius or spacing value directly — that is what
/// lets one widget serve every DF app.
library;

// Layout & structure
export 'src/section_header.dart';
export 'src/branded_app_bar.dart';
export 'src/scroll_hint.dart';

// Async, empty and error states
export 'src/async_state.dart';
export 'src/skeleton.dart';

// Content
export 'src/avatar.dart';
export 'src/quick_action_chip.dart';
export 'src/summary_bullet_list.dart';
export 'src/keyword_chip_list.dart';
export 'src/text_parsing.dart';
export 'src/numbered_step_list.dart';
export 'src/success_banner.dart';

// Input affordances
export 'src/character_counter.dart';
export 'src/loading_app_bar_action.dart';
export 'src/speech_text_controller.dart';

// Audio
export 'src/audio_level_bar.dart';
export 'src/recording_timer.dart';
export 'src/filter_chip_bar.dart';
export 'src/typing_indicator.dart';
