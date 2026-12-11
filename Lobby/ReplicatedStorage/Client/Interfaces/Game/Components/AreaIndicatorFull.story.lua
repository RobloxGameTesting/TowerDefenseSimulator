local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement
local createPortal = ReactRoblox.createPortal
local useRef = React.useRef
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local useTween = require(ReplicatedStorage.Client.Interfaces.Hooks.useTween)
local CurrentCamera = workspace.CurrentCamera

local v = {
	radius = 10,
	tweenInfo = TweenInfo.new(1.75, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
	lifeTime = 1.85,
	color3 = Color3.new(1, 0, 0.4),
	position = Vector3.new(0, 0, 0),
	fadeInTime = 0.5
}

local function render(p)
	local v2, v3 = useTween(0, TweenInfo.new(v.fadeInTime or 0), true, true, false)
	v3(1)

	local v4, v5 = useTween(0, v.tweenInfo, true, true, false)
	v5(1)

	local v6, v7 = useTween(0, TweenInfo.new(0.25), true, true, false)

	local vector3 = Vector3.new(v.radius * 2, 0.001, v.radius * 2)
	local v8 = useRef()

	React.useEffect(function()
		if not v.lifeTime then
			return
		end

		local thread = task.spawn(function()
			task.delay(v.lifeTime, function()
				v7(1)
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
		Adornee = v8
	}, {
		portal = createPortal({
			part = createElement("Part", {
				Anchored = true,
				CanCollide = false,
				CanQuery = false,
				CanTouch = false,
				Size = v2:map(function(p2)
					return vector3 * p2
				end),
				Transparency = 1,
				Position = v.position,
				ref = v8
			}, {
				mesh = createElement("SpecialMesh", {
					MeshType = Enum.MeshType.FileMesh,
					MeshId = "rbxassetid://12597915770",
					Scale = vector3
				})
			})
		}, p.root),
		container = createElement(
			"Frame",
			{ BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Rotation = -90 },
			{
				background = createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = v.color3,
					BackgroundTransparency = v6:map(function(p2)
						return 0.8 + 0.2 * p2
					end),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(1, 1),
					ZIndex = 1
				}, {
					uiCorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
				}),
				fill = createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = v.color3,
					BackgroundTransparency = v6:map(function(p2)
						return 0.5 + 0.5 * p2
					end),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = v4:map(function(p2)
						return UDim2.fromScale(p2, p2)
					end),
					ZIndex = 2
				}, {
					uiCorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
				}),
				stroke = createElement("Frame", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1
				}, {
					uiCorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
					uiStroke = createElement("UIStroke", {
						Color = v.color3:Lerp(Color3.new(0, 0, 0), 0.3),
						Thickness = 12,
						Transparency = v6:map(function(p2)
							return (math.clamp(1 * p2 + 0.25, 0, 1))
						end)
					})
				})
			}
		)
	})
end

return function(_)
	local root2 = Create("Folder", { Name = "AreaIndicators", Parent = CurrentCamera })

	local element = createElement(render, { root = root2 })
	local root = ReactRoblox.createRoot(root2)
	root:render(element)

	return function()
		root:unmount()
		root2:Destroy()
	end
end