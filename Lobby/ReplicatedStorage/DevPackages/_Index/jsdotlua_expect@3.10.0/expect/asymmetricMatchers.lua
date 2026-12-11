local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean
local err = luaupolyfill.Error
local object = luaupolyfill.Object
local symbol = luaupolyfill.Symbol
local instanceof = luaupolyfill.instanceof

require(script.Parent.Parent:WaitForChild("luau-regexp"))

local jestgettype = require(script.Parent.Parent:WaitForChild("jest-get-type"))
local getType = jestgettype.getType

local jestutil = require(script.Parent.Parent:WaitForChild("jest-util"))
local pluralize = jestutil.pluralize
local jasmineUtils = require(script.Parent:WaitForChild("jasmineUtils"))
local equals = jasmineUtils.equals
local hasProperty = jasmineUtils.hasProperty
local isA = jasmineUtils.isA
local isUndefined = jasmineUtils.isUndefined

local jestMatchersObject_extracted = require(script.Parent:WaitForChild("jestMatchersObject_extracted"))
local getState = jestMatchersObject_extracted.getState
require(script.Parent:WaitForChild("types"))

local utils = require(script.Parent:WaitForChild("utils"))
local iterableEquality = utils.iterableEquality
local subsetEquality = utils.subsetEquality
local frozen = object.freeze(object.assign({}, {}, {
	iterableEquality = iterableEquality,
	subsetEquality = subsetEquality
}))

local class = {}

class.__index = class

function class.new(sample, inverse: boolean?)
	if inverse == nil then
		inverse = false
	end

	if inverse == nil then
		inverse = false
	end

	local v = {
		sample = sample,
		inverse = inverse,
		["$$typeof"] = symbol.for_("jest.asymmetricMatcher")
	}

	setmetatable(v, class)

	return v
end

function class.getMatcherContext(p)
	return object.assign({}, getState(), { equals = equals, isNot = p.inverse, utils = frozen })
end

local class2 = {}
class2.__index = class2
setmetatable(class2, class)
function class2.new(value)
	if typeof(value) ~= "table" and typeof(value) ~= "string" then
		error("any() expects to be passed a typename string or a prototype class. Please pass one or use anything() to match any object.")
	end

	local v = class.new(value)
	setmetatable(v, class2)
	return v
end

function class2.asymmetricMatch(p, p2)
	local kind = getType(p.sample)
	local kind2 = getType(p2)

	if kind == "table" and kind2 == "table" or kind == "error" and kind2 == "error" then
		return instanceof(p2, p.sample)
	end

	return kind == "string" and p.sample == kind2
end

function class2:toString(): string
	return "Any"
end

function class2.getExpectedType(p)
	return (tostring(p.sample))
end

function class2.toAsymmetricMatcher(p)
	return "Any<" .. tostring(p.sample) .. ">"
end

local class3 = {}
class3.__index = class3
setmetatable(class3, class)
function class3.new(p)
	local v = class.new(p)
	setmetatable(v, class3)
	return v
end

function class3.asymmetricMatch(_, p): boolean
	return not isUndefined(p)
end

function class3:toString(): string
	return "Anything"
end

function class3.toAsymmetricMatcher(_): string
	return "Anything"
end

local class4 = {}
class4.__index = class4
setmetatable(class4, class)
function class4.new(p)
	local v = class.new(p)
	setmetatable(v, class4)
	return v
end

function class4.asymmetricMatch(_, p)
	return isUndefined(p)
end

function class4:toString(): string
	return "Nothing"
end

function class4.getExpectedType(_): string
	return "nil"
end

function class4.toAsymmetricMatcher(_): string
	return "Nothing"
end

local class5 = {}
class5.__index = class5
setmetatable(class5, class)
function class5.new(p, flag: boolean?)
	if flag == nil then
		flag = false
	end

	local v = class.new(p, flag)
	setmetatable(v, class5)
	return v
end

function class5:asymmetricMatch(p)
	if not array.isArray(self.sample) then
		error(string.format("You must provide an array to %s, not '%s'.", self:toString(), (typeof(self.sample))))
	end

	local v = #self.sample == 0 or (array.isArray(p) and array.every(self.sample, function(p2)
		return array.some(p, function(p3)
			return equals(p2, p3)
		end)
	end) and true or false)

	if self.inverse then
		return not v
	end

	return v
end

function class5:toString(): string
	if self.inverse then
		return "ArrayNotContaining"
	end

	return "ArrayContaining"
end

function class5.getExpectedType(_): string
	return "array"
end

local class6 = {}
class6.__index = class6
setmetatable(class6, class)
function class6.new(p, flag: boolean?)
	if flag == nil then
		flag = false
	end

	local v = class.new(p, flag)
	setmetatable(v, class6)
	return v
end

