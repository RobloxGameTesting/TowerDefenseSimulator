local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SkillReset = require(script.Parent.SkillReset)

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local function render()
	local visible, v = React.useBinding(true)
	local state, _ = React.useState(10000)
	local state2, _ = React.useState(500000)

	return React.createElement(
		"Frame",
		{
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1
		},
		{
			skillReset = React.createElement(SkillReset, {
				Visible = visible,
				ExitCallback = function()
					v(false)
				end,
				PurchaseCallback = function()
					v(false)
				end,
				refundCost = state,
				refundSkillPoints = state2
			})
		}
	)
end

return function(p)
	local root = ReactRoblox.createRoot(p)

	root:render(React.createElement(render))

	return function()
		root:unmount()
	end
end