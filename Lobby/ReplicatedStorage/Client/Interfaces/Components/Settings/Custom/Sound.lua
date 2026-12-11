local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local SegmentedButton = require(ReplicatedStorage.Client.Interfaces.Components.SegmentedButton)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

local values = { "Muted", "Low", "Medium", "Loud" }
local v = { Muted = 0, Low = 0.5, Medium = 1, Loud = 2 }

local object = setmetatable({}, {
	__index = function(p, p2)
		for _, v2 in values do
			if v[v2] == p2 then
				p[p2] = v2
				return v2
			end
		end
	end
})

local _ = {
	{ Text = 0.8, Value = Enum2.UIScale.Small },
	{ Text = 1, Value = Enum2.UIScale.Default },
	{ Text = 1.2, Value = Enum2.UIScale.Large }
}

return function(p)
	local clicked = p.Clicked or function(_) end

	return createElement(SegmentedButton, {
		Selected = object[p.Current or 1],
		Values = values,
		Clicked = function(p2)
			clicked(v[p2])
		end
	})
end