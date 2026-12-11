local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local React = require(ReplicatedStorage.Shared.UI.React)
local SegmentedButton = require(ReplicatedStorage.Client.Interfaces.Components.SegmentedButton)
local createElement = React.createElement

local values = { "Small", "Default", "Large", "Huge" }
local v = {
	["Small"] = Enum2.UIScale.Small,
	Default = Enum2.UIScale.Default,
	Large = Enum2.UIScale.Large,
	Huge = Enum2.UIScale.Huge
}

local v2 = {}
setmetatable(v2, {
	__index = function(p, p2)
		for _, v3 in values do
			if v[v3] == p2 then
				p[p2] = v3
				return v3
			end
		end
	end
})

return function(p)
	local clicked = p.Clicked or function(_) end

	return createElement(SegmentedButton, {
		Selected = v2[p.Current or 1],
		Values = values,
		Clicked = function(p2)
			clicked(v[p2])
		end
	})
end