local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local useTween = require(ReplicatedStorage.Client.Interfaces.Hooks.useTween)

local memo = React.memo
local useMemo = React.useMemo
local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect
local useRef = React.useRef
local createPortal = ReactRoblox.createPortal

local CurrentCamera = workspace.CurrentCamera

local function gradient(p)
	local right = p.right

	return createElement("UIGradient", {
		Rotation = p.rotation,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, right and 0 or 1),
			NumberSequenceKeypoint.new(0.5, right and 0 or 1),
			NumberSequenceKeypoint.new(0.501, right and 1 or 0),
			NumberSequenceKeypoint.new(1, right and 1 or 0)
		})
	})
end

local function areaIndicator(props)
	local rotation = useMemo(function()
		return props.angle:map(function(p)
			return p / 2
		end)
	end, { props.angle })

	local rotation2 = useMemo(function()
		return props.angle:map(function(p)
			return -p / 2
		end)
	end, { props.angle })

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		Rotation = props.rotation
	}, {
		right = createElement("CanvasGroup", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			GroupTransparency = props.transparency,
			ClipsDescendants = true,
			Position = UDim2.fromScale(0.75, 0.5),
			Size = UDim2.fromScale(0.5, 1)
		}, {
			fill = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = props.color,
				BackgroundTransparency = 0.8,
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.fromScale(2, 1)
			}, {
				uICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
				uIStroke = createElement(
					"UIStroke",
					{
						BorderStrokePosition = Enum.BorderStrokePosition.Inner,
						Color = props.color,
						Thickness = 6,
						Transparency = props.transparency
					},
					{
						gradient = createElement(gradient, { right = true, rotation = rotation })
					}
				),
				gradient = createElement(gradient, { right = true, rotation = rotation })
			}),
			edge = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0, 0.5),
				Rotation = rotation,
				Size = UDim2.new(0, 6, 1, 0)
			}, {
				frame = createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = props.color,
					BorderSizePixel = 0,
					Position = UDim2.fromScale(0, 0.5),
					Size = UDim2.fromScale(1, 1)
				}, {
					gradient = createElement(gradient, { right = true, rotation = 90 })
				})
			})
		}),
		left = createElement("CanvasGroup", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			GroupTransparency = props.transparency,
			ClipsDescendants = true,
			Position = UDim2.fromScale(0.25, 0.5),
			Size = UDim2.fromScale(0.5, 1)
		}, {
			fill = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = props.color,
				BackgroundTransparency = 0.8,
				Position = UDim2.fromScale(1, 0.5),
				Size = UDim2.fromScale(2, 1)
			}, {
				uICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
				uIStroke = createElement(
					"UIStroke",
					{
						BorderStrokePosition = Enum.BorderStrokePosition.Inner,
						Color = props.color,
						Thickness = 6,
						Transparency = props.transparency
					},
					{
						gradient = createElement(gradient, { right = false, rotation = rotation2 })
					}
				),
				gradient = createElement(gradient, { right = false, rotation = rotation2 })
			}),
			edge = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(1, 0.5),
				Rotation = rotation2,
				Size = UDim2.new(0, 6, 1, 0)
			}, {
				frame = createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = props.color,
					BorderSizePixel = 0,
					Position = UDim2.fromScale(1, 0.5),
					Size = UDim2.fromScale(1, 1)
				}, {
					gradient = createElement(gradient, { right = true, rotation = 90 })
				})
			})
		})
	})
end

return memo(function(props)
	local angle, v = useTween(props.initialAngle, props.tweenInfo, true, true, true)
	v(props.desiredAngle)

	local transparency, v2 = useTween(0, TweenInfo.new(0.25), true, true, true)
	local anchored, v3 = useBinding(props.basePart == nil)

	local vector3 = Vector3.new(props.radius * 2, 0.001, props.radius * 2)
	local v4 = useRef()
	local part = useRef()

	local _ = (not props.basePart and props.cframe or CFrame.new()) * CFrame.Angles(0, 1.5707963267948966, 0)

	useEffect(function()
		if not props.lifeTime then
			return
		end

		part.current = props.basePart

		local thread = task.spawn(function()
			TimescaleUtilities.Delay(props.lifeTime, function()
				v2(1)
			end)
		end)
		local destroyingConnection

		if props.basePart then
			destroyingConnection = props.basePart.Destroying:Connect(function()
				v3(true)
			end)
		else
			destroyingConnection = nil
		end

		return function()
			task.cancel(thread)

			if destroyingConnection then
				destroyingConnection:Disconnect()
			end
		end
	end, {})

	return createElement("SurfaceGui", {
		AlwaysOnTop = true,
		Brightness = 2,
		ClipsDescendants = true,
		SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
		Face = Enum.NormalId.Top,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Adornee = v4
	}, {
		portal = createPortal({
			part = createElement("Part", {
				Anchored = anchored,
				CanCollide = false,
				CanQuery = false,
				CanTouch = false,
				Size = vector3,
				Transparency = 1,
				CFrame = not props.basePart and props.cframe or CFrame.new(),
				ref = v4
			}, {
				motor6D = props.basePart and createElement("Motor6D", {
					Part0 = v4,
					Part1 = part,
					C0 = props.cframe
				})
			})
		}, CurrentCamera),
		indicator = createElement(areaIndicator, {
			angle = angle,
			transparency = transparency,
			color = props.color3,
			rotation = 90
		})
	})
end)