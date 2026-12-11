local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local Sift = require(ReplicatedStorage.Packages.Sift)
local useDebounce = require(ReplicatedStorage.Client.Interfaces.Hooks.useDebounce)
local useLastInputType = require(ReplicatedStorage.Client.Interfaces.Hooks.useLastInputType)
local useMediaQuery = require(ReplicatedStorage.Client.Interfaces.Hooks.useMediaQuery)
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)
local useTween = require(ReplicatedStorage.Client.Interfaces.Hooks.useTween)

local EmoteWheelPagination = require(script.EmoteWheelPagination)
local EmoteWheelSegment = require(script.EmoteWheelSegment)

local EmoteWheelSlots = require(script.EmoteWheelSlots)
local EmoteWheelSlotEmpty = EmoteWheelSlots.EmoteWheelSlotEmpty
local EmoteWheelSlot = EmoteWheelSlots.EmoteWheelSlot

local createElement = React.createElement
local useBinding = React.useBinding
local useState = React.useState
local useRef = React.useRef

local vector2 = Vector2.new(0.5, 0.5)
local udim = UDim2.fromScale(0.5, 0.5)
local udim2 = UDim2.fromScale(1, 1)

local mouse = Players.LocalPlayer:GetMouse()

local function getMousePosition() -- 2 equivalent calls inferred from this helper
	return Vector2.new(mouse.X, mouse.Y)
end

local function offsetPosition(position: UDim2, p: number)
	return UDim2.new(position.X.Scale, position.X.Offset, position.Y.Scale, position.Y.Offset + p)
end

