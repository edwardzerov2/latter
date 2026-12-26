(comment) @comment
[(string) (period_string) (character)] @string
(number) @number
[(int_type) (string_type)] @type.builtin
(target) @type
(module_name) @type
["Dear" "Sincerely" "From" "import" "Define" "Let" "Keep" "Return"
 "If" "Otherwise" "While" "End" "Break" "Continue" "Say" "Put"] @keyword
["Ask" "Len"] @function @function.builtin
["Not" "And" "Or" "=" "==" "!=" "<" ">" "<=" ">="
 "+" "-" "*" "/" "%" "~" "&" "|" "^" "<<" ">>"] @operator
["(" ")" "[" "]"] @punctuation.bracket
["," "." ":"] @punctuation.delimiter
(identifier) @variable
(function_definition name: (identifier) @function)
(parameter name: (identifier) @variable.parameter)
(call_expression function: (identifier) @function)
(import_statement name: (identifier) @function)
(declaration kind: "Keep" name: (identifier) @constant)
(signature author: (identifier) @label)