function class6:asymmetricMatch(p)
	if typeof(self.sample) ~= "table" then
		error(string.format("You must provide an object to %s, not '%s'.", self:toString(), (typeof(self.sample))))
	end

	local v = true

	for k, v2 in pairs(self.sample) do
		if not (hasProperty(p, k) and equals(v2, p[k])) then
			v = false
			break
		end
	end

	if self.inverse then
		return not v
	end

	return v
end

function class6:toString(): string
	if self.inverse then
		return "ObjectNotContaining"
	end

	return "ObjectContaining"
end

function class6.getExpectedType(_): string
	return "object"
end

local class7 = {}
class7.__index = class7
setmetatable(class7, class)
function class7.new(p: string, flag: boolean?)
	if flag == nil then
		flag = false
	end

	if not isA("string", p) then
		error("Expected is not a String")
	end

	local v = class.new(p, flag)
	setmetatable(v, class7)
	return v
end

function class7.asymmetricMatch(p, value: string)
	local v = isA("string", value) and value:find(p.sample, 1, true)

	if p.inverse then
		return not v
	end

	return v and true or false
end

function class7:toString(): string
	if self.inverse then
		return "StringNotContaining"
	end

	return "StringContaining"
end

function class7.getExpectedType(_): string
	return "string"
end

local class8 = {}
class8.__index = class8
setmetatable(class8, class)
function class8.new(p, flag: boolean?)
	if flag == nil then
		flag = false
	end

	if not (isA("string", p) or isA("regexp", p)) then
		error("Expected is not a String")
	end

	local v = class.new(p, flag)
	setmetatable(v, class8)
	return v
end

function class8:asymmetricMatch(value: string)
	local v

	if isA("string", value) then
		if isA("string", self.sample) then
			self.sample = string.gsub(self.sample, "\27%[", "\27%%[")
			v = value:find(self.sample)
		else
			v = self.sample:test(value)
		end
	else
		v = false
	end

	if self.inverse then
		return not v
	end

	return v and true or false
end

function class8:toString(): string
	if self.inverse then
		return "StringNotMatching"
	end

	return "StringMatching"
end

function class8.getExpectedType(_): string
	return "string"
end

local object2 = setmetatable({}, { __index = class })

object2.__index = object2

function object2.new(p: number, p2: number?, inverse: boolean?)
	local precision = p2 == nil and 2 or p2

	if inverse == nil then
		inverse = false
	end

	if not boolean.toJSBoolean(isA("number", p)) then
		error(err.new("Expected is not a Number"))
	end

	if not boolean.toJSBoolean(isA("number", precision)) then
		error(err.new("Precision is not a Number"))
	end

	local v = class.new(p)
	setmetatable(v, object2)
	v.inverse = inverse
	v.precision = precision

	return v
end

function object2.asymmetricMatch(data, p: number)
	if not boolean.toJSBoolean(isA("number", p)) then
		return false
	end

	local v = p == 1e999 and data.sample == 1e999
		or p == -1e999 and data.sample == -1e999
		or math.abs(data.sample - p) < math.pow(10, -data.precision) / 2

	if boolean.toJSBoolean(data.inverse) then
		return not boolean.toJSBoolean(v)
	end

	return v
end

function object2:toString()
	return ("Number%sCloseTo"):format(boolean.toJSBoolean(self.inverse) and "Not" or "")
end

function object2.getExpectedType(_): string
	return "number"
end

function object2:toAsymmetricMatcher()
	return array.join(
		{ self:toString(), self.sample, ("(%s)"):format((tostring(pluralize("digit", self.precision)))) },
		" "
	)
end

local AsymmetricMatchers = {}
AsymmetricMatchers.AsymmetricMatcher = class

function AsymmetricMatchers.any(p)
	return class2.new(p)
end

function AsymmetricMatchers.anything()
	return class3.new()
end

function AsymmetricMatchers.nothing()
	return class4.new()
end

function AsymmetricMatchers.arrayContaining(p)
	return class5.new(p)
end

function AsymmetricMatchers.arrayNotContaining(p)
	return class5.new(p, true)
end

function AsymmetricMatchers.objectContaining(p)
	return class6.new(p)
end

function AsymmetricMatchers.objectNotContaining(p)
	return class6.new(p, true)
end

function AsymmetricMatchers.stringContaining(p: string)
	return class7.new(p)
end

function AsymmetricMatchers.stringNotContaining(p: string)
	return class7.new(p, true)
end

function AsymmetricMatchers.stringMatching(p)
	return class8.new(p)
end

function AsymmetricMatchers.stringNotMatching(p)
	return class8.new(p, true)
end

function AsymmetricMatchers.closeTo(p: number, p2: number?)
	return object2.new(p, p2)
end

function AsymmetricMatchers.notCloseTo(p: number, p2: number?)
	return object2.new(p, p2, true)
end

return AsymmetricMatchers