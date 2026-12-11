local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Components = ReplicatedStorage.Client.Interfaces.Components
local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local CrateDisplayName = require(ReplicatedStorage.Client.Interfaces.CrateDisplayName)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local useConfetti = require(Hooks.useConfetti)
local useSound = require(Hooks.useSound)

local ImageLabel = require(Components.ImageLabel)
local PVPItem = require(script.PVPItem)
local Tooltip = require(Components.Tooltip)

local Event = React.Event
local Spring = ReactFlow.Spring

local useTween = ReactFlow.useTween
local useSpring = ReactFlow.useSpring
local useState = React.useState
local useAnimation = ReactFlow.useAnimation
local useGroupAnimation = ReactFlow.useGroupAnimation
local useMemo = React.useMemo
local useBinding = React.useBinding
local useEffect = React.useEffect
local useRef = React.useRef
local createElement = React.createElement
local memo = React.memo

local _ = { Default = 1197061307, Premium = 1197061307, Completed = 119365628513374 }

local v = { Default = UDim2.fromScale(0.25, 0.25), Completed = UDim2.fromScale(0.4, 0.4) }

local v2 = {
	{
		Amount = 40,
		Direction = Vector2.new(-0.9, 0),
		Lifetime = 1,
		Force = 20,
		Radius = 5
	}
}

local v3 = memo(function(props)
	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = props.Position or UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1.002, 1),
		Visible = props.Visible,
		Active = false,
		ZIndex = 3
	}, {
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.054, 0) }),
		imageLabel = createElement(ImageLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = typeof(props.icon) == "string" and props.icon or `rbxassetid://{props.icon}`,
			ImageTransparency = props.Transparency,
			ImageColor3 = props.color,
			Position = UDim2.fromScale(0.8, 0.2),
			ScaleType = Enum.ScaleType.Fit,
			Size = props.Size,
			disableSpinner = true
		})
	})
end)

return (memo(function(props)
	local v4 = useSound("Obtain")

	local ref = useRef()
	local v5, v6 = useConfetti(v2)

	local state, setState = useState(false)
	local v7, v8 = useGroupAnimation({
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

	local clicked = props.clicked

	local transparency = props.Transparency or useBinding(0)
	local removeBG = props.removeBG == true
	local slice = props.slice == true

	local item = props.item
	local subject = ""

	local v9 = props.color or Color3.fromRGB(42, 255, 97)
	local lockedColor = props.lockedColor or Color3.fromRGB(58, 58, 58)

	local visible = props.iconVisible == nil or props.iconVisible
	local premium = props.premium == true

	local completed = props.completed == true
	local locked = props.locked == true
	local selected = props.selected == true

	local v10 = useRef(completed)

	local v11 = nil
	local icon = 1197061307
	local v12 = v.Default

	if item and completed then
		v9 = Color3.fromRGB(42, 255, 97)

		v12 = v.Completed
		v11 = v9
		icon = 119365628513374
	elseif locked then
		v9 = lockedColor
	end

	if locked then
		icon = 1197061307
		v12 = v.Default
		v11 = Color3.new(1, 1, 1)
	end

	if props.reference then
		props.reference.current = ref.current
	end

	local v13, v14 = useSpring({ start = 0, target = 0, speed = 15, damper = 0.4 })
	local imageColor, v15 = useTween({
		info = TweenInfo.new(0.2, Enum.EasingStyle.Sine),
		start = v9,
		target = v9
	})

	if item then
		local v16 = item.type:sub(1, 1):upper() .. item.type:sub(2)
		local v17 = v16 == "Nametag" and "Tag" or v16

		if item.type == "tower" then
			subject = `{item.tower} {v17}`
		elseif item.type == "skin" then
			subject = `{item.skin} {item.tower} Skin`
		elseif item.type == "crate" then
			subject = (item.amount and item.amount > 1 and `x{item.amount} ` or "") .. CrateDisplayName.withSuffix(item.name)
		elseif item.type == "stat" then
			subject = `{item.amount} {item.stat == "Experience" and "XP" or item.stat}`
		elseif item.type == "flair" then
			subject = `[ {item.name} ]`
		elseif item.type ~= "badge" then
			subject = `{item.name} {v17}`
		end
	end

	local v16 = useMemo(function()
		if item then
			return tbl.merge({}, item, {
				Visible = visible,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.868, 0.868),
				ZIndex = 2,
				playing = state
			})
		end

		return nil
	end, { item, state })

	useEffect(function()
		v14({ force = 1.5 })
	end, { icon })

	useEffect(function()
		v15({ target = v9 })
	end, { v9 })

	useEffect(function()
		local v17 = not (completed == v10.current) and completed
		v10.current = completed

		if v17 and item then
			v6()
			v4()
		end
	end, { completed, item })

	useEffect(function()
		if v5.current and ref.current then
			v5.current.Parent = ref.current
		end
	end, { v5, ref })

	local v17 = {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder or 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = props.Size or UDim2.fromScale(1, 0.404),
		SizeConstraint = props.SizeConstraint,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		Text = "",
		ref = ref,
		ZIndex = props.ZIndex,
		[Event.MouseButton1Down] = function()
			if state and clicked then
				v8("pressing")
			end
		end,
		[Event.MouseButton1Up] = function()
			if clicked then
				if state then
					v8("hovering")
				else
					v8("idle")
				end
			end

			if state and clicked then
				clicked()
			end
		end,
		[Event.MouseEnter] = function()
			if clicked then
				setState(true)
				v8("hovering")
			end
		end,
		[Event.MouseLeave] = function()
			if clicked then
				setState(false)
				v8("idle")
			end
		end
	}
	local aspectRatio

	if props.AspectRatio then
		aspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = props.AspectRatio })
	end

	local v18 = {
		Size = props.innerSize or UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1
	}

	local v19 = {
		scale = createElement("UIScale", { Scale = v7.scale }),
		locked = createElement(v3, {
			Visible = visible and (locked or completed),
			Transparency = transparency,
			Position = v13:map(function(p)
				return UDim2.fromScale(0.5, 0.5 - p)
			end),
			Size = v13:map(function(p)
				local scale = v12.X.Scale
				local scale2 = v12.Y.Scale

				return UDim2.fromScale(scale, scale2 + p)
			end),
			icon = icon,
			color = v11 or Color3.new(1, 1, 1),
			premium = premium
		}),
		bG = not removeBG and createElement(ImageLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = props.bgSize or UDim2.fromScale(1.6, 1.61),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.999,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = "rbxassetid://85205412837336",
			ImageColor3 = imageColor,
			ImageTransparency = transparency,
			ScaleType = slice and Enum.ScaleType.Slice or nil,
			SliceCenter = slice and Rect.new(249, 245, 249, 245) or nil,
			disableSpinner = true
		}),
		tooltip = v16 and createElement(Tooltip, {
			Name = `{v16.tower or v16.stat or v16.name}BattlepassTooltip`,
			Header = "Reward",
			Subject = subject
		}),
		item = 0,
		children = 0
	}
	local v20

	if v16 then
		local merge = tbl.merge

		if locked and not selected then
			transparency = transparency:map(function(p)
				return 1 - 0.4 * (1 - p)
			end)
		end

		v20 = createElement(PVPItem, merge({}, v16, { Transparency = transparency })) or nil
	end

	v19.item = v20

	v19.children = createElement(React.Fragment, {}, props.children)
	return createElement("TextButton", v17, {
		aspectRatio = aspectRatio,
		content = createElement("Frame", v18, v19)
	})
end))