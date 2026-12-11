local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local boolean = luaupolyfill.Boolean
local str = luaupolyfill.String

local utils = require(script.Parent:WaitForChild("utils"))
local constants = require(script.Parent:WaitForChild("constants"))

local CHAR_ASTERISK = constants.CHAR_ASTERISK
local CHAR_AT = constants.CHAR_AT
local CHAR_BACKWARD_SLASH = constants.CHAR_BACKWARD_SLASH
local CHAR_COMMA = constants.CHAR_COMMA
local CHAR_DOT = constants.CHAR_DOT
local CHAR_EXCLAMATION_MARK = constants.CHAR_EXCLAMATION_MARK
local CHAR_FORWARD_SLASH = constants.CHAR_FORWARD_SLASH
local CHAR_LEFT_CURLY_BRACE = constants.CHAR_LEFT_CURLY_BRACE
local CHAR_LEFT_PARENTHESES = constants.CHAR_LEFT_PARENTHESES
local CHAR_LEFT_SQUARE_BRACKET = constants.CHAR_LEFT_SQUARE_BRACKET
local CHAR_PLUS = constants.CHAR_PLUS
local CHAR_QUESTION_MARK = constants.CHAR_QUESTION_MARK
local CHAR_RIGHT_CURLY_BRACE = constants.CHAR_RIGHT_CURLY_BRACE
local CHAR_RIGHT_PARENTHESES = constants.CHAR_RIGHT_PARENTHESES
local CHAR_RIGHT_SQUARE_BRACKET = constants.CHAR_RIGHT_SQUARE_BRACKET

local function isPathSeparator(p): boolean -- 1 equivalent call inferred from this helper
	return p == CHAR_FORWARD_SLASH or p == CHAR_BACKWARD_SLASH
end

local function depth(state) -- 2 equivalent calls inferred from this helper
	if state.isPrefix ~= true then
		state.depth = boolean.toJSBoolean(state.isGlobstar) and 1e999 or 1
	end
end

