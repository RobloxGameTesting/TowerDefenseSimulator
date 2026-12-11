local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SegmentedButton = require(ReplicatedStorage.Client.Interfaces.Components.SegmentedButton)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

local values = { "Auto", "On", "Off" }
local v = { Auto = "Auto", On = "Enabled", Off = "Disabled" }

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