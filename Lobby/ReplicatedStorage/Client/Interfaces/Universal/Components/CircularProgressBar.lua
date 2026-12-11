local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Party.Background)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)

local createElement = React.createElement

return function(props)
	local reverse = props.Reverse or false
	local factor = props.Factor or 1
	local thickness = props.Thickness or 2

	if factor > 1 and factor <= 3 then
		("@%*x"):format(factor)
	end

	return createElement("Frame", {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Size = props.Size or UDim2.new(1, 8, 1, 8),
		Position = props.Position or UDim2.fromScale(0.5, 0.5),
		ZIndex = 2
	}, {
		gradient1 = createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0.5, 1),
			ClipsDescendants = true,
			Visible = props.Alpha:map(function(p): boolean
				if reverse then
					return true
				end

				return p >= 0.001
			end)
		}, {
			border = createElement("Frame", {
				Size = UDim2.fromScale(2, 1),
				BackgroundTransparency = 1
			}, {
				corner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
				stroke = createElement("UIStroke", {
					Color = props.Color or Color3.fromRGB(255, 255, 255),
					BorderStrokePosition = Enum.BorderStrokePosition.Inner,
					Transparency = props.Transparency or 0,
					Thickness = thickness
				}, {
					gradient = createElement("UIGradient", {
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.5, 1),
							NumberSequenceKeypoint.new(0.501, 0),
							NumberSequenceKeypoint.new(1, 0)
						}),
						Rotation = props.Alpha:map(function(p)
							if reverse then
								return (math.clamp(p * 360 - 180, 0, 180))
							end

							return (math.clamp((1 - p) * 360, 180, 360))
						end)
					})
				})
			})
		}),
		gradient2 = createElement("Frame", {
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromScale(0.5, 1),
			ClipsDescendants = true,
			Visible = props.Alpha:map(function(p): boolean
				if reverse then
					return true
				end

				return p >= 0.501
			end)
		}, {
			border = createElement(
				"Frame",
				{
					Size = UDim2.fromScale(2, 1),
					Position = UDim2.fromScale(-1, 0),
					BackgroundTransparency = 1
				},
				{
					corner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
					stroke = createElement("UIStroke", {
						Color = props.Color or Color3.fromRGB(255, 255, 255),
						BorderStrokePosition = Enum.BorderStrokePosition.Inner,
						Transparency = props.Transparency or 0,
						Thickness = thickness
					}, {
						gradient = createElement("UIGradient", {
							Transparency = NumberSequence.new({
								NumberSequenceKeypoint.new(0, 1),
								NumberSequenceKeypoint.new(0.5, 1),
								NumberSequenceKeypoint.new(0.501, 0),
								NumberSequenceKeypoint.new(1, 0)
							}),
							Rotation = props.Alpha:map(function(p)
								if reverse then
									return (math.clamp(p * 360 - 180, -180, 0))
								end

								return (math.clamp(math.clamp(1 - p, 0, 0.5) * 360, 0, 180))
							end)
						})
					})
				}
			)
		})
	})
end