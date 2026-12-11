local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Container = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewUpgrade.Alignments.BaseComponents.Container)

local React = require(ReplicatedStorage.Shared.UI.React)
local useEvent = require(ReplicatedStorage.Client.Interfaces.Hooks.useEvent)

local MouseCursorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.MouseCursorStore)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local useMouse = require(ReplicatedStorage.Client.Interfaces.Hooks.useMouse)
require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local createElement = React.createElement

local useState = React.useState
local useBinding = React.useBinding
local useEffect = React.useEffect

local Event = React.Event

local function withDraggerLogic(callback)
	return function(p)
		if p.visible then
			return createElement(callback, p, p.children)
		end

		return nil
	end
end

local function fn(props)
	local position, v = useBinding(props.Position)
	local v2, v3 = useBinding(1)

	local v4 = React.useCallback(function(value)
		v3((math.clamp(value, 0.2, 1.2)))
	end, {})

	local scale, v5 = useSpring(props.visible and 1 or 0, 1, 30, true)

	local v6, v7 = useBinding(false)
	local v8, v9 = useBinding(false)

	local mapped = React.joinBindings({ v2 }):map(function(list)
		return (math.clamp(list[1], 0.5, 1.2))
	end)

	local _, _, v10, v11 = useMouse()

	useEffect(function()
		v(props.Position)
	end, { props.Position })

	useEffect(function()
		v5(props.visible and 1 or 0)
	end, { props.visible })

	local v12 = React.useCallback(function()
		if v6:getValue() then
			v7(false)
			MouseCursorStore.remove("Dragging")
		end

		if v8:getValue() then
			v9(false)
			MouseCursorStore.remove("Resizing")
		end
	end, {})

	useEffect(function()
		return function()
			MouseCursorStore.remove("Dragging")
			MouseCursorStore.remove("Resizing")
			MouseCursorStore.remove("DragMouseEnter")
			MouseCursorStore.remove("ResizeMouseEnter")
		end
	end, {})

	useEvent(UserInputService.InputEnded, function(p)
		if p.UserInputType == Enum.UserInputType.MouseButton1 then
			v12()
		end
	end)

	useEvent(UserInputService.InputChanged, function(p, _: boolean)
		if p.UserInputType == Enum.UserInputType.MouseMovement then
			if v6:getValue() then
				v(position:getValue() + UDim2.fromOffset(v10:getValue(), v11:getValue()))
			end

			if v8:getValue() then
				local vector2 = Vector2.new(v10:getValue(), v11:getValue())
				v4(v2:getValue() + vector2.Magnitude * 0.0045 * math.sign(vector2.X))
			end
		end
	end, {})

	local v13 = React.useMemo(function()
		local children = {
			uiScale = createElement("UIScale", { Scale = mapped }),
			ratio = createElement("UIAspectRatioConstraint", {
				AspectRatio = props.AspectRatio or 1.5
			}),
			draggableTopBar = createElement(Container, {
				Size = UDim2.new(1, 0, 0, 60),
				Position = UDim2.fromScale(0.5, 0),
				AnchorPoint = Vector2.new(0.5, 1),
				ZIndex = 10,
				[Event.InputBegan] = function(_, p)
					if p.UserInputType == Enum.UserInputType.MouseButton1 then
						v7(true)
						MouseCursorStore.push("Dragging", "Move")
					end
				end,
				[Event.MouseEnter] = function()
					MouseCursorStore.push("DragMouseEnter", "Move")
				end,
				[Event.MouseLeave] = function()
					MouseCursorStore.remove("DragMouseEnter")
				end
			}, {
				scale = createElement("UIScale", { Scale = scale }),
				dropShadow = createElement("ImageLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.new(1, 12, 1, 12),
					BackgroundTransparency = 1,
					ZIndex = -1,
					Image = "rbxassetid://9239716855",
					ImageTransparency = 0.2,
					Rotation = 180,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(14, 14, 64, 24)
				}, {
					gradient = createElement("UIGradient", {
						Rotation = -90,
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0),
							NumberSequenceKeypoint.new(0.77, 0),
							NumberSequenceKeypoint.new(1, 1)
						})
					})
				}),
				background = createElement("ImageLabel", {
					Size = UDim2.fromScale(1, 1),
					Position = UDim2.fromScale(0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0),
					ZIndex = 0,
					BackgroundTransparency = 1,
					Image = "rbxassetid://76824295248156",
					ImageColor3 = Color3.fromRGB(35, 73, 90),
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(50, 50, 50, 50)
				}, {
					gradient = createElement("UIGradient", {
						Rotation = 90,
						Transparency = NumberSequence.new(0),
						Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(171, 171, 171))
					})
				}),
				title = props.title and createElement("TextLabel", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					FontFace = Font.new(
						"rbxasset://fonts/families/Montserrat.json",
						Enum.FontWeight.Bold,
						Enum.FontStyle.Normal
					),
					TextXAlignment = Enum.TextXAlignment.Center,
					TextYAlignment = Enum.TextYAlignment.Center,
					Text = props.title,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 24
				}, {
					stroke = createElement("UIStroke", {
						Thickness = 3,
						Transparency = 0,
						Color = Color3.new(0, 0, 0)
					})
				})
			}),
			resizableCorner = 0
		}
		local resizableCorner

		if props.allowResizing then
			resizableCorner = createElement("ImageLabel", {
				Size = UDim2.fromOffset(70, 70),
				Position = props.ResizePosition or UDim2.fromScale(1, 1),
				AnchorPoint = Vector2.new(1, 1),
				BackgroundTransparency = 1,
				ZIndex = 10,
				Image = "rbxassetid://83210709118610",
				ImageTransparency = scale:map(function(p)
					return 1 - p
				end),
				[Event.InputBegan] = function(_, p)
					if p.UserInputType == Enum.UserInputType.MouseButton1 then
						v9(true)
						MouseCursorStore.push("Resizing", "Resize")
					end
				end,
				[Event.MouseEnter] = function()
					MouseCursorStore.push("ResizeMouseEnter", "Resize")
				end,
				[Event.MouseLeave] = function()
					MouseCursorStore.remove("ResizeMouseEnter")
				end
			}, {
				scale = createElement("UIScale", { Scale = scale })
			})
		end

		children.resizableCorner = resizableCorner

		for k, child in props.children do
			children[k] = child
		end

		return children
	end, { props.children })

	return createElement("Frame", {
		Position = position,
		Size = props.Size,
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1
	}, v13)
end

return function(p)
	if p.visible then
		return createElement(fn, p, p.children)
	end

	return nil
end