/// A program without a window has only its console to be read from, so it
/// prints in every build.
const bool mirrorsLogToConsole = true;

// The logger's own console, so there is no logging framework to defer to.
// ignore: avoid_print
void printLogLine(String line) => print(line);
