local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SkillInfo = require(script.Parent.SkillInfo)

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local function render()
	local beefedUpMinions = Enum2.SkillTreeNode.BeefedUpMinions
	local skillPointCost = React.useBinding(1000)
	local skillPriceNumber = React.useBinding(500)

	return React.createElement(
		"Frame",
		{
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1
		},
		{
			skillInfo = React.createElement(SkillInfo, {
				SkillEnum = beefedUpMinions,
				SkillComparison = "+10% Minion Health",
				SkillPointCost = skillPointCost,
				SkillPriceNumber = skillPriceNumber,
				SkillPoints = 0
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