local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local PVPHealthBar = require(ReplicatedStorage.Client.Interfaces.Game.Components.PVP.PVPHealthBar)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)
local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)
local useGameRule = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameRule)

local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)
local usePropertyBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.usePropertyBinding)
local useReplicatedState = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatedState)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local useTagReplicatorInstance = require(ReplicatedStorage.Client.Interfaces.Hooks.useTagReplicatorInstance)
require(ReplicatedStorage.Client.Interfaces.Hooks.useTagReplicators)

local createElement = React.createElement
local useEffect = React.useEffect

local color = Color3.fromRGB(211, 77, 77)

NewNetwork.Channel("Sound"):onUnreliableEvent("PlaySound", function(p: string)
	Sound(p):Play()
end)

local function withPVPLogic(RenderTopBar)
	local v = useGameStateValue("GameMode") == "PVP"
	local v2 = useGameStateValue("Intermission")

	if v and not v2 then
		return createElement(RenderTopBar)
	end

	return nil
end

local function RenderTopBar()
	local v = useSound("Timer")

	local modifiers = useReplicatedState(
		useTagReplicatorInstance(Players.LocalPlayer, "Replicator", "EnemyQueue"),
		"Modifiers",
		{}
	)

	local v2, _, v3 = useSpring(0, 1, 40, true)
	local v4, _, v5 = useSpring(0, 1, 40, true)

	local v6 = useGameStateValue("Wave")
	local v7 = useGameStateValue("HealthPerTeam")

	local v8 = v7[Enum2.Team.Red]
	local v9 = v7[Enum2.Team.Blue]

	local lowHealthSound = useSound("LowDamage")
	local mediumHealthSound = useSound("MediumDamage")
	local fatalHealthSound = useSound("FatalHealth")
	local healHealthSound = useSound("HealthHeal")
	local shieldDamageSound = useSound("ShieldDamage")

	local v10 = useGameRule("Invincible")
	local leftInvincible = v10 or v8 and v8.Current >= 900000000
	local rightInvincible = v10 or v9 and v9.Current >= 900000000

	useEffect(function()
		v3(1)
	end, { v6 })

	local mapped = usePropertyBinding(ReplicatedStorage.State.Timer.Time, "Value"):map(function(p)
		if p < 5 then
			if ReplicatedStorage.State.Timer.Sound.Value and p > 0 then
				v()
			end

			v5(1)
		end

		if p > 10000 then
			return "∞"
		end

		local v11 = (p - p % 60) / 60
		local v12 = p - v11 * 60

		return `{string.format("%02i", v11)}:{string.format("%02i", v12)}`
	end)

	return createElement("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromOffset(640, 60),
		Visible = true
	}, {
		uiScale = createElement("UIScale", { Scale = useScale(1.5) }),
		waveTitle = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0, 0),
			Size = UDim2.fromOffset(60, 20),
			BackgroundTransparency = 1,
			ZIndex = 2,
			Font = Enum.Font.GothamMedium,
			TextSize = 20,
			TextColor3 = Color3.new(1, 1, 1),
			Text = "Wave:"
		}, {
			stroke = createElement("UIStroke", {
				Thickness = 3,
				LineJoinMode = Enum.LineJoinMode.Round,
				Transparency = 0.35
			})
		}),
		wave = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(0, 60, 1, -20),
			BackgroundTransparency = 1,
			ZIndex = 2,
			Font = Enum.Font.GothamBlack,
			TextScaled = true,
			Text = Comma(v6),
			TextColor3 = v2:map(function(p)
				return Color3.new(1, 1, 1):Lerp(color, p)
			end)
		}, {
			gradient = createElement("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
					ColorSequenceKeypoint.new(0.6, Color3.new(1, 1, 1)),
					ColorSequenceKeypoint.new(0.601, Color3.fromRGB(235, 235, 235)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(235, 235, 235))
				})
			}),
			stroke = createElement("UIStroke", {
				Thickness = 3,
				LineJoinMode = Enum.LineJoinMode.Round,
				Transparency = 0.35
			}),
			scale = createElement("UIScale", {
				Scale = v2:map(function(p: number)
					return p * 0.2 + 1
				end)
			})
		}),
		timerTitle = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(60, 20),
			Position = UDim2.fromScale(1, 0),
			BackgroundTransparency = 1,
			ZIndex = 2
		}, {
			title = createElement("TextLabel", {
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.fromOffset(0, 20),
				BackgroundTransparency = 1,
				Text = "Time Left:",
				Font = Enum.Font.GothamMedium,
				TextColor3 = Color3.fromRGB(222, 222, 222),
				TextSize = 20
			}, {
				padding = createElement("UIPadding", { PaddingLeft = UDim.new(0, 26) }),
				stroke = createElement("UIStroke", { Thickness = 3, Transparency = 0.35 })
			}),
			icon = createElement("ImageLabel", {
				Size = UDim2.fromOffset(24, 24),
				Position = UDim2.fromOffset(0, 0.5),
				BackgroundTransparency = 1,
				Image = "rbxassetid://5577896365",
				ScaleType = Enum.ScaleType.Fit
			})
		}),
		time = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(1, 1),
			Size = UDim2.new(0, 90, 1, -20),
			ZIndex = 2,
			Font = Enum.Font.GothamBlack,
			TextSize = 36,
			TextWrapped = false,
			Text = mapped,
			TextColor3 = v4:map(function(p)
				return Color3.new(1, 1, 1):Lerp(color, p)
			end)
		}, {
			gradient = createElement("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
					ColorSequenceKeypoint.new(0.6, Color3.new(1, 1, 1)),
					ColorSequenceKeypoint.new(0.601, Color3.fromRGB(235, 235, 235)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(235, 235, 235))
				})
			}),
			stroke = createElement("UIStroke", {
				Thickness = 3,
				LineJoinMode = Enum.LineJoinMode.Round,
				Transparency = 0.35
			}),
			scale = createElement("UIScale", {
				Scale = v4:map(function(p: number)
					return p * 0.2 + 1
				end)
			})
		}),
		healthbar = createElement(PVPHealthBar, {
			leftHealth = v8.Current,
			leftMaxHealth = v8.Max,
			leftInvincible = leftInvincible,
			rightHealth = v9.Current,
			rightMaxHealth = v9.Max,
			rightInvincible = rightInvincible,
			modifiers = modifiers,
			lowHealthSound = lowHealthSound,
			mediumHealthSound = mediumHealthSound,
			fatalHealthSound = fatalHealthSound,
			healHealthSound = healHealthSound,
			shieldDamageSound = shieldDamageSound
		})
	})
end

return function()
	return withPVPLogic(RenderTopBar)
end