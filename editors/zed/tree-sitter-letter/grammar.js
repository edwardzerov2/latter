// Keep the syntax aligned with docs/grammar.md and the Mailman compiler.
// Numeric ranges, name resolution, mutability and type checking belong to Mailman.
const bin = (left, operators, right) => seq(
  field("left", left),
  field("operator", operators.length === 1 ? operators[0] : choice(...operators)),
  field("right", right),
);
const delimited = (item) => optional(seq(item, repeat(seq(",", item))));

module.exports = grammar({
  name: "letter",
  extras: $ => [/[ \t\r\n]/, $.comment],
  word: $ => $.identifier,
  rules: {
    source_file: $ => seq(
      $.greeting,
      repeat($.import_statement),
      repeat($.function_definition),
      optional(field("body", $.block)),
      $.signature,
    ),
    greeting: $ => seq("Dear", field("target", $.target), ","),
    target: _ => choice("Main", "Kernel"),
    signature: $ => seq("Sincerely", ",", field("author", $.identifier), "."),
    import_statement: $ => seq("From", field("module", alias("Math", $.module_name)), ",", "import",
      field("name", choice(alias("Sqrt", $.identifier), alias("Min", $.identifier), alias("Max", $.identifier))), "."),

    function_definition: $ => seq(
      "Define", field("name", $.identifier),
      field("parameters", $.parameter_list), ":", field("return_type", $.int_type), ",",
      optional(field("body", $.block)), $.end,
    ),
    parameter_list: $ => seq("(", delimited($.parameter), ")"),
    parameter: $ => seq(field("name", $.identifier), ":", field("type", choice($.int_type, $.reference_type))),
    int_type: _ => "Int",
    string_type: _ => "String",
    reference_type: $ => seq($.int_type, "[", "]"),
    array_type: $ => seq($.int_type, "[", field("length", $.number), "]"),
    end: _ => seq("End", "."),
    block: $ => repeat1($._statement),
    _statement: $ => choice(
      $.declaration, $.assignment, $.say_statement, $.put_statement,
      $.return_statement, $.if_statement, $.while_statement, $.jump_statement,
    ),
    declaration: $ => seq(
      field("kind", choice("Let", "Keep")), field("name", $.identifier), ":",
      choice(
        seq(field("type", $.int_type), "=", field("value", $._expression)),
        field("type", $.array_type),
        seq(field("type", $.string_type), "=", field("value", $._string)),
      ),
      ".",
    ),
    assignment: $ => seq(field("target", choice($.identifier, $.index_expression)), "=", field("value", $._expression), "."),
    // A literal ending with an internal dot can omit the statement's external dot.
    say_statement: $ => seq("Say", $._output),
    put_statement: $ => seq("Put", $._output),
    _output: $ => choice(
      seq(field("value", choice($.string, $._expression)), "."),
      seq(field("value", $.period_string), optional(".")),
    ),
    return_statement: $ => seq("Return", field("value", $._expression), "."),
    if_statement: $ => seq("If", field("condition", $._expression), ",",
      optional(field("body", $.block)), optional(field("alternative", $.otherwise_clause)), $.end),
    otherwise_clause: $ => seq("Otherwise", ",", optional(field("body", $.block))),
    while_statement: $ => seq("While", field("condition", $._expression), ",", optional(field("body", $.block)), $.end),
    jump_statement: _ => seq(choice("Break", "Continue"), "."),

    // Each tier is explicitly left-associative. Unlike the other tiers a
    // comparison has at most one operator, as in the language reference.
    _expression: $ => $._or,
    _or: $ => choice($._and, $.or_expression),
    or_expression: $ => bin($._or, ["Or"], $._and),
    _and: $ => choice($._comparison, $.and_expression),
    and_expression: $ => bin($._and, ["And"], $._comparison),
    _comparison: $ => choice($._bit_or, $.comparison_expression),
    comparison_expression: $ => bin($._bit_or, ["==", "!=", "<=", ">=", "<", ">"], $._bit_or),
    _bit_or: $ => choice($._bit_xor, $.bit_or_expression),
    bit_or_expression: $ => bin($._bit_or, ["|"], $._bit_xor),
    _bit_xor: $ => choice($._bit_and, $.bit_xor_expression),
    bit_xor_expression: $ => bin($._bit_xor, ["^"], $._bit_and),
    _bit_and: $ => choice($._shift, $.bit_and_expression),
    bit_and_expression: $ => bin($._bit_and, ["&"], $._shift),
    _shift: $ => choice($._sum, $.shift_expression),
    shift_expression: $ => bin($._shift, ["<<", ">>"], $._sum),
    _sum: $ => choice($._product, $.sum_expression),
    sum_expression: $ => bin($._sum, ["+", "-"], $._product),
    _product: $ => choice($._atom, $.product_expression),
    product_expression: $ => bin($._product, ["*", "/", "%"], $._atom),
    _atom: $ => choice(
      $.number, $.character, $.unary_expression, $.parenthesized_expression, $.identifier,
      $.index_expression, $.call_expression, $.ask_expression, $.len_expression,
    ),
    unary_expression: $ => seq(field("operator", choice("-", "~", "Not")), field("operand", $._atom)),
    parenthesized_expression: $ => seq("(", $._expression, ")"),
    index_expression: $ => seq(field("object", $.identifier), "[", field("index", $._expression), "]"),
    call_expression: $ => seq(field("function", $.identifier), field("arguments", $.argument_list)),
    argument_list: $ => seq("(", delimited($._expression), ")"),
    ask_expression: $ => seq("Ask", "(", optional(field("timeout", $._expression)), ")"),
    len_expression: $ => seq("Len", "(", field("collection", $.identifier), ")"),

    comment: _ => token(seq("#", /[^\n]*/)),
    identifier: _ => /[A-Za-z_][A-Za-z0-9_]*/,
    number: _ => token(choice(/0[xX][0-9a-fA-F]+/, /0[bB][01]+/, /[0-9]+/)),
    character: _ => token(/'[ -~]'/),
    _string: $ => choice($.string, $.period_string),
    string: _ => token(/"[^"\x00-\x1f]*"/),
    period_string: _ => token(prec(1, /"[^"\x00-\x1f]*\."/)),
  },
});
