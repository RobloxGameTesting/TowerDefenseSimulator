local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local PVPConstants = require(ReplicatedStorage.Shared.Modules.PVPConstants)
local PVPLeaderboardCard = require(script.Parent.PVPLeaderboardCard)
local PVPLeaderboardRank = require(script.Parent.PVPLeaderboardRank)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement
local useState = React.useState
local useEffect = React.useEffect
local memo = React.memo

local v = { Color3.fromRGB(255, 170, 0), Color3.fromRGB(255, 255, 255), (Color3.fromRGB(255, 114, 43)) }

return memo(function(props)
	local globalRank = props.globalRank or 1
	local color = v[globalRank] or Color3.fromRGB(103, 103, 103)

	local rank = props.rank or Enum2.Rank.PrivateI
	local v2 = PVPConstants.RANK_DATA[rank] or PVPConstants.RANK_DATA[Enum2.Rank.PrivateI]

	local userId = props.userId or 0
	local state, setState = useState(`Player#{userId}`)

	useEffect(function()
		local thread = nil
		thread = task.spawn(function()
			setState(`Player#{userId}`)

			local success, result = pcall(function()
				return Players:GetNameFromUserIdAsync(userId)
			end)

			if success and result then
				setState(result)
			end

			thread = nil
		end)

		return function()
			if thread then
				task.cancel(thread)
			end
		end
	end, { userId })

	return createElement("Frame", {
		BackgroundTransparency = 1,
		Size = props.size or UDim2.fromScale(1, 1),
		Position = props.position,
		AnchorPoint = props.anchorPoint,
		LayoutOrder = props.layoutOrder
	}, {
		aspectRatio = createElement("UIAspectRatioConstraint", {
			AspectRatio = props.aspectRatio or 4.26
		}),
		rank = createElement(PVPLeaderboardRank, {
			position = UDim2.fromScale(0.04, 0.5),
			text = `#{globalRank}`,
			color = color
		}),
		playerInfoCard = createElement(PVPLeaderboardCard, {
			anchorPoint = Vector2.new(0, 0.5),
			position = UDim2.fromScale(0.22, 0.5),
			size = UDim2.fromScale(0.76, 0.75),
			userName = state,
			displayName = state,
			userId = props.userId,
			rankIcon = v2.Icon,
			wins = props.wins,
			losses = props.losses
		})
	})
end)