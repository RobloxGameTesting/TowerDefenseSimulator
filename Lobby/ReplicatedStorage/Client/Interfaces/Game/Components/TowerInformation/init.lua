local ReplicatedStorage = game:GetService("ReplicatedStorage")

local IconButton = require(ReplicatedStorage.Client.Interfaces.Components.IconButton)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local OtherOptionsTowerInformation = require(script.OtherOptionsTowerInformation)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local TextMarquee = require(ReplicatedStorage.Client.Interfaces.Universal.Components.TextMarquee)
local TowerInformationStatsPanel = require(script.TowerInformationStatsPanel)
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)

local createElement = React.createElement
local memo = React.memo
local useEffect = React.useEffect
local useLayoutEffect = React.useLayoutEffect
local useBinding = React.useBinding
local useRef = React.useRef
local useSpring = ReactFlow.useSpring
local useTween = ReactFlow.useTween

local function toAssetId(towerIcon) -- 1 equivalent call inferred from this helper
	if typeof(towerIcon) == "number" and towerIcon ~= 0 then
		return `rbxassetid://{towerIcon}`
	end

	if typeof(towerIcon) == "string" and towerIcon ~= "" then
		return towerIcon
	end

	return "rbxassetid://70910607127530"
end

local function getStatusEffectNames(statusEffects)
	local v = {}

	for k in statusEffects or {} do
		table.insert(v, (tostring(k)))
	end

	table.sort(v)

	return table.concat(v, ",")
end

