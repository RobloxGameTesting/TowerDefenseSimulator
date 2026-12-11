local ReplicatedStorage = game:GetService("ReplicatedStorage")

local parentModule = require(script.Parent)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

local function Story()
	return React.createElement(parentModule, {
		Size = UDim2.fromOffset(900, 550),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Title = "Event Title",
		Rewards = {
			{ Icon = "rbxassetid://5430597512", Text = "Reward 1" },
			{ Icon = "rbxassetid://5430597512", Text = "Reward 2" }
		},
		EventDescription = "Event Description",
		EventSmallDescription = "Event Small Description",
		EventThumbnail = "rbxassetid://5430597512",
		EventObjective = "OBJECTIVE"
	}, {})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(Story))

	return function()
		root:unmount()
	end
end