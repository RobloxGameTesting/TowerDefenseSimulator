local luaupolyfill = require(script.Parent.Parent.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean

local Markup = {}

local printText

require(script.Parent.Parent.Parent:WaitForChild("Types"))

local escapeHTML = require(script.Parent:WaitForChild("escapeHTML"))
local default = escapeHTML.default

local v = {
	comment = { close = "", open = "" },
	content = { close = "", open = "" },
	prop = { close = "", open = "" },
	tag = { close = "", open = "" },
	value = { close = "", open = "" }
}

function Markup.printProps(p, p2, data, p3: string, p4: number, p5, callback)
	local v2 = p3 .. data.indent

	local colors = data.colors or v
	return array.join(array.map(p, function(p6: string)
		local v3 = p2[p6]
		local v4 = callback(v3, data, v2, p4, p5)

		if typeof(v3) ~= "string" then
			if string.find(v4, "\n") ~= nil then
				v4 = data.spacingOuter .. v2 .. v4 .. data.spacingOuter .. p3
			end

			v4 = "{" .. v4 .. "}"
		end

		if typeof(p6) == "table" then
			if p6.name then
				p6 = p6.name
			else
				p6 = callback(p6, data, v2, p4, p5)
			end
		end

		return data.spacingInner .. p3 .. colors.prop.open .. colors.prop.open .. p6 .. colors.prop.close .. "=" .. colors.value.open .. v4 .. colors.value.close .. colors.value.close
	end), "")
end

function Markup.printChildren(p, p2, p3: string, p4: number, p5, callback)
	return array.join(array.map(p, function(value)
		local spacingOuter = p2.spacingOuter
		local v2

		if typeof(value) == "string" then
			v2 = printText(value, p2)
		else
			v2 = callback(value, p2, p3, p4, p5)
		end

		return spacingOuter .. p3 .. v2
	end), "")
end

printText = function(value: string, p)
	local content = (p.colors or v).content

	return content.open .. default(value) .. content.close
end

Markup.printText = printText

function Markup.printComment(p: string, p2)
	local comment = (p2.colors or v).comment

	return comment.open .. "<!--" .. default(p) .. "-->" .. comment.close
end

function Markup.printElement(p: string, p2: string, p3: string, data, p4: string)
	local tag = (data.colors or v).tag

	local open = tag.open
	local v2

	if boolean.toJSBoolean(p2) then
		v2 = tag.close .. p2 .. data.spacingOuter .. p4 .. tag.open
	else
		v2 = p2
	end

	local v3

	if boolean.toJSBoolean(p3) then
		v3 = ">" .. tag.close .. p3 .. data.spacingOuter .. p4 .. tag.open .. "</" .. p
	else
		v3 = (boolean.toJSBoolean(p2) and not boolean.toJSBoolean(data.min) and "" or " ") .. "/"
	end

	return open .. "<" .. p .. v2 .. v3 .. ">" .. tag.close
end

function Markup.printElementAsLeaf(p: string, p2)
	local tag = (p2.colors or v).tag

	return tag.open .. "<" .. p .. tag.close .. " …" .. tag.open .. " />" .. tag.close
end

return Markup