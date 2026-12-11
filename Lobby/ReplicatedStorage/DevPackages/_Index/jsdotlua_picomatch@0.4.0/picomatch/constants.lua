local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local object = luaupolyfill.Object

local luauregexp = require(script.Parent.Parent:WaitForChild("luau-regexp"))

local formatted = ("[^%s]"):format("\\\\/")

local formatted2 = ("(?:%s|$)"):format("\\/")
local formatted3 = ("(?:^|%s)"):format("\\/")
local formatted4 = ("%s{1,2}%s"):format("\\.", formatted2)
local v = {
	DOT_LITERAL = "\\.",
	PLUS_LITERAL = "\\+",
	QMARK_LITERAL = "\\?",
	SLASH_LITERAL = "\\/",
	ONE_CHAR = "(?=.)",
	QMARK = "[^/]",
	END_ANCHOR = formatted2,
	DOTS_SLASH = formatted4,
	NO_DOT = ("(?!%s)"):format("\\."),
	NO_DOTS = ("(?!%s%s)"):format(formatted3, formatted4),
	NO_DOT_SLASH = ("(?!%s{0,1}%s)"):format("\\.", formatted2),
	NO_DOTS_SLASH = ("(?!%s)"):format(formatted4),
	QMARK_NO_DOT = ("[^.%s]"):format("\\/"),
	STAR = ("%s*?"):format("[^/]"),
	START_ANCHOR = formatted3
}

local v2 = object.assign({}, v, {
	SLASH_LITERAL = ("[%s]"):format("\\\\/"),
	QMARK = formatted,
	STAR = ("%s*?"):format(formatted),
	DOTS_SLASH = ("%s{1,2}(?:[%s]|$)"):format("\\.", "\\\\/"),
	NO_DOT = ("(?!%s)"):format("\\."),
	NO_DOTS = ("(?!(?:^|[%s])%s{1,2}(?:[%s]|$))"):format("\\\\/", "\\.", "\\\\/"),
	NO_DOT_SLASH = ("(?!%s{0,1}(?:[%s]|$))"):format("\\.", "\\\\/"),
	NO_DOTS_SLASH = ("(?!%s{1,2}(?:[%s]|$))"):format("\\.", "\\\\/"),
	QMARK_NO_DOT = ("[^.%s]"):format("\\\\/"),
	START_ANCHOR = ("(?:^|[%s])"):format("\\\\/"),
	END_ANCHOR = ("(?:[%s]|$)"):format("\\\\/")
})
local Constants = {}
Constants.MAX_LENGTH = 65536
Constants.POSIX_REGEX_SOURCE = {
	alnum = "a-zA-Z0-9",
	alpha = "a-zA-Z",
	ascii = "\\x00-\\x7F",
	blank = " \\t",
	cntrl = "\\x00-\\x1F\\x7F",
	digit = "0-9",
	graph = "\\x21-\\x7E",
	lower = "a-z",
	print = "\\x20-\\x7E ",
	punct = "\\-!\"#$%&'()\\*+,./:;<=>?@[\\]^_`{|}~",
	space = " \\t\\r\\n\\v\\f",
	upper = "A-Z",
	word = "A-Za-z0-9_",
	xdigit = "A-Fa-f0-9"
}
Constants.REGEX_NON_SPECIAL_CHARS = "^[^@![%].,$*+?^{}()|\\/]+"
Constants.REGEX_SPECIAL_CHARS = "[-*+?.^${}(|)[%]]"
Constants.REGEX_SPECIAL_CHARS_BACKREF = luauregexp("(\\\\?)((\\W)(\\3*))")

Constants.REGEX_SPECIAL_CHARS_GLOBAL = luauregexp("([-*+?.^${}(|)[\\]])")

Constants.REPLACEMENTS = { ["***"] = "*", ["**/**"] = "**", ["**/**/**"] = "**" }
Constants.CHAR_0 = 48
Constants.CHAR_9 = 57
Constants.CHAR_UPPERCASE_A = 65
Constants.CHAR_LOWERCASE_A = 97
Constants.CHAR_UPPERCASE_Z = 90
Constants.CHAR_LOWERCASE_Z = 122
Constants.CHAR_LEFT_PARENTHESES = 40
Constants.CHAR_RIGHT_PARENTHESES = 41
Constants.CHAR_ASTERISK = 42
Constants.CHAR_AMPERSAND = 38
Constants.CHAR_AT = 64
Constants.CHAR_BACKWARD_SLASH = 92
Constants.CHAR_CARRIAGE_RETURN = 13
Constants.CHAR_CIRCUMFLEX_ACCENT = 94
Constants.CHAR_COLON = 58
Constants.CHAR_COMMA = 44
Constants.CHAR_DOT = 46
Constants.CHAR_DOUBLE_QUOTE = 34
Constants.CHAR_EQUAL = 61
Constants.CHAR_EXCLAMATION_MARK = 33
Constants.CHAR_FORM_FEED = 12
Constants.CHAR_FORWARD_SLASH = 47
Constants.CHAR_GRAVE_ACCENT = 96
Constants.CHAR_HASH = 35
Constants.CHAR_HYPHEN_MINUS = 45
Constants.CHAR_LEFT_ANGLE_BRACKET = 60
Constants.CHAR_LEFT_CURLY_BRACE = 123
Constants.CHAR_LEFT_SQUARE_BRACKET = 91
Constants.CHAR_LINE_FEED = 10
Constants.CHAR_NO_BREAK_SPACE = 160
Constants.CHAR_PERCENT = 37
Constants.CHAR_PLUS = 43
Constants.CHAR_QUESTION_MARK = 63
Constants.CHAR_RIGHT_ANGLE_BRACKET = 62
Constants.CHAR_RIGHT_CURLY_BRACE = 125
Constants.CHAR_RIGHT_SQUARE_BRACKET = 93
Constants.CHAR_SEMICOLON = 59
Constants.CHAR_SINGLE_QUOTE = 39
Constants.CHAR_SPACE = 32
Constants.CHAR_TAB = 9
Constants.CHAR_UNDERSCORE = 95
Constants.CHAR_VERTICAL_LINE = 124
Constants.CHAR_ZERO_WIDTH_NOBREAK_SPACE = 65279
Constants.SEP = "/"

function Constants.extglobChars(p)
	return {
		["!"] = { type = "negate", open = "(?:(?!(?:", close = ("))%s)"):format(p.STAR) },
		["?"] = { type = "qmark", open = "(?:", close = ")?" },
		["+"] = { type = "plus", open = "(?:", close = ")+" },
		["*"] = { type = "star", open = "(?:", close = ")*" },
		["@"] = { type = "at", open = "(?:", close = ")" }
	}
end

function Constants.globChars(p)
	return if p == true then v2 else v
end

return Constants