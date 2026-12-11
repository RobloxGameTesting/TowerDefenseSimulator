local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local BattlepassStars = require(script.Parent.BattlepassStars)

local Event = React.Event
local Spring = ReactFlow.Spring

local useState = React.useState
local useAnimation = ReactFlow.useAnimation
local useGroupAnimation = ReactFlow.useGroupAnimation
local createElement = React.createElement
local memo = React.memo

local v = { Golden = 13671358230, Blue = 128884225767916 }

local v2 = { Golden = 110337213971845, Blue = 104803345073731 }

local v3 = { Golden = Color3.fromRGB(135, 23, 25), Blue = Color3.fromRGB(14, 55, 68) }

return (memo(function(props)
	local icon = props.icon or "Golden"
	local text = props.text or ""
	local clicked = props.clicked

	local stars = props.stars == true

	local style = props.style or icon

	local color = v3[style] or v3.Golden
	local v4 = v2[style] or 110337213971845
	local v5 = typeof(icon) ~= "number" and (v[icon] or 13671358230) or icon

	local state, setState = useState(false)
	local v6, v7 = useGroupAnimation({
		pressing = useAnimation({
			scale = Spring({ target = 0.95, speed = 30, damper = 0.6 })
		}),
		hovering = useAnimation({
			scale = Spring({ target = 1.05, speed = 30, damper = 0.6 })
		}),
		idle = useAnimation({
			scale = Spring({ target = 1, speed = 30, damper = 0.6 })
		})
	}, { scale = 1 })

	return createElement("Frame", {
		Position = props.Position or UDim2.fromScale(0, 0),
		Size = props.Size or UDim2.fromScale(1, 0.483),
		BackgroundTransparency = 1,
		AnchorPoint = props.AnchorPoint
	}, {
		button = createElement("ImageButton", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			[Event.MouseButton1Down] = function()
				if state then
					v7("pressing")
				end
			end,
			[Event.MouseButton1Up] = function()
				if state then
					v7("hovering")
				else
					v7("idle")
				end

				if state and clicked then
					clicked()
				end
			end,
			[Event.MouseEnter] = function()
				setState(true)
				v7("hovering")
			end,
			[Event.MouseLeave] = function()
				setState(false)
				v7("idle")
			end
		}, {
			stars = stars and createElement(BattlepassStars, {
				Transparency = props.Transparency,
				duration = NumberRange.new(0.8, 1),
				rate = 6,
				speed = 90,
				scale = 1
			}),
			scale = clicked and createElement("UIScale", { Scale = v6.scale }),
			bG = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 0.999,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Image = `rbxassetid://{v4}`,
				ImageTransparency = props.Transparency,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1)
			}),
			icon = createElement(ImageLabel, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Image = `rbxassetid://{v5}`,
				ImageTransparency = props.Transparency,
				Position = UDim2.fromScale(0.5, 0.45),
				Size = UDim2.fromScale(0.526, 0.656)
			}),
			textLabel = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.ExtraBold,
					Enum.FontStyle.Normal
				),
				Position = UDim2.fromScale(0.475, 0.79),
				Size = UDim2.fromScale(0.828, 0.217),
				Text = text,
				TextTransparency = props.Transparency,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				ZIndex = 2
			}, {
				uIStroke = createElement("UIStroke", {
					Color = color,
					Transparency = props.Transparency,
					Thickness = 2
				})
			})
		})
	})
end))