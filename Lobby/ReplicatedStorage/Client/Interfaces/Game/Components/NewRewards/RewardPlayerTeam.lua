local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Player = require(ReplicatedStorage.Client.Interfaces.Components.Player)
local React = require(ReplicatedStorage.Shared.UI.React)

local usePlayerReplicatorValue = require(ReplicatedStorage.Client.Interfaces.Hooks.usePlayerReplicatorValue)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local createElement = React.createElement

local v = { 10714388352, 10714016223, 10714372526 }

local function RewardPlayerTeam(props)
	local player = props.player
	local team = props.team

	local index = props.Index or 1
	local visible = props.Visible ~= false
	local animationId = v[index] or v[#v]

	local v2 = team ~= usePlayerReplicatorValue(player, "Team", Enum2.Team.Player)

	local scale, v3, _, v4 = useSpring(0, 0.7, 15, true)

	React.useEffect(function()
		if visible and not v2 then
			local v5 = true
			task.delay(0.1 * index, function()
				if not v5 then
					return
				end

				v3(1)
				v4(20)
			end)

			return function()
				v5 = false
			end
		end

		v3(0)
	end, { visible, v2 })

	if v2 or not player then
		return
	end

	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(300, 300),
		LayoutOrder = props.LayoutOrder,
		ZIndex = props.ZIndex
	}, {
		content = createElement("Frame", {
			Size = UDim2.fromScale(1 + (v2 and 0.4 or 0), 1 + (v2 and 0.4 or 0)),
			Position = UDim2.fromScale(0.5 + (v2 and -2 or 0), 0.5 + (v2 and 1 or 0)),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1
		}, {
			scale = createElement("UIScale", { Scale = scale }),
			player = createElement("ViewportFrame", {
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(400, 400),
				ZIndex = 0
			}, {
				player = createElement(Player, {
					userId = player.UserId,
					animationId = animationId,
					useWorldModel = true,
					origin = CFrame.new(0, 0.5, -7) * CFrame.Angles(0, 3.141592653589793, 0)
				})
			})
		})
	})
end

return React.memo(RewardPlayerTeam)