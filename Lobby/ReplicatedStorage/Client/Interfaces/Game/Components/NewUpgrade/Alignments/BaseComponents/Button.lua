local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ui = ReplicatedStorage.Shared.UI
local Packages = ReplicatedStorage.Packages
local Interfaces = ReplicatedStorage.Client.Interfaces

local parent = script.Parent
local Hooks = Interfaces.Hooks

local React = require(ui.React)
local ReactFlow = require(Packages.ReactFlow)

local TutorialStore = require(Interfaces.Stores.Game.TutorialStore)
local useSound = require(Hooks.useSound)
local useTransparencyModifier = require(Hooks.useTransparencyModifier)

local ImageLabel = require(parent.ImageLabel)
local TextLabel = require(parent.TextLabel)

local createElement = React.createElement
local useCallback = React.useCallback
local useRef = React.useRef
local useEffect = React.useEffect
local __subscribeToBinding = React.__subscribeToBinding

local useSpring = ReactFlow.useSpring

local function isBinding(p): boolean -- 1 equivalent call inferred from this helper
	return typeof(p) == "table" and p["$$typeof"] == 60132
end

local function useDebounce(activationDebounce: number)
	local v = useRef(0)
	return useCallback(function(): boolean
		local now = tick()

		if activationDebounce < now - v.current then
			v.current = now
			return true
		end

		return false
	end, { activationDebounce })
end

