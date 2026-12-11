local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local createElement = React.createElement

local function PlayerVote(p)
	local rotation, v = ReactFlow.useSpring({ start = 0, target = 0, speed = 20, damper = 0.6 })

	local scale, v2 = ReactFlow.useSpring({ start = 0, target = 0, speed = 17, damper = 0.5 })

	React.useEffect(function()
		v({ start = -180, target = 0 })

		v2({ start = 0, target = 1 })
	end, {})

	local image, v3 = React.useBinding("")
	local position, v4 = React.useBinding(UDim2.fromScale(1, 1))

	React.useEffect(function()
		local number = Random.new():NextNumber(0.12, 0.8)
		local number2 = Random.new():NextNumber(0.12, 0.8)

		v4(UDim2.fromScale(number, number2))

		local Players = game:GetService("Players")
		local playerByUserId = Players:GetPlayerByUserId(p.userId)

		if playerByUserId then
			v3((Players:GetUserThumbnailAsync(
				playerByUserId.UserId,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size420x420
			)))
		end
	end, { p.userId })

	return createElement("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.new(0.2, 0, 0.2, 0),
		BackgroundTransparency = 0.2,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		Rotation = rotation,
		Position = position,
		Image = image,
		ZIndex = 9999
	}, {
		AspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 1 }),
		UICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
		UIScale = createElement("UIScale", { Scale = scale }),
		UIStroke = createElement("UIStroke", {
			Color = Color3.fromRGB(255, 255, 255),
			Thickness = 3
		})
	})
end

return React.memo(PlayerVote)