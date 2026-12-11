local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)

local PartyContext = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Party.PartyContext)
local React = require(ReplicatedStorage.Shared.UI.React)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect

return function(p)
	local v = React.useContext(PartyContext)

	local v2, v3 = useBinding(v.hostLevel)

	useEffect(function()
		v3(v.hostLevel)
	end, { v.hostLevel })

	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, 32),
		Size = UDim2.fromOffset(384, 112),
		Visible = p.visible
	}, {
		divider = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.8,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.new(0.5, 0, 1, 10),
			Size = UDim2.new(1.05, 0, 0, 3)
		}),
		hostFrame = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundColor3 = Color3.fromRGB(30, 30, 30),
			BackgroundTransparency = 0.2,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 1),
			Size = UDim2.fromOffset(379, 78)
		}, {
			playerIcon = createElement(ImageLabel, {
				Image = `rbxthumb://type=AvatarHeadShot&id={v.host and v.host.UserId or 0}&w=150&h=150`,
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 0.8,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.new(0, 8, 0.5, 0),
				Size = UDim2.fromOffset(64, 64)
			}, {
				uiCorner = createElement("UICorner"),
				uiStroke = createElement("UIStroke", {
					Color = Color3.fromRGB(255, 255, 255),
					Thickness = 2,
					Transparency = 0.8
				})
			}),
			playerName = createElement(TextLabel, {
				FontWeight = "Bold",
				Text = `{v.host and v.host.Name or "???"}`,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				Position = UDim2.fromOffset(86, 20),
				Size = UDim2.new(0.812, -96, 0, 24),
				AnchorPoint = Vector2.zero,
				StrokeThickness = 2
			}),
			level = createElement(TextLabel, {
				FontWeight = "Medium",
				Text = v2:map(function(value)
					return `Lvl. {value or 0}`
				end),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextTransparency = 0.3,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				Position = UDim2.fromOffset(86, 45),
				Size = UDim2.new(0.812, -96, -0.0456, 20),
				AnchorPoint = Vector2.zero
			}),
			uiStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(255, 255, 255),
				Thickness = 2
			})
		})
	})
end