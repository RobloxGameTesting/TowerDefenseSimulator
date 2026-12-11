local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PVPIntermissionStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.PVPIntermissionStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local createElement = React.createElement

return function(props)
	local v = ReactCharm.useSignalState(PVPIntermissionStore.getState)

	local v2, v3 = useSpring(v.Enabled and 1 or 0, 1, 10 / (props.idx * 0.5), true)

	React.useEffect(function()
		v3(v.Enabled and 1 or 0)
	end, { v.Enabled })

	return createElement("Frame", {
		BackgroundTransparency = 1,
		Size = props.Size,
		LayoutOrder = props.idx
	}, {
		createElement("ImageLabel", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 1),
			Position = v2:map(function(p)
				return UDim2.fromScale(0.5, 1.5):Lerp(UDim2.fromScale(0.5, 1), p)
			end),
			Size = v2:map(function(p)
				return UDim2.fromScale(0.5, 0.5):Lerp(UDim2.fromScale(1, 1), p)
			end),
			Image = `rbxthumb://type=AvatarHeadShot&id={props.UserId}&w=420&h=420`,
			ImageTransparency = v2:map(function(p)
				return 1 - p
			end)
		}, {
			ratio = createElement("UIAspectRatioConstraint")
		})
	})
end