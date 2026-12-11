local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local useEffect = React.useEffect
local useBinding = React.useBinding

local function formatHealth(maxHealth: number) -- 1 equivalent call inferred from this helper
	return Comma((math.round(maxHealth)))
end

local function HealthBar(props)
	local maxHealth = props.MaxHealth or 1000
	local shield = props.Shield or 0
	local v = shield + (props.Health or maxHealth)

	local v2, v3 = useSpring(v / maxHealth, 1, 20, true)
	local v4, v5 = useSpring(shield / maxHealth, 1, 20, true)

	useEffect(function()
		v5(shield / maxHealth)
	end, { shield, maxHealth })

	useEffect(function()
		v3(v / maxHealth)
	end, { v, maxHealth })

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		BackgroundColor3 = Color3.fromRGB(44, 44, 44),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 1, -26)
	}, {
		uIStroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(255, 255, 255),
			LineJoinMode = Enum.LineJoinMode.Bevel,
			Thickness = 2
		}),
		bar = createElement("ImageLabel", {
			Image = "rbxassetid://300134974",
			ImageColor3 = Color3.fromRGB(0, 0, 0),
			ImageTransparency = 0.8,
			ScaleType = Enum.ScaleType.Tile,
			SliceCenter = Rect.new(0, 256, 0, 256),
			TileSize = UDim2.fromOffset(90, 90),
			BackgroundColor3 = Color3.fromRGB(18, 245, 45),
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 2
		}, {
			uIGradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
				}),
				Offset = v2:map(function(value)
					return Vector2.new(math.clamp(value, 0, 1) - 0.5, 0)
				end),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(0.505, 1),
					NumberSequenceKeypoint.new(1, 1)
				})
			})
		}),
		shadow = createElement("ImageLabel", {
			Image = "rbxassetid://405124116",
			ImageColor3 = Color3.fromRGB(0, 0, 0),
			ImageTransparency = 0.6,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(12, 12, 115, 115),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 28, 1, 28),
			ZIndex = -1
		}),
		thresholds = createElement(
			"Frame",
			{
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 5
			},
			{
				uIListLayout = createElement("UIListLayout", {
					Padding = UDim.new(0.333, 0),
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center
				}),
				frame = createElement("Frame", {
					BackgroundColor3 = Color3.fromRGB(44, 44, 44),
					BorderColor3 = Color3.fromRGB(44, 44, 44),
					BorderSizePixel = 0,
					Size = UDim2.new(0, 2, 1, 0)
				}),
				frame1 = createElement("Frame", {
					BackgroundColor3 = Color3.fromRGB(44, 44, 44),
					BorderColor3 = Color3.fromRGB(44, 44, 44),
					BorderSizePixel = 0,
					Size = UDim2.new(0, 2, 1, 0)
				})
			}
		),
		icon = createElement("ImageLabel", {
			Image = "rbxassetid://5945850925",
			ImageColor3 = Color3.fromRGB(44, 44, 44),
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 4, 0.5, 0),
			Size = UDim2.fromOffset(12, 12),
			ZIndex = 10
		}),
		healthCount = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Text = string.format("%s / %s", formatHealth(v), formatHealth(maxHealth)), -- inferred equivalent call
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 14,
			TextStrokeTransparency = 0,
			TextXAlignment = Enum.TextXAlignment.Right,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Size = UDim2.new(1, -4, 1, 0),
			ZIndex = 10
		}),
		shield = createElement("ImageLabel", {
			Image = "rbxassetid://300134974",
			ImageColor3 = Color3.fromRGB(0, 0, 0),
			ImageTransparency = 0.8,
			ScaleType = Enum.ScaleType.Tile,
			SliceCenter = Rect.new(0, 256, 0, 256),
			TileSize = UDim2.fromOffset(90, 90),
			BackgroundColor3 = Color3.fromRGB(255, 213, 0),
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 3
		}, {
			uIGradient1 = createElement("UIGradient", {
				Offset = v4:map(function(value)
					return Vector2.new(0.5 - math.clamp(value, 0, 1), 0)
				end),
				Rotation = 180,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
				}),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(0.505, 1),
					NumberSequenceKeypoint.new(1, 1)
				})
			})
		})
	})
end

