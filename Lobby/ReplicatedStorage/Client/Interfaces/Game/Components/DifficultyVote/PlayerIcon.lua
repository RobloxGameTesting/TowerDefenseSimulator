local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)
local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState
local useRef = React.useRef

local udim = UDim2.fromScale(-1.2, 1.2)
local random = Random.new()

local function getPlayerVote(playerId: number, items) -- 1 equivalent call inferred from this helper
	for playerVote, list in items do
		if table.find(list, playerId) then
			return playerVote
		end
	end
end

local function votePower(playerId: number): string -- 1 equivalent call inferred from this helper
	local playerByUserId = Players:GetPlayerByUserId(playerId)
	local entity = PlayerReplicator.GetEntityFromPlayer(playerByUserId)

	if entity and (entity.LegacyVIP or entity.VIPPlus) then
		return "x2"
	end

	return "x1"
end

return function(p)
	local ref = useRef()
	local v = useState({})
	local playerId = p.PlayerId

	local position, v2 = useSpring(udim, 1, 15, true)

	local v3 = useGameStateValue("DifficultyVotes") or {}
	local v4 = useGameStateValue("HasDifficultyVoteCompleted") or false

	useEffect(function()
		if v4 then
			v2(udim)
			v[playerId] = nil
		end
	end, { v4 })

	useEffect(function()
		if next(v3) == nil then
			return
		end

		local playerVote = getPlayerVote(playerId, v3) -- inferred equivalent call

		if not playerVote then
			return
		end

		if playerVote == p.DifficultyName then
			if not v[playerId] then
				v[playerId] = UDim2.fromScale(random:NextNumber(0.05, 0.85), random:NextNumber(0.1, 0.85))
				v2(v[playerId])
			end
		else
			v2(udim)
			v[playerId] = nil
		end
	end, { v3 })

	return createElement("ImageLabel", {
		Image = `rbxthumb://type=AvatarHeadShot&id={playerId}&w=150&h=150`,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(0, 170, 255),
		BackgroundTransparency = 0.35,
		Position = position,
		Size = UDim2.fromOffset(48, 48),
		ref = ref
	}, {
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
		uIStroke = createElement("UIStroke", { Color = Color3.fromRGB(0, 170, 255), Thickness = 2 }),
		textLabel = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Text = votePower(p.PlayerId), -- inferred equivalent call
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 12,
			TextWrapped = true,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.9, 0.9),
			Size = UDim2.fromScale(0.4, 0.4)
		}, {
			uIStroke = createElement("UIStroke", { Thickness = 2 })
		})
	})
end