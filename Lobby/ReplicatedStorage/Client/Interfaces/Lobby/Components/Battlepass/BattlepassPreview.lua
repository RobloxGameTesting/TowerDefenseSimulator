local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Components = ReplicatedStorage.Client.Interfaces.Components

local CrateDisplayName = require(ReplicatedStorage.Client.Interfaces.CrateDisplayName)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local ShopNameUtils = require(ReplicatedStorage.Shared.Modules.ShopNameUtils)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local BattlepassItem = require(script.Parent.BattlepassItem)
local ImageLabel = require(Components.ImageLabel)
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

local v2 = memo(function(props)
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
	local ref = useRef()

	local state, setState = useState(false)
	local v3, v4 = useGroupAnimation({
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

	local v5 = props.color or Color3.fromRGB(42, 255, 97)
	local lockedColor = props.lockedColor or Color3.fromRGB(58, 58, 58)

	local visible = props.iconVisible == nil or props.iconVisible
	local premium = props.premium == true

	local completed = props.completed == true
	local locked = props.locked == true
	local selected = props.selected == true

	local v6 = nil
	local icon = 1197061307
	local v7 = v.Default

	if item and completed then
		v5 = Color3.fromRGB(42, 255, 97)

		v7 = v.Completed
		v6 = v5
		icon = 119365628513374
	elseif locked then
		v5 = lockedColor
	end

	if locked then
		icon = 1197061307
		v7 = v.Default
		v6 = Color3.new(1, 1, 1)
	end

	if props.reference then
		props.reference.current = ref.current
	end

	local v8, v9 = useSpring({ start = 0, target = 0, speed = 15, damper = 0.4 })
	local imageColor, v10 = useTween({
		info = TweenInfo.new(0.2, Enum.EasingStyle.Sine),
		start = v5,
		target = v5
	})

	if item then
		local v11 = item.type:sub(1, 1):upper() .. item.type:sub(2)
		local v12 = v11 == "Nametag" and "Tag" or v11

		if item.type == "tower" then
			subject = `{ShopNameUtils.getTowerDisplayName(item.tower)} {v12}`
		elseif item.type == "skin" then
			subject = `{ShopNameUtils.getTowerSkinDisplayName(item.tower, item.skin)} {ShopNameUtils.getTowerDisplayName(item.tower)} Skin`
		elseif item.type == "crate" then
			subject = (item.amount and item.amount > 1 and `x{item.amount} ` or "") .. CrateDisplayName.withSuffix(item.name)
		elseif item.type == "stat" then
			subject = `{item.amount} {item.stat == "Experience" and "XP" or item.stat}`
		elseif item.type == "flair" then
			subject = `[ {item.name} ]`
		elseif item.type ~= "badge" then
			subject = `{item.name} {v12}`
		end
	end

	local v11 = useMemo(function()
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
		v9({ force = 1.5 })
	end, { icon })

	useEffect(function()
		v10({ target = v5 })
	end, { v5 })

	local v12 = {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.9,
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
				v4("pressing")
			end
		end,
		[Event.MouseButton1Up] = function()
			if clicked then
				if state then
					v4("hovering")
				else
					v4("idle")
				end
			end

			if state and clicked then
				clicked()
			end
		end,
		[Event.MouseEnter] = function()
			if clicked then
				setState(true)
				v4("hovering")
			end
		end,
		[Event.MouseLeave] = function()
			if clicked then
				setState(false)
				v4("idle")
			end
		end
	}
	local aspectRatio

	if props.AspectRatio then
		aspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = props.AspectRatio })
	end

	local v13 = {
		Size = props.innerSize or UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1
	}

	local v14 = {
		scale = createElement("UIScale", { Scale = v3.scale }),
		locked = createElement(v2, {
			Visible = visible and (locked or completed),
			Transparency = transparency,
			Position = v8:map(function(p)
				return UDim2.fromScale(0.5, 0.5 - p)
			end),
			Size = v8:map(function(p)
				local scale = v7.X.Scale
				local scale2 = v7.Y.Scale

				return UDim2.fromScale(scale, scale2 + p)
			end),
			icon = icon,
			color = v6 or Color3.new(1, 1, 1),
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
		tooltip = v11 and createElement(Tooltip, {
			Name = `{v11.tower or v11.stat or v11.name}BattlepassTooltip`,
			Header = "Reward",
			Subject = subject
		}),
		item = 0,
		children = 0
	}
	local v15

	if v11 then
		local merge = tbl.merge

		if locked and not selected then
			transparency = transparency:map(function(p)
				return 1 - 0.4 * (1 - p)
			end)
		end

		v15 = createElement(BattlepassItem, merge({}, v11, { Transparency = transparency })) or nil
	end

	v14.item = v15

	v14.children = createElement(React.Fragment, {}, props.children)
	return createElement("TextButton", v12, {
		aspectRatio = aspectRatio,
		content = createElement("Frame", v13, v14)
	})
end))