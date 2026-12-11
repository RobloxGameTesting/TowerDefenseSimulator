local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local createElement = React.createElement
local useEffect = React.useEffect

return function(props)
	local v, v2 = ReactFlow.useTween({
		start = -1,
		target = -1,
		info = TweenInfo.new(1, Enum.EasingStyle.Linear)
	})

	local rotation, v3 = React.useBinding(23)

	local sweepColor = props.SweepColor or props.Color

	React.useEffect(function()
		local v4 = Maid.new()
		local v5 = 23

		if props.Rotation then
			v4:Mark(RunService.RenderStepped:Connect(function(dt)
				v5 = (v5 + dt * 60) % 360
				v3(v5)
			end))
		end

		return function()
			v4:Sweep()
		end
	end, { props.Rotation })

	useEffect(function()
		local thread = task.spawn(function()
			while true do
				v2({ target = -1, info = TweenInfo.new(0) })
				task.delay(0, function()
					v2({
						target = 1,
						info = TweenInfo.new(1, Enum.EasingStyle.Linear)
					})
				end)
				task.wait(2)
			end
		end)

		return function()
			task.cancel(thread)
		end
	end, {})

	local v4 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(255, 255, 255),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		ZIndex = -1
	}

	local v5 = {
		iGradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, props.Color or Color3.fromRGB(255, 69, 174)),
				ColorSequenceKeypoint.new(1, props.Color or Color3.fromRGB(255, 52, 96))
			}),
			Rotation = rotation
		}),
		frame = 0
	}

	local v6 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 4
	}

	local v7 = {
		label = createElement("ImageLabel", {
			Image = "rbxassetid://18536350728",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 25, 1, 25),
			ZIndex = -3
		}, {
			iGradient1 = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, sweepColor or Color3.fromRGB(255, 94, 228)),
					ColorSequenceKeypoint.new(0.474, sweepColor or Color3.fromRGB(255, 100, 214)),
					ColorSequenceKeypoint.new(1, sweepColor or Color3.fromRGB(255, 106, 198))
				}),
				Offset = v:map(function(p)
					return Vector2.new(p, 0)
				end),
				Rotation = 23,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.202, 1),
					NumberSequenceKeypoint.new(0.48, 0),
					NumberSequenceKeypoint.new(0.505, 0),
					NumberSequenceKeypoint.new(0.527, 0),
					NumberSequenceKeypoint.new(0.798, 1),
					NumberSequenceKeypoint.new(1, 1)
				})
			})
		}),
		iStroke = 0
	}
	local iStroke

	if props.NoBorder == true then
		iStroke = false
	else
		iStroke = createElement("UIStroke", {
			Color = Color3.fromRGB(255, 255, 255),
			Thickness = props.strokeThickness or 4
		}, {
			iGradient2 = createElement("UIGradient", {
				Offset = Vector2.new(-0.2, 0),
				Rotation = rotation,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.202, 1),
					NumberSequenceKeypoint.new(0.48, 0),
					NumberSequenceKeypoint.new(0.505, 0),
					NumberSequenceKeypoint.new(0.527, 0),
					NumberSequenceKeypoint.new(0.798, 1),
					NumberSequenceKeypoint.new(1, 1)
				})
			})
		})
	end

	v7.iStroke = iStroke
	v5.frame = createElement("Frame", v6, v7, props.children)
	return createElement("Frame", v4, v5, props.children)
end