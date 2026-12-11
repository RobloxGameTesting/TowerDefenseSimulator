local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RadioCloseButton = require(ReplicatedStorage.Client.Interfaces.Game.Components.Radio.RadioCloseButton)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
require(ReplicatedStorage.Client.Interfaces.Components.GlowButton)
local PVPConstants = require(ReplicatedStorage.Shared.Modules.PVPConstants)
require(ReplicatedStorage.Shared.Modules.PVPConstants.PVPSeasons)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local BattlepassWindow = require(script.Parent.Battlepass.BattlepassWindow)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)

local newCFrame = CFrame.new
local newVector3 = Vector3.new
local newUDim = UDim.new
local newUDim2 = UDim2.new
local newVector2 = Vector2.new

local useGroupAnimation = ReactFlow.useGroupAnimation
local useAnimation = ReactFlow.useAnimation

local useMemo = React.useMemo
local useState = React.useState
local useEffect = React.useEffect
local useBinding = React.useBinding
local memo = React.memo

local Spring = ReactFlow.Spring

local PVPUserRank = require(script.PVPUserRank)
local RankRewards = require(script.RankRewards)

local function getTimeDelta(unixTimestamp: number) -- 1 equivalent call inferred from this helper
	return (math.ceil((unixTimestamp - workspace:GetServerTimeNow()) / 86400))
end

local reduced = tbl.reduce(PVPConstants.RANK_DATA, function(p, p2, p3)
	p[tonumber(p3)] = p2
	return p
end, {})

local function PVPRankedNew(props)
	local visible = props.Visible
	local period = props.period or {}
	local rank = props.rank or useBinding(2800)
	local completedRanks = props.completedRanks or {}
	local state, setState = useState(Enum2.Rank.PrivateI)

	local v = math.max(0, 4 - #period)
	local lastSeason = PVPConstants.getLastSeason()
	local timeDelta = getTimeDelta(lastSeason.endsAt.UnixTimestamp) -- inferred equivalent call

	useReactBindings(function(p)
		for k, v2 in reduced do
			if v2.RankRange.Min <= p and p <= v2.RankRange.Max then
				setState(k)
				return
			end
		end

		setState(-1)
	end, { rank }, {})
	local emitter = props.emitter

	local rankData = useMemo(function()
		return reduced[state]
	end, { state })

	local previousRankData = useMemo(function()
		local v2 = state - 1

		if v2 < 1 then
			return nil
		end

		return reduced[v2]
	end, { state })

	local nextRankData = useMemo(function()
		local v2 = state == -1 and 1 or state + 1

		if #reduced < v2 then
			return nil
		end

		return reduced[v2]
	end, { state })

	local v2, v3 = useGroupAnimation({
		enable = useAnimation({
			WindowPosition = Spring({ target = UDim2.fromScale(0.5, 0.5), speed = 16, damper = 0.4 }),
			RankPosition = Spring({
				target = UDim2.fromScale(0.075, 0.7),
				speed = 16,
				damper = 0.45
			}),
			UserRankPosition = Spring({
				target = UDim2.fromScale(0.065, 0.925),
				speed = 15,
				damper = 0.45
			}),
			RankRewardsPosition = Spring({
				target = UDim2.fromScale(0.93, 0.925),
				speed = 14,
				damper = 0.45
			})
		}),
		disable = useAnimation({
			WindowPosition = Spring({
				target = UDim2.fromScale(0.5, 0.55),
				speed = 15,
				damper = 0.4
			}),
			RankPosition = Spring({
				target = UDim2.fromScale(0.155, 0.7),
				speed = 16,
				damper = 0.45
			}),
			UserRankPosition = Spring({
				target = UDim2.fromScale(0.065, 1.1),
				speed = 10,
				damper = 0.3
			}),
			RankRewardsPosition = Spring({
				target = UDim2.fromScale(0.93, 1.1),
				speed = 9,
				damper = 0.3
			})
		})
	}, {
		WindowPosition = UDim2.fromScale(0.5, 0.55),
		UserRankPosition = UDim2.fromScale(0.065, 1.1),
		RankRewardsPosition = UDim2.fromScale(0.93, 1.1),
		RankPosition = UDim2.fromScale(0.155, 0.8)
	})

	useEffect(function()
		if visible then
			v3("enable")
		else
			v3("disable")
		end
	end, { visible })

	return React.createElement(BattlepassWindow, {
		render = "92688354089161",
		renderTransparency = 0.8,
		title = `PVP Season - {lastSeason.name}`,
		subTitle = not (timeDelta > 0) and "Season has ended!" or `Season ends in {timeDelta} days!`,
		subColor = Color3.fromRGB(255, 196, 85),
		subTransparency = 0,
		AspectRatio = 1.538,
		MaxSize = 1000,
		BackgroundColor3 = Color3.fromRGB(15, 15, 15),
		Position = v2.WindowPosition,
		titleSize = UDim2.fromScale(0.622, 0.09),
		subTitleSize = UDim2.fromScale(0.452, 0.05),
		subTitlePosition = UDim2.fromScale(0.0734, 0.14),
		iconPosition = UDim2.fromScale(0.035, 0.165),
		iconSize = UDim2.fromScale(0.0282, 0.038),
		Visible = visible
	}, {
		Button = React.createElement(RadioCloseButton, {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(0.97, 0.045),
			Size = UDim2.fromScale(0.075, 0.075),
			onActivated = props.close
		}),
		PVPUserRank = React.createElement(PVPUserRank, {
			Position = v2.UserRankPosition,
			previousRankData = previousRankData,
			nextRankData = nextRankData,
			rankData = rankData,
			rankEnum = state,
			rank = rank,
			emitter = emitter
		}),
		RankRewards = React.createElement(RankRewards, {
			Position = v2.RankRewardsPosition,
			rank = state,
			rewards = lastSeason.rewards,
			completedRanks = completedRanks
		}),
		Disclaimer = React.createElement("TextLabel", {
			Visible = tostring(state) == "-1",
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = v2.RankPosition,
			Size = UDim2.fromScale(0.4, 0.03),
			Text = `Beat {v} {v == 1 and "Match" or "Matches"} to get your Rank!`,
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = true,
			TextTransparency = 0.4,
			ZIndex = 3
		})
	})
end

return PVPRankedNew