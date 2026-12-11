local luaupolyfill = require(script.Parent.Parent.Parent:WaitForChild("luau-polyfill"))
local symbol = luaupolyfill.Symbol

local Collections = require(script.Parent.Parent:WaitForChild("Collections"))
local printListItems = Collections.printListItems
local printTableEntries = Collections.printTableEntries

require(script.Parent.Parent:WaitForChild("Types"))

local for_ = symbol.for_("jest.asymmetricMatcher")

local function unescape(sample: string) -- 1 equivalent call inferred from this helper
	return sample:gsub("%%([%$%%%^%*%(%)%.%[%]%+%-%?])", "%1")
end

local AsymmetricMatcher = {}

function AsymmetricMatcher.serialize(object, p, p2: string, p3: number, p4, callback)
	local str = object:toString()

	if str == "ArrayContaining" or str == "ArrayNotContaining" then
		local v = p3 + 1

		if p.maxDepth < v then
			return "[" .. str .. "]"
		end

		return str .. " " .. "{" .. printListItems(object.sample, p, p2, v, p4, callback) .. "}"
	elseif str == "ObjectContaining" or str == "ObjectNotContaining" then
		local v = p3 + 1

		if p.maxDepth < v then
			return "[" .. str .. "]"
		end

		return str .. " " .. "{" .. printTableEntries(object.sample, p, p2, v, p4, callback) .. "}"
	else
		if str == "StringMatching" or str == "StringNotMatching" then
			return str .. " " .. callback(object.sample, p, p2, p3, p4)
		end

		if str == "StringContaining" or str == "StringNotContaining" then
			return str .. " " .. callback(unescape(object.sample), p, p2, p3, p4) -- inferred equivalent call
		end

		if typeof(object.toAsymmetricMatcher) ~= "function" then
			error("Asymmetric matcher does not implement toAsymmetricMatcher()")
		end

		return object:toAsymmetricMatcher()
	end
end

function AsymmetricMatcher.test(p): boolean
	return typeof(p) == "table" and p ~= nil and p["$$typeof"] == for_
end

return AsymmetricMatcher