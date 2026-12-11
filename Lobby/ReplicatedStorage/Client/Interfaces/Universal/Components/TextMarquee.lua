local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local React = require(ReplicatedStorage.Shared.UI.React)
local Sift = require(ReplicatedStorage.Packages.Sift)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local useUnscaledGuiProperty = require(ReplicatedStorage.Client.Interfaces.Hooks.useUnscaledGuiProperty)

local useState = React.useState
local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect
local useMemo = React.useMemo
return (React.memo(function(props)
	local padding = props.padding
	local speed = props.speed or 50
	local restartDelay = props.restartDelay or 1
	local transparencyDelay = props.transparencyDelay or 0.25
	local startDelay = props.startDelay or 1
	local alwaysMarquee = props.alwaysMarquee or false

	local size = props.Size
	local anchorPoint = props.AnchorPoint
	local position = props.Position
	local layoutOrder = props.LayoutOrder
	local zIndex = props.ZIndex
	local hoverRef = props.hoverRef

	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	local v, v2 = useBinding(0)
	local textTransparency, v3 = useBinding(0)

	local state, setState = useState(false)
	local state2, setState2 = useState(false)
	local v4 = alwaysMarquee or state or state2
	local v5 = useUnscaledGuiProperty(ref, "AbsoluteSize", {}) or Vector2.zero
	local v6 = useUnscaledGuiProperty(ref2, "TextBounds", {}) or Vector2.zero

	local v7 = padding and (padding.Scale * v5.X + padding.Offset) * 2 or 0
	local v8

	if v5 == Vector2.zero or v6 == Vector2.zero then
		v8 = false
	else
		v8 = v6.X > v5.X - v7
	end

	local v9 = useMemo(function()
		return Instance.new("NumberValue")
	end, {})

	local v10 = useMemo(function()
		return (Instance.new("NumberValue"))
	end, {})

	useEffect(function()
		v9.Changed:Connect(function(p)
			v2(p)
		end)
		v10.Changed:Connect(function(p)
			v3(p)
		end)

		v9.Value = 0
		v10.Value = 0

		return function()
			v9:Destroy()
			v10:Destroy()
		end
	end, {})

	useEffect(function()
		if hoverRef and hoverRef.current then
			local mouseEnterConnection = hoverRef.current.MouseEnter:Connect(function()
				setState(true)
			end)
			local mouseLeaveConnection = hoverRef.current.MouseLeave:Connect(function()
				setState(false)
			end)

			return function()
				mouseEnterConnection:Disconnect()
				mouseLeaveConnection:Disconnect()
			end
		end

		setState(false)
	end, { hoverRef })

	useEffect(function()
		if not (v4 and v8) then
			v9.Value = 0
			return
		end

		local flag = true
		local v11 = nil
		local v12 = nil
		local v13 = nil

		local v14 = v6.X + v7

		local thread = task.spawn(function()
			local v15 = (v14 - v5.X + 4) / speed

			local tweenInfo = TweenInfo.new(v15, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)

			while flag do
				v9.Value = 0

				local tween = TweenService:Create(v9, tweenInfo, {
					Value = v5.X - v14
				})
				tween:Play()
				v11 = tween

				task.wait(v15)
				v11 = nil

				task.wait(restartDelay)

				local tween2 = TweenService:Create(
					v10,
					TweenInfo.new(transparencyDelay, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
					{ Value = 1 }
				)

				tween2:Play()
				v12 = tween2

				task.wait(transparencyDelay)

				local tween3 = TweenService:Create(
					v10,
					TweenInfo.new(transparencyDelay, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
					{ Value = 0 }
				)

				tween3:Play()
				v13 = tween3

				v9.Value = 0

				task.wait(startDelay)
			end

			if v11 then
				v11:Cancel()
			end

			if v12 then
				v12:Cancel()
			end

			if v13 then
				v13:Cancel()
			end
		end)

		return function()
			if v11 then
				v11:Cancel()
			end

			if v12 then
				v12:Cancel()
			end

			if v13 then
				v13:Cancel()
			end

			v10.Value = 0

			flag = false
			pcall(task.cancel, thread)
		end
	end, { v8, v6, v5, v4, restartDelay, startDelay, speed })

	local copy = Sift.Dictionary.copy(props)

	copy.speed = nil
	copy.padding = nil
	copy.hoverRef = nil
	copy.startDelay = nil
	copy.restartDelay = nil
	copy.hoverRef = nil
	copy.alwaysMarquee = nil
	copy.Visible = nil
	copy.clips = nil

	copy.ZIndex = props.ZIndex
	copy.LayoutOrder = 0
	copy.Size = UDim2.fromScale(1, 1)
	copy.AnchorPoint = Vector2.zero
	copy.Position = UDim2.new()
	local textWrapped

	if not props.TextScaled then
		textWrapped = false
	end

	copy.TextWrapped = textWrapped
	copy.TextXAlignment = v8 and Enum.TextXAlignment.Left or copy.TextXAlignment
	copy.TextTruncate = Enum.TextTruncate.SplitWord
	copy.Visible = not (v8 and v4)
	copy.Active = false
	copy.TextTransparency = textTransparency

	local v11 = useTransparencyModifier(textTransparency)

	if copy.children then
		for _, child in copy.children do
			if child.type == "UIStroke" and tonumber(child.props.Transparency) then
				child.props.Transparency = v11(child.props.Transparency)
			end
		end
	end

	local copy2 = Sift.Dictionary.copy(copy)
	copy2.Visible = v4 and v8
	copy2.TextTruncate = Enum.TextTruncate.None
	copy2.Size = UDim2.new(0, v6.X * 100, 1, 0)
	copy2.AnchorPoint = Vector2.new(0, 0.5)
	copy2.Position = v:map(function(p)
		return UDim2.new(0, p, 0.5, 0)
	end)

	copy2.ref = ref2

	return createElement("Frame", {
		Size = size,
		Position = position,
		AnchorPoint = anchorPoint,
		ClipsDescendants = v8 and (props.clips == nil or props.clips),
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		ZIndex = zIndex,
		Visible = props.Visible,
		Active = false,
		[React.Event.MouseEnter] = function()
			setState2(true)
		end,
		[React.Event.MouseLeave] = function()
			setState2(false)
		end,
		ref = ref
	}, {
		padding = padding and createElement("UIPadding", {
			PaddingLeft = props.padding or UDim.new(),
			PaddingRight = props.padding or UDim.new()
		}),
		refLabel = createElement("TextLabel", copy),
		marqueeLabel = createElement("TextLabel", copy2)
	})
end))