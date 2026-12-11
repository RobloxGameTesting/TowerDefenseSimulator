local luaupolyfill = require(script.Parent.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean
local object = luaupolyfill.Object

local reactis = require(script.Parent.Parent.Parent:WaitForChild("react-is"))
require(script.Parent.Parent:WaitForChild("Types"))

local markup = require(script.Parent:WaitForChild("lib"):WaitForChild("markup"))
local printChildren = markup.printChildren
local printElement = markup.printElement
local printElementAsLeaf = markup.printElementAsLeaf
local printProps = markup.printProps
local function getChildren(children, options)
	local children2 = options or {}

	if array.isArray(children) then
		array.forEach(children, function(p)
			getChildren(p, children2)
		end)
		return children2
	end

	if children ~= nil and children ~= false then
		table.insert(children2, children)
	end

	return children2
end

local function getType(p)
	local kind = p.type

	if typeof(kind) == "string" then
		return kind
	end

	if typeof(kind) == "function" then
		local v = debug.info(kind, "n")
		return if boolean.toJSBoolean(v) then v else "Unknown"
	end

	if typeof(kind) == "table" then
		local metatable = getmetatable(kind)

		if metatable ~= nil and typeof(metatable.__call) == "function" then
			if boolean.toJSBoolean(kind.displayName) then
				return kind.displayName
			end

			if boolean.toJSBoolean(kind.name) then
				return kind.name
			end

			return "Unknown"
		end
	end

	if reactis.isFragment(p) then
		return "React.Fragment"
	end

	if reactis.isSuspense(p) then
		return "React.Suspense"
	end

	if typeof(kind) ~= "table" or kind == nil then
		return "UNDEFINED"
	end

	if reactis.isContextProvider(p) then
		return "Context.Provider"
	end

	if reactis.isContextConsumer(p) then
		return "Context.Consumer"
	end

	if reactis.isForwardRef(p) then
		if boolean.toJSBoolean(kind.displayName) then
			return kind.displayName
		end

		local v

		if typeof(kind.render) == "function" and boolean.toJSBoolean(debug.info(kind.render, "n")) then
			v = debug.info(kind.render, "n")
		elseif typeof(kind.render) == "table" then
			if boolean.toJSBoolean(kind.render.displayName) then
				v = kind.render.displayName
			else
				v = not boolean.toJSBoolean(kind.render.name) and "" or kind.render.name
			end
		else
			v = ""
		end

		if v == "" then
			return "ForwardRef"
		end

		return "ForwardRef(" .. v .. ")"
	elseif reactis.isMemo(p) then
		local v

		if boolean.toJSBoolean(kind.displayName) then
			v = kind.displayName
		elseif typeof(kind.type) == "table" and boolean.toJSBoolean(kind.type.displayName) then
			v = kind.type.displayName
		else
			v = (typeof(kind.type) ~= "function" or not boolean.toJSBoolean(debug.info(kind.type, "n"))) and ""
				or debug.info(kind.type, "n")
		end

		if v == "" then
			return "Memo"
		end

		return "Memo(" .. v .. ")"
	end

	return "UNDEFINED"
end

local function getPropKeys(p)
	local props = p.props

	return array.sort(array.filter(object.keys(props), function(p2): boolean
		return p2 ~= "children" and props[p2] ~= nil
	end))
end

local function serialize(p, p2, p3: string, p4: number, p5, p6)
	local v = p4 + 1

	if p2.maxDepth < v then
		return (printElementAsLeaf(getType(p), p2))
	end

	local kind = getType(p)
	local props = p.props

	return (printElement(kind, printProps(array.sort(array.filter(object.keys(props), function(p7): boolean
		return p7 ~= "children" and props[p7] ~= nil
	end)), p.props, p2, p3 .. p2.indent, v, p5, p6), printChildren(
		getChildren(p.props.children),
		p2,
		p3 .. p2.indent,
		v,
		p5,
		p6
	), p2, p3))
end

local function test(p)
	return p ~= nil and reactis.isElement(p)
end

return {
	["serialize"] = serialize,
	test = test,
	default = { serialize = serialize, test = test }
}