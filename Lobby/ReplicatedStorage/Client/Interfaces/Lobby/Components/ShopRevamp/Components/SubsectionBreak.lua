local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage.Packages
local Client = ReplicatedStorage.Client

local React = require(Packages.React)
local ReactFlow = require(Packages.ReactFlow)

local TextLabel = require(Client.Interfaces.Components.TextLabel)
local Timer = require(Client.Interfaces.Universal.Components.Timer)

local useGroupAnimation = ReactFlow.useGroupAnimation
local useAnimation = ReactFlow.useAnimation
local createElement = React.createElement
local useBindings = ReactFlow.useBindings
local useBinding = React.useBinding
local Spring = ReactFlow.Spring

local function SubsectionBreak(props)
	local visible = props.visible ~= false

	local v, _ = useBinding(false)
	local v2, _ = useBinding(false)

	local v3, v4 = useGroupAnimation({
		onSelected = useAnimation({
			highlightTransparency = Spring({ target = 0.8, damper = 1, speed = 40 }),
			textTransparency = Spring({ target = 0, damper = 1, speed = 40 }),
			sectionScale = Spring({ target = 0.985, damper = 1, speed = 40 })
		}),
		onHovered = useAnimation({
			highlightTransparency = Spring({ target = 0.95, damper = 1, speed = 40 }),
			textTransparency = Spring({ target = 0, damper = 1, speed = 40 }),
			sectionScale = Spring({ target = 1.02, damper = 1, speed = 40 })
		}),
		onDefault = useAnimation({
			highlightTransparency = Spring({ target = 1, damper = 1, speed = 40 }),
			textTransparency = Spring({ target = 0.4, damper = 1, speed = 40 }),
			sectionScale = Spring({ target = 1, damper = 1, speed = 40 })
		})
	}, { highlightTransparency = 1, textTransparency = 0, sectionScale = 1 })

	useBindings(function(p, p2)
		if p2 then
			v4("onSelected")
		elseif p then
			v4("onHovered")
		else
			v4("onDefault")
		end
	end, { v, v2 }, {})

	return createElement("TextButton", {
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
		Size = props.size or UDim2.fromScale(0.975, 0.035),
		Text = "",
		Visible = visible,
		Interactable = false
	}, {
		UIScale = createElement("UIScale", { Scale = v3.sectionScale }),
		Title = createElement(TextLabel, {
			Text = props.title,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0.92, 0.7),
			Position = UDim2.fromScale(0, 0.6),
			AnchorPoint = Vector2.new(0, 0.5),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTransparency = v3.textTransparency,
			FontWeight = "Bold",
			StrokeThickness = 0.1,
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		}),
		Timer = props.timeLeft and createElement(Timer, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.fromScale(1, 0.6),
			TimeLeft = props.timeLeft,
			TimerTemplate = "Refreshes in %s",
			IconScale = 0.65,
			TextSize = 16,
			MaxTextSize = 16,
			CornerRadius = UDim.new(1, 0),
			HasNoStroke = false,
			Size = UDim2.fromScale(0, 0.8)
		}) or nil,
		HighlightFrame = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = v3.highlightTransparency,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.6),
			Size = UDim2.fromScale(1.025, 0.825)
		}, {
			UICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
		})
	})
end

return SubsectionBreak