local function Timer(p)
	local timeLeft = p.TimeLeft
	local maxTimeLeft = p.MaxTimeLeft

	local v, v2 = useBinding(timeLeft)

	useEffect(function()
		if not timeLeft then
			return
		end

		v2(timeLeft)

		local heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
			if not RunService:IsRunning() or GameState.GameStarted then
				local v3 = dt * GameState.TimeScale
				v2(v:getValue() - v3)
			end
		end)

		return function()
			heartbeatConnection:Disconnect()
		end
	end, { timeLeft })

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0, 0),
		Size = v:map(function(_)
			return UDim2.new(1, 0, 0, 5)
		end),
		Position = UDim2.new(0, 0, 1, 8),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0
	}, {
		uiCorner = createElement("UICorner", { CornerRadius = UDim.new(0, 0) }),
		uiStroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(0, 0, 0),
			Thickness = 1
		}),
		gradient = createElement("UIGradient", {
			Offset = v:map(function(p2)
				return Vector2.new(math.clamp(p2 / maxTimeLeft, 0, 1) - 0.5, 0)
			end),
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 136, 0)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 136, 0)),
				ColorSequenceKeypoint.new(0.501, Color3.fromRGB(44, 44, 44)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(44, 44, 44))
			})
		})
	})
end

local function Extras(p)
	local padding = p.padding or 8
	local elements = {}

	for k, v in pairs(p.Data or {}) do
		local icon = v.Icon

		local v2 = {
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.4,
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(0, 20),
			LayoutOrder = k
		}

		local children = {
			uIPadding = createElement("UIPadding", {
				PaddingBottom = UDim.new(0, 4),
				PaddingLeft = UDim.new(0, 4),
				PaddingRight = UDim.new(0, 4),
				PaddingTop = UDim.new(0, 4)
			}),
			imageLabel = 0,
			textLabel = 0,
			borderStroke = 0
		}

		if type(icon) ~= "string" then
			icon = `rbxassetid://{icon}`
		end

		children.imageLabel = createElement("ImageLabel", {
			Image = icon,
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(16, 16)
		})

		children.textLabel = createElement("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Text = v.Text or "",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 16,
			TextXAlignment = Enum.TextXAlignment.Left,
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(22, 0),
			Size = UDim2.fromScale(0, 1)
		})

		children.borderStroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(255, 255, 255),
			LineJoinMode = Enum.LineJoinMode.Bevel
		})
		local element = createElement("Frame", v2, children)

		elements[tostring(k)] = element
	end

	return createElement(
		"Frame",
		{
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 0, 1, padding),
			Size = UDim2.new(1, 0, 0, 20)
		},
		{
			uIListLayout = createElement("UIListLayout", {
				Padding = UDim.new(0, 8),
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder
			}),
			content = React.createElement(React.Fragment, {}, elements)
		}
	)
end

local function HealthInfo(p)
	local name = p.Name or "Hidden Boss"

	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(-16, p.NoHealth and 20 or 0),
		Size = UDim2.fromOffset(200, 20)
	}, {
		uIListLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, 4),
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		textLabel = createElement("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Text = name,
			TextScaled = true,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 20,
			TextXAlignment = Enum.TextXAlignment.Left,
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(0, 22)
		}, {
			uIStroke = createElement("UIStroke", { Thickness = 2, Transparency = 0.2 })
		})
	})
end

return function(props)
	local timeLeft = props.TimeLeft
	local maxTimeLeft = props.MaxTimeLeft

	local v = {
		AnchorPoint = Vector2.new(0, 1),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = props.Position or UDim2.fromScale(0.5, 0.5),
		Size = props.Size or UDim2.fromOffset(224, 44)
	}
	local children = {
		scale = createElement("UIScale", { Scale = useScale(1.2) }),
		healthBar = 0,
		healthInfo = 0,
		timer = 0,
		extras = 0
	}
	local healthBar

	if not props.NoHealth then
		healthBar = createElement(HealthBar, {
			Health = props.Health,
			MaxHealth = props.MaxHealth,
			Shield = props.Shield
		})
	end

	children.healthBar = healthBar

	children.healthInfo = createElement(HealthInfo, {
		Name = props.Name,
		Extras = props.Extras or {},
		NoHealth = props.NoHealth
	})

	children.timer = timeLeft
		and maxTimeLeft
		and createElement(Timer, { TimeLeft = timeLeft, MaxTimeLeft = maxTimeLeft })

	children.extras = createElement(Extras, {
		Data = props.Extras or {},
		padding = timeLeft and 20 or 8
	})
	return createElement("Frame", v, children)
end