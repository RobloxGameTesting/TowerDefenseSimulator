local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameModeCard = require(script.Parent.GameModeCard)
local GameModeData = require(ReplicatedStorage.Shared.Data.GameModeData)
local MatchmakingMenu = require(script.Parent.MatchmakingMenu)
local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
local Notifications = require(ReplicatedStorage.Client.Interfaces.Universal.Views.Notifications)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)

local createElement = React.createElement

local v = {
	{
		title = "Hardcore",
		internalDifficulty = "Easy",
		subTitle = "Hardcore Mode",
		subTitleColor = Color3.fromRGB(225, 0, 255),
		character = 126383122109632,
		characterAnchorPoint = Vector2.new(0.55, 0.82),
		characterSize = UDim2.fromScale(1.35, 1.35)
	},
	{
		title = "Voidcore",
		internalDifficulty = "Hard",
		subTitle = "Only for the very best",
		subTitleColor = Color3.fromRGB(225, 0, 255),
		character = 128952127679051,
		characterAnchorPoint = Vector2.new(0.4, 0.82),
		characterSize = UDim2.fromScale(1.35, 1.35)
	}
}

local function Component(p)
	local hasTriumphHardcoreBadge = p.hasTriumphHardcoreBadge
	local children = {
		layout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0.06, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		})
	}

	for k, v2 in v do
		local disabled

		if v2.internalDifficulty == "Hard" then
			disabled = not hasTriumphHardcoreBadge
		else
			disabled = false
		end

		local hardcore = v2.internalDifficulty == "Easy" and GameModeData.Hardcore or GameModeData.Voidcore

		children[`difficulty{k}`] = createElement(GameModeCard, {
			title = v2.title,
			subTitle = v2.subTitle,
			subTitleColor = v2.subTitleColor,
			character = v2.character,
			characterAnchorPoint = v2.characterAnchorPoint,
			characterSize = v2.characterSize,
			background = "rbxassetid://85475926125534",
			playerLevel = 999,
			LayoutOrder = k,
			Size = UDim2.fromScale(0.45, 1),
			rewardInfo = hardcore,
			disabled = disabled,
			disabledText = "Beat Hardcore First To Unlock Voidcore",
			disabledTextPosition = UDim2.fromScale(0.5, 0.68),
			disabledTextWrapped = false,
			clicked = function()
				if disabled then
					Notification.Create({
						Text = "MockPlayer cannot queue: Beat Hardcore first to unlock Voidcore.",
						Color = Color3.fromRGB(255, 0, 0)
					})
				else
					print(`Selected {v2.title} (internal difficulty: {v2.internalDifficulty})`)
				end
			end
		})
	end

	return createElement(React.Fragment, {}, {
		menu = createElement(MatchmakingMenu, { title = "Hardcore Difficulties" }, {
			content = createElement(
				"Frame",
				{
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.5, 0.54),
					Size = UDim2.fromScale(0.72, 0.62)
				},
				children
			)
		}),
		notifications = createElement(Notifications)
	})
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = { hasTriumphHardcoreBadge = false },
	story = function(p)
		ViewController:init()

		return createElement(Component, {
			hasTriumphHardcoreBadge = p.controls.hasTriumphHardcoreBadge
		})
	end
}