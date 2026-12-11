game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local React = require(ReplicatedStorage.Shared.UI.React)

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks
local Components = ReplicatedStorage.Client.Interfaces.Lobby.Components

require(ReplicatedStorage.Shared.Modules.Utils.table)

require(Hooks.usePropertyValue)

local useBinding = React.useBinding
local useEffect = React.useEffect
local createElement = React.createElement
local joinBindings = React.joinBindings
return React.memo(function(props)
	local timeLeft = props.timeLeft
	local intermission = props.intermission or 20

	local v, v2 = useBinding(timeLeft or 0)

	local capacity = props.capacity
	local players = props.players
	local barColor = props.barColor or Color3.fromRGB(85, 255, 127)

	useEffect(function()
		if not timeLeft then
			v2(0)
			return
		end

		v2(timeLeft)

		local heartbeatConnection = nil

		if timeLeft > 0 then
			heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
				local v3 = math.max(0, v:getValue() - dt)

				if v3 <= 0 and heartbeatConnection then
					heartbeatConnection:Disconnect()
				end

				v2(v3)
			end)
		end

		return function()
			if heartbeatConnection then
				heartbeatConnection:Disconnect()
			end
		end
	end, { timeLeft })

	return createElement("Frame", {
		Visible = props.Visible,
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 1),
		Position = props.Position or UDim2.new(0.5, 0, 1, -8),
		Size = props.Size or UDim2.new(1, -16, 0, 24),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.2,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		ZIndex = 4
	}, {
		uICorner = createElement("UICorner"),
		bar = createElement("ImageLabel", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = "rbxassetid://76856872302406",
			ImageColor3 = barColor,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 2
		}, {
			uICorner1 = createElement("UICorner"),
			uIGradient = createElement("UIGradient", {
				Offset = v:map(function(p)
					if p == 0 or players == 0 then
						return Vector2.new(0.5, 0)
					end

					local v3 = math.clamp(p / intermission, 0, 1)
					return Vector2.new(v3 - 0.5, 0)
				end),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(0.501, 1),
					NumberSequenceKeypoint.new(1, 1)
				})
			})
		}),
		uIStroke = createElement("UIStroke", { Color = Color3.fromRGB(39, 39, 39), Thickness = 2 }),
		dropShadow = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Image = "rbxassetid://9239716855",
			ImageTransparency = 0.2,
			Position = UDim2.fromScale(0.5, 0.5),
			ScaleType = Enum.ScaleType.Slice,
			Size = UDim2.new(1, 16, 1, 16),
			SliceCenter = Rect.new(14, 14, 64, 24),
			ZIndex = -1
		}),
		icon = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Image = "rbxassetid://5577896365",
			ImageColor3 = Color3.fromRGB(141, 141, 141),
			ImageTransparency = 0.5,
			Position = UDim2.new(0, 16, 0.5, 0),
			Size = UDim2.fromOffset(20, 20),
			ZIndex = 4
		}),
		players = not props.dontShowPlayers or createElement("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundColor3 = Color3.fromRGB(139, 139, 139),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			BorderSizePixel = 0,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.new(1, -15, 0.5, 0),
			Size = UDim2.fromScale(0.2, 0.8),
			Text = `{players}/{capacity}`,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 20,
			TextStrokeTransparency = 0.5,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 4
		}),
		state = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(139, 139, 139),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			BorderSizePixel = 0,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.SemiBold,
				Enum.FontStyle.Normal
			),
			Position = UDim2.new(0, 32, 0.5, 0),
			Size = UDim2.new(1, -32, 0.8, 0),
			Text = v:map(function(p)
				local v3 = math.ceil(p)

				if players == 0 or v3 == -1 then
					return "Waiting for Players..."
				end

				if v3 == 0 then
					return "Teleporting..."
				end

				return `{v3} Seconds Left`
			end),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 20,
			TextStrokeTransparency = 0.5,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 3
		}, {
			uITextSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 18 }),
			uIStroke1 = createElement("UIStroke", {
				Color = Color3.fromRGB(53, 53, 53),
				Thickness = 2
			})
		})
	})
end)