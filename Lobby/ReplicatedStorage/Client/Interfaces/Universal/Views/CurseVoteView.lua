local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Components = ReplicatedStorage.Client.Interfaces.Game.Components
local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local CurseUI = require(ReplicatedStorage.Client.Interfaces.Game.Components.CurseUI)
local React = require(ReplicatedStorage.Shared.UI.React)

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local useReplicatedState = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatedState)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useTagReplicators = require(ReplicatedStorage.Client.Interfaces.Hooks.useTagReplicators)

require(Components.MainObjective)

local createElement = React.createElement
local useEffect = React.useEffect

local channel = NewNetwork.Channel("CurseVote")

return function(_)
	if workspace.Type.Value ~= "Game" then
		return nil
	end

	local v = useTagReplicators("CurseReplicator")[1]

	local enabled = useReplicatedState(v, "VotingActive")
	local v2 = useReplicatedState(v, "Curses", {})
	local votingText = useReplicatedState(v, "VotingText", "")
	local v3 = useReplicatedState(v, "Votes", {})

	local v4 = useSound("CurseUIOpen")
	local v5 = useSound("CurseUIClose")

	local ref = React.useRef(nil)

	useEffect(function()
		ref.current = EasySound.Create({
			id = 113747608376743,
			volume = 0.4,
			looped = true,
			parent = SoundService
		})
	end, {})

	useEffect(function()
		if enabled == nil then
			return
		end

		if enabled then
			v4()
		else
			v5()
		end

		if ref.current then
			if enabled then
				ref.current:Play()
			else
				ref.current:Stop()
			end
		end
	end, { enabled, ref })

	local state, setState = React.useState(nil)
	local state2, setState2 = React.useState("")

	local ref2 = React.useRef(nil)

	useEffect(function()
		local curseVoteBlur = Instance.new("BlurEffect")
		curseVoteBlur.Name = "CurseVoteBlur"
		curseVoteBlur.Size = 0

		curseVoteBlur:AddTag("DONT_TOUCH")
		curseVoteBlur.Parent = game:GetService("Lighting")
		ref2.current = curseVoteBlur
	end, {})

	useEffect(function()
		if enabled then
			TweenService:Create(
				ref2.current,
				TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				{ Size = 50 }
			):Play()
		else
			TweenService:Create(
				ref2.current,
				TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				{ Size = 0 }
			):Play()
		end
	end, { enabled })
	local cards = {}

	for _, v6 in v2 or {} do
		local v7 = Content("GlobalModifiers")[v6]

		if not v7 then
			continue
		end

		local module = require(v7)

		local v8 = {}

		for k, v9 in v3 or {} do
			if k == v6 then
				v8 = v9
			end
		end

		table.insert(cards, {
			data = {
				icon = `rbxassetid://{module.icon}`,
				title = module.displayName,
				modifiers = { module.description },
				votedFor = v8 or {}
			}
		})
	end

	return createElement(CurseUI, {
		cards = cards,
		selected = state,
		clickedOn = state2,
		enabled = enabled,
		votingText = votingText,
		onHover = function(p: string)
			setState(p)
		end,
		onUnhover = function()
			setState("")
		end,
		selectCurse = function(p: string)
			setState2(p)
			channel:fireServer("Vote", p)
		end
	})
end