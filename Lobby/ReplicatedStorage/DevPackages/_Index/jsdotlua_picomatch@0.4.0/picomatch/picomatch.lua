local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean
local err = luaupolyfill.Error
local object = luaupolyfill.Object

local luauregexp = require(script.Parent.Parent:WaitForChild("luau-regexp"))

local scan = require(script.Parent:WaitForChild("scan"))
local parse = require(script.Parent:WaitForChild("parse"))
local utils = require(script.Parent:WaitForChild("utils"))
local constants = require(script.Parent:WaitForChild("constants"))
local function isObject(value): boolean -- 1 equivalent call inferred from this helper
	return typeof(value) == "table" and not array.isArray(value)
end

local picomatch_
local object2 = setmetatable({}, {
	__call = function(_, p, p2, flag: boolean?)
		return picomatch_(p, p2, flag)
	end
})

picomatch_ = function(glob, options, flag: boolean?)
	local v = flag or false

	if array.isArray(glob) then
		local mapped = array.map(glob, function(p)
			return object2(p, options, v)
		end)

		local arrayMatcher_
		local object3 = setmetatable({}, {
			__call = function(_, p: string)
				return arrayMatcher_(p)
			end
		})

		arrayMatcher_ = function(p: string)
			for _, v2 in ipairs(mapped) do
				local v3 = v2(p)

				if v3 then
					return v3
				end
			end

			return false
		end

		return object3
	else
		local v2 = isObject(glob) and boolean.toJSBoolean(glob.tokens) and boolean.toJSBoolean(glob.input) -- inferred equivalent call

		if glob == "" or typeof(glob) ~= "string" and not v2 then
			error(err.new("TypeError: Expected pattern to be a non-empty string"))
		end

		local v3 = options or {}
		local windows = utils.isWindows(options)
		local regex

		if v2 then
			regex = object2.compileRe(glob, options)
		else
			regex = object2.makeRe(glob, options, false, true)
		end

		local state = regex.state
		regex.state = nil

		local function isIgnored(_): boolean
			return false
		end

		if boolean.toJSBoolean(v3.ignore) then
			local v4 = object.assign({}, options, {
				ignore = object.None,
				onMatch = object.None,
				onResult = object.None
			})

			isIgnored = object2(v3.ignore, v4, v)
		end

		local matcher_
		local object3 = setmetatable({}, {
			__call = function(_, p: string, flag2: boolean?)
				return matcher_(p, flag2)
			end
		})

		matcher_ = function(input: string, flag2: boolean?)
			local v4 = flag2 or false

			local v5 = object2.test(input, regex, options, { glob = glob, posix = windows })
			local isMatch = v5.isMatch
			local match = v5.match
			local v6 = {
				glob = glob,
				state = state,
				regex = regex,
				posix = windows,
				input = input,
				output = v5.output,
				match = match,
				isMatch = isMatch
			}

			if typeof(v3.onResult) == "function" then
				v3.onResult(v6)
			end

			if isMatch == false then
				v6.isMatch = false
				return if v4 then v6 else false
			elseif isIgnored(input) then
				if typeof(v3.onIgnore) == "function" then
					v3.onIgnore(v6)
				end

				v6.isMatch = false
				return if v4 then v6 else false
			else
				if typeof(v3.onMatch) == "function" then
					v3.onMatch(v6)
				end

				return not v4 or v6
			end
		end

		if boolean.toJSBoolean(v) then
			object3.state = state
		end

		return object3
	end
end

function object2.test(value: string, object3, options, options2)
	local v = options2 or {}
	local glob = v.glob
	local posix = v.posix

	if typeof(value) ~= "string" then
		error(err.new("TypeError: Expected input to be a string"))
	end

	if value == "" then
		return { isMatch = false, output = "" }
	end

	local v2 = options or {}
	local v3

	if boolean.toJSBoolean(v2.format) then
		v3 = v2.format
	elseif boolean.toJSBoolean(posix) then
		v3 = utils.toPosixSlashes
	end

	local match = value == glob
	local output

	if match and boolean.toJSBoolean(v3) then
		output = v3(value)
	else
		output = value
	end

	if match == false then
		if boolean.toJSBoolean(v3) then
			output = v3(value)
		else
			output = value
		end

		match = output == glob
	end

	if match == false or v2.capture == true then
		if v2.matchBase == true or v2.basename == true then
			match = object2.matchBase(value, object3, options, posix)
		else
			match = object3:exec(output)
		end
	end

	return { isMatch = boolean.toJSBoolean(match), match = match, output = output }
end

function object2.matchBase(_, _, _, _: boolean?)
	error("matchBase not implemented")
end

function object2.isMatch(p: string, p2, p3)
	return object2(p2, p3)(p)
end

function object2.parse(p, p2)
	if array.isArray(p) then
		return array.map(p, function(p3)
			return object2.parse(p3, p2)
		end)
	end

	return parse(p, object.assign({}, p2, { fastpaths = false }))
end

function object2.scan(p, p2)
	return scan(p, p2)
end

function object2.compileRe(state, options, flag: boolean?, flag2: boolean?)
	if (flag or false) == true then
		return state.output
	end

	local v = options or {}
	local v2 = boolean.toJSBoolean(v.contains) and "" or "^"
	local v3 = boolean.toJSBoolean(v.contains) and "" or "$"

	local formatted = ("%s(?:%s)%s"):format(v2, tostring(state.output), v3)

	if typeof(state) == "table" and state.negated == true then
		formatted = ("^(?!%s).*$"):format(formatted)
	end

	local regex = object2.toRegex(formatted, options)

	if (flag2 or false) == true then
		regex.state = state
	end

	return regex
end

function object2.makeRe(value: string, options, flag: boolean?, flag2: boolean?)
	local v = options or {}

	if not boolean.toJSBoolean(value) or typeof(value) ~= "string" then
		error(err.new("TypeError: Expected a non-empty string"))
	end

	local v2 = { negated = false, fastpaths = true }

	if v.fastpaths ~= false and (string.sub(value, 1, 1) == "." or string.sub(value, 1, 1) == "*") then
		v2.output = parse.fastpaths(value, v)
	end

	if not boolean.toJSBoolean(v2.output) then
		v2 = parse(value, v)
	end

	return object2.compileRe(v2, v, flag or false, flag2 or false)
end

function object2.toRegex(p: string, options)
	local success, result = pcall(function()
		local v = options or {}
		return luauregexp(p, boolean.toJSBoolean(v.flags) and v.flags or boolean.toJSBoolean(v.nocase) and "i" or "")
	end)

	if success then
		return result
	end

	if options ~= nil and options.debug == true then
		error(result)
	end

	return luauregexp("$^")
end

object2.constants = constants

return object2