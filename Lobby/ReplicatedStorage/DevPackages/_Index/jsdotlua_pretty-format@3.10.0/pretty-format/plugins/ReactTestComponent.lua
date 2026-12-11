local luaupolyfill = require(script.Parent.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local object = luaupolyfill.Object
local symbol = luaupolyfill.Symbol

require(script.Parent.Parent:WaitForChild("Types"))

local markup = require(script.Parent:WaitForChild("lib"):WaitForChild("markup"))
local printChildren = markup.printChildren
local printElement = markup.printElement
local printElementAsLeaf = markup.printElementAsLeaf
local printProps = markup.printProps

local for_ = symbol.for_("react.test.json")

local function getPropKeys(data)
	local props = data.props

	if props == nil then
		return {}
	end

	return (array.sort(array.filter(object.keys(props), function(p): boolean
		return props[p] ~= nil
	end)))
end

local function serialize(data, p, p2: string, count: number, p3, p4)
	count += 1

	if p.maxDepth < count then
		return (printElementAsLeaf(data.type, p))
	end

	return (printElement(
		data.type,
		data.props == nil and "" or printProps(getPropKeys(data), data.props, p, p2 .. p.indent, count, p3, p4),
		data.children == nil and "" or printChildren(data.children, p, p2 .. p.indent, count, p3, p4),
		p,
		p2
	))
end

local function test(p): boolean
	return typeof(p) == "table" and p["$$typeof"] == for_
end

return {
	["serialize"] = serialize,
	test = test,
	default = { serialize = serialize, test = test }
}