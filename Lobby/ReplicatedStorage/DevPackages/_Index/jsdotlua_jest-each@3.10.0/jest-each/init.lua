local luaupolyfill = require(script.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean
local err = luaupolyfill.Error
local object = luaupolyfill.Object

local nilPlaceholder = require(script:WaitForChild("nilPlaceholder"))

require(script.Parent:WaitForChild("jest-types"))

local bind = require(script:WaitForChild("bind"))
local default = bind.default

local function install(data, p, ...)
	local v = select("#", ...) > 0 and { ... } or {}

	local v2 = #v == 0
	local v3 = array.isArray(p) and boolean.toJSBoolean(p.raw)

	if not (v2 or v3) then
		error(err.new("`.each` must only be called with an Array or Tagged Template Literal."))
	end

	local object2 = setmetatable({}, {
		__call = function(_, p2: string, p3, p4: number?)
			return default(data.test)(p, table.unpack(v))(p2, p3, p4)
		end
	})
	local v4

	if data.test then
		v4 = data.test.skip
	end

	object2.skip = default(v4)(p, table.unpack(v))
	local v5

	if data.test then
		v5 = data.test.only
	end

	object2.only = default(v5)(p, table.unpack(v))

	local object3 = setmetatable({}, {
		__call = function(_, p2: string, p3, p4: number?)
			return default(data.it)(p, table.unpack(v))(p2, p3, p4)
		end
	})
	local v6

	if data.it then
		v6 = data.it.skip
	end

	object3.skip = default(v6)(p, table.unpack(v))
	local v7

	if data.it then
		v7 = data.it.only
	end

	object3.only = default(v7)(p, table.unpack(v))

	local xit = default(data.xit)(p, table.unpack(v))
	local fit = default(data.fit)(p, table.unpack(v))
	local xtest = default(data.xtest)(p, table.unpack(v))

	local object4 = setmetatable({}, {
		__call = function(_, p2: string, p3, p4: number?)
			return default(data.describe, false)(p, table.unpack(v))(p2, p3, p4)
		end
	})
	local v8

	if data.describe then
		v8 = data.describe.skip
	end

	object4.skip = default(v8, false)(p, table.unpack(v))
	local v9

	if data.describe then
		v9 = data.describe.only
	end

	object4.only = default(v9, false)(p, table.unpack(v))

	local fdescribe = default(data.fdescribe, false)(p, table.unpack(v))
	local xdescribe = default(data.xdescribe, false)(p, table.unpack(v))

	local testSKIP = default(data.testSKIP)(p, table.unpack(v))
	local testFOCUS = default(data.testFOCUS)(p, table.unpack(v))
	local itSKIP = default(data.itSKIP)(p, table.unpack(v))
	local itFOCUS = default(data.itFOCUS)(p, table.unpack(v))
	return {
		describe = object4,
		fdescribe = fdescribe,
		fit = fit,
		it = object3,
		test = object2,
		xdescribe = xdescribe,
		xit = xit,
		xtest = xtest,
		describeSKIP = default(data.describeSKIP, false)(p, table.unpack(v)),
		describeFOCUS = default(data.describeFOCUS, false)(p, table.unpack(v)),
		itSKIP = itSKIP,
		itFOCUS = itFOCUS,
		testSKIP = testSKIP,
		testFOCUS = testFOCUS
	}
end

local function maybeHandleTemplateString(raw)
	if typeof(raw) ~= "string" then
		return raw
	end

	local flag = false
	local v = 1
	local v2 = {}
	local v3 = 1
	local v4 = {}

	for i = 1, #raw do
		local v5 = string.sub(raw, i, i)
		local v6

		if i < #raw then
			v6 = string.sub(raw, i + 1, i + 1)
		end

		if i == #raw then
			if flag then
				error("expression not closed")
			end

			table.insert(v2, (string.sub(raw, v)))
		elseif flag or v5 ~= "$" then
			if flag and v5 == "}" then
				local v7 = string.sub(raw, v, v3)
				local v8 = string.sub(raw, v3 + 3, i - 1)
				table.insert(v2, v7)
				table.insert(v4, v8)
				v = i + 1
				flag = false
			end
		elseif v6 == "{" then
			v3 = i - 1
			flag = true
		end
	end

	return (setmetatable(v2, {
		__index = { raw = raw }
	}))
end

return {
	["bind"] = default,
	default = function(p)
		local v = p == nil and {} or p

		array.forEach(object.keys(v), function(p2)
			local v2 = v[p2]
			local v3

			if typeof(v2) == "function" then
				v3 = setmetatable({}, {
					__call = function(_, ...)
						return v2(...)
					end
				})
			else
				v3 = v2
			end

			v[p2] = v3
		end)

		return (setmetatable({
			withGlobal = function(p2)
				return function(raw, ...)
					return install(p2, maybeHandleTemplateString(raw), ...)
				end
			end
		}, {
			__call = function(_, raw, ...)
				return install(v, maybeHandleTemplateString(raw), ...)
			end
		}))
	end,
	NIL = nilPlaceholder
}