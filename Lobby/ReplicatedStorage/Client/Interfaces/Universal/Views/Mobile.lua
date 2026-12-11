local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks
local Components = ReplicatedStorage.Client.Interfaces.Components
local components = ReplicatedStorage.Client.Interfaces.Universal.Components

local CommunicationAvailability = require(ReplicatedStorage.Client.Modules.CommunicationAvailability)
local Mobile = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Mobile)
local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)
local React = require(ReplicatedStorage.Shared.UI.React)

local MobileButton = require(components.MobileButton)

local useAttribute = require(Hooks.useAttribute)
local useEvent = require(Hooks.useEvent)
local useFFlag = require(Hooks.useFFlag)
local useGameStateValue = require(Hooks.useGameStateValue)
local useIsTutorialMatch = require(Hooks.useIsTutorialMatch)
local useView = require(Hooks.useView)

local Fragment = React.Fragment
local useState = React.useState
local useEffect = React.useEffect
local useMemo = React.useMemo
local createElement = React.createElement

local LocalPlayer = Players.LocalPlayer

local v = {
	{
		{ "Sticker", "Emote", "Run" },
		{ "Communication" }
	},
	{
		{ "Rotate", "Trash" }
	}
}

local v2 = {
	Run = 137073199794871,
	Walk = 79363904276603,
	Emote = 95613610599489,
	Sticker = 131700179762636,
	Communication = 89327088116089,
	Rotate = 86625900702034,
	Trash = 113439229278725
}

local function getAngleIndex(k: number, maxValue: number) -- 1 equivalent call inferred from this helper
	return maxValue - k + 1
end

local function RotatedMobileButton(props)
	local jumpButtonSize = props.jumpButtonSize
	local jumpButtonCenter = props.jumpButtonCenter

	local angleIndex = props.angleIndex
	local layoutOrder = props.layoutOrder
	local name = props.name
	local radius = props.radius
	local v3 = jumpButtonSize * 0.8

	local v4 = math.rad(50 * (angleIndex - 1)) + 3.141592653589793

	local v5 = radius * math.cos(v4)
	local v6 = radius * math.sin(v4)

	local image = v2[name]
	local color = nil

	if name == "Run" then
		image = useAttribute(LocalPlayer, "Sprinting") and 79363904276603 or 137073199794871
	elseif name == "Sticker" then
		color = Color3.fromRGB(223, 223, 223)
	end

	return createElement(MobileButton, {
		Visible = true,
		LayoutOrder = layoutOrder,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(v3, v3),
		Position = UDim2.fromOffset(jumpButtonCenter.X, jumpButtonCenter.Y) + UDim2.fromOffset(v5, v6),
		Image = image,
		ImageColor3 = color,
		click = function()
			Mobile.Signals[name]:Fire()
		end
	})
end

return function()
	local v3 = useView(true)
	local state, setState = useState(Mobile.Index)
	local v4 = useGameStateValue("GameMode")
	local v5 = useGameStateValue("PlayerCount", #Players:GetPlayers())
	local v6 = useGameStateValue("PlayerCountPerTeam", {})
	local v7 = useGameStateValue("Intermission", false)
	local v8 = useFFlag("communication.enabled", false)
	local v9 = useIsTutorialMatch()

	local state2, setState2 = useState(nil)
	local v10 = useMemo(function()
		if state2 then
			return state2:WaitForChild("TouchControlFrame"):FindFirstChild("JumpButton")
		end

		return nil
	end, { state2 })

	useEvent(Mobile.IndexChanged, function(p)
		setState(p)
	end)

	useEffect(function()
		local thread = nil
		thread = task.spawn(function()
			local touchGui = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("TouchGui", 3)

			if not touchGui then
				return
			end

			thread = nil

			touchGui.DisplayOrder = 10
			setState2(touchGui)
		end)

		return function()
			if thread then
				task.cancel(thread)
			end
		end
	end, {})

	if not (v10 and state2) then
		return
	end

	local offset = v10.Size.Y.Offset
	local jumpButtonCenter = v10.AbsolutePosition + v10.AbsoluteSize / 2

	local v11 = v[state]
	local v12 = offset * 0.8 + 20
	local entity = PlayerReplicator.GetEntityFromPlayer(LocalPlayer)
	local canUseFromState = CommunicationAvailability.canUseFromState(v4, v5, v6, entity and entity.Team, v7, v8, v9)
	local maxValue = 0
	local count = 0
	local children = {}

	for _, v13 in v11 do
		maxValue = math.max(maxValue, #v13)
	end

	for k, v13 in v11 do
		for k2, name in v13 do
			if not (name ~= "Communication" or canUseFromState) then
				continue
			end

			count += 1
			children[name] = createElement(RotatedMobileButton, {
				name = name,
				angleIndex = getAngleIndex(k2, maxValue), -- inferred equivalent call
				layoutOrder = count,
				radius = v12 * k,
				jumpButtonCenter = jumpButtonCenter,
				jumpButtonSize = offset
			})
		end
	end

	return createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		AnchorPoint = Vector2.new(0, 0),
		BackgroundTransparency = 1,
		Visible = v3:map(function(p): boolean
			return p == "Hotbar" or p == ""
		end)
	}, {
		components = createElement(Fragment, {}, children)
	})
end