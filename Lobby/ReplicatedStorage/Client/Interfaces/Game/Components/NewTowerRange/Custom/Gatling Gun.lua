local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local useReplicatedState = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatedState)

local useTagReplicatorInstance = require(ReplicatedStorage.Client.Interfaces.Hooks.useTagReplicatorInstance)
local useTween = require(ReplicatedStorage.Client.Interfaces.Hooks.useTween)
local createElement = React.createElement

local CurrentCamera = workspace.CurrentCamera

local function getRotatePart(p)
	local parent = p.Parent

	if not parent then
		return nil
	end

	local rotate = parent:FindFirstChild("Rotate")
	return if rotate and rotate:IsA("BasePart") then rotate else nil
end

return {
	HideDefaultRing = true,
	Render = function(props)
		local ref = React.useRef(nil)
		local color

		if props.IsValid then
			color = Color3.new(1, 1, 1)
		else
			color = Color3.new(1, 0, 0)
		end

		local parent = props.Target.Parent
		local rotate

		if parent then
			rotate = parent:FindFirstChild("Rotate")

			if not (rotate and rotate:IsA("BasePart")) then
				rotate = nil
			end
		else
			rotate = nil
		end

		local parent2 = rotate and rotate.Parent

		local v = useTagReplicatorInstance(parent2, "TowerReplicator", "Tower")

		local v2, v3 = useTween(
			0,
			TweenInfo.new(0.65, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
			true,
			true,
			false
		)

		local angle = props.Stats and props.Stats.Attributes and props.Stats.Attributes.Angle
		local v4 = useReplicatedState(v, "CurrentAngle")
		local v5 = not (v4 and v4 > 0) and (angle or 360) or v4
		v3(v5)

		local mapped = React.joinBindings({ props.Range, v2 }):map(function(list)
			return Vector3.new(list[1] * 2, 0.001, list[1] * 2) * (list[2] / v5)
		end)

		local rangeRef = props.RangeRef

		local c0, v6 = React.useBinding(CFrame.new())

		React.useEffect(function()
			if rotate and rotate.Parent then
				local steppedConnection = RunService.Stepped:Connect(function()
					if not rotate.Parent then
						return
					end

					local _, v7, _ = rotate.CFrame.Rotation:ToEulerAnglesYXZ()
					v6((CFrame.Angles(0, v7, 0)))
				end)

				return function()
					steppedConnection:Disconnect()
				end
			end
		end, { rotate })

		if rotate and rotate.Parent then
			local _, v7, _ = rotate.CFrame.Rotation:ToEulerAnglesYXZ()

			v6(CFrame.Angles(0, v7, 0))

			return createElement("SurfaceGui", {
				AlwaysOnTop = true,
				Brightness = 2,
				ClipsDescendants = true,
				SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
				Face = Enum.NormalId.Top,
				ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
				Adornee = ref
			}, {
				portal = ReactRoblox.createPortal({
					part = createElement("Part", {
						CanCollide = false,
						CanQuery = false,
						CanTouch = false,
						Size = mapped,
						Transparency = 1,
						ref = ref
					}, {
						mesh = createElement("SpecialMesh", {
							MeshType = Enum.MeshType.FileMesh,
							MeshId = "rbxassetid://12597915770",
							Scale = mapped
						}),
						weld = createElement("Weld", {
							Part0 = rangeRef,
							Part1 = ref,
							C0 = c0,
							C1 = CFrame.new(0, 0, 0)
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
							ZIndex = 2
						}, {
							imageLabel = createElement("Frame", {
								BackgroundColor3 = color,
								BackgroundTransparency = 0,
								Position = UDim2.fromScale(0.2, 0),
								Size = UDim2.new(0, 7, 1, -3),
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
							ZIndex = 2
						}, {
							imageLabel = createElement("Frame", {
								BackgroundColor3 = color,
								BackgroundTransparency = 0,
								Position = UDim2.fromScale(0.2, 0),
								Size = UDim2.new(0, 7, 1, 3),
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
								Position = UDim2.fromScale(0.5, 0)
							},
							{
								inner = createElement(
									"Frame",
									{
										BackgroundColor3 = color,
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
											{ Color = color, Thickness = 7, Transparency = 0 },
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
								Position = UDim2.new(0, 0, 0, 0)
							},
							{
								inner = createElement(
									"Frame",
									{
										BackgroundColor3 = color,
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
										BackgroundColor3 = color,
										BackgroundTransparency = 1,
										Size = UDim2.new(2, -12, 1, -12)
									},
									{
										uICorner = createElement("UICorner", {
											CornerRadius = UDim.new(1, 0)
										}),
										uIstroke = createElement(
											"UIStroke",
											{ Color = color, Thickness = 7, Transparency = 0 },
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

		return nil
	end
}