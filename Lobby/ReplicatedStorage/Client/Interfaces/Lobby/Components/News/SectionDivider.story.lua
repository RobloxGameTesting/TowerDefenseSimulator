local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local SectionDivider = require(script.Parent.SectionDivider)

local createElement = React.createElement

return function(p)
	local element = createElement(SectionDivider, {
		Size = UDim2.fromScale(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.1),
		AnchorPoint = Vector2.new(0.5, 0),
		SectionName = "📜 Update Log:",
		LayoutOrder = 1
	})

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end