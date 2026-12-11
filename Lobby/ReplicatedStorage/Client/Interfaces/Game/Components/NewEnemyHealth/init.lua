local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local EnemyHealthBar = require(script.EnemyHealthBar)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local createElement = React.createElement
local memo = React.memo
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState
local useTween = ReactFlow.useTween
local useSpring = ReactFlow.useSpring

local color = Color3.fromRGB(196, 92, 255)

local function buildGlitchName(random, current: string, enemyName: string, p: number)
	local v = math.floor((utf8.len(enemyName) or #enemyName) * p + 0.5)
	local count = 0
	local v2 = {}

	for _, v3 in utf8.codes(current) do
		count += 1
		v2[count] = utf8.char(v3)
	end

	local count2 = 0
	local v3 = {}

	for _, v4 in utf8.codes(enemyName) do
		count2 += 1

		if count2 <= v then
			table.insert(v3, utf8.char(v4))
		elseif v2[count2] and random:NextNumber() < 0.5 then
			table.insert(v3, v2[count2])
		else
			local integer = random:NextInteger(1, 20)
			table.insert(v3, (string.sub("!@#$%^&*<>/\\|_-+=~01", integer, integer)))
		end
	end

	return table.concat(v3)
end

local function formatHealth(p: number) -- 2 equivalent calls inferred from this helper
	return Comma((math.round(p)))
end

local function getCenterRevealTransparency(value: number, revealAnchorPoint: number?)
	local v = math.clamp(value, 0, 1)
	local v2 = math.clamp(revealAnchorPoint or 0.5, 0, 1)

	if v <= 0 then
		return NumberSequence.new(1)
	end

	if v >= 1 then
		return NumberSequence.new(0)
	end

	local v3 = v2 - v * v2
	local v4 = v2 + v * (1 - v2)
	local v5 = math.max(v3 - 0, 0)
	local v6 = math.min(v4 + 0, 1)

	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(v5, 1),
		NumberSequenceKeypoint.new(v3, 0),
		NumberSequenceKeypoint.new(v4, 0),
		NumberSequenceKeypoint.new(v6, 1),
		NumberSequenceKeypoint.new(1, 1)
	})
end

local v = { rage = Color3.fromRGB(255, 0, 85) }

