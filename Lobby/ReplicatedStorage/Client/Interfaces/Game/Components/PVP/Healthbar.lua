local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)
local usePooledEvent = require(ReplicatedStorage.Client.Interfaces.Hooks.usePooledEvent)
local useReactBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBinding)
local useReplicatedState = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatedState)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local createElement = React.createElement

local useEffect = React.useEffect
local useRef = React.useRef
local joinBindings = React.joinBindings

local color = Color3.fromRGB(211, 77, 77)
local color2 = Color3.fromRGB(106, 197, 106)
local color3 = Color3.new(1, 1, 1)

local random = Random.new()

local v = {
	[Enum2.Team.Player] = Enum2.Team.Enemy,
	[Enum2.Team.Enemy] = Enum2.Team.Player,
	[Enum2.Team.Red] = Enum2.Team.Blue,
	[Enum2.Team.Blue] = Enum2.Team.Red
}

return function()
	local entity = PlayerReplicator.GetEntityFromPlayer(Players.LocalPlayer)

	local v2 = useGameStateValue("HealthPerTeam")
	local visible = useGameStateValue("GameMode") == "PVP"

	local v3 = useReplicatedState(entity.Replicator, "Team")
	local v4 = v[v3]

	local v5 = useSound("Damage", true)

	local v6, v7 = useReactBinding(Vector2.zero)
	local v8 = useRef(0)

	local v9, _, v10 = useSpring(0, 1, 40, true)
	local v11, _, v12 = useSpring(0, 1, 40, true)
	local v13, _, v14 = useSpring(0, 1, 40, true)

	local mapped = joinBindings({ v9, v11, v13 }):map(function(list)
		return (math.max(unpack(list)))
	end)

	local v15, v16 = useSpring(v2[Enum2.Team.Red].Current / v2[Enum2.Team.Red].Max, 1, 40, true)

	local v17, v18 = useSpring(v2[Enum2.Team.Blue].Current / v2[Enum2.Team.Blue].Max, 1, 40, true)

	local _, v19 = useSpring(v2[Enum2.Team.Player].Current / v2[Enum2.Team.Player].Max, 1, 40, true)

	local v20, v21 = useReactBinding(v2[v3].Current)

	local v22, v23 = useReactBinding(v2[v4].Current)

	local v24, v25 = useReactBinding(v2[Enum2.Team.Red].Current)

	local v26, v27 = useReactBinding(v2[Enum2.Team.Blue].Current)

	local v28, v29 = useReactBinding(v2[Enum2.Team.Player].Current)

	useEffect(function()
		v16(v2[Enum2.Team.Red].Current / v2[Enum2.Team.Red].Max)
		v18(v2[Enum2.Team.Blue].Current / v2[Enum2.Team.Blue].Max)
		v19(v2[Enum2.Team.Player].Current / v2[Enum2.Team.Player].Max)

		if visible then
			print("play sound")

			if v2[v3].Current < v20:getValue() then
				v5(random:NextNumber(0.85, 1.1))
			end

			if v2[v4].Current < v22:getValue() then
				v5(random:NextNumber(1.35, 1.51))
			end
		end

		if v2[Enum2.Team.Red].Current < v24:getValue() then
			v10(1)
		end

		if v2[Enum2.Team.Blue].Current < v26:getValue() then
			v12(1)
		end

		if v2[Enum2.Team.Player].Current < v28:getValue() then
			v14(1)
		end

		v21(v2[v3].Current)
		v23(v2[v3].Current)

		v25(v2[Enum2.Team.Red].Current)
		v27(v2[Enum2.Team.Blue].Current)
		v29(v2[Enum2.Team.Player].Current)
	end, { visible, v2 })

	usePooledEvent(RunService.Heartbeat, function(p)
		v8.current += p

		if v8.current < 1 / 30 then
			return
		end

		v8.current = 0

		local v30 = mapped:getValue() * 10

		if v30 <= 0 then
			if v6:getValue() ~= Vector2.zero then
				v7(Vector2.zero)
			end
		else
			v7(Vector2.new(random:NextNumber(), random:NextNumber()) * v30)
		end
	end)

	local v30 = {
		Size = UDim2.fromOffset(640, 60),
		AnchorPoint = Vector2.new(0.5, 0),
		Position = v6:map(function(p)
			return UDim2.new(0.5, p.X, 0, p.Y)
		end),
		BackgroundTransparency = 1,
		Visible = visible
	}

	local v31 = {
		Size = UDim2.new(1, -190, 0.5, 0),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Visible = visible
	}

	local children = {
		stroke = createElement("UIStroke", {
			Thickness = 2,
			LineJoinMode = Enum.LineJoinMode.Bevel,
			Color = Color3.new(1, 1, 1)
		}),
		redTeam = 0,
		blueTeam = 0,
		shadow = 0,
		icon = 0
	}

	local v32 = {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 0.4,
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromScale(0.5, 1)
	}
	local v41 = {
		fill = createElement("Frame", {
			BackgroundColor3 = v9:map(function(p)
				return Color3.fromRGB(255, 71, 71):Lerp(color, p)
			end),
			AnchorPoint = Vector2.new(1, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(1, 0),
			Size = v15:map(function(p)
				return UDim2.fromScale(p, 1)
			end)
		}, {
			gradient = createElement("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(225, 225, 225)),
					ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(225, 225, 225))
				})
			})
		}),
		amount = createElement("TextLabel", {
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromScale(0.9, 0.6),
			ZIndex = 2,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = `{v2[Enum2.Team.Red].Current} / {v2[Enum2.Team.Red].Max}`,
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = 14
		}, {
			stroke = createElement("UIStroke", {
				Thickness = 2,
				Transparency = 0.5,
				Color = Color3.new(),
				LineJoinMode = Enum.LineJoinMode.Round
			})
		}),
		teamName = 0
	}

	local v44 = {
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundTransparency = 1,
		Position = UDim2.new(0.5, 0, 0, -8),
		Size = UDim2.fromScale(0.9, 0.6),
		ZIndex = 2,
		Font = 0,
		Text = "Red Team",
		TextColor3 = 0,
		TextSize = 14
	}
	local font

	if v3 == Enum2.Team.Red then
		font = Enum.Font.GothamBlack
	else
		font = Enum.Font.GothamMedium
	end

	v44.Font = font

	local textColor = if v3 == Enum2.Team.Red then color2 else color3
	v44.TextColor3 = textColor
	v41.teamName = createElement("TextLabel", v44, {
		stroke = createElement("UIStroke", {
			Thickness = 2,
			Transparency = 0.5,
			Color = Color3.new(),
			LineJoinMode = Enum.LineJoinMode.Round
		})
	})
	children.redTeam = createElement("Frame", v32, v41)

	local v49 = {
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundTransparency = 0.4,
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.fromScale(0.5, 1)
	}
	local v50 = {
		fill = createElement("Frame", {
			BackgroundColor3 = v11:map(function(p)
				return Color3.fromRGB(0, 170, 255):Lerp(color, p)
			end),
			BorderSizePixel = 0,
			Size = v17:map(function(p)
				return UDim2.fromScale(p, 1)
			end)
		}, {
			gradient = createElement("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(225, 225, 225)),
					ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(225, 225, 225))
				})
			})
		}),
		amount = createElement("TextLabel", {
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0.9, 0.6),
			TextColor3 = Color3.new(1, 1, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 2,
			Font = Enum.Font.GothamBold,
			Text = `{v2[Enum2.Team.Blue].Current} / {v2[Enum2.Team.Blue].Max}`,
			TextSize = 14
		}, {
			stroke = createElement("UIStroke", {
				Thickness = 2,
				Transparency = 0.5,
				Color = Color3.new(),
				LineJoinMode = Enum.LineJoinMode.Round
			})
		}),
		teamName = 0
	}

	local v53 = {
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundTransparency = 1,
		Position = UDim2.new(0.5, 0, 0, -8),
		Size = UDim2.fromScale(0.9, 0.6),
		ZIndex = 2,
		Font = 0,
		Text = "Blue Team",
		TextColor3 = 0,
		TextSize = 14
	}
	local font2

	if v3 == Enum2.Team.Blue then
		font2 = Enum.Font.GothamBlack
	else
		font2 = Enum.Font.GothamMedium
	end

	v53.Font = font2

	local textColor2 = if v3 == Enum2.Team.Blue then color2 else color3
	v53.TextColor3 = textColor2
	v50.teamName = createElement("TextLabel", v53, {
		stroke = createElement("UIStroke", {
			Thickness = 2,
			Transparency = 0.5,
			Color = Color3.new(),
			LineJoinMode = Enum.LineJoinMode.Round
		})
	})
	children.blueTeam = createElement("Frame", v49, v50)

	children.shadow = createElement("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 28, 1, 28),
		ZIndex = -1,
		Image = "rbxassetid://405124116",
		ImageColor3 = Color3.new(),
		ImageTransparency = 0.7,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(12, 12, 115, 115)
	})

	children.icon = createElement("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(24, 24),
		ZIndex = 2,
		Image = "rbxassetid://7245682360",
		ImageColor3 = Color3.new(),
		ImageTransparency = 0.5,
		ScaleType = Enum.ScaleType.Fit
	})
	return createElement("Frame", v30, {
		pvpBar = createElement("Frame", v31, children)
	})
end