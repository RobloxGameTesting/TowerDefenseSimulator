local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local Loader = require(ReplicatedStorage.Client.Interfaces.Components.Loader)
local React = require(ReplicatedStorage.Shared.UI.React)

local ShopItemBanner = require(script.Parent.ShopItemBanner)
local ShopIcon = require(script.Parent.ShopIcon)

local useFontScale = require(Hooks.useFontScale)

local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState
local useRef = React.useRef
local memo = React.memo

local v = memo(function(p)
	return createElement("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = "rbxassetid://12072054746",
		Position = UDim2.fromScale(0.502153, 0.526851),
		Size = UDim2.fromScale(0.25, 0.25),
		LayoutOrder = p.layoutOrder
	}, {
		uIAspectRatioConstraint = createElement("UIAspectRatioConstraint")
	})
end)

return (memo(function(props)
	local ref = useRef()
	local ref2 = useRef()

	local loading = props.loading == true
	local state, setState = useState(Vector2.zero)
	local state2, setState2 = useState(Vector2.zero)
	local v2 = useFontScale({ scale = 3.5 })
	local children = {}

	for k, item in props.items do
		children[`item{k}`] = createElement(ShopIcon, {
			size = UDim2.fromOffset(state.Y * 0.7, state.Y * 0.7),
			layoutOrder = k * 2 - 1,
			text = item.text,
			icon = item.icon,
			banner = item.banner,
			iconSize = item.iconSize,
			iconScaleType = item.iconScaleType,
			color = item.color
		})

		children[`divider{k}`] = k < #props.items and createElement(v, {
			layoutOrder = k * 2
		}) or nil
	end

	useEffect(function()
		if ref2.current then
			setState2(ref2.current.AbsoluteContentSize)
		end

		if ref.current then
			setState(ref.current.AbsoluteSize)
		end
	end, { ref, ref2 })

	local v3 = {}
	v3.Active = false
	v3.AnchorPoint = props.anchorPoint
	v3.AutomaticSize = props.automaticSize
	local size

	if loading then
		size = props.size
	else
		size = UDim2.new(UDim.new(0, state2.X + v2), props.size and props.size.Y or UDim.new(1, 0))
	end

	v3.Size = size

	v3.Position = props.position or UDim2.fromScale(0.505157, -0.0155759)
	local backgroundColor

	if loading then
		backgroundColor = Color3.fromRGB(116, 116, 116)
	else
		backgroundColor = props.color or Color3.fromRGB(91, 150, 227)
	end

	v3.BackgroundColor3 = backgroundColor

	v3.ScaleType = Enum.ScaleType.Crop
	v3.Selectable = false
	v3.LayoutOrder = props.layoutOrder
	v3.ref = ref
	v3[React.Event.MouseButton1Click] = props.onClick
	v3[React.Change.AbsoluteSize] = function(p)
		setState(p.AbsoluteSize)
	end
	local v4 = {
		corner = createElement("UICorner", {
			CornerRadius = props.cornerRadius or UDim.new(0.0349345, 0)
		}),
		stroke = createElement("UIStroke", { Color = Color3.new(1, 1, 1) }),
		gradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(48, 48, 48))
			}),
			Rotation = 90
		}),
		aspectRatio = loading and createElement("UIAspectRatioConstraint", {
			AspectRatio = 1,
			AspectType = Enum.AspectType.FitWithinMaxSize,
			DominantAxis = Enum.DominantAxis.Height
		}),
		loading = loading and createElement(Loader, {
			Size = UDim2.fromScale(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			ZIndex = 10,
			Visible = true
		}),
		banner = 0,
		content = 0,
		design = 0
	}
	local banner

	if not loading then
		banner = props.banner
			and createElement(ShopItemBanner, {
				position = UDim2.fromScale(1.008, -0.065),
				size = UDim2.fromScale(0.662225, 0.133895),
				text = props.banner
			})
	end

	v4.banner = banner

	v4.content = createElement("Frame", {
		Size = props.itemContainerSize or UDim2.fromScale(1, 0.75),
		Position = props.itemContainerPosition or UDim2.new(0, v2 / 2, 0.93, 0),
		AnchorPoint = Vector2.new(0, 1),
		BackgroundTransparency = 1,
		Visible = not loading
	}, {
		listLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0.03, 0),
			ref = ref2,
			[React.Change.AbsoluteContentSize] = function(p)
				setState2(p.AbsoluteContentSize)
			end
		})
	}, children)

	v4.design = createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 0
	}, {
		imageLabel = createElement("ImageLabel", {
			BackgroundTransparency = 1,
			Image = "rbxassetid://107406366403543",
			ImageColor3 = Color3.fromRGB(251, 251, 251),
			ImageTransparency = 0.8,
			Position = UDim2.fromScale(-0.146545, -0.211917),
			Size = UDim2.fromScale(0.891293, 0.897628)
		}),
		imageLabel2 = createElement("ImageLabel", {
			BackgroundTransparency = 1,
			Image = "rbxassetid://107406366403543",
			ImageColor3 = Color3.fromRGB(251, 251, 251),
			ImageTransparency = 0.8,
			Position = UDim2.fromScale(0.367445, -0.0889666),
			Size = UDim2.fromScale(0.849714, 1.00026)
		}),
		imageLabel3 = createElement("ImageLabel", {
			BackgroundTransparency = 1,
			Image = "rbxassetid://140505470920175",
			ImageColor3 = Color3.fromRGB(251, 251, 251),
			ImageTransparency = 0.8,
			Position = UDim2.fromScale(0.272391, 0.426869),
			Size = UDim2.fromScale(0.828881, 0.897628)
		})
	})
	return createElement("ImageButton", v3, v4, props.children)
end))