local function EnemyHealth(props)
	local v2, v3 = useTween({
		start = 0,
		target = 0,
		info = TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	})

	local rotation, v4 = useSpring({ start = 0, target = 0, damper = 0.6, speed = 10 })

	local scale, v5 = useTween({
		start = 3,
		target = 3,
		info = TweenInfo.new(0.95, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
	})

	local v6, v7 = useSpring({ start = 0, target = 0, damper = 0.7, speed = 12 })

	local v8, v9 = useSpring({ start = 0, target = 0, damper = 0.4, speed = 6 })

	local v10, v11 = useTween({
		start = 1,
		target = 1,
		info = TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	})

	local v12 = useTransparencyModifier(v10)

	local v13, v14 = useTween({
		start = 0,
		target = 0,
		info = TweenInfo.new(3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	})

	local v15, v16 = useTween({
		start = 1,
		target = 1,
		info = TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	})

	local v17, v18 = useTween({
		start = 0,
		target = 0,
		info = TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	})

	local v19 = useTransparencyModifier(v15)

	local state, setState = useState(nil)
	local v20 = useRef(props.enemyName)

	useEffect(function()
		if not props.nameGlitchKey or props.nameGlitchKey == 0 then
			v20.current = props.enemyName
			return
		end

		local current = v20.current or props.enemyName or "???"
		local enemyName = props.enemyName or "???"
		v20.current = enemyName

		local random = Random.new()
		local lastTime = os.clock()

		local thread = task.spawn(function()
			while true do
				local v21 = math.clamp((os.clock() - lastTime) / 1, 0, 1)

				local v22 = {
					text = buildGlitchName(random, current, enemyName, v21),
					color = 0
				}
				local color2

				if random:NextNumber() < 0.6 then
					color2 = color
				else
					color2 = Color3.new(1, 1, 1)
				end

				v22.color = color2
				setState(v22)

				if v21 >= 1 then
					break
				end

				task.wait(0.045)
			end

			setState(nil)
		end)

		return function()
			if coroutine.status(thread) ~= "dead" then
				task.cancel(thread)
			end
		end
	end, { props.nameGlitchKey })

	useEffect(function()
		local v21 = Maid.new()

		v4({ start = -180, target = 0 })

		v5({ start = 3.75, target = 2.2 })

		v11({ target = 0 })

		v18({ start = 1, target = 0 })

		v21:Mark(task.delay(0.1, function()
			task.delay(0.5, function()
				v14({ start = -0.5, target = 0 })

				v16({ target = 0 })

				v7({ target = -50 })
			end)
			task.delay(0.6, function()
				v9({ force = 30 })

				v4({ damper = 0.3, force = 420, speed = 8 })

				v3({ target = 1 })
			end)

			v5({ target = 1.2 })
		end))

		return function()
			v21:Sweep()
		end
	end, {})

	local mapped = v2:map(function(p)
		return getCenterRevealTransparency(p, props.revealAnchorPoint)
	end)

	local groupTransparency, v21 = useTween({
		start = 0,
		target = 0,
		info = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	})

	local v22, v23 = useTween({
		start = 0,
		target = 0,
		info = TweenInfo.new(0.65, Enum.EasingStyle.Exponential, Enum.EasingDirection.In)
	})

	local v24 = React.useMemo(function()
		local children = {}

		for k, v24 in props.markers or {} do
			children[k] = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.new(),
				BackgroundTransparency = v19(0.1),
				BorderColor3 = Color3.new(),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(v24.value, 0.5),
				Size = UDim2.fromScale(0.00520833, 2)
			}, {
				uIGradient = React.createElement("UIGradient", {
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.391504, 0.0875),
						NumberSequenceKeypoint.new(0.717566, 0),
						NumberSequenceKeypoint.new(1, 0)
					})
				}),
				frame = React.createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = v[k] or v24.color or Color3.fromRGB(255, 255, 255),
					BorderColor3 = Color3.new(),
					BorderSizePixel = 0,
					Position = UDim2.fromScale(0.5, 1),
					Rotation = 45,
					Size = UDim2.fromScale(2, 2),
					BackgroundTransparency = v19(0)
				}, {
					iStroke = React.createElement("UIStroke", {
						StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
						Thickness = 0.5,
						Transparency = v19(0.4)
					}),
					uIAspectRatioConstraint = React.createElement("UIAspectRatioConstraint")
				}),
				frame2 = React.createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.new(1, 1, 1),
					BackgroundTransparency = v19(0.5),
					BorderColor3 = Color3.new(),
					BorderSizePixel = 0,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(8, 0.5)
				}, {
					uIGradient = React.createElement("UIGradient", {
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.49786, 0.64375),
							NumberSequenceKeypoint.new(1, 1)
						})
					})
				})
			})
		end

		return children
	end, { props.markers })

	useEffect(function()
		if props.remove then
			task.delay(0.3, function()
				v21({ target = 1 })
			end)
			v23({ target = 1 })

			task.delay(1, function()
				if props.destroy then
					props.destroy()
				end
			end)
		end

		return function() end
	end, { props.remove })
	return createElement(
		"Frame",
		{
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.293915, 0.0555556)
		},
		{
			MainContainer = createElement("CanvasGroup", {
				Size = UDim2.fromScale(1.2, 4),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = v22:map(function(p)
					return UDim2.fromScale(0.5, 0.5 + p)
				end),
				BackgroundTransparency = 1,
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				GroupTransparency = groupTransparency
			}, {
				container = createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Position = v17:map(function(p)
						return UDim2.fromScale(0.5, 0.2 + p)
					end),
					Size = UDim2.fromScale(0.55, 0.22)
				}, {
					hPBar = createElement("Frame", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = Color3.new(),
						BackgroundTransparency = 1,
						Position = v8:map(function(p)
							return UDim2.fromScale(0.5 + p / 100, 0.8125)
						end),
						Size = UDim2.fromScale(1, 0.375)
					}, {
						markers = createElement(
							"Frame",
							{
								BackgroundTransparency = 1,
								Size = UDim2.fromScale(1, 1),
								ZIndex = 999
							},
							{
								Markers = createElement(React.Fragment, nil, v24)
							}
						),
						Canvas = createElement("CanvasGroup", {
							Size = UDim2.fromScale(1, 1),
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.fromScale(0.5, 0.5),
							BackgroundTransparency = 0.2,
							BackgroundColor3 = Color3.fromRGB(0, 0, 0)
						}, {
							Health = createElement(EnemyHealthBar, {
								health = props.health,
								maxHealth = props.maxHealth,
								delayBarColor1 = ColorSequence.new({
									ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 221)),
									ColorSequenceKeypoint.new(1, Color3.new(1, 0, 0.866667))
								})
							}),
							Shield = props.shieldHealth and createElement(EnemyHealthBar, {
								health = props.shieldHealth or 0,
								maxHealth = props.maxHealth,
								color = ColorSequence.new({
									ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 225, 0)),
									ColorSequenceKeypoint.new(0.429066, Color3.fromRGB(255, 200, 0)),
									ColorSequenceKeypoint.new(0.467128, Color3.fromRGB(255, 243, 78)),
									ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
									ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1))
								}),
								delayBarColor1 = ColorSequence.new({
									ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 187, 0)),
									ColorSequenceKeypoint.new(1, Color3.new(1, 0.6, 0))
								}),
								reversed = true
							}),
							uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.3, 0) }),
							uIStroke = createElement(
								"UIStroke",
								{
									Color = Color3.new(1, 1, 1),
									StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
									Thickness = 0.025
								},
								{
									uIGradient = createElement("UIGradient", {
										Transparency = mapped
									})
								}
							),
							uIGradient = createElement("UIGradient", { Transparency = mapped })
						}),
						amount = createElement("TextLabel", {
							AnchorPoint = Vector2.new(0.5, 0.5),
							BackgroundTransparency = 1,
							FontFace = Font.new(
								"rbxassetid://11702779517",
								Enum.FontWeight.ExtraBold,
								Enum.FontStyle.Normal
							),
							Position = UDim2.fromScale(0.5, 0.5),
							Size = UDim2.new(1, -32, 0.85, 0),
							Text = `{formatHealth(props.health + (props.shieldHealth or 0))}/ {formatHealth(props.maxHealth)}`,
							TextColor3 = Color3.new(1, 1, 1),
							TextScaled = true,
							TextXAlignment = Enum.TextXAlignment.Right,
							ZIndex = 1000
						}, {
							uIStroke = createElement("UIStroke", {
								StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
								Thickness = 0.15,
								Transparency = 0.12
							})
						}),
						dropShadow = createElement("ImageLabel", {
							AnchorPoint = Vector2.new(0.5, 0.5),
							BackgroundTransparency = 1,
							Image = "http://www.roblox.com/asset/?id=9239716855",
							ImageTransparency = 0.4,
							Position = UDim2.fromScale(0.5, 0.5),
							ScaleType = Enum.ScaleType.Slice,
							Size = UDim2.fromScale(1.03, 1.67),
							SliceCenter = Rect.new(14, 14, 64, 24),
							ZIndex = -1
						}, {
							uIGradient = createElement("UIGradient", { Transparency = mapped })
						}),
						iconHolder = createElement("Frame", {
							AnchorPoint = Vector2.new(0.5, 0.5),
							BackgroundTransparency = 1,
							Position = React.joinBindings({ v6, v8 }):map(function(list)
								local v25, v26 = unpack(list)

								return UDim2.fromScale(0.5 + v25 / 100 - v26 / 50, 0.5)
							end),
							Size = UDim2.fromScale(0.0416667, 1.33333),
							ZIndex = 12,
							Rotation = rotation
						}, {
							uIScale = createElement("UIScale", { Scale = scale }),
							icon = createElement("ImageLabel", {
								AnchorPoint = Vector2.new(0.5, 0.5),
								BackgroundTransparency = 1,
								Image = "rbxassetid://101759304675153",
								Position = UDim2.fromScale(0.5, 0.5),
								ScaleType = Enum.ScaleType.Fit,
								Size = UDim2.fromScale(0.875, 0.875),
								ZIndex = 5,
								ImageTransparency = v12(0)
							}),
							second = createElement("ImageLabel", {
								AnchorPoint = Vector2.new(0.5, 0.5),
								BackgroundTransparency = 1,
								Image = "rbxassetid://73249921010150",
								Position = UDim2.fromScale(0.5, 0.5),
								ScaleType = Enum.ScaleType.Fit,
								Size = UDim2.fromOffset(28, 28),
								Visible = false,
								ZIndex = 5,
								ImageTransparency = v12(0)
							}),
							other = createElement("ImageLabel", {
								AnchorPoint = Vector2.new(0.5, 0.5),
								BackgroundTransparency = 1,
								Image = "rbxassetid://118315539005216",
								Position = UDim2.fromScale(0.5, 0.5),
								ScaleType = Enum.ScaleType.Fit,
								Size = UDim2.fromOffset(28, 28),
								Visible = false,
								ZIndex = 5,
								ImageTransparency = v12(0)
							}),
							shape = createElement("Frame", {
								AnchorPoint = Vector2.new(0.5, 0.5),
								BackgroundColor3 = Color3.fromRGB(71, 71, 71),
								Position = UDim2.fromScale(0.5, 0.5),
								Rotation = 45,
								Size = UDim2.fromScale(1, 1),
								ZIndex = 4,
								BackgroundTransparency = v12(0)
							}, {
								iStroke1 = createElement("UIStroke", {
									Color = Color3.new(1, 1, 1),
									Transparency = v12(0)
								})
							}),
							uIAspectRatioConstraint = createElement("UIAspectRatioConstraint")
						})
					}),
					dropshadow = createElement("ImageLabel", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						Image = "rbxassetid://81763585875720",
						ImageColor3 = Color3.new(),
						Position = UDim2.fromScale(0.5, 0.56),
						Size = UDim2.fromScale(0.75, 2.25),
						ZIndex = -1,
						ImageTransparency = v19(0.5)
					}, {
						iGradient = createElement("UIGradient", {
							Transparency = NumberSequence.new({
								NumberSequenceKeypoint.new(0, 1),
								NumberSequenceKeypoint.new(0.12744, 0.8125),
								NumberSequenceKeypoint.new(0.233065, 0),
								NumberSequenceKeypoint.new(0.63031, 0.23125),
								NumberSequenceKeypoint.new(1, 1)
							})
						})
					}),
					enemyName = createElement("TextLabel", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						FontFace = Font.new(
							"rbxasset://fonts/families/GothamSSm.json",
							Enum.FontWeight.Bold,
							Enum.FontStyle.Normal
						),
						Position = v13:map(function(p)
							return UDim2.fromScale(0.5, 0.3 + p)
						end),
						Size = UDim2.fromScale(1, 0.45),
						Text = state and state.text or props.enemyName or "???",
						TextColor3 = state and state.color or Color3.new(1, 1, 1),
						TextScaled = true,
						ZIndex = 2,
						TextTransparency = v19(0)
					}, {
						iStroke = createElement("UIStroke", {
							StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
							Thickness = 0.1,
							Transparency = v19(0.5)
						})
					})
				})
			})
		}
	) -- inferred equivalent call
end

return memo(EnemyHealth)