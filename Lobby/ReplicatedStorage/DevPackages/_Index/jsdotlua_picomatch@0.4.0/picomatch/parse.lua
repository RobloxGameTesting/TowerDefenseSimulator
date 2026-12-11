local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean
local err = luaupolyfill.Error
local object = luaupolyfill.Object
local str = luaupolyfill.String
local stringUtils = require(script.Parent:WaitForChild("stringUtils"))
local stringReplace = stringUtils.stringReplace

local luauregexp = require(script.Parent.Parent:WaitForChild("luau-regexp"))
local constants = require(script.Parent:WaitForChild("constants"))
local utils = require(script.Parent:WaitForChild("utils"))

local MAX_LENGTH = constants.MAX_LENGTH
local POSIX_REGEX_SOURCE = constants.POSIX_REGEX_SOURCE
local REGEX_NON_SPECIAL_CHARS = constants.REGEX_NON_SPECIAL_CHARS
local REGEX_SPECIAL_CHARS_BACKREF = constants.REGEX_SPECIAL_CHARS_BACKREF
local replacements = constants.REPLACEMENTS

local function expandRange(list, p)
	if typeof(p.expandRange) == "function" then
		return p.expandRange(table.unpack(list), p)
	end

	array.sort(list)
	local formatted = ("[%s]"):format(array.join(list, "-"))

	if pcall(function()
		luauregexp(formatted)
	end) then
		return formatted
	end

	return array.join(array.map(list, function(p2)
		return utils.escapeRegex(p2)
	end), "..")
end

local function syntaxError(p, p2)
	return ("Missing %s: \"%s\" - use \"\\%s\" to match literal characters"):format(p, p2, p2)
end

local parse_
local object2 = setmetatable({}, {
	__call = function(_, p: string, p2)
		return parse_(p, p2)
	end
})

