local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local createElement = React.createElement
local createPortal = ReactRoblox.createPortal
local useRef = React.useRef
local useTween = require(ReplicatedStorage.Client.Interfaces.Hooks.useTween)
local useMemo = React.useMemo

local CurrentCamera = workspace.CurrentCamera

local function areaIndicator(props)
	local size = useMemo(function()
		return props.progress:map(function(p)
			return UDim2.fromScale(p, p)
		end)
	end)

	return createElement(
		"CanvasGroup",
		{
			BackgroundTransparency = 1,
			GroupTransparency = props.transparency,
			Size = UDim2.fromScale(1, 1),
			Rotation = -90
		},
		{
			background = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = props.color,
				BackgroundTransparency = 0.8,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				ZIndex = 1
			}, {
				uiCorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
				uIStroke = createElement("UIStroke", {
					BorderStrokePosition = Enum.BorderStrokePosition.Inner,
					Color = props.color,
					Thickness = 6
				})
			}),
			fill = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = props.color,
				BackgroundTransparency = 0.5,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = size,
				ZIndex = 2
			}, {
				uiCorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
			})
		}
	)
end

return function(props)
	local progress, v = useTween(0, props.tweenInfo, true, true, true)
	v(1)

	local transparency, v2 = useTween(0, TweenInfo.new(0.25), true, true, true)

	local vector3 = Vector3.new(props.radius * 2, 0.001, props.radius * 2)
	local v3 = useRef()

	React.useEffect(function()
		if not props.lifeTime then
			return
		end

		local thread = task.spawn(function()
			TimescaleUtilities.Delay(props.lifeTime, function()
				v2(1)
			end)
		end)
		return function()
			task.cancel(thread)
		end
	end, {})

	return createElement("SurfaceGui", {
		AlwaysOnTop = true,
		Brightness = 2,
		ClipsDescendants = true,
		SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
		Face = Enum.NormalId.Top,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Adornee = v3
	}, {
		portal = createPortal({
			part = createElement("Part", {
				Anchored = true,
				CanCollide = false,
				CanQuery = false,
				CanTouch = false,
				Size = vector3,
				Transparency = 1,
				Position = props.position,
				ref = v3
			})
		}, CurrentCamera),
		areaIndicator = createElement(areaIndicator, {
			transparency = transparency,
			progress = progress,
			color = props.color3
		})
	})
end