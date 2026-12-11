local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local BattlepassPreview = require(script.Parent.BattlepassPreview)
local BattlepassValueDisplay = require(script.Parent.BattlepassValueDisplay)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local useConfetti = require(Hooks.useConfetti)
local useSound = require(Hooks.useSound)

local createElement = React.createElement
local useEffect = React.useEffect
local useTween = ReactFlow.useTween
local useRef = React.useRef
local memo = React.memo

local color = Color3.fromRGB(58, 58, 58)
local v = {
	{
		Amount = 40,
		Direction = Vector2.new(-0.9, 0),
		Lifetime = 1,
		Force = 20,
		Radius = 5
	}
}

local v2 = memo(function(p): nil
	local rootRef = p.rootRef
	local v2 = useSound("Obtain")
	local v3, v4 = useConfetti(v)

	useEffect(function()
		if v3.current and rootRef.current then
			v3.current.Parent = rootRef.current
		end
	end, { v3, rootRef })

	useEffect(function()
		v4()
		v2()
	end, {})

	return nil
end)

return (memo(function(props)
	local v3 = useRef()
	local v4, v5 = useTween({
		info = TweenInfo.new(0.1, Enum.EasingStyle.Sine),
		start = 0,
		target = 1
	})

	local scrollRef = props.scrollRef

	local level = props.level or 1
	local layoutOrder = props.LayoutOrder or 1
	local maxLevel = props.maxLevel or 1

	local color2 = Color3.fromRGB(254, 163, 3)
	local color3 = Color3.fromRGB(255, 255, 255)

	local locked = props.locked
	local completed = props.completed
	local selected = props.selected
	local visible = props.Visible ~= false

	local regular = props.regular
	local premium = props.premium
	local premiumLocked = props.premiumLocked

	local v6 = useRef(completed)
	local v7 = useRef(selected)

	if completed then
		color2 = Color3.fromRGB(42, 255, 97)
		color3 = Color3.fromRGB(11, 33, 0)
	elseif locked then
		color2 = Color3.fromRGB(58, 58, 58)
		color3 = Color3.fromRGB(161, 161, 161)
	end

	useEffect(function()
		v5({
			start = visible and 1 or 0,
			target = visible and 0 or 1,
			info = TweenInfo.new(0.1 + 0.05 * layoutOrder, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
		})
	end, { visible })

	useEffect(function()
		local v8 = completed ~= v6.current
		local v9 = selected ~= v7.current

		v6.current = completed
		v7.current = selected

		if not (v8 or v9) then
			return
		end

		if not (scrollRef and v3 and scrollRef.current and v3.current) then
			return
		end

		local current = scrollRef.current

		local x = current.AbsoluteCanvasSize.X
		local x2 = current.CanvasPosition.X
		local x3 = current.AbsoluteSize.X

		local v10 = x / math.max(maxLevel, 1)
		local v11 = (layoutOrder - 1) * v10

		local v12 = x2 + x3

		local v13 = v11 + v10

		if v11 < x2 or v12 < v13 then
			TweenService:Create(current, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {
				CanvasPosition = Vector2.new(v11, 0)
			}):Play()
		end
	end, { selected, completed })

	local v8 = {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0, 0.585),
		Size = UDim2.fromScale(0.169, 0.916),
		LayoutOrder = props.LayoutOrder or 1,
		ref = v3
	}
	local confetti

	if props.regularJustClaimed or props.premiumJustClaimed then
		confetti = createElement(v2, { rootRef = v3 }) or nil
	end

	local children = {
		confetti = confetti,
		aspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 0.42 }),
		regular = 0,
		premium = 0,
		level = 0
	}

	local v9 = {
		Position = v4:map(function(p)
			return UDim2.fromScale(0, p)
		end),
		Transparency = props.Transparency,
		selected = props.selected,
		iconVisible = regular ~= nil,
		locked = 0,
		completed = 0,
		color = 0,
		clicked = 0,
		item = 0
	}
	local locked2

	if regular then
		locked2 = regular.locked or locked
	else
		locked2 = locked
	end

	v9.locked = locked2
	local completed2

	if regular then
		completed2 = regular.completed or completed
	else
		completed2 = completed
	end

	v9.completed = completed2
	v9.color = regular and Color3.fromRGB(61, 194, 255) or color
	v9.clicked = regular and regular.clicked
	v9.item = regular and regular.data
	children.regular = createElement(BattlepassPreview, v9)

	local v10 = {
		Position = v4:map(function(p)
			return UDim2.fromScale(0, 0.432 + p)
		end),
		Transparency = props.Transparency,
		selected = props.selected,
		iconVisible = premium ~= nil,
		locked = premium and premium.locked or premiumLocked or locked,
		completed = 0,
		color = 0,
		clicked = 0,
		item = 0,
		premium = true
	}
	local completed3

	if premium then
		completed3 = premium.completed or completed
	else
		completed3 = completed
	end

	v10.completed = completed3
	v10.color = premium and Color3.fromRGB(255, 183, 42) or color
	v10.clicked = premium and premium.clicked
	v10.item = premium and premium.data
	children.premium = createElement(BattlepassPreview, v10)

	children.level = createElement(BattlepassValueDisplay, {
		level = level,
		color = color2,
		textColor = color3,
		Transparency = props.Transparency
	})
	return createElement("Frame", v8, children)
end))