parse_ = function(value, p)
	if typeof(value) ~= "string" then
		error(err.new("TypeError: Expected a string"))
	end

	local input = replacements[value] or value

	local v = object.assign({}, p)
	local v2

	if typeof(v.maxLength) == "number" then
		v2 = math.min(MAX_LENGTH, v.maxLength)
	else
		v2 = MAX_LENGTH
	end

	local count = #input

	if v2 < count then
		error(err.new(("SyntaxError: Input length: %s, exceeds maximum allowed length: %s"):format(
			tostring(count),
			(tostring(v2))
		)))
	end

	local v3 = {
		type = "bos",
		value = "",
		output = v.prepend or ""
	}
	local states = { v3 }

	local v4 = boolean.toJSBoolean(v.capture) and "" or "?:"
	local windows = utils.isWindows(p)

	local globChars = constants.globChars(windows)
	local extglobChars = constants.extglobChars(globChars)

	local DOT_LITERAL = globChars.DOT_LITERAL
	local PLUS_LITERAL = globChars.PLUS_LITERAL
	local SLASH_LITERAL = globChars.SLASH_LITERAL
	local ONE_CHAR = globChars.ONE_CHAR
	local DOTS_SLASH = globChars.DOTS_SLASH
	local NO_DOT = globChars.NO_DOT
	local NO_DOT_SLASH = globChars.NO_DOT_SLASH
	local NO_DOTS_SLASH = globChars.NO_DOTS_SLASH
	local qmark = globChars.QMARK
	local QMARK_NO_DOT = globChars.QMARK_NO_DOT
	local output5 = globChars.STAR
	local START_ANCHOR = globChars.START_ANCHOR

	local function globstar(p2) -- 2 equivalent calls inferred from this helper
		local v5

		if boolean.toJSBoolean(p2.dot) then
			v5 = DOTS_SLASH
		else
			v5 = DOT_LITERAL
		end

		return ("(%s(?:(?!%s%s).)*?)"):format(v4, START_ANCHOR, v5)
	end

	local v5 = boolean.toJSBoolean(v.dot) and "" or NO_DOT
	local output6

	if boolean.toJSBoolean(v.dot) then
		output6 = qmark
	else
		output6 = QMARK_NO_DOT
	end

	if v.bash == true then
		output5 = globstar(v) -- inferred equivalent call
	end

	if boolean.toJSBoolean(v.capture) then
		output5 = ("(%s)"):format(output5)
	end

	if typeof(v.noext) == "boolean" then
		v.noextglob = v.noext
	end

	local result = {
		input = input,
		index = 0,
		start = 1,
		dot = v.dot == true,
		consumed = "",
		output = "",
		prefix = "",
		backtrack = false,
		negated = false,
		brackets = 0,
		braces = 0,
		parens = 0,
		quotes = 0,
		globstar = false,
		tokens = states
	}

	local output7 = utils.removePrefix(input, result)
	local count2 = #output7

	local v6 = {}
	local v7 = {}
	local v8 = {}
	local prev2 = v3
	local output8 = nil

	local function eos(): boolean -- 5 equivalent calls inferred from this helper
		return result.index == count2
	end

	function result.peek(p2: number?)
		local v9 = p2 == nil and 1 or p2
		return (string.sub(output7, result.index + v9, result.index + v9))
	end

	local peek = result.peek
	function result.advance()
		result.index += 1
		return string.sub(output7, result.index, result.index) or ""
	end

	local advance = result.advance
	local function remaining() -- 2 equivalent calls inferred from this helper
		return (string.sub(output7, result.index + 1))
	end

	local function consume(value2: string?, value3: number?)
		result.consumed ..= value2 or ""
		result.index += value3 or 0
	end

	local function append(state) -- 1 equivalent call inferred from this helper
		local v9 = result
		local output = v9.output
		local v10

		if state.output == nil then
			v10 = state.value
		else
			v10 = state.output
		end

		v9.output = output .. v10
		local value2 = state.value or ""
		result.consumed ..= value2
		result.index += 0
	end

	local function negate(): boolean
		local v9 = 1

		while peek() == "!" and (peek(2) ~= "(" or peek(3) == "?") do
			advance()
			result.start += 1
			v9 += 1
		end

		if v9 % 2 == 0 then
			return false
		end

		result.negated = true
		result.start += 1
		return true
	end

	local function increment(p2) -- 1 equivalent call inferred from this helper
		result[p2] += 1
		table.insert(v8, p2)
	end

	local function decrement(p2) -- 1 equivalent call inferred from this helper
		result[p2] -= 1
		table.remove(v8)
	end

	local function push(state)
		if prev2.type == "globstar" then
			local v9

			if result.braces > 0 then
				v9 = state.type == "comma" or state.type == "brace"
			else
				v9 = false
			end

			local v10

			if state.extglob == true then
				v10 = true
			elseif #v6 == 0 then
				v10 = #v6
			else
				v10 = state.type == "pipe" or state.type == "paren"
			end

			if state.type ~= "slash" and state.type ~= "paren" and not (v9 or v10) then
				result.output = str.slice(result.output, 0, -#prev2.output)
				prev2.type = "star"
				prev2.value = "*"
				prev2.output = output5
				result.output ..= prev2.output
			end
		end

		if #v6 ~= 0 and state.type ~= "paren" then
			v6[#v6].inner ..= state.value
		end

		if boolean.toJSBoolean(state.value) or boolean.toJSBoolean(state.output) then
			append(state) -- inferred equivalent call
		end

		if prev2 == nil or prev2.type ~= "text" or state.type ~= "text" then
			state.prev = prev2
			table.insert(states, state)
			prev2 = state
		else
			prev2.value ..= state.value
			prev2.output = (prev2.output or "") .. state.value
		end
	end

	local function extglobOpen(p2, p3)
		local v9 = object.assign({}, extglobChars[p3], { conditions = 1, inner = "" })

		v9.prev = prev2
		v9.parens = result.parens
		v9.output = result.output
		local output = (boolean.toJSBoolean(v.capture) and "(" or "") .. v9.open
		increment("parens") -- inferred equivalent call
		push({
			type = p2,
			value = p3,
			output = boolean.toJSBoolean(result.output) and "" or ONE_CHAR
		})

		push({ type = "paren", extglob = true, value = advance(), output = output })
		table.insert(v6, v9)
	end

	local function extglobClose(state)
		local output = state.close .. (boolean.toJSBoolean(v.capture) and ")" or "")

		if state.type == "negate" then
			local v9 = output5

			if state.inner ~= nil and #state.inner > 1 and state.inner:find("/", 1, true) ~= nil then
				v9 = globstar(v) -- inferred equivalent call
			end

			if v9 ~= output5 or eos() or luauregexp("^\\)+$"):test(remaining()) then -- inferred equivalent call
				state.close = (")$))%s"):format(v9)
				output = state.close
			end

			if state.inner:find("*", 1, true) ~= nil then
				local v10 = remaining() -- inferred equivalent call

				if v10 and luauregexp("^\\.[^\\\\/.]+$"):test(v10) then
					state.close = (")%s)%s)"):format(
						object2(v10, object.assign({}, p, { fastpaths = false })).output,
						v9
					)
					output = state.close
				end
			end

			if state.prev.type == "bos" then
				result.negatedExtglob = true
			end
		end

		push({ type = "paren", extglob = true, value = output8, output = output })
		decrement("parens") -- inferred equivalent call
	end

	if v.fastpaths == false or luauregexp("(^[*!]|[/()[\\]{}\"])"):test(output7) then
		while result.index ~= count2 do
			output8 = advance()

			if output8 == "\0" then
				continue
			end

			local v9, output, v10, value2, v11, v12, v13, v14, v15, v16, output2, v17, value3, v18, v19, v20, v21, output3, v22, value4, v23, v24, v25, v26, v27, output9, output10, v28, output4, v29, v30, output11, v31, v32, v42, output12, v44, v45, v46, v47, v48, prev, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59, v60, v61, v62, v63, v64, v65, v66, v67, v68, v69, v70, v71, v72, v73, v74, v75, match, v76, v77

			if output8 == "\\" then
				local v78 = peek()

				if (v78 ~= "/" or v.bash == true) and v78 ~= "." and v78 ~= ";" then
					if boolean.toJSBoolean(v78) then
						local v79 = luauregexp("^\\\\+")
						local v80 = result.index + 1
						local v81 = v79:exec((string.sub(output7, v80)))

						if v81 ~= nil and #v81[1] > 2 then
							local count3 = #v81[1]
							result.index += count3

							if count3 % 2 ~= 0 then
								output8 ..= "\\"
							end
						end

						if v.unescape == true then
							output8 = advance()
						else
							output8 ..= advance()
						end

						if result.brackets == 0 then
							push({ type = "text", value = output8 })
						elseif
							result.brackets > 0
							and (output8 ~= "]" or prev2.value == "[" or prev2.value == "[^")
						then
							if v.posix == false or output8 ~= ":" then
								if output8 == "[" and peek() ~= ":" or output8 == "-" and peek() == "]" then
									output8 = ("\\%s"):format(output8)
								end

								if output8 == "]" and (prev2.value == "[" or prev2.value == "[^") then
									output8 = ("\\%s"):format(output8)
								end

								if v.posix == true and output8 == "!" and prev2.value == "[" then
									output8 = "^"
								end

								prev2.value ..= output8
								v9 = { value = output8 }
								output = result.output

								if v9.output == nil then
									v10 = v9.value
								else
									v10 = v9.output
								end

								result.output = output .. v10
								value2 = v9.value or ""
								result.consumed ..= value2
								result.index += 0
							else
								v11 = str.slice(prev2.value, 1)

								if v11:find("[", 1, true) == nil then
									if output8 == "[" and peek() ~= ":" or output8 == "-" and peek() == "]" then
										output8 = ("\\%s"):format(output8)
									end

									if output8 == "]" and (prev2.value == "[" or prev2.value == "[^") then
										output8 = ("\\%s"):format(output8)
									end

									if v.posix == true and output8 == "!" and prev2.value == "[" then
										output8 = "^"
									end

									prev2.value ..= output8
									v9 = { value = output8 }
									output = result.output

									if v9.output == nil then
										v10 = v9.value
									else
										v10 = v9.output
									end

									result.output = output .. v10
									value2 = v9.value or ""
									result.consumed ..= value2
									result.index += 0
								else
									prev2.posix = true

									if v11:find(":", 1, true) == nil then
										if output8 == "[" and peek() ~= ":" or output8 == "-" and peek() == "]" then
											output8 = ("\\%s"):format(output8)
										end

										if output8 == "]" and (prev2.value == "[" or prev2.value == "[^") then
											output8 = ("\\%s"):format(output8)
										end

										if v.posix == true and output8 == "!" and prev2.value == "[" then
											output8 = "^"
										end

										prev2.value ..= output8
										v9 = { value = output8 }
										output = result.output

										if v9.output == nil then
											v10 = v9.value
										else
											v10 = v9.output
										end

										result.output = output .. v10
										value2 = v9.value or ""
										result.consumed ..= value2
										result.index += 0
									else
										v12 = str.lastIndexOf(prev2.value, "[")
										v13 = str.slice(prev2.value, 1, v12)
										v14 = str.slice(prev2.value, v12 + 2)
										v15 = POSIX_REGEX_SOURCE[v14]

										if v15 then
											prev2.value = v13 .. v15
											result.backtrack = true
											advance()

											if
												not boolean.toJSBoolean(v3.output)
												and array.indexOf(states, prev2) == 2
											then
												v3.output = ONE_CHAR
											end
										else
											if output8 == "[" and peek() ~= ":" or output8 == "-" and peek() == "]" then
												output8 = ("\\%s"):format(output8)
											end

											if output8 == "]" and (prev2.value == "[" or prev2.value == "[^") then
												output8 = ("\\%s"):format(output8)
											end

											if v.posix == true and output8 == "!" and prev2.value == "[" then
												output8 = "^"
											end

											prev2.value ..= output8
											v9 = { value = output8 }
											output = result.output

											if v9.output == nil then
												v10 = v9.value
											else
												v10 = v9.output
											end

											result.output = output .. v10
											value2 = v9.value or ""
											result.consumed ..= value2
											result.index += 0
										end
									end
								end
							end
						elseif result.quotes == 1 and output8 ~= "\"" then
							output8 = utils.escapeRegex(output8)
							prev2.value ..= output8
							v16 = { value = output8 }
							output2 = result.output

							if v16.output == nil then
								v17 = v16.value
							else
								v17 = v16.output
							end

							result.output = output2 .. v17
							value3 = v16.value or ""
							result.consumed ..= value3
							result.index += 0
						elseif output8 == "\"" then
							result.quotes = result.quotes == 1 and 0 or 1

							if v.keepQuotes == true then
								push({ type = "text", value = output8 })
							end
						elseif output8 == "(" then
							result.parens += 1
							table.insert(v8, "parens")

							push({ type = "paren", value = output8 })
						elseif output8 == ")" then
							if result.parens == 0 and v.strictBrackets == true then
								error(err.new("SyntaxError: " .. ("Missing %s: \"%s\" - use \"\\%s\" to match literal characters"):format(
									"opening",
									"(",
									"("
								)))
							end

							v18 = v6[#v6]

							if v18 == nil or result.parens ~= v18.parens + 1 then
								push({
									type = "paren",
									value = output8,
									output = boolean.toJSBoolean(result.parens) and ")" or "\\)"
								})
								result.parens -= 1
								table.remove(v8)
							else
								extglobClose(table.remove(v6))
							end
						elseif output8 == "[" then
							if v.nobracket == true then
								if v.nobracket ~= true and v.strictBrackets == true then
									error(err.new("SyntaxError: " .. ("Missing %s: \"%s\" - use \"\\%s\" to match literal characters"):format(
										"closing",
										"]",
										"]"
									)))
								end

								output8 = ("\\%s"):format(output8)
							else
								v19 = result.index + 1

								if string.sub(output7, v19):find("]", 1, true) == nil then
									if v.nobracket ~= true and v.strictBrackets == true then
										error(err.new("SyntaxError: " .. ("Missing %s: \"%s\" - use \"\\%s\" to match literal characters"):format(
											"closing",
											"]",
											"]"
										)))
									end

									output8 = ("\\%s"):format(output8)
								else
									result.brackets += 1
									table.insert(v8, "brackets")
								end
							end

							push({ type = "bracket", value = output8 })
						elseif output8 == "]" then
							if
								v.nobracket == true
								or prev2 ~= nil and prev2.type == "bracket" and #prev2.value == 1
							then
								push({
									type = "text",
									value = output8,
									output = ("\\%s"):format(output8)
								})
							elseif result.brackets == 0 then
								if v.strictBrackets == true then
									error(err.new("SyntaxError: " .. ("Missing %s: \"%s\" - use \"\\%s\" to match literal characters"):format(
										"opening",
										"[",
										"["
									)))
								end

								push({
									type = "text",
									value = output8,
									output = ("\\%s"):format(output8)
								})
							else
								result.brackets -= 1
								table.remove(v8)

								v20 = str.slice(prev2.value, 2)

								if prev2.posix ~= true and v20:sub(1, 1) == "^" and v20:find("/", 1, true) == nil then
									output8 = ("/%s"):format(output8)
								end

								prev2.value ..= output8
								v21 = { value = output8 }
								output3 = result.output

								if v21.output == nil then
									v22 = v21.value
								else
									v22 = v21.output
								end

								result.output = output3 .. v22
								value4 = v21.value or ""
								result.consumed ..= value4
								result.index += 0

								if v.literalBrackets ~= false and not utils.hasRegexChars(v20) then
									v23 = utils.escapeRegex(prev2.value)
									result.output = str.slice(result.output, 1, -#prev2.value)

									if v.literalBrackets == true then
										result.output ..= v23
										prev2.value = v23
									else
										prev2.value = ("(%s%s|%s)"):format(v4, v23, prev2.value)
										result.output ..= prev2.value
									end
								end
							end
						elseif output8 == "{" and v.nobrace ~= true then
							result.braces += 1
							table.insert(v8, "braces")

							v24 = {
								type = "brace",
								value = output8,
								output = "(",
								outputIndex = #result.output,
								tokensIndex = #result.tokens
							}

							table.insert(v7, v24)
							push(v24)
						elseif output8 == "}" then
							v25 = v7[#v7]

							if v.nobrace == true or not boolean.toJSBoolean(v25) then
								push({ type = "text", value = output8, output = output8 })
							else
								if v25.dots == true then
									v26 = array.slice(states)
									v27 = {}

									for i = #v26, 1, -1 do
										table.remove(states)

										if v26[i].type == "brace" then
											break
										end

										if v26[i].type ~= "dots" then
											table.insert(v27, 1, v26[i].value)
										end
									end

									output9 = expandRange(v27, v)
									result.backtrack = true
								else
									output9 = ")"
								end

								if v25.comma ~= true and v25.dots ~= true then
									output10 = str.slice(result.output, 1, v25.outputIndex)
									v28 = array.slice(result.tokens, v25.tokensIndex)
									v25.output = "\\{"
									v25.value = v25.output
									output9 = "\\}"
									output8 = output9
									result.output = output10

									for i, v82 in ipairs(v28) do
										output4 = result.output

										if boolean.toJSBoolean(v82.output) then
											v29 = v82.output
										else
											v29 = v82.value
										end

										result.output = output4 .. v29
									end
								end

								push({ type = "brace", value = output8, output = output9 })
								result.braces -= 1
								table.remove(v8)

								table.remove(v7)
							end
						elseif output8 == "|" then
							if #v6 > 0 then
								v30 = v6[#v6]
								v30.conditions += 1
							end

							push({ type = "text", value = output8 })
						elseif output8 == "," then
							output11 = output8

							v31 = v7[#v7]

							if boolean.toJSBoolean(v31) and v8[#v8] == "braces" then
								v31.comma = true
								output11 = "|"
							end

							push({ type = "comma", value = output8, output = output11 })
						elseif output8 == "/" then
							if prev2.type == "dot" and result.index == result.start + 1 then
								result.start = result.index + 1
								result.consumed = ""
								result.output = ""
								table.remove(states)
								prev2 = v3
							else
								push({ type = "slash", value = output8, output = SLASH_LITERAL })
							end
						elseif output8 == "." then
							if result.braces > 0 and prev2.type == "dot" then
								if prev2.value == "." then
									prev2.output = DOT_LITERAL
								end

								v32 = v7[#v7]
								prev2.type = "dots"
								prev2.output ..= output8
								prev2.value ..= output8
								v32.dots = true
							elseif
								result.braces + result.parens == 0
								and prev2.type ~= "bos"
								and prev2.type ~= "slash"
							then
								push({ type = "text", value = output8, output = DOT_LITERAL })
							else
								push({ type = "dot", value = output8, output = DOT_LITERAL })
							end
						elseif output8 == "?" then
							if
								boolean.toJSBoolean(prev2) and prev2.value == "("
								or boolean.toJSBoolean(v.noextglob) == true
								or peek() ~= "("
								or peek(2) == "?"
							then
								if boolean.toJSBoolean(prev2) and prev2.type == "paren" then
									v42 = peek()
									output12 = output8

									if v42 == "<" and not utils.supportsLookbehinds() then
										error(err.new("Node.js v10 or higher is required for regex lookbehinds"))
									end

									if prev2.value == "(" and not luauregexp("[!=<:]"):test(v42) then
										output12 = ("\\%s"):format(output8)
									elseif v42 == "<" then
										v44 = luauregexp("<([!=]|\\w+>)")
										v45 = result.index + 1

										if not v44:test((string.sub(output7, v45))) then
											output12 = ("\\%s"):format(output8)
										end
									end

									push({ type = "text", value = output8, output = output12 })
								elseif v.dot == true or prev2.type ~= "slash" and prev2.type ~= "bos" then
									push({ type = "qmark", value = output8, output = qmark })
								else
									push({ type = "qmark", value = output8, output = QMARK_NO_DOT })
								end
							else
								extglobOpen("qmark", output8)
							end
						else
							if output8 == "!" then
								if
									boolean.toJSBoolean(v.noextglob) ~= true
									and peek() == "("
									and (peek(2) ~= "?" or not luauregexp("[!=<:]"):test(peek(3)))
								then
									extglobOpen("negate", output8)
									continue
								end

								if v.nonegate ~= true and result.index == 1 then
									negate()
									continue
								end
							end

							if output8 == "+" then
								if boolean.toJSBoolean(v.noextglob) == true or peek() ~= "(" or peek(2) == "?" then
									if (prev2 == nil or prev2.value ~= "(") and v.regex ~= false then
										if
											(prev2 == nil or prev2.type ~= "bracket" and prev2.type ~= "paren" and prev2.type ~= "brace")
											and not (result.parens > 0)
										then
											push({ type = "plus", value = PLUS_LITERAL })
										else
											push({ type = "plus", value = output8 })
										end
									else
										push({
											type = "plus",
											value = output8,
											output = PLUS_LITERAL
										})
									end
								else
									extglobOpen("plus", output8)
								end
							elseif output8 == "@" then
								if boolean.toJSBoolean(v.noextglob) == true or peek() ~= "(" or peek(2) == "?" then
									push({ type = "text", value = output8 })
								else
									push({
										type = "at",
										extglob = true,
										value = output8,
										output = ""
									})
								end
							elseif output8 == "*" then
								if prev2 == nil or prev2.type ~= "globstar" and prev2.star ~= true then
									v46 = result.index + 1
									v47 = string.sub(output7, v46)

									if
										boolean.toJSBoolean(v.noextglob) == true
										or not luauregexp("^\\([^?]"):test(v47)
									then
										if prev2.type == "star" then
											if v.noglobstar == true then
												v48 = output8 or ""

												result.consumed ..= v48
												result.index += 0
											else
												prev = prev2.prev
												v49 = prev.prev
												v50 = prev.type == "slash" or prev.type == "bos"

												if boolean.toJSBoolean(v49) then
													v49 = v49.type == "star" or v49.type == "globstar"
												end

												if
													v.bash == true
													and (not v50 or v47:sub(1, 1) ~= nil and v47:sub(1, 1) ~= "/")
												then
													push({
														type = "star",
														value = output8,
														output = ""
													})
												else
													if result.braces > 0 then
														v51 = prev.type == "comma" or prev.type == "brace"
													else
														v51 = false
													end

													if #v6 > 0 then
														v52 = prev.type == "pipe" or prev.type == "paren"
													else
														v52 = false
													end

													if v50 or prev.type == "paren" or v51 or v52 then
														while str.slice(v47, 1, 4) == "/**" do
															v53 = result.index + 4
															v54 = result.index + 4
															v55 = output7:sub(v53, v54)

															if boolean.toJSBoolean(v55) and v55 ~= "/" then
																break
															end

															v47 = str.slice(v47, 4)
															result.consumed ..= "/**"
															result.index += 3
														end

														if prev.type == "bos" and eos() then -- inferred equivalent call
															prev2.type = "globstar"
															prev2.value ..= output8
															v56 = "(%s(?:(?!%s%s).)*?)"

															if boolean.toJSBoolean(v.dot) then
																v57 = DOTS_SLASH
															else
																v57 = DOT_LITERAL
															end

															prev2.output = v56:format(v4, START_ANCHOR, v57)
															result.output = prev2.output
															result.globstar = true
															v58 = output8 or ""

															result.consumed ..= v58
															result.index += 0
														elseif
															prev.type == "slash"
															and prev.prev.type ~= "bos"
															and not boolean.toJSBoolean(v49)
															and eos() -- inferred equivalent call
														then
															result.output = str.slice(result.output, 1, -#(prev.output .. prev2.output))
															prev.output = ("(?:%s"):format(prev.output)

															prev2.type = "globstar"
															v59 = "(%s(?:(?!%s%s).)*?)"

															if boolean.toJSBoolean(v.dot) then
																v60 = DOTS_SLASH
															else
																v60 = DOT_LITERAL
															end

															prev2.output = v59:format(v4, START_ANCHOR, v60) .. (v.strictSlashes and ")" or "|$)")
															prev2.value ..= output8
															result.globstar = true
															result.output ..= prev.output .. prev2.output
															v61 = output8 or ""

															result.consumed ..= v61
															result.index += 0
														elseif
															prev.type == "slash"
															and prev.prev.type ~= "bos"
															and v47:sub(1, 1) == "/"
														then
															v62 = v47:sub(2, 2) == nil and "" or "|$"

															result.output = str.slice(result.output, 1, -#(prev.output .. prev2.output))
															prev.output = ("(?:%s"):format(prev.output)

															prev2.type = "globstar"
															v63 = "%s%s|%s%s)"
															v64 = "(%s(?:(?!%s%s).)*?)"

															if boolean.toJSBoolean(v.dot) then
																v65 = DOTS_SLASH
															else
																v65 = DOT_LITERAL
															end

															prev2.output = v63:format(
																v64:format(v4, START_ANCHOR, v65),
																SLASH_LITERAL,
																SLASH_LITERAL,
																v62
															)
															prev2.value ..= output8

															result.output ..= prev.output .. prev2.output
															result.globstar = true
															v66 = output8 .. advance() or ""
															result.consumed ..= v66
															result.index += 0

															push({
																type = "slash",
																value = "/",
																output = ""
															})
														elseif prev.type == "bos" and v47:sub(1, 1) == "/" then
															prev2.type = "globstar"
															prev2.value ..= output8
															v67 = "(?:^|%s|%s%s)"
															v68 = "(%s(?:(?!%s%s).)*?)"

															if boolean.toJSBoolean(v.dot) then
																v69 = DOTS_SLASH
															else
																v69 = DOT_LITERAL
															end

															prev2.output = v67:format(
																SLASH_LITERAL,
																v68:format(v4, START_ANCHOR, v69),
																SLASH_LITERAL
															)
															result.output = prev2.output
															result.globstar = true
															v70 = output8 .. advance() or ""
															result.consumed ..= v70
															result.index += 0

															push({
																type = "slash",
																value = "/",
																output = ""
															})
														else
															result.output = str.slice(result.output, 1, -#prev2.output)

															prev2.type = "globstar"
															v71 = "(%s(?:(?!%s%s).)*?)"

															if boolean.toJSBoolean(v.dot) then
																v72 = DOTS_SLASH
															else
																v72 = DOT_LITERAL
															end

															prev2.output = v71:format(v4, START_ANCHOR, v72)
															prev2.value ..= output8

															result.output ..= prev2.output
															result.globstar = true
															v73 = output8 or ""

															result.consumed ..= v73
															result.index += 0
														end
													else
														push({
															type = "star",
															value = output8,
															output = ""
														})
													end
												end
											end
										else
											v74 = {
												type = "star",
												value = output8,
												output = output5
											}

											if v.bash == true then
												v74.output = ".*?"

												if prev2.type == "bos" or prev2.type == "slash" then
													v74.output = v5 .. v74.output
												end
											elseif
												prev2 == nil
												or prev2.type ~= "bracket" and prev2.type ~= "paren"
												or v.regex ~= true
											then
												if
													result.index == result.start
													or prev2.type == "slash"
													or prev2.type == "dot"
												then
													if prev2.type == "dot" then
														result.output ..= NO_DOT_SLASH
														prev2.output ..= NO_DOT_SLASH
													elseif v.dot == true then
														result.output ..= NO_DOTS_SLASH
														prev2.output ..= NO_DOTS_SLASH
													else
														result.output ..= v5
														prev2.output ..= v5
													end

													if peek() ~= "*" then
														result.output ..= ONE_CHAR
														prev2.output ..= ONE_CHAR
													end
												end
											else
												v74.output = output8
											end

											push(v74)
										end
									else
										extglobOpen("star", output8)
									end
								else
									prev2.type = "star"
									prev2.star = true
									prev2.value ..= output8
									prev2.output = output5
									result.backtrack = true
									result.globstar = true
									v75 = output8 or ""

									result.consumed ..= v75
									result.index += 0
								end
							else
								if output8 == "$" or output8 == "^" then
									output8 = ("\\%s"):format(output8)
								end

								match = string.match
								v76 = result.index + 1
								v77 = match(string.sub(output7, v76), REGEX_NON_SPECIAL_CHARS)

								if v77 ~= nil then
									output8 ..= v77
									result.index += #v77
								end

								push({ type = "text", value = output8 })
							end
						end
					else
						output8 ..= "\\"
						push({ type = "text", value = output8 })
					end
				end
			elseif result.brackets > 0 and (output8 ~= "]" or prev2.value == "[" or prev2.value == "[^") then
				if v.posix == false or output8 ~= ":" then
					if output8 == "[" and peek() ~= ":" or output8 == "-" and peek() == "]" then
						output8 = ("\\%s"):format(output8)
					end

					if output8 == "]" and (prev2.value == "[" or prev2.value == "[^") then
						output8 = ("\\%s"):format(output8)
					end

					if v.posix == true and output8 == "!" and prev2.value == "[" then
						output8 = "^"
					end

					prev2.value ..= output8
					v9 = { value = output8 }
					output = result.output

					if v9.output == nil then
						v10 = v9.value
					else
						v10 = v9.output
					end

					result.output = output .. v10
					value2 = v9.value or ""
					result.consumed ..= value2
					result.index += 0
				else
					v11 = str.slice(prev2.value, 1)

					if v11:find("[", 1, true) == nil then
						if output8 == "[" and peek() ~= ":" or output8 == "-" and peek() == "]" then
							output8 = ("\\%s"):format(output8)
						end

						if output8 == "]" and (prev2.value == "[" or prev2.value == "[^") then
							output8 = ("\\%s"):format(output8)
						end

						if v.posix == true and output8 == "!" and prev2.value == "[" then
							output8 = "^"
						end

						prev2.value ..= output8
						v9 = { value = output8 }
						output = result.output

						if v9.output == nil then
							v10 = v9.value
						else
							v10 = v9.output
						end

						result.output = output .. v10
						value2 = v9.value or ""
						result.consumed ..= value2
						result.index += 0
					else
						prev2.posix = true

						if v11:find(":", 1, true) == nil then
							if output8 == "[" and peek() ~= ":" or output8 == "-" and peek() == "]" then
								output8 = ("\\%s"):format(output8)
							end

							if output8 == "]" and (prev2.value == "[" or prev2.value == "[^") then
								output8 = ("\\%s"):format(output8)
							end

							if v.posix == true and output8 == "!" and prev2.value == "[" then
								output8 = "^"
							end

							prev2.value ..= output8
							v9 = { value = output8 }
							output = result.output

							if v9.output == nil then
								v10 = v9.value
							else
								v10 = v9.output
							end

							result.output = output .. v10
							value2 = v9.value or ""
							result.consumed ..= value2
							result.index += 0
						else
							v12 = str.lastIndexOf(prev2.value, "[")
							v13 = str.slice(prev2.value, 1, v12)
							v14 = str.slice(prev2.value, v12 + 2)
							v15 = POSIX_REGEX_SOURCE[v14]

							if v15 then
								prev2.value = v13 .. v15
								result.backtrack = true
								advance()

								if not boolean.toJSBoolean(v3.output) and array.indexOf(states, prev2) == 2 then
									v3.output = ONE_CHAR
								end
							else
								if output8 == "[" and peek() ~= ":" or output8 == "-" and peek() == "]" then
									output8 = ("\\%s"):format(output8)
								end

								if output8 == "]" and (prev2.value == "[" or prev2.value == "[^") then
									output8 = ("\\%s"):format(output8)
								end

								if v.posix == true and output8 == "!" and prev2.value == "[" then
									output8 = "^"
								end

								prev2.value ..= output8
								v9 = { value = output8 }
								output = result.output

								if v9.output == nil then
									v10 = v9.value
								else
									v10 = v9.output
								end

								result.output = output .. v10
								value2 = v9.value or ""
								result.consumed ..= value2
								result.index += 0
							end
						end
					end
				end
			elseif result.quotes == 1 and output8 ~= "\"" then
				output8 = utils.escapeRegex(output8)
				prev2.value ..= output8
				v16 = { value = output8 }
				output2 = result.output

				if v16.output == nil then
					v17 = v16.value
				else
					v17 = v16.output
				end

				result.output = output2 .. v17
				value3 = v16.value or ""
				result.consumed ..= value3
				result.index += 0
			elseif output8 == "\"" then
				result.quotes = result.quotes == 1 and 0 or 1

				if v.keepQuotes == true then
					push({ type = "text", value = output8 })
				end
			elseif output8 == "(" then
				result.parens += 1
				table.insert(v8, "parens")

				push({ type = "paren", value = output8 })
			elseif output8 == ")" then
				if result.parens == 0 and v.strictBrackets == true then
					error(err.new("SyntaxError: " .. ("Missing %s: \"%s\" - use \"\\%s\" to match literal characters"):format(
						"opening",
						"(",
						"("
					)))
				end

				v18 = v6[#v6]

				if v18 == nil or result.parens ~= v18.parens + 1 then
					push({
						type = "paren",
						value = output8,
						output = boolean.toJSBoolean(result.parens) and ")" or "\\)"
					})
					result.parens -= 1
					table.remove(v8)
				else
					extglobClose(table.remove(v6))
				end
			elseif output8 == "[" then
				if v.nobracket == true then
					if v.nobracket ~= true and v.strictBrackets == true then
						error(err.new("SyntaxError: " .. ("Missing %s: \"%s\" - use \"\\%s\" to match literal characters"):format(
							"closing",
							"]",
							"]"
						)))
					end

					output8 = ("\\%s"):format(output8)
				else
					v19 = result.index + 1

					if string.sub(output7, v19):find("]", 1, true) == nil then
						if v.nobracket ~= true and v.strictBrackets == true then
							error(err.new("SyntaxError: " .. ("Missing %s: \"%s\" - use \"\\%s\" to match literal characters"):format(
								"closing",
								"]",
								"]"
							)))
						end

						output8 = ("\\%s"):format(output8)
					else
						result.brackets += 1
						table.insert(v8, "brackets")
					end
				end

				push({ type = "bracket", value = output8 })
			elseif output8 == "]" then
				if v.nobracket == true or prev2 ~= nil and prev2.type == "bracket" and #prev2.value == 1 then
					push({ type = "text", value = output8, output = ("\\%s"):format(output8) })
				elseif result.brackets == 0 then
					if v.strictBrackets == true then
						error(err.new("SyntaxError: " .. ("Missing %s: \"%s\" - use \"\\%s\" to match literal characters"):format(
							"opening",
							"[",
							"["
						)))
					end

					push({ type = "text", value = output8, output = ("\\%s"):format(output8) })
				else
					result.brackets -= 1
					table.remove(v8)

					v20 = str.slice(prev2.value, 2)

					if prev2.posix ~= true and v20:sub(1, 1) == "^" and v20:find("/", 1, true) == nil then
						output8 = ("/%s"):format(output8)
					end

					prev2.value ..= output8
					v21 = { value = output8 }
					output3 = result.output

					if v21.output == nil then
						v22 = v21.value
					else
						v22 = v21.output
					end

					result.output = output3 .. v22
					value4 = v21.value or ""
					result.consumed ..= value4
					result.index += 0

					if v.literalBrackets ~= false and not utils.hasRegexChars(v20) then
						v23 = utils.escapeRegex(prev2.value)
						result.output = str.slice(result.output, 1, -#prev2.value)

						if v.literalBrackets == true then
							result.output ..= v23
							prev2.value = v23
						else
							prev2.value = ("(%s%s|%s)"):format(v4, v23, prev2.value)
							result.output ..= prev2.value
						end
					end
				end
			elseif output8 == "{" and v.nobrace ~= true then
				result.braces += 1
				table.insert(v8, "braces")

				v24 = {
					type = "brace",
					value = output8,
					output = "(",
					outputIndex = #result.output,
					tokensIndex = #result.tokens
				}

				table.insert(v7, v24)
				push(v24)
			elseif output8 == "}" then
				v25 = v7[#v7]

				if v.nobrace == true or not boolean.toJSBoolean(v25) then
					push({ type = "text", value = output8, output = output8 })
				else
					if v25.dots == true then
						v26 = array.slice(states)
						v27 = {}

						for i = #v26, 1, -1 do
							table.remove(states)

							if v26[i].type == "brace" then
								break
							end

							if v26[i].type ~= "dots" then
								table.insert(v27, 1, v26[i].value)
							end
						end

						output9 = expandRange(v27, v)
						result.backtrack = true
					else
						output9 = ")"
					end

					if v25.comma ~= true and v25.dots ~= true then
						output10 = str.slice(result.output, 1, v25.outputIndex)
						v28 = array.slice(result.tokens, v25.tokensIndex)
						v25.output = "\\{"
						v25.value = v25.output
						output9 = "\\}"
						output8 = output9
						result.output = output10

						for i, v82 in ipairs(v28) do
							output4 = result.output

							if boolean.toJSBoolean(v82.output) then
								v29 = v82.output
							else
								v29 = v82.value
							end

							result.output = output4 .. v29
						end
					end

					push({ type = "brace", value = output8, output = output9 })
					result.braces -= 1
					table.remove(v8)

					table.remove(v7)
				end
			elseif output8 == "|" then
				if #v6 > 0 then
					v30 = v6[#v6]
					v30.conditions += 1
				end

				push({ type = "text", value = output8 })
			elseif output8 == "," then
				output11 = output8

				v31 = v7[#v7]

				if boolean.toJSBoolean(v31) and v8[#v8] == "braces" then
					v31.comma = true
					output11 = "|"
				end

				push({ type = "comma", value = output8, output = output11 })
			elseif output8 == "/" then
				if prev2.type == "dot" and result.index == result.start + 1 then
					result.start = result.index + 1
					result.consumed = ""
					result.output = ""
					table.remove(states)
					prev2 = v3
				else
					push({ type = "slash", value = output8, output = SLASH_LITERAL })
				end
			elseif output8 == "." then
				if result.braces > 0 and prev2.type == "dot" then
					if prev2.value == "." then
						prev2.output = DOT_LITERAL
					end

					v32 = v7[#v7]
					prev2.type = "dots"
					prev2.output ..= output8
					prev2.value ..= output8
					v32.dots = true
				elseif result.braces + result.parens == 0 and prev2.type ~= "bos" and prev2.type ~= "slash" then
					push({ type = "text", value = output8, output = DOT_LITERAL })
				else
					push({ type = "dot", value = output8, output = DOT_LITERAL })
				end
			elseif output8 == "?" then
				if
					boolean.toJSBoolean(prev2) and prev2.value == "("
					or boolean.toJSBoolean(v.noextglob) == true
					or peek() ~= "("
					or peek(2) == "?"
				then
					if boolean.toJSBoolean(prev2) and prev2.type == "paren" then
						v42 = peek()
						output12 = output8

						if v42 == "<" and not utils.supportsLookbehinds() then
							error(err.new("Node.js v10 or higher is required for regex lookbehinds"))
						end

						if prev2.value == "(" and not luauregexp("[!=<:]"):test(v42) then
							output12 = ("\\%s"):format(output8)
						elseif v42 == "<" then
							v44 = luauregexp("<([!=]|\\w+>)")
							v45 = result.index + 1

							if not v44:test((string.sub(output7, v45))) then
								output12 = ("\\%s"):format(output8)
							end
						end

						push({ type = "text", value = output8, output = output12 })
					elseif v.dot == true or prev2.type ~= "slash" and prev2.type ~= "bos" then
						push({ type = "qmark", value = output8, output = qmark })
					else
						push({ type = "qmark", value = output8, output = QMARK_NO_DOT })
					end
				else
					extglobOpen("qmark", output8)
				end
			else
				if output8 == "!" then
					if
						boolean.toJSBoolean(v.noextglob) ~= true
						and peek() == "("
						and (peek(2) ~= "?" or not luauregexp("[!=<:]"):test(peek(3)))
					then
						extglobOpen("negate", output8)
						continue
					end

					if v.nonegate ~= true and result.index == 1 then
						negate()
						continue
					end
				end

				if output8 == "+" then
					if boolean.toJSBoolean(v.noextglob) == true or peek() ~= "(" or peek(2) == "?" then
						if (prev2 == nil or prev2.value ~= "(") and v.regex ~= false then
							if
								(prev2 == nil or prev2.type ~= "bracket" and prev2.type ~= "paren" and prev2.type ~= "brace")
								and not (result.parens > 0)
							then
								push({ type = "plus", value = PLUS_LITERAL })
							else
								push({ type = "plus", value = output8 })
							end
						else
							push({ type = "plus", value = output8, output = PLUS_LITERAL })
						end
					else
						extglobOpen("plus", output8)
					end
				elseif output8 == "@" then
					if boolean.toJSBoolean(v.noextglob) == true or peek() ~= "(" or peek(2) == "?" then
						push({ type = "text", value = output8 })
					else
						push({ type = "at", extglob = true, value = output8, output = "" })
					end
				elseif output8 == "*" then
					if prev2 == nil or prev2.type ~= "globstar" and prev2.star ~= true then
						v46 = result.index + 1
						v47 = string.sub(output7, v46)

						if boolean.toJSBoolean(v.noextglob) == true or not luauregexp("^\\([^?]"):test(v47) then
							if prev2.type == "star" then
								if v.noglobstar == true then
									v48 = output8 or ""

									result.consumed ..= v48
									result.index += 0
								else
									prev = prev2.prev
									v49 = prev.prev
									v50 = prev.type == "slash" or prev.type == "bos"

									if boolean.toJSBoolean(v49) then
										v49 = v49.type == "star" or v49.type == "globstar"
									end

									if
										v.bash == true
										and (not v50 or v47:sub(1, 1) ~= nil and v47:sub(1, 1) ~= "/")
									then
										push({ type = "star", value = output8, output = "" })
									else
										if result.braces > 0 then
											v51 = prev.type == "comma" or prev.type == "brace"
										else
											v51 = false
										end

										if #v6 > 0 then
											v52 = prev.type == "pipe" or prev.type == "paren"
										else
											v52 = false
										end

										if v50 or prev.type == "paren" or v51 or v52 then
											while str.slice(v47, 1, 4) == "/**" do
												v53 = result.index + 4
												v54 = result.index + 4
												v55 = output7:sub(v53, v54)

												if boolean.toJSBoolean(v55) and v55 ~= "/" then
													break
												end

												v47 = str.slice(v47, 4)
												result.consumed ..= "/**"
												result.index += 3
											end

											if prev.type == "bos" and eos() then -- inferred equivalent call
												prev2.type = "globstar"
												prev2.value ..= output8
												v56 = "(%s(?:(?!%s%s).)*?)"

												if boolean.toJSBoolean(v.dot) then
													v57 = DOTS_SLASH
												else
													v57 = DOT_LITERAL
												end

												prev2.output = v56:format(v4, START_ANCHOR, v57)
												result.output = prev2.output
												result.globstar = true
												v58 = output8 or ""

												result.consumed ..= v58
												result.index += 0
											elseif
												prev.type == "slash"
												and prev.prev.type ~= "bos"
												and not boolean.toJSBoolean(v49)
												and eos() -- inferred equivalent call
											then
												result.output = str.slice(result.output, 1, -#(prev.output .. prev2.output))
												prev.output = ("(?:%s"):format(prev.output)

												prev2.type = "globstar"
												v59 = "(%s(?:(?!%s%s).)*?)"

												if boolean.toJSBoolean(v.dot) then
													v60 = DOTS_SLASH
												else
													v60 = DOT_LITERAL
												end

												prev2.output = v59:format(v4, START_ANCHOR, v60) .. (v.strictSlashes and ")" or "|$)")
												prev2.value ..= output8
												result.globstar = true
												result.output ..= prev.output .. prev2.output
												v61 = output8 or ""

												result.consumed ..= v61
												result.index += 0
											elseif
												prev.type == "slash"
												and prev.prev.type ~= "bos"
												and v47:sub(1, 1) == "/"
											then
												v62 = v47:sub(2, 2) == nil and "" or "|$"

												result.output = str.slice(result.output, 1, -#(prev.output .. prev2.output))
												prev.output = ("(?:%s"):format(prev.output)

												prev2.type = "globstar"
												v63 = "%s%s|%s%s)"
												v64 = "(%s(?:(?!%s%s).)*?)"

												if boolean.toJSBoolean(v.dot) then
													v65 = DOTS_SLASH
												else
													v65 = DOT_LITERAL
												end

												prev2.output = v63:format(
													v64:format(v4, START_ANCHOR, v65),
													SLASH_LITERAL,
													SLASH_LITERAL,
													v62
												)
												prev2.value ..= output8

												result.output ..= prev.output .. prev2.output
												result.globstar = true
												v66 = output8 .. advance() or ""
												result.consumed ..= v66
												result.index += 0

												push({ type = "slash", value = "/", output = "" })
											elseif prev.type == "bos" and v47:sub(1, 1) == "/" then
												prev2.type = "globstar"
												prev2.value ..= output8
												v67 = "(?:^|%s|%s%s)"
												v68 = "(%s(?:(?!%s%s).)*?)"

												if boolean.toJSBoolean(v.dot) then
													v69 = DOTS_SLASH
												else
													v69 = DOT_LITERAL
												end

												prev2.output = v67:format(
													SLASH_LITERAL,
													v68:format(v4, START_ANCHOR, v69),
													SLASH_LITERAL
												)
												result.output = prev2.output
												result.globstar = true
												v70 = output8 .. advance() or ""
												result.consumed ..= v70
												result.index += 0

												push({ type = "slash", value = "/", output = "" })
											else
												result.output = str.slice(result.output, 1, -#prev2.output)

												prev2.type = "globstar"
												v71 = "(%s(?:(?!%s%s).)*?)"

												if boolean.toJSBoolean(v.dot) then
													v72 = DOTS_SLASH
												else
													v72 = DOT_LITERAL
												end

												prev2.output = v71:format(v4, START_ANCHOR, v72)
												prev2.value ..= output8

												result.output ..= prev2.output
												result.globstar = true
												v73 = output8 or ""

												result.consumed ..= v73
												result.index += 0
											end
										else
											push({ type = "star", value = output8, output = "" })
										end
									end
								end
							else
								v74 = { type = "star", value = output8, output = output5 }

								if v.bash == true then
									v74.output = ".*?"

									if prev2.type == "bos" or prev2.type == "slash" then
										v74.output = v5 .. v74.output
									end
								elseif
									prev2 == nil
									or prev2.type ~= "bracket" and prev2.type ~= "paren"
									or v.regex ~= true
								then
									if result.index == result.start or prev2.type == "slash" or prev2.type == "dot" then
										if prev2.type == "dot" then
											result.output ..= NO_DOT_SLASH
											prev2.output ..= NO_DOT_SLASH
										elseif v.dot == true then
											result.output ..= NO_DOTS_SLASH
											prev2.output ..= NO_DOTS_SLASH
										else
											result.output ..= v5
											prev2.output ..= v5
										end

										if peek() ~= "*" then
											result.output ..= ONE_CHAR
											prev2.output ..= ONE_CHAR
										end
									end
								else
									v74.output = output8
								end

								push(v74)
							end
						else
							extglobOpen("star", output8)
						end
					else
						prev2.type = "star"
						prev2.star = true
						prev2.value ..= output8
						prev2.output = output5
						result.backtrack = true
						result.globstar = true
						v75 = output8 or ""

						result.consumed ..= v75
						result.index += 0
					end
				else
					if output8 == "$" or output8 == "^" then
						output8 = ("\\%s"):format(output8)
					end

					match = string.match
					v76 = result.index + 1
					v77 = match(string.sub(output7, v76), REGEX_NON_SPECIAL_CHARS)

					if v77 ~= nil then
						output8 ..= v77
						result.index += #v77
					end

					push({ type = "text", value = output8 })
				end
			end
		end

		while result.brackets > 0 do
			if v.strictBrackets == true then
				error(err.new("SyntaxError: " .. ("Missing %s: \"%s\" - use \"\\%s\" to match literal characters"):format(
					"closing",
					"]",
					"]"
				)))
			end

			result.output = utils.escapeLast(result.output, "[")
			result.brackets -= 1
			table.remove(v8)
		end

		while result.parens > 0 do
			if v.strictBrackets == true then
				error(err.new("SyntaxError: " .. ("Missing %s: \"%s\" - use \"\\%s\" to match literal characters"):format(
					"closing",
					")",
					")"
				)))
			end

			result.output = utils.escapeLast(result.output, "(")
			result.parens -= 1
			table.remove(v8)
		end

		while result.braces > 0 do
			if v.strictBrackets == true then
				error(err.new("SyntaxError: " .. ("Missing %s: \"%s\" - use \"\\%s\" to match literal characters"):format(
					"closing",
					"}",
					"}"
				)))
			end

			result.output = utils.escapeLast(result.output, "{")
			result.braces -= 1
			table.remove(v8)
		end

		if v.strictSlashes ~= true and (prev2.type == "star" or prev2.type == "bracket") then
			push({ type = "maybe_slash", value = "", output = ("%s?"):format(SLASH_LITERAL) })
		end

		if result.backtrack ~= true then
			return result
		end

		result.output = ""

		for _, token in ipairs(result.tokens) do
			local output = result.output
			local v9

			if token.output == nil then
				v9 = token.value
			else
				v9 = token.output
			end

			result.output = output .. v9

			if token.suffix then
				result.output ..= token.suffix
			end
		end

		return result
	else
		local v9 = false

		local v10 = stringReplace(output7, REGEX_SPECIAL_CHARS_BACKREF, function(p2, p3, list, p4, list2, p5)
			if p4 == "\\" then
				v9 = true
				return p2
			end

			if p4 == "?" then
				if boolean.toJSBoolean(p3) then
					return p3 .. "?" .. (list2 == nil and "" or string.rep(qmark, #list2))
				end

				if p5 == 0 then
					return output6 .. (list2 == nil and "" or string.rep(qmark, #list2))
				end

				return string.rep(qmark, #list)
			end

			if p4 == "." then
				return string.rep(DOT_LITERAL, #list)
			end

			if p4 == "*" then
				if boolean.toJSBoolean(p3) then
					return p3 .. "*" .. (list2 == nil and "" or output5)
				end

				return output5
			elseif boolean.toJSBoolean(p3) then
				return p2
			else
				return (("\\%s"):format(p2))
			end
		end)

		if v9 == true then
			if v.unescape == true then
			end

			error("not implemented")
		end

		if v10 == output7 and v.contains == true then
			result.output = output7
			return result
		end

		result.output = utils.wrapOutput(v10, result, p)
		return result
	end
end

function object2.fastpaths(list: string, p)
	local v = object.assign({}, p)
	local v2

	if typeof(v.maxLength) == "number" then
		v2 = math.min(MAX_LENGTH, v.maxLength)
	else
		v2 = MAX_LENGTH
	end

	local count = #list

	if v2 < count then
		error(err.new(("SyntaxError: Input length: %s, exceeds maximum allowed length: %s"):format(
			tostring(count),
			(tostring(v2))
		)))
	end

	list = boolean.toJSBoolean(replacements[list]) and replacements[list] or list
	local windows = utils.isWindows(p)

	local globChars = constants.globChars(windows)

	local DOT_LITERAL = globChars.DOT_LITERAL
	local SLASH_LITERAL = globChars.SLASH_LITERAL
	local ONE_CHAR = globChars.ONE_CHAR
	local DOTS_SLASH = globChars.DOTS_SLASH
	local v3 = globChars.NO_DOT
	local v4 = globChars.NO_DOTS
	local NO_DOTS_SLASH = globChars.NO_DOTS_SLASH
	local star = globChars.STAR
	local START_ANCHOR = globChars.START_ANCHOR

	if not boolean.toJSBoolean(v.dot) then
		v4 = v3
	end

	if boolean.toJSBoolean(v.dot) then
		v3 = NO_DOTS_SLASH
	end

	local v5 = boolean.toJSBoolean(v.capture) and "" or "?:"

	local v6 = v.bash == true and ".*?" or star

	if boolean.toJSBoolean(v.capture) then
		v6 = ("(%s)"):format(v6)
	end

	local function globstar(p2) -- 4 equivalent calls inferred from this helper
		if p2.noglobstar == true then
			return v6
		end

		local v7

		if boolean.toJSBoolean(p2.dot) then
			v7 = DOTS_SLASH
		else
			v7 = DOT_LITERAL
		end

		return ("(%s(?:(?!%s%s).)*?)"):format(v5, START_ANCHOR, v7)
	end

	local function create(p2)
		if p2 == "*" then
			return ("%s%s%s"):format(v4, ONE_CHAR, v6)
		elseif p2 == ".*" then
			return ("%s%s%s"):format(DOT_LITERAL, ONE_CHAR, v6)
		elseif p2 == "*.*" then
			return ("%s%s%s%s%s"):format(v4, v6, DOT_LITERAL, ONE_CHAR, v6)
		elseif p2 == "*/*" then
			return ("%s%s%s%s%s%s"):format(v4, v6, SLASH_LITERAL, ONE_CHAR, v3, v6)
		end

		if p2 == "**" then
			return v4 .. globstar(v) -- inferred equivalent call
		elseif p2 == "**/*" then
			return ("(?:%s%s%s)?%s%s%s"):format(v4, globstar(v), SLASH_LITERAL, v3, ONE_CHAR, v6) -- inferred equivalent call
		elseif p2 == "**/*.*" then
			return ("(?:%s%s%s)?%s%s%s%s%s"):format(v4, globstar(v), SLASH_LITERAL, v3, v6, DOT_LITERAL, ONE_CHAR, v6) -- inferred equivalent call
		elseif p2 == "**/.*" then
			return ("(?:%s%s%s)?%s%s%s"):format(v4, globstar(v), SLASH_LITERAL, DOT_LITERAL, ONE_CHAR, v6) -- inferred equivalent call
		else
			local v7 = luauregexp("^(.*?)\\.(\\w+)$"):exec(p2)

			if not boolean.toJSBoolean(v7) then
				return nil
			end

			local v8 = create(v7[2])

			if boolean.toJSBoolean(v8) then
				return v8 .. DOT_LITERAL .. v7[3]
			end

			return nil
		end
	end

	local v7 = create((utils.removePrefix(list, { negated = false, prefix = "" })))

	if v7 ~= nil and boolean.toJSBoolean(v7) and v.strictSlashes ~= true then
		return v7 .. ("%s?"):format(SLASH_LITERAL)
	end

	return v7
end

return object2