local function EmoteWheel(props)
	local v = UserInputService.TouchEnabled and "TouchTap" or "Activated"

	local v2 = useMediaQuery("large") and 1 or 1.2

	local state, setState = useState(nil)
	local v3 = useRef(nil)
	local ref = useRef(nil)
	local v4 = useLastInputType()

	local size, v5 = useBinding(Vector2.zero)
	local visible = props.Visible or useBinding(true)

	local v6, _, _, v7 = useSpring(0, 0.5, 30, true)
	local v8, v9 = useSpring(0, 1, 30, true)

	local transparency, v10 = useTween(0, TweenInfo.new(0.2, Enum.EasingStyle.Sine), true, true)

	local items = props.items or {}
	local page = props.page or 1
	local maxPages = props.maxPages or 1
	local showEmptySlots = props.showEmptySlots ~= false

	local mapped = v8:map(function(p): boolean
		return p > 0.01
	end)

	local merged = Sift.Dictionary.merge(
		{ AnchorPoint = vector2, BackgroundTransparency = 1, Position = udim, Size = udim2 },
		props.native or {}
	)
	local position = merged.Position
	local v11 = merged[React.Change.AbsoluteSize]
	merged.Position = v6:map(function(p)
		return offsetPosition(position, p)
	end)

	merged.ref = ref
	merged[React.Change.AbsoluteSize] = function(p)
		v5(p.AbsoluteSize)

		if v11 then
			v11(p)
		end
	end

	React.useEffect(function()
		v3.current = state
	end, { state })

	local v12 = useSound("Click", true)
	local onNextPage = React.useCallback(function(flag: boolean)
		v7(-1000)
		v12()
		local v13

		if flag then
			local v14 = page + 1
			v13 = maxPages < v14 and 1 or v14
		else
			v13 = page - 1

			if v13 < 1 then
				v13 = maxPages
			end
		end

		if props.updatePage then
			props.updatePage(v13)
		end
	end, { page, props.updatePage })

	local v13 = React.useCallback(function(p, vector2_2: Vector2)
		local v13 = vector2_2 - (p.AbsolutePosition + p.AbsoluteSize / 2)
		local v14 = math.atan2(v13.Y, v13.X) + 1.5707963267948966

		if v14 < 0 then
			v14 += 6.283185307179586
		end

		local v15 = math.ceil((math.deg(v14) + 30) / 60) - 1
		local v16 = (v15 > 6 or v15 < 1) and 6 or v15

		setState(v16)

		return v16
	end, {})
	local children = {}

	for i = 1, 6 do
		local item = items[i]

		children[`{i}`] = createElement(EmoteWheelSegment, {
			Visible = visible,
			Size = size,
			Rotation = i * 60 - 180,
			selected = i == state,
			transparency = transparency,
			index = i
		}, {
			empty = not item and showEmptySlots and createElement(EmoteWheelSlotEmpty, {
				transparency = transparency
			}),
			item = item and createElement(EmoteWheelSlot, {
				name = item.displayName or item.name,
				icon = item.icon,
				subIcon = item.subIcon,
				animation = item.animation,
				disabled = item.disabled,
				transparency = transparency,
				active = i == state
			})
		})
	end

	useReactBindings(function(p)
		v9(p and 1 or 0)
		v10(p and 1 or 0)
	end, { visible }, {})

	React.useEffect(function()
		if v4 ~= Enum.UserInputType.Gamepad1 then
			return
		end

		ContextActionService:BindActionAtPriority("UpdateEmoteWheelSelection", function(_, _, p)
			if not (visible:getValue() and ref.current) then
				return Enum.ContextActionResult.Pass
			end

			if p.Position.Magnitude < 0.05 then
				setState(nil)
				return Enum.ContextActionResult.Sink
			end

			local current = ref.current
			local v14 = current.AbsolutePosition + current.AbsoluteSize / 2
			local v15 = current.AbsoluteSize.X * 0.25

			local position2 = p.Position

			v13(current, v14 + Vector2.new(position2.X * v15, -position2.Y * v15))
			return Enum.ContextActionResult.Sink
		end, false, Enum.ContextActionPriority.High.Value + 1, Enum.KeyCode.Thumbstick2)

		ContextActionService:BindActionAtPriority("EmoteWheelSelectSegment", function(_, p, _)
			if visible:getValue() and v3.current then
				if p == Enum.UserInputState.Begin and props.useItem then
					props.useItem(v3.current, items[v3.current])
				end

				return Enum.ContextActionResult.Sink
			end

			return Enum.ContextActionResult.Pass
		end, false, Enum.ContextActionPriority.High.Value + 1, Enum.KeyCode.ButtonA)

		return function()
			ContextActionService:UnbindAction("UpdateEmoteWheelSelection")
			ContextActionService:UnbindAction("EmoteWheelSelectSegment")
		end
	end, { ref, v13, v4, props })

	React.useEffect(function()
		if v4 ~= Enum.UserInputType.Gamepad1 then
			return nil
		end

		UserInputService.MouseIconEnabled = false
		return function()
			UserInputService.MouseIconEnabled = true
		end
	end, { v4 })

	return createElement("TextButton", {
		Visible = mapped,
		Active = mapped,
		AnchorPoint = Vector2.zero,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0, 0),
		Size = UDim2.fromScale(1, 1),
		Text = "",
		[React.Event[v]] = function(_)
			if not mapped:getValue() then
				return
			end

			local current = ref.current

			if not current then
				return
			end

			local v14 = current.AbsolutePosition + current.AbsoluteSize / 2
			local v15 = current.AbsoluteSize.Y * 0.5 * 1.1 * (v8:getValue() * v2)
			local mousePosition = getMousePosition() -- inferred equivalent call
			local v16 = v13(current, mousePosition)

			if (getMousePosition() - v14).Magnitude < v15 / 2 then -- inferred equivalent call
				if props.useItem then
					props.useItem(v16, items[v16])
				end
			elseif props.onClose then
				props.onClose()
			end
		end,
		[React.Event.MouseMoved] = function(_, p, p2)
			local current = ref.current

			if not current then
				return
			end

			local v14 = p2 - GuiService.TopbarInset.Height

			v13(current, Vector2.new(p, v14))
		end,
		[React.Event.MouseWheelForward] = useDebounce(0.1, function()
			if not mapped:getValue() then
				return
			end

			onNextPage(false)
		end),
		[React.Event.MouseWheelBackward] = useDebounce(0.1, function()
			if not mapped:getValue() then
				return
			end

			onNextPage(true)
		end),
		[React.Event.TouchSwipe] = function(_, p)
			if not mapped:getValue() then
				return
			end

			if p == Enum.SwipeDirection.Left then
				onNextPage(false)
			elseif p == Enum.SwipeDirection.Right then
				onNextPage(true)
			end
		end
	}, {
		container = createElement("Frame", merged, {
			scale = createElement("UIScale", {
				Scale = v8:map(function(p)
					return p * v2
				end)
			}),
			center = createElement(EmoteWheelPagination, {
				page = page,
				maxPages = maxPages,
				onNextPage = onNextPage,
				transparency = transparency
			}),
			segments = createElement(React.Fragment, {}, children)
		})
	})
end

return React.memo(EmoteWheel)