local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local createElement = React.createElement
local useEffect = React.useEffect
local useBinding = React.useBinding
local joinBindings = React.joinBindings

local color = Color3.fromRGB(185, 151, 94)

local v = { start = 0, target = 0, damper = 1.5, speed = 18 }

local udim = UDim2.fromScale(-0.0930066779, 0)
local udim2 = UDim2.fromScale(1.19674063, 1)

local function squareConstraint() -- 3 equivalent calls inferred from this helper
	return createElement("UIAspectRatioConstraint", {
		AspectRatio = 1,
		DominantAxis = Enum.DominantAxis.Width
	})
end

local function Background(p)
	local v2, v3 = useBinding(0)
	local v4, v5 = ReactFlow.useSpring(v)
	local v6, v7 = ReactFlow.useSpring(v)

	useEffect(function()
		if not p.visible then
			return nil
		end

		local total = 0
		local v8 = 0
		local v9 = 0

		local heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
			total += dt
			v3(total * 5)

			local v10 = total // 1

			if v10 ~= v8 then
				v8 = v10
				v5({
					target = v8 * 20
				})
			end

			local v11 = math.max(0, (total - 0.5) // 1)

			if v11 ~= v9 then
				v9 = v11
				v7({
					target = v9 * 20
				})
			end
		end)

		return function()
			heartbeatConnection:Disconnect()
		end
	end, { p.visible })

	local mapped = joinBindings({ v2, v4 }):map(function(list)
		return list[1] + list[2]
	end)

	local mapped2 = joinBindings({ v2, v6 }):map(function(list)
		return (list[1] + list[2]) * -1.5
	end)

	local function layer(image: string, zIndex: number, imageColor: Color3?) -- 5 equivalent calls inferred from this helper
		return createElement("ImageLabel", {
			Image = image,
			ImageColor3 = imageColor,
			ImageTransparency = p.transparency,
			ScaleType = Enum.ScaleType.Fit,
			BackgroundTransparency = 1,
			Position = udim,
			Size = udim2,
			ZIndex = zIndex
		})
	end

	local function star(position: UDim2)
		return createElement("ImageLabel", {
			Image = "rbxassetid://103807120406379",
			ImageTransparency = p.transparency,
			BackgroundTransparency = 1,
			Position = position,
			Size = UDim2.fromScale(0.0896991715, 0.17527616)
		}, { aspect = squareConstraint() }) -- inferred equivalent call
	end

	return createElement(
		"Frame",
		{
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.0485501885, 0.0361785702),
			Size = UDim2.fromScale(0.902899623, 0.873553514),
			ZIndex = -1
		},
		{
			content = createElement(
				"Frame",
				{
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0, -0.0167162567),
					Size = UDim2.fromScale(1, 1.03343248),
					ZIndex = -1
				},
				{
					aspect = createElement("UIAspectRatioConstraint", {
						AspectRatio = 1.2802,
						DominantAxis = Enum.DominantAxis.Width
					}),
					largeGear = createElement("ImageLabel", {
						Image = "rbxassetid://111544058519525",
						ImageColor3 = color,
						ImageTransparency = p.transparency,
						BackgroundTransparency = 1,
						Position = UDim2.fromScale(0.737761557, 0.0140225217),
						Size = UDim2.fromScale(0.365972608, 0.715126753),
						Rotation = mapped,
						ZIndex = -2
					}, { aspect = squareConstraint() }), -- inferred equivalent call
					smallGear = createElement("ImageLabel", {
						Image = "rbxassetid://93884106455236",
						ImageColor3 = color,
						ImageTransparency = p.transparency,
						BackgroundTransparency = 1,
						Position = UDim2.fromScale(-0.0972088724, 0.566734135),
						Size = UDim2.fromScale(0.292651176, 0.374651968),
						Rotation = mapped2,
						ZIndex = -2
					}, { aspect = squareConstraint() }), -- inferred equivalent call
					panel = layer("rbxassetid://139854046026598", -1, Color3.fromRGB(18, 18, 18)), -- inferred equivalent call
					glow = layer("rbxassetid://116682386442477", 0, Color3.fromRGB(193, 69, 199)), -- inferred equivalent call
					texture = layer("rbxassetid://132870611458900", 0), -- inferred equivalent call
					textureDetail = layer("rbxassetid://84405172029022", 0), -- inferred equivalent call
					stroke = layer("rbxassetid://85727962165190", 0), -- inferred equivalent call
					leftStar = star(UDim2.fromScale(-0.0896991715, 0.41236192)),
					rightStar = star(UDim2.fromScale(0.999999881, 0.41236192))
				}
			)
		}
	)
end

return {
	gamemodes = { "Halloween2026" },
	background = Background,
	commander = {
		image = "rbxassetid://85804585321274",
		position = UDim2.fromScale(0.377504051, 0.00561686838),
		size = UDim2.fromScale(0.605968714, 0.605968714)
	},
	voiceDelay = 1,
	dialogs = {
		{
			text = "Succumb to the dark sun! Like many before you..",
			voice = "rbxassetid://71074933465124"
		},
		{
			text = "The Way You Struggle Against Fate, It's Adorable",
			voice = "rbxassetid://134459954868073"
		},
		{ text = "Your feeble acts were all for NOTHING!", voice = "rbxassetid://106792274586542" },
		{ text = "Feast on their souls!", voice = "rbxassetid://75152669243324" }
	}
}