local function scan(input: string, options)
	local v = options or {}

	local v2 = #input + 1
	local v3 = v.parts == true or v.scanToEnd == true
	local slashes = {}
	local tokens = {}
	local slices = {}

	local v4 = input
	local count = 0
	local total = 1
	local v5 = 1
	local isBrace = false
	local isBracket = false
	local isGlob = false
	local isExtglob = false
	local isGlobstar = false
	local v6 = false
	local v7 = false
	local negated = false
	local negatedExtglob = false
	local v8 = false
	local v9 = 0
	local v10 = nil
	local v11 = nil

	local function eos(): boolean
		return v2 <= count
	end

	local function peek()
		return str.charCodeAt(v4, count + 1)
	end

	local function advance() -- 15 equivalent calls inferred from this helper
		v10 = v11
		count += 1
		return str.charCodeAt(v4, count)
	end

	local v12 = { value = "", depth = 0, isGlob = false }

	while count < v2 do
		v11 = advance() -- inferred equivalent call

		if v11 == CHAR_BACKWARD_SLASH then
			v12.backslashes = true
			v7 = v12.backslashes
			v11 = advance() -- inferred equivalent call

			v6 = v11 == CHAR_LEFT_CURLY_BRACE or v6
		elseif v6 == true or v11 == CHAR_LEFT_CURLY_BRACE then
			v9 += 1

			while (v2 <= count) ~= true do
				local toJSBoolean = boolean.toJSBoolean
				v11 = advance() -- inferred equivalent call

				if not toJSBoolean(v11) then
					break
				end

				if v11 == CHAR_BACKWARD_SLASH then
					v12.backslashes = true
					v7 = v12.backslashes
					advance() -- inferred equivalent call
				elseif v11 == CHAR_LEFT_CURLY_BRACE then
					v9 += 1
				elseif v6 == true or v11 ~= CHAR_DOT then
					if v6 == true or v11 ~= CHAR_COMMA then
						if v11 == CHAR_RIGHT_CURLY_BRACE then
							v9 -= 1

							if v9 == 0 then
								v12.isBrace = true
								isBrace = v12.isBrace
								v6 = false
								v8 = true
								break
							end
						end
					else
						v12.isBrace = true
						isBrace = v12.isBrace
						v12.isGlob = true
						isGlob = v12.isGlob
						v8 = true

						if v3 ~= true then
							break
						end
					end
				else
					v11 = advance() -- inferred equivalent call

					if v11 == CHAR_DOT then
						v12.isBrace = true
						isBrace = v12.isBrace
						v12.isGlob = true
						isGlob = v12.isGlob
						v8 = true

						if v3 ~= true then
							break
						end
					elseif v6 == true or v11 ~= CHAR_COMMA then
						if v11 == CHAR_RIGHT_CURLY_BRACE then
							v9 -= 1

							if v9 == 0 then
								v12.isBrace = true
								isBrace = v12.isBrace
								v6 = false
								v8 = true
								break
							end
						end
					else
						v12.isBrace = true
						isBrace = v12.isBrace
						v12.isGlob = true
						isGlob = v12.isGlob
						v8 = true

						if v3 ~= true then
							break
						end
					end
				end
			end

			if v3 ~= true then
				break
			end
		elseif v11 == CHAR_FORWARD_SLASH then
			table.insert(slashes, count)
			table.insert(tokens, v12)
			v12 = { value = "", depth = 0, isGlob = false }

			if v8 ~= true then
				if v10 == CHAR_DOT and count == total + 1 then
					total += 2
				else
					v5 = count + 1
				end
			end
		else
			local toJSBoolean, v13, toJSBoolean2

			if
				v.noext == true
				or (v11 == CHAR_PLUS or v11 == CHAR_AT or v11 == CHAR_ASTERISK or v11 == CHAR_QUESTION_MARK or v11 == CHAR_EXCLAMATION_MARK) ~= true
			then
				if v11 == CHAR_ASTERISK then
					if v10 == CHAR_ASTERISK then
						v12.isGlobstar = true
						isGlobstar = v12.isGlobstar
					end

					v12.isGlob = true
					isGlob = v12.isGlob

					if v3 ~= true then
						break
					end

					v8 = true
				elseif v11 == CHAR_QUESTION_MARK then
					v12.isGlob = true
					isGlob = v12.isGlob

					if v3 ~= true then
						break
					end

					v8 = true
				elseif v11 == CHAR_LEFT_SQUARE_BRACKET then
					while (v2 <= count) ~= true do
						toJSBoolean = boolean.toJSBoolean
						v13 = advance() -- inferred equivalent call

						if not toJSBoolean(v13) then
							break
						end

						if v13 == CHAR_BACKWARD_SLASH then
							v12.backslashes = true
							v7 = v12.backslashes
							advance() -- inferred equivalent call
						elseif v13 == CHAR_RIGHT_SQUARE_BRACKET then
							v12.isBracket = true
							isBracket = v12.isBracket
							v12.isGlob = true
							isGlob = v12.isGlob
							v8 = true
							break
						end
					end

					if v3 ~= true then
						break
					end
				elseif v.nonegate == true or v11 ~= CHAR_EXCLAMATION_MARK or count ~= total then
					if v.noparen == true or v11 ~= CHAR_LEFT_PARENTHESES then
						if isGlob == true then
							if v3 ~= true then
								break
							end

							v8 = true
						end
					else
						v12.isGlob = true
						isGlob = v12.isGlob

						if v3 ~= true then
							break
						end

						while (v2 <= count) ~= true do
							toJSBoolean2 = boolean.toJSBoolean
							v11 = advance() -- inferred equivalent call

							if not toJSBoolean2(v11) then
								break
							end

							if v11 == CHAR_LEFT_PARENTHESES then
								v12.backslashes = true
								v7 = v12.backslashes
								v11 = advance() -- inferred equivalent call
							elseif v11 == CHAR_RIGHT_PARENTHESES then
								v8 = true
								break
							end
						end
					end
				else
					v12.negated = true
					negated = v12.negated
					total += 1
				end
			else
				local charCodeAt = str.charCodeAt
				local v14 = v4

				if charCodeAt(v14, count + 1) == CHAR_LEFT_PARENTHESES then
					v12.isGlob = true
					isGlob = v12.isGlob
					v12.isExtglob = true
					isExtglob = v12.isExtglob

					negatedExtglob = v11 == CHAR_EXCLAMATION_MARK and count == total or negatedExtglob

					if v3 ~= true then
						break
					end

					v8 = true

					while (v2 <= count) ~= true do
						local toJSBoolean3 = boolean.toJSBoolean
						v11 = advance() -- inferred equivalent call

						if not toJSBoolean3(v11) then
							break
						end

						if v11 == CHAR_BACKWARD_SLASH then
							v12.backslashes = true
							v7 = v12.backslashes
							v11 = advance() -- inferred equivalent call
						elseif v11 == CHAR_RIGHT_PARENTHESES then
							v12.isGlob = true
							isGlob = v12.isGlob
							v8 = true
							break
						end
					end
				elseif v11 == CHAR_ASTERISK then
					if v10 == CHAR_ASTERISK then
						v12.isGlobstar = true
						isGlobstar = v12.isGlobstar
					end

					v12.isGlob = true
					isGlob = v12.isGlob

					if v3 ~= true then
						break
					end

					v8 = true
				elseif v11 == CHAR_QUESTION_MARK then
					v12.isGlob = true
					isGlob = v12.isGlob

					if v3 ~= true then
						break
					end

					v8 = true
				elseif v11 == CHAR_LEFT_SQUARE_BRACKET then
					while (v2 <= count) ~= true do
						toJSBoolean = boolean.toJSBoolean
						v13 = advance() -- inferred equivalent call

						if not toJSBoolean(v13) then
							break
						end

						if v13 == CHAR_BACKWARD_SLASH then
							v12.backslashes = true
							v7 = v12.backslashes
							advance() -- inferred equivalent call
						elseif v13 == CHAR_RIGHT_SQUARE_BRACKET then
							v12.isBracket = true
							isBracket = v12.isBracket
							v12.isGlob = true
							isGlob = v12.isGlob
							v8 = true
							break
						end
					end

					if v3 ~= true then
						break
					end
				elseif v.nonegate == true or v11 ~= CHAR_EXCLAMATION_MARK or count ~= total then
					if v.noparen == true or v11 ~= CHAR_LEFT_PARENTHESES then
						if isGlob == true then
							if v3 ~= true then
								break
							end

							v8 = true
						end
					else
						v12.isGlob = true
						isGlob = v12.isGlob

						if v3 ~= true then
							break
						end

						while (v2 <= count) ~= true do
							toJSBoolean2 = boolean.toJSBoolean
							v11 = advance() -- inferred equivalent call

							if not toJSBoolean2(v11) then
								break
							end

							if v11 == CHAR_LEFT_PARENTHESES then
								v12.backslashes = true
								v7 = v12.backslashes
								v11 = advance() -- inferred equivalent call
							elseif v11 == CHAR_RIGHT_PARENTHESES then
								v8 = true
								break
							end
						end
					end
				else
					v12.negated = true
					negated = v12.negated
					total += 1
				end
			end
		end
	end

	if v.noext == true then
		isGlob = false
		isExtglob = false
	end

	local v13 = v4

	local glob = ""
	local prefix

	if total > 1 then
		prefix = str.slice(v4, 1, total)
		v4 = str.slice(v4, total)
		v5 -= total
	else
		prefix = ""
	end

	local base

	if boolean.toJSBoolean(v13) and isGlob == true and v5 > 1 then
		base = str.slice(v4, 1, v5)
		glob = str.slice(v4, v5)
	elseif isGlob == true then
		glob = v4
		base = ""
	else
		base = v4
	end

	if
		boolean.toJSBoolean(base)
		and base ~= ""
		and base ~= "/"
		and base ~= v4
		and isPathSeparator(str.charCodeAt(base, #base)) -- inferred equivalent call
	then
		base = str.slice(base, 1, -1)
	end

	if v.unescape == true then
		if boolean.toJSBoolean(glob) then
			glob = utils.removeBackslashes(glob)
		end

		if boolean.toJSBoolean(base) and v7 == true then
			base = utils.removeBackslashes(base)
		end
	end

	local result = {
		prefix = prefix,
		input = input,
		start = total,
		base = base,
		glob = glob,
		isBrace = isBrace,
		isBracket = isBracket,
		isGlob = isGlob,
		isExtglob = isExtglob,
		isGlobstar = isGlobstar,
		negated = negated,
		negatedExtglob = negatedExtglob
	}

	if v.tokens == true then
		result.maxDepth = 0
		local v14 = v11

		if v14 ~= CHAR_FORWARD_SLASH and v14 ~= CHAR_BACKWARD_SLASH then
			table.insert(tokens, v12)
		end

		result.tokens = tokens
	end

	if v.parts ~= true and v.tokens ~= true then
		return result
	end

	local v14 = nil

	for i = 1, #slashes do
		local v15

		if boolean.toJSBoolean(v14) then
			v15 = v14 + 1
		else
			v15 = total
		end

		v14 = slashes[i]
		local slice = str.slice(input, v15, v14)

		if boolean.toJSBoolean(v.tokens) then
			if i == 1 and total ~= 1 then
				tokens[1].isPrefix = true
				tokens[1].value = prefix
			else
				tokens[i].value = slice
			end

			depth(tokens[i]) -- inferred equivalent call
			result.maxDepth += tokens[i].depth
		end

		if i ~= 1 or slice ~= "" then
			table.insert(slices, slice)
		end
	end

	if boolean.toJSBoolean(v14) and v14 + 1 < #input then
		local slice = str.slice(input, v14 + 1)
		table.insert(slices, slice)

		if boolean.toJSBoolean(v.tokens) then
			tokens[#tokens].value = slice
			depth(tokens[#tokens]) -- inferred equivalent call
			result.maxDepth += tokens[#tokens].depth
		end
	end

	result.slashes = slashes
	result.parts = slices

	return result
end

return scan