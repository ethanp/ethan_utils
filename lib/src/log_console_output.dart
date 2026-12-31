/// Where [ELogger] sends warnings and errors besides the log buffer.
library;

export 'log_console_output_stdout.dart'
    if (dart.library.ui) 'log_console_output_flutter.dart';
