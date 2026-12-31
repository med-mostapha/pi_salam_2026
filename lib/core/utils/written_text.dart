/// Text that a person wrote, in any language. It keeps its own direction, so
/// that the full stop of a French sentence stays at its end on an Arabic page.
String writtenText(String text) => '\u2068$text\u2069';
