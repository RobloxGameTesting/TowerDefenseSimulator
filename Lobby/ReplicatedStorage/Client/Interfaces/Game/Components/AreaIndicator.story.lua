local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)

local createElement = React.createElement
local createPortal = ReactRoblox.createPortal
local useRef = React.useRef
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local useTween = require(ReplicatedStorage.Client.Interfaces.Hooks.useTween)
local CurrentCamera = workspace.CurrentCamera

local useBinding = React.useBinding

local v = {
	radius = 30,
	initialAngle = 0,
	desiredAngle = 45,
	tweenInfo = TweenInfo.new(1.75, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
	lifeTime = 9999,
	color3 = Color3.new(1, 1, 1),
	cframe = CFrame.new()
}

local function render(_)
	local v2, v3 = useTween(v.initialAngle, v.tweenInfo, true, true, false)
	v3(v.desiredAngle)

	local v4, v5 = useTween(0, TweenInfo.new(0.25), true, true, false)

	local v6, v7 = useTween(0, TweenInfo.new(v.tweenInfo.Time / 2), true, true, false)

	local function fn(): boolean -- 2 equivalent calls inferred from this helper
		return v2:getValue() % 360 ~= 0
	end

	local visible, v8 = useBinding(fn()) -- inferred equivalent call

	local vector3 = Vector3.new(v.radius * 2, 0.001, v.radius * 2)
	local v9 = useRef()

	useReactBindings(function()
		v8(fn()) -- inferred equivalent call
	end, { v2 })

	React.useEffect(function()
		if not v.lifeTime then
			return
		end

		local thread = task.spawn(function()
			task.delay(v.tweenInfo.Time / 2, function()
				if v.desiredAngle ~= 360 then
					return
				end

				v7(1)
			end)
			task.delay(v.lifeTime, function()
				v5(1)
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
		Adornee = v9
	}, {
		portal = createPortal({
			part = createElement("Part", {
				Anchored = true,
				CanCollide = false,
				CanQuery = false,
				CanTouch = false,
				Size = vector3,
				Transparency = 1,
				CFrame = v.cframe,
				ref = v9
			}, {
				mesh = createElement("SpecialMesh", {
					MeshType = Enum.MeshType.FileMesh,
					MeshId = "rbxassetid://12597915770",
					Scale = vector3
				})
			})
		}, CurrentCamera),
		container = createElement(
			"Frame",
			{ BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Rotation = -90 },
			{
				edge1 = createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.5, 0.5),
					Rotation = v2:map(function(p)
						return -p / 2
					end),
					Size = UDim2.fromScale(0.013, 1),
					Visible = visible,
					ZIndex = 2
				}, {
					imageLabel = createElement("Frame", {
						BackgroundColor3 = v.color3,
						BackgroundTransparency = React.joinBindings({ v4, v6 }):map(function(list)
							return list[1] + list[2]
						end),
						Position = UDim2.fromScale(0.2, 0),
						Size = UDim2.new(0, 15, 1, -3),
						BorderSizePixel = 0
					}, {
						uIGradient = createElement("UIGradient", {
							Rotation = -90,
							Transparency = NumberSequence.new({
								NumberSequenceKeypoint.new(0, 0),
								NumberSequenceKeypoint.new(0.5, 0),
								NumberSequenceKeypoint.new(0.501, 1),
								NumberSequenceKeypoint.new(1, 1)
							})
						})
					})
				}),
				edge2 = createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.5, 0.5),
					Rotation = v2:map(function(p)
						return p / 2
					end),
					Size = UDim2.fromScale(0.013, 1),
					Visible = visible,
					ZIndex = 2
				}, {
					imageLabel = createElement("Frame", {
						BackgroundColor3 = v.color3,
						BackgroundTransparency = React.joinBindings({ v4, v6 }):map(function(list)
							return list[1] + list[2]
						end),
						Position = UDim2.fromScale(0.2, 0),
						Size = UDim2.new(0, 15, 1, 3),
						BorderSizePixel = 0
					}, {
						uIGradient = createElement("UIGradient", {
							Rotation = -90,
							Transparency = NumberSequence.new({
								NumberSequenceKeypoint.new(0, 0),
								NumberSequenceKeypoint.new(0.5, 0),
								NumberSequenceKeypoint.new(0.501, 1),
								NumberSequenceKeypoint.new(1, 1)
							})
						})
					})
				}),
				circle1 = createElement(
					"CanvasGroup",
					{
						BackgroundTransparency = 1,
						Size = UDim2.new(0.5, 0, 1, 0),
						Position = UDim2.fromScale(0.5, 0),
						GroupTransparency = v4
					},
					{
						inner = createElement(
							"Frame",
							{
								BackgroundColor3 = v.color3,
								BackgroundTransparency = 0.8,
								Position = UDim2.fromScale(-1, 0),
								Size = UDim2.new(2, -12, 1, -12)
							},
							{
								uICorner = createElement("UICorner", {
									CornerRadius = UDim.new(1, 0)
								}),
								uIGradient4 = createElement("UIGradient", {
									Rotation = v2:map(function(p)
										return -p / 2 + 180
									end),
									Transparency = NumberSequence.new({
										NumberSequenceKeypoint.new(0, 1),
										NumberSequenceKeypoint.new(0.5, 1),
										NumberSequenceKeypoint.new(0.501, 0),
										NumberSequenceKeypoint.new(1, 0)
									})
								})
							}
						),
						outer = createElement(
							"Frame",
							{
								BackgroundColor3 = Color3.fromRGB(255, 0, 102),
								BackgroundTransparency = 1,
								Position = UDim2.new(-1, 0, 0, 0),
								Size = UDim2.new(2, -12, 1, -12)
							},
							{
								uICorner = createElement("UICorner", {
									CornerRadius = UDim.new(1, 0)
								}),
								uIstroke = createElement(
									"UIStroke",
									{ Color = v.color3, Thickness = 14, Transparency = v4 },
									{
										uIGradient5 = createElement("UIGradient", {
											Rotation = v2:map(function(p)
												return -p / 2 + 180
											end),
											Transparency = NumberSequence.new({
												NumberSequenceKeypoint.new(0, 1),
												NumberSequenceKeypoint.new(0.5, 1),
												NumberSequenceKeypoint.new(0.501, 0),
												NumberSequenceKeypoint.new(1, 0)
											})
										})
									}
								)
							}
						)
					}
				),
				circle2 = createElement(
					"CanvasGroup",
					{
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(0.5, 1),
						Position = UDim2.new(0, 0, 0, 0),
						GroupTransparency = v4
					},
					{
						inner = createElement(
							"Frame",
							{
								BackgroundColor3 = v.color3,
								BackgroundTransparency = 0.8,
								Size = UDim2.fromScale(2, 1),
								Position = UDim2.new(0, -5, 0, -5)
							},
							{
								uICorner = createElement("UICorner", {
									CornerRadius = UDim.new(1, 0)
								}),
								uIGradient4 = createElement("UIGradient", {
									Rotation = v2:map(function(p)
										return p / 2
									end),
									Transparency = NumberSequence.new({
										NumberSequenceKeypoint.new(0, 1),
										NumberSequenceKeypoint.new(0.5, 1),
										NumberSequenceKeypoint.new(0.501, 0),
										NumberSequenceKeypoint.new(1, 0)
									})
								})
							}
						),
						outer = createElement(
							"Frame",
							{
								BackgroundColor3 = v.color3,
								BackgroundTransparency = 1,
								Size = UDim2.new(2, -12, 1, -12)
							},
							{
								uICorner = createElement("UICorner", {
									CornerRadius = UDim.new(1, 0)
								}),
								uIstroke = createElement(
									"UIStroke",
									{ Color = v.color3, Thickness = 14, Transparency = v4 },
									{
										uIGradient5 = createElement("UIGradient", {
											Rotation = v2:map(function(p)
												return p / 2
											end),
											Transparency = NumberSequence.new({
												NumberSequenceKeypoint.new(0, 1),
												NumberSequenceKeypoint.new(0.5, 1),
												NumberSequenceKeypoint.new(0.501, 0),
												NumberSequenceKeypoint.new(1, 0)
											})
										})
									}
								)
							}
						)
					}
				)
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