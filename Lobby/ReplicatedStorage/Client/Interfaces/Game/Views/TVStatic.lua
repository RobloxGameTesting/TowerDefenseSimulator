local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local TVStatic = require(ReplicatedStorage.Client.Interfaces.Stores.Game.TVStatic)

local createElement = React.createElement

local function render(p)
	local v = ReactCharm.useSignalState(TVStatic.getState)

	React.useEffect(function()
		if v.enabled then
			p.setTransparency({ target = 0.8 })
		else
			p.setTransparency({ target = 1 })
		end
	end, { v })

	if v.enabled then
		return createElement("VideoFrame", {
			Looped = true,
			Playing = true,
			Video = "rbxassetid://5608411652",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.3,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1)
		}, {
			uIGradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(179, 26, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(179, 26, 255))
				}),
				Transparency = p.tranpsarency:map(function(p2)
					return NumberSequence.new({ NumberSequenceKeypoint.new(0, p2), NumberSequenceKeypoint.new(1, p2) })
				end)
			})
		})
	end

	return nil
end

return function(p)
	local tranpsarency, setTransparency = ReactFlow.useTween({
		info = TweenInfo.new(0.5),
		target = 1,
		start = 1
	})

	p.setDisplayOrder(-999)
	p.setIgnoreGuiInset(true)

	return createElement(render, { tranpsarency = tranpsarency, setTransparency = setTransparency })
end