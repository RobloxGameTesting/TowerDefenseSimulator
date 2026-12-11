local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage.Packages

local React = require(Packages.React)

local ItemBar = require(script.ItemBar)

local memo = React.memo
local createElement = React.createElement

local function RestrictedCrateView(p)
	local crate = p.crate

	return createElement("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, {
		ItemBar = createElement(ItemBar, {
			items = not crate and {} or crate.items
		})
	})
end

return memo(RestrictedCrateView)