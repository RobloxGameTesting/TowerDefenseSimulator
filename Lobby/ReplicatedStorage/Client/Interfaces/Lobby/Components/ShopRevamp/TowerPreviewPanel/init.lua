local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Packages = ReplicatedStorage.Packages
local Client = ReplicatedStorage.Client
local Modules = Shared.Modules
local ui = Shared.UI
local Interfaces = Client.Interfaces
local Inventory = Interfaces.Universal.Components.Inventory
local Handlers = Modules.Asset.Handlers
local Hooks = Interfaces.Hooks

local React = require(ui.React)
local ReactFlow = require(Packages.ReactFlow)
require(ui.ReactTypes)
local TowerStats = require(Inventory.TowerStats)
local Troops = require(Handlers.Troops)

local Stats = require(script.Stats)

local useMediaQuery = require(Hooks.useMediaQuery)
local createElement = React.createElement
local memo = React.memo
local useEffect = React.useEffect
local useMemo = React.useMemo

local useGroupAnimation = ReactFlow.useGroupAnimation
local useSequenceAnimation = ReactFlow.useSequenceAnimation
local useAnimation = ReactFlow.useAnimation
local useBindings = ReactFlow.useBindings
local useSpring = ReactFlow.useSpring
local Spring = ReactFlow.Spring

local function getPanelPosition(value: number) -- 1 equivalent call inferred from this helper
	return UDim2.fromScale(math.lerp(0.7, 0.975, (math.clamp(value, 0, 1))), 0.5)
end

local function createSpacerFrame(layoutOrder: number) -- 1 equivalent call inferred from this helper
	return createElement("Frame", {
		Size = UDim2.fromScale(1, 0.025),
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder
	})
end

local function TowerPreviewPanel(props)
	local stats = useMemo(function()
		local troops = Troops(props.towerName)
		local stats = troops and troops.Stats

		local v = stats and (props.skinName and stats[props.skinName] or stats.Default)

		return Stats.createDisplayStats(v, props.level, props.path)
	end, {
		props.level,
		props.path or 0,
		props.skinName or "",
		props.towerName
	})

	local v = not useMediaQuery("large")
	local position, v2 = useSpring({ start = UDim2.fromScale(1.25, 0.25), speed = 50, damper = 1 })

	useBindings(function(value)
		v2({ target = getPanelPosition(value) }) -- inferred equivalent call
	end, { props.zoomInScalar }, {})

	local v3, v4 = useGroupAnimation({
		enabled = useSequenceAnimation({
			{
				timestamp = 0.05,
				panelScale = Spring({ target = 1, speed = 15, damper = 0.5 }),
				panelRotation = Spring({ target = 0, speed = 15, damper = 0.5 })
			}
		}),
		disabled = useAnimation({})
	}, { panelRotation = 0, panelScale = 0.5 })

	useEffect(function()
		v4("enabled")
	end, {})

	if #stats == 0 then
		return createElement(React.Fragment, nil)
	end

	return createElement("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = Color3.fromRGB(20, 20, 20),
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		Position = position,
		Size = v and UDim2.new(0.025, 75, 0, 0) or UDim2.new(0, 175, 0.1, 0),
		Rotation = v3.panelRotation,
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 2
	}, {
		UIScale = createElement("UIScale", { Scale = v3.panelScale }),
		UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.04, 0) }),
		UIGradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(27, 31, 57)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 10, 20))
			}),
			Rotation = 90
		}),
		UIStroke = createElement("UIStroke", {
			Color = Color3.fromRGB(255, 255, 255),
			Thickness = 1.5,
			Transparency = 0.72
		}),
		UIListLayout = createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 10)
		}),
		UIShadow = createElement("UIShadow", { BlurRadius = UDim.new(0.05, 0), Transparency = 0.5 }),
		TopSpacerFrame = createSpacerFrame(-1), -- inferred equivalent call
		Header = createElement("TextLabel", {
			BackgroundTransparency = 1,
			FontFace = Font.fromName("Montserrat", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal),
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0.025),
			Size = UDim2.fromScale(0.8, 0.09),
			Text = "Tower Stats",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 3,
			LayoutOrder = 1
		}, {
			UIStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(0, 0, 0),
				Thickness = 2,
				Transparency = 0.35
			})
		}),
		Divider = createElement("Frame", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.75,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.1, 0.125),
			Size = UDim2.new(0.8, 0, 0, 1),
			LayoutOrder = 4,
			ZIndex = 3
		}),
		StatWrapper = createElement(
			"Frame",
			{
				Size = UDim2.fromScale(0.8, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				LayoutOrder = 5
			},
			{
				Stats = createElement(TowerStats, {
					native = { Size = UDim2.fromScale(1, 0), Position = UDim2.fromScale(0, 0) },
					scale = 0.6,
					stats = stats
				})
			}
		)
	})
end

return memo(TowerPreviewPanel)