local function TowerInformation(props)
	local statusEffectNames = getStatusEffectNames(props.statusEffects)
	local ref = useRef(nil)
	local v = useRef(false)
	local v2 = useRef(false)
	local v3 = useRef(props.towerModel)
	local scale, v4 = useBinding(1)
	local image = toAssetId(props.towerIcon) -- inferred equivalent call
	local v5 = useSound("New Upgrade Open", true)
	local v6, v7 = useSpring({ start = 0, target = 0, damper = 0.68, speed = 18 })

	local color, v8 = useTween({
		start = Color3.new(1, 1, 1),
		target = Color3.new(1, 1, 1),
		info = TweenInfo.new(0)
	})

	local transparency, v9 = useTween({ start = 0.35, target = 0.35, info = TweenInfo.new(0) })

	useReactBindings(function(current)
		if current then
			v7({ target = 1 })

			if not v.current then
				v5()
			end
		else
			v7({ start = 0, target = 0 })
		end

		v.current = current
	end, { props.towerInformationEnabled }, { v5 })

	useEffect(function()
		local v10 = not v2.current
		local v11 = v3.current ~= props.towerModel

		v2.current = true
		v3.current = props.towerModel

		if v10 or v11 then
			v8({ target = Color3.new(1, 1, 1), info = TweenInfo.new(0) })

			v9({ target = 0.35, info = TweenInfo.new(0) })
		else
			if not v.current then
				return
			end

			v8({ target = Color3.fromRGB(23, 255, 128), info = TweenInfo.new(0) })

			v9({ target = 0, info = TweenInfo.new(0) })

			local thread = task.delay(0.2, function()
				v8({
					target = Color3.new(1, 1, 1),
					info = TweenInfo.new(0.75, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
				})

				v9({
					target = 0.35,
					info = TweenInfo.new(0.75, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
				})
			end)

			return function()
				task.cancel(thread)
			end
		end
	end, {
		props.towerModel,
		props.level,
		props.path,
		props.towerStats,
		statusEffectNames,
		props.plotData
	})

	useLayoutEffect(function()
		local v10 = Maid.new()
		local current = ref.current

		if not current then
			return function()
				v10:Sweep()
			end
		end

		local function updateScale() -- 1 equivalent call inferred from this helper
			v4(current.AbsoluteSize.Y / 578)
		end

		updateScale() -- inferred equivalent call
		v10:Mark(current:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateScale))

		return function()
			v10:Sweep()
		end
	end, { ref })

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.new(),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 0.5),
		Visible = props.towerInformationEnabled,
		ref = ref
	}, {
		main = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.new(),
			BackgroundTransparency = 0.15,
			Position = v6:map(function(p)
				local v10 = (1 - p) * 0.14
				return UDim2.fromScale(0.5, 0.5 + v10)
			end),
			Size = UDim2.fromOffset(940, 578)
		}, {
			towerName = createElement(
				"Frame",
				{
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(30, 30),
					Size = UDim2.fromOffset(271, 100)
				},
				{
					towerIconShadow = createElement("ImageLabel", {
						BackgroundTransparency = 1,
						Image = image,
						ImageColor3 = Color3.new(),
						ImageTransparency = 0.7,
						Position = UDim2.new(-0.22, 2, -0.5, 6),
						Rotation = -1,
						ScaleType = Enum.ScaleType.Fit,
						Size = UDim2.fromOffset(240, 240),
						ZIndex = 3
					}, {
						uIGradient = createElement("UIGradient", {
							Rotation = 90,
							Transparency = NumberSequence.new({
								NumberSequenceKeypoint.new(0, 0),
								NumberSequenceKeypoint.new(0.401439, 0.175),
								NumberSequenceKeypoint.new(0.646043, 0.95),
								NumberSequenceKeypoint.new(1, 1)
							})
						})
					}),
					towerIcon = createElement("ImageLabel", {
						BackgroundTransparency = 1,
						Image = image,
						Position = UDim2.fromScale(-0.22, -0.5),
						Rotation = -1,
						ScaleType = Enum.ScaleType.Fit,
						Size = UDim2.fromOffset(240, 240),
						ZIndex = 4
					}, {
						uIGradient = createElement("UIGradient", {
							Rotation = 90,
							Transparency = NumberSequence.new({
								NumberSequenceKeypoint.new(0, 0),
								NumberSequenceKeypoint.new(0.401439, 0.175),
								NumberSequenceKeypoint.new(0.646043, 0.95),
								NumberSequenceKeypoint.new(1, 1)
							})
						})
					}),
					title = createElement(TextMarquee, {
						BackgroundTransparency = 1,
						alwaysMarquee = true,
						padding = UDim.new(0, 10),
						FontFace = Font.new(
							"rbxasset://fonts/families/GothamSSm.json",
							Enum.FontWeight.ExtraBold,
							Enum.FontStyle.Normal
						),
						Position = UDim2.fromScale(0.380074, 0.08),
						Size = UDim2.fromOffset(285, 50),
						Text = props.towerName or "Tower",
						TextColor3 = Color3.new(1, 1, 1),
						TextSize = 55,
						TextXAlignment = Enum.TextXAlignment.Left,
						ZIndex = 12
					}, {
						uIStroke = createElement("UIStroke", {
							LineJoinMode = Enum.LineJoinMode.Miter,
							Thickness = 4,
							Transparency = 0.1
						})
					}),
					role = createElement("TextLabel", {
						BackgroundTransparency = 1,
						FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
						Text = props.towerRole or "",
						Position = UDim2.fromScale(0.380074, 0.53),
						Size = UDim2.fromOffset(338, 32),
						TextColor3 = Color3.fromRGB(229, 229, 229),
						TextSize = 30,
						TextXAlignment = Enum.TextXAlignment.Left,
						ZIndex = 12
					}, {
						uIStroke = createElement("UIStroke", {
							LineJoinMode = Enum.LineJoinMode.Miter,
							Thickness = 2,
							Transparency = 1
						})
					})
				}
			),
			filter = createElement(
				"Frame",
				{
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(56, 56, 56),
					Position = UDim2.fromScale(0.5, -0.025),
					Size = UDim2.new(1, 30, 0.11, 0)
				},
				{
					uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 10) }),
					uIStroke = createElement("UIStroke", {
						Color = Color3.fromRGB(33, 33, 33),
						Thickness = 2
					}),
					uIGradient = createElement("UIGradient", {
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(130, 130, 130))
						}),
						Rotation = 90
					}),
					informationLabel = createElement("TextLabel", {
						AnchorPoint = Vector2.new(0, 0.5),
						BackgroundTransparency = 1,
						FontFace = Font.new(
							"rbxasset://fonts/families/GothamSSm.json",
							Enum.FontWeight.ExtraBold,
							Enum.FontStyle.Normal
						),
						Position = UDim2.new(0, 20, 0.5, 0),
						Size = UDim2.fromScale(1, 0.54),
						Text = "Tower Information",
						TextColor3 = Color3.new(1, 1, 1),
						TextScaled = true,
						TextXAlignment = Enum.TextXAlignment.Left
					}, {
						uIStroke = createElement("UIStroke", { Thickness = 5, Transparency = 0.31 })
					}),
					closeButton = createElement(IconButton, {
						Size = UDim2.fromOffset(50, 50),
						Color = Color3.fromRGB(255, 60, 60),
						Position = UDim2.fromScale(0.93, 0.5),
						Clicked = props.onClose
					})
				}
			),
			uICorner = createElement("UICorner"),
			uIStroke = createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = color,
				Enabled = true,
				Thickness = 3,
				Transparency = transparency
			}),
			shadow = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = "rbxassetid://9239716855",
				Position = UDim2.fromScale(0.5, 0.5),
				ScaleType = Enum.ScaleType.Slice,
				Size = UDim2.new(1, 14, 1, 13),
				SliceCenter = Rect.new(14, 14, 64, 24),
				ZIndex = -3
			}),
			statInformation = createElement(TowerInformationStatsPanel, {
				statusEffects = props.statusEffects,
				towerStats = props.towerStats,
				damageStats = props.damageStats
			}),
			otherOptions = createElement(OtherOptionsTowerInformation, {
				plotData = props.plotData,
				towerAsset = props.towerAsset,
				towerSkin = props.towerSkin,
				towerStats = props.towerStats,
				upgradeOptions = props.upgradeOptions
			}),
			uIScale = createElement("UIScale", { Scale = scale })
		}),
		uIAspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 1.77943 })
	})
end

return memo(TowerInformation)