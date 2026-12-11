require(script.Parent.Parent.Types)
local VirtualRows = require(script.Parent.Parent.VirtualRows)

local Filler = require(script.Parent.Parent.Elements.Filler)
local Header = require(script.Parent.Parent.Elements.Header)

return function(p, p2, count: number, vector2: Vector2)
	VirtualRows.append(p, `{p2.key}_Filler`, UDim2.fromScale(1, 0.025), vector2, Filler(), p2.title)

	count += 1

	VirtualRows.append(p, `{p2.key}_Header`, UDim2.fromScale(1, 0.04), vector2, Header(p2, count), nil)

	return count + 1
end