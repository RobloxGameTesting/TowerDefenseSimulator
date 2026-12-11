local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Battlepass = ReplicatedStorage.Client.Interfaces.Lobby.Components.Battlepass

local BattlepassPreview = require(Battlepass.BattlepassPreview)
local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local Icons = require(ReplicatedStorage.Client.Interfaces.Icons)
local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local Tooltip = require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)
local getEnemyIcon = require(ReplicatedStorage.Client.Interfaces.Hooks.getEnemyIcon)
local useEnemyStats = require(ReplicatedStorage.Client.Interfaces.Hooks.useEnemyStats)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local createElement = React.createElement
local useMemo = React.useMemo

local channel = NewNetwork.Channel("Sandbox")

return function(props)
	local enemyName = props.enemyName
	local legacy = props.legacy == true
	local v

	if legacy then
		v = string.sub(enemyName, 1, #enemyName - 7)
	else
		v = enemyName
	end

	local v2 = useEnemyStats(enemyName)
	local displayName = v2 and v2.DisplayName

	if typeof(displayName) ~= "string" or displayName == "" then
		displayName = props.displayName or v
	end

	local maxHealth

	if v2 then
		maxHealth = v2.MaxHealth
	end

	local v3 = not v2 and 0 or v2.Speed

	local v4, v5 = useSpring(props.enabled and 1 or 0, 1, 30 - props.idx * 1.5, true)

	local v6 = useSound("Click")

	React.useEffect(function()
		v5(props.enabled and 1 or 0)
	end, { props.enabled })

	local mapped = v4:map(function(p)
		return 1 - p
	end)

	local image = useMemo(function()
		if v and v ~= "" then
			return getEnemyIcon(v, legacy) or "rbxassetid://15913919212"
		end

		return ""
	end, { legacy, v })

	local v7 = {
		Size = UDim2.fromScale(1, 1),
		color = Color3.fromRGB(58, 58, 58),
		clicked = function()
			if props.locked then
				if props.legacy then
					MarketplaceService:PromptGamePassPurchase(Players.LocalPlayer, 1002808617)
				end
			else
				v6()
				channel:fireServer("SpawnEnemy", props.enemyName)
			end
		end
	}

	local v8 = {
		Name = props.enemyName,
		Subject = "Enemy Stats",
		Header = displayName,
		Disabled = not props.enabled,
		Content = 0
	}
	local content

	if props.locked then
		content = props.legacy and {
			{
				Icon = "rbxassetid://91688211474848",
				Text = "You need the Admin mode gamepass to unlock this enemy!"
			}
		} or {
			{
				Icon = "rbxassetid://91688211474848",
				Text = "Collect this enemy's logbook entry to unlock!"
			}
		}
	else
		content = {
			{
				Icon = Icons.EnemyHealth,
				Text = not maxHealth and "???" or Comma(maxHealth)
			},
			{ Icon = Icons.EnemySpeed, Text = Comma(v3) }
		}
	end

	v8.Content = content
	return createElement(BattlepassPreview, v7, {
		Tooltip = createElement(Tooltip, v8),
		icon = createElement(ImageLabel, {
			BackgroundTransparency = 1,
			Image = image,
			ImageTransparency = mapped,
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.95, 0.95),
			ZIndex = 2
		}),
		Locked = createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			ZIndex = 999,
			BackgroundTransparency = 0.4,
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Visible = props.locked
		}, {
			uICorner = createElement("UICorner"),
			image = createElement("ImageLabel", {
				Image = "rbxassetid://1197061307",
				ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.fromScale(0.55, 0.55),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				BackgroundTransparency = 1,
				ZIndex = 999
			})
		})
	})
end