return function(data)
	local hoverSizeScale = data.HoverSizeScale or 1.15
	local depressSizeScale = data.DepressSizeScale or 2 - hoverSizeScale

	local scale, v = useSpring({ start = 1, speed = 30, damper = 0.7 })

	local v2 = data.ActivationDebounce and useDebounce(data.ActivationDebounce)

	local v3 = data.HoverSound and useSound(data.HoverSound, true)
	local v4 = data.PressSound and useSound(data.PressSound, true)

	local function onMouseDown()
		v({ target = depressSizeScale })

		if data[React.Event.MouseButton1Down] then
			data[React.Event.MouseButton1Down]()
		end
	end

	local function onMouseUp()
		v({ target = hoverSizeScale })

		if v4 then
			v4(data.PressSoundPitch)
		end

		if data[React.Event.MouseButton1Up] then
			data[React.Event.MouseButton1Up]()
		end
	end

	local function onMouseEnter()
		v({ target = hoverSizeScale })

		if v3 then
			v3(data.HoverSoundPitch)
		end

		if data[React.Event.MouseEnter] then
			data[React.Event.MouseEnter]()
		end
	end

	local function onMouseLeave()
		v({ target = 1 })

		if data[React.Event.MouseLeave] then
			data[React.Event.MouseLeave]()
		end
	end

	local v5 = useTransparencyModifier(data.Transparency)

	local ref = useRef()

	useEffect(function()
		local spotlightRefName = data.SpotlightRefName

		if not spotlightRefName then
			return
		end

		local v6 = data.Visible == nil or data.Visible
		local function syncSpotlight(flag: boolean) -- 3 equivalent calls inferred from this helper
			if flag then
				TutorialStore.addValidInstanceOrRef(spotlightRefName, ref)
			else
				TutorialStore.removeValidInstanceOrRef(spotlightRefName)
			end
		end

		if isBinding(v6) then -- inferred equivalent call
			if v6:getValue() then
				syncSpotlight(true) -- inferred equivalent call
			else
				syncSpotlight(false) -- inferred equivalent call
			end

			local v7 = __subscribeToBinding(v6, syncSpotlight)
			return function()
				v7()
				TutorialStore.removeValidInstanceOrRef(spotlightRefName)
			end
		end

		if v6 then
			TutorialStore.addValidInstanceOrRef(spotlightRefName, ref)
		else
			syncSpotlight(false) -- inferred equivalent call
		end

		return function()
			TutorialStore.removeValidInstanceOrRef(spotlightRefName)
		end
	end, { data.Visible, data.SpotlightRefName })

	local v6 = {
		Size = data.Size or UDim2.fromScale(1, 1),
		Position = data.Position or UDim2.fromScale(0.5, 0.5),
		AnchorPoint = data.AnchorPoint or Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Active = data.Active,
		Visible = data.Visible,
		Rotation = data.Rotation,
		ZIndex = data.ZIndex,
		LayoutOrder = data.LayoutOrder,
		Selectable = data.Selectable,
		Modal = data.Modal,
		Text = "",
		AutoButtonColor = false,
		ref = ref,
		[React.Event.Activated] = function()
			if data[React.Event.Activated] and (not v2 or v2()) then
				data[React.Event.Activated]()
			end
		end,
		[React.Event.MouseButton1Down] = onMouseDown,
		[React.Event.MouseButton1Up] = onMouseUp,
		[React.Event.MouseEnter] = onMouseEnter,
		[React.Event.MouseLeave] = onMouseLeave,
		[React.Event.SelectionGained] = onMouseEnter,
		[React.Event.SelectionLost] = onMouseLeave
	}
	local aspectRatio

	if data.AspectRatio then
		aspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = data.AspectRatio })
	end

	return createElement("TextButton", v6, {
		aspectRatio = aspectRatio,
		buttonContainer = createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = v5(data.BackgroundTransparency),
			BackgroundColor3 = data.BackgroundColor3,
			BorderSizePixel = 0,
			ClipsDescendants = data.ClipsDescendants
		}, {
			textLabel = data.Text and createElement(TextLabel, {
				Size = data.TextSize,
				Position = data.TextPosition,
				AnchorPoint = data.TextAnchorPoint,
				ZIndex = data.TextZIndex or 2,
				Text = data.Text,
				TextColor3 = data.TextColor3,
				TextTransparency = data.TextTransparency,
				TextXAlignment = data.TextXAlignment,
				TextYAlignment = data.TextYAlignment,
				FontWeight = data.TextFontWeight,
				StrokeColor = data.TextStrokeColor,
				StrokeThickness = data.TextStrokeThickness,
				StrokeTransparency = data.TextStrokeTransparency,
				StrokeMode = data.TextStrokeMode,
				StrokeLineJoinMode = data.TextStrokeLineJoinMode,
				Transparency = data.Transparency
			}),
			imageLabel = data.Image and createElement(ImageLabel, {
				Size = data.ImageSize or UDim2.fromScale(1, 1),
				Position = data.ImagePosition or UDim2.fromScale(0.5, 0.5),
				AnchorPoint = data.ImageAnchorPoint or Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Rotation = data.ImageRotation,
				ZIndex = data.ImageZIndex,
				Image = data.Image,
				ImageColor3 = data.ImageColor3,
				ImageTransparency = data.ImageTransparency,
				ScaleType = data.ImageScaleType,
				SliceCenter = data.ImageSliceCenter,
				ImageRectOffset = data.ImageRectOffset,
				ImageRectSize = data.ImageRectSize,
				Transparency = data.Transparency
			}),
			uiScale = data.AutoButtonAnimate and createElement("UIScale", { Scale = scale }),
			uiCorner = (data.CornerRadius or data.CornerRadiusScale) and createElement("UICorner", {
				CornerRadius = UDim.new(data.CornerRadiusScale, data.CornerRadius)
			}),
			uiStroke = (data.StrokeColor or data.StrokeThickness or data.StrokeTransparency) and createElement(
				"UIStroke",
				{
					Color = data.StrokeColor,
					Thickness = data.StrokeThickness,
					Transparency = v5(data.StrokeTransparency)
				},
				{
					uiGradient = (data.StrokeGradientColor or data.StrokeGradientRotation or data.StrokeGradientTransparency) and createElement("UIGradient", {
						Color = data.StrokeGradientColor,
						Rotation = data.StrokeGradientRotation,
						Transparency = v5(data.StrokeGradientTransparency or NumberSequence.new(0))
					})
				}
			),
			uiGradient = (data.GradientColor or data.GradientTransparency) and createElement("UIGradient", {
				Color = data.GradientColor,
				Rotation = data.GradientRotation,
				Offset = data.GradientOffset,
				Transparency = v5(data.GradientTransparency or NumberSequence.new(0))
			}),
			children = createElement(React.Fragment, {}, data.children)
		}),
		uiAspectRatio = data.AspectRatio and createElement("UIAspectRatioConstraint", {
			AspectRatio = data.AspectRatio
		})
	})
end