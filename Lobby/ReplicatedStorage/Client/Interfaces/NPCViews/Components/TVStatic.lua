local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local NewSpriteSheet = require(script.Parent.NewSpriteSheet)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local createElement = React.createElement
local useEffect = React.useEffect
local useTween = ReactFlow.useTween

Random.new()

local function TVStatic(p)
	local v, v2 = useTween({
		info = TweenInfo.new(p.windUpTime or 1, Enum.EasingStyle.Cubic, Enum.EasingDirection.In),
		start = 1,
		target = 1
	})

	local v3, v4 = React.useBinding(0)

	useEffect(function()
		local v5 = Maid.new()

		local total = 0
		v5:Mark(RunService.Heartbeat:Connect(function(dt)
			total += dt
			v4(math.noise(total * 10))
		end))

		return function()
			v5:Sweep()
		end
	end, {})

	useEffect(function()
		if p.enabled then
			v2({
				target = 0,
				info = TweenInfo.new(p.windUpTime or 1, Enum.EasingStyle.Cubic, Enum.EasingDirection.In)
			})
		else
			v2({
				target = 1,
				info = TweenInfo.new(p.windUpTime or 1, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
			})
		end
	end, { p.enabled })

	return createElement("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, {
		mainGradient = createElement("UIGradient", {
			Transparency = v:map(function(p2)
				return NumberSequence.new({
					NumberSequenceKeypoint.new(0, p2 + 0.9),
					NumberSequenceKeypoint.new(0.5, p2),
					NumberSequenceKeypoint.new(1, p2 + 0.9)
				})
			end)
		}),
		vig = createElement("ImageLabel", {
			Image = "rbxassetid://18720640102",
			Size = UDim2.fromScale(1, 1.1),
			Position = v3:map(function(p2)
				return UDim2.fromScale(0.5, 0.5 + p2 * 0.1)
			end),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			ImageTransparency = 0,
			ScaleType = Enum.ScaleType.Stretch,
			ImageColor3 = Color3.fromRGB(255, 48, 255),
			BorderSizePixel = 0,
			ZIndex = -3
		}, {
			grad = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 23, 174)),
					ColorSequenceKeypoint.new(0.207612, Color3.fromRGB(168, 28, 255)),
					ColorSequenceKeypoint.new(0.479239, Color3.fromRGB(255, 21, 255)),
					ColorSequenceKeypoint.new(0.756055, Color3.fromRGB(123, 29, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 24, 205))
				})
			})
		}),
		staticSprite1 = createElement(NewSpriteSheet, {
			native = {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.2, 0.3),
				ScaleType = Enum.ScaleType.Slice,
				Size = UDim2.fromScale(3, 0.5),
				SliceCenter = Rect.new(502, 0, 512, 512),
				BackgroundTransparency = 1,
				ImageColor3 = Color3.fromRGB(0, 0, 0)
			},
			elementType = "ImageLabel",
			sheets = {
				{
					id = 102872805379767,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 117134233408015,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 135629595528732,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 94054690057641,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 78369423750572,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 134781260454216,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 78720526491750,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 100161771138251,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 97655489424816,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 89126753949322,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 128449087666172,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 116970094872484,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 139474559282638,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 104470870774390,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 74112111386595,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				}
			},
			looped = true,
			playing = true,
			frameRate = 90
		}),
		staticSprite2 = createElement(NewSpriteSheet, {
			native = {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.2, 0.9),
				Rotation = 180,
				ScaleType = Enum.ScaleType.Slice,
				Size = UDim2.fromScale(2, 1),
				SliceCenter = Rect.new(500, 0, 500, 512),
				BackgroundTransparency = 1,
				ImageColor3 = Color3.fromRGB(0, 0, 0)
			},
			elementType = "ImageLabel",
			sheets = {
				{
					id = 102872805379767,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 117134233408015,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 135629595528732,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 94054690057641,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 78369423750572,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 134781260454216,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 78720526491750,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 100161771138251,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 97655489424816,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 89126753949322,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 128449087666172,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 116970094872484,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 139474559282638,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 104470870774390,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 74112111386595,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				}
			},
			looped = true,
			playing = true,
			frameRate = 300
		}),
		staticSprite3 = createElement(NewSpriteSheet, {
			native = {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Rotation = 180,
				ScaleType = Enum.ScaleType.Stretch,
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ImageColor3 = Color3.fromRGB(255, 255, 255)
			},
			elementType = "ImageLabel",
			sheets = {
				{
					id = 102872805379767,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 117134233408015,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 135629595528732,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 94054690057641,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 78369423750572,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 134781260454216,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 78720526491750,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 100161771138251,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 97655489424816,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 89126753949322,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 128449087666172,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 116970094872484,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 139474559282638,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 104470870774390,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				},
				{
					id = 74112111386595,
					grid = Vector2.new(2, 2),
					size = Vector2.new(512, 512),
					max = 2
				}
			},
			looped = true,
			playing = true,
			frameRate = 50
		})
	})
end

return React.memo(TVStatic)