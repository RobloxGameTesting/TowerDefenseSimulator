local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local LocalPlayer = Players.LocalPlayer

local Charm = require(ReplicatedStorage.Packages.Charm)
local MatchmakingStore = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.MatchmakingStore)
local Network = require(script.Network)

local Sound2 = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)
Sound = Sound2
local LazyLoader2 = require(Shared.UI.LazyLoader)
LazyLoader = LazyLoader2
local ViewController2 = require(script.Parent.Parent.Controllers.ViewController)
ViewController = ViewController2
local MatchmakingStates = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.MatchmakingStates)
States = MatchmakingStates

local Emitter = require(ReplicatedStorage.Shared.Modules.Emitter)
local FFlagController = require(ReplicatedStorage.Client.Controllers.Shared.FFlagController)

local class = {}
class.__index = class

local v = ""

local v2 = FFlagController.get("matchmaking.active", false)
local v3 = { Interface = true, LoadingScreen = true, ReactUniversalMatchmaking = true }

local function updateActive() -- 1 equivalent call inferred from this helper
	local v4 = v2()
	MatchmakingStore.setActive(v4)
end

function class:init(callback)
	local flag = false
	local statues = {}
	self.statues = statues

	local v4 = Emitter.new()

	v4:On("manualMatch", function(p)
		if not class:isInParty() then
			local party, v5 = class:createParty(true)

			if not party then
				ViewController:notify(string.format("Error: %s", v5 or "unknown"), 5, Color3.new(1, 0, 0))

				return
			end
		end

		local count = #class:getParty().players

		class:setCount(count)

		local v5, v6 = class:startMatchmaking(p, count)

		if not v5 then
			ViewController:notify(
				string.format("Error: %s", v6 or "Unable to start matchmaking"),
				5,
				Color3.new(1, 0, 0)
			)
		end
	end)

	local function onMatchStatue(instance)
		local Statue = require(script.Statue)
		local v5 = Statue.new(instance, v4)
		statues[instance] = v5

		local v6 = nil

		if instance.Name == "PvP" then
			v5:SetDisabled(true)
		else
			local function updateStatueActive(flag2: boolean) -- 1 equivalent call inferred from this helper
				v5:SetDisabled(not flag2)
			end

			v6 = Charm.subscribe(MatchmakingStore.getActive, updateStatueActive)
			updateStatueActive(MatchmakingStore.getActive()) -- inferred equivalent call
		end

		v5:On("triggered", function(p, p2, p3, p4, p5)
			if self:getCurrentState() == States.IDLE then
				self:updateModeSelection(States.SELECTING, p, p2, p3, p4, p5)

				Sound("Bleep"):Play()
			end
		end)

		instance:GetPropertyChangedSignal("Parent"):Connect(function()
			if not instance.Parent then
				if v6 then
					v6()
					v6 = nil
				end

				v5:Destroy()
				statues[instance] = nil
			end
		end)
	end

	local function onMatchState()
		local matchState = MatchmakingStore.getMatchState()
		local v5 = matchState < States.SELECTING

		for _, v6 in pairs(statues) do
			v6:SetEnabled(v5)
		end

		if matchState == States.SELECTING then
			ViewController:setView("ModeSelection")
		elseif matchState == States.MATCHED then
			ViewController:setView("Matched")

			if workspace.Type.Value == "Game" then
				for _, screenGui in Players.LocalPlayer.PlayerGui:GetChildren() do
					if not screenGui:IsA("ScreenGui") or v3[screenGui.Name] then
						continue
					end

					screenGui.Enabled = false
				end
			end
		elseif matchState == States.SEARCHING then
			ViewController:setView("Matchmaking")
		end

		if States.SELECTING <= matchState then
			v = "Matchmaking"
		end

		if States.MATCHED <= matchState then
			if not flag then
				flag = true
			end
		elseif flag then
			flag = false
		end
	end

	if workspace.Type.Value == "Lobby" then
		CollectionService:GetInstanceAddedSignal("MATCH_STATUE"):Connect(onMatchStatue)

		for _, v5 in ipairs(CollectionService:GetTagged("MATCH_STATUE")) do
			task.spawn(onMatchStatue, v5)
		end
	end

	FFlagController.Updated:Connect(updateActive)
	updateActive() -- inferred equivalent call
	Charm.subscribe(MatchmakingStore.getMatchState, onMatchState)
	onMatchState()

	Network:init()
	callback()
end

function class:isLeader(): boolean
	return self:getParty().leader == LocalPlayer
end

function class.canCancel(_)
	return MatchmakingStore.getCanCancel()
end

function class.isActive(_)
	return MatchmakingStore.getActive()
end

function class.getKickingPlayers(_)
	return MatchmakingStore.getKickingPlayers()
end

function class:isKickingPlayers(): boolean
	return #self:getKickingPlayers() > 0
end

function class:setKickPlayers(p)
	MatchmakingStore.setKickingPlayers(p)
end

function class:removeKickingPlayer(p): boolean
	local clone = table.clone(self:getKickingPlayers())
	local index = table.find(clone, p)

	if index then
		table.remove(clone, index)
	end

	MatchmakingStore.setKickingPlayers(clone)

	local v4, v5 = self:kickPlayer(p)

	if not v4 then
		ViewController:notify(v5, 5, Color3.new(1, 0, 0))
	end

	return index ~= nil
end

function class:isInParty()
	return MatchmakingStore.getIsInParty()
end

function class:hasInvite(p): boolean
	local invites = self:getInvites()

	for _, invite in pairs(invites) do
		if invite == p then
			return true
		end
	end

	return false
end

function class:isSingleParty()
	return MatchmakingStore.getSingleParty()
end

function class:updateModeSelection(matchState, mode, night, christmas, difficulty, challenge)
	MatchmakingStore.updateSelectionState({
		mode = mode,
		night = night,
		christmas = christmas,
		difficulty = difficulty,
		matchState = matchState,
		challenge = challenge
	})
end

function class:getState()
	return MatchmakingStore.getMatchState()
end

function class:getCurrentState(_)
	return self:getState()
end

function class.getCount(_)
	return MatchmakingStore.getCount()
end

function class.setCount(_, p: number)
	MatchmakingStore.setCount(p)
end

function class.getStates(_)
	return States
end

function class.getParty(_)
	return MatchmakingStore.getParty()
end

function class.getSearch(_)
	return MatchmakingStore.getSearch()
end

function class.getMode(_)
	return MatchmakingStore.getSelection().mode
end

function class.getNight(_)
	return MatchmakingStore.getSelection().night
end

function class.getDifficulty(_)
	return MatchmakingStore.getSelection().difficulty
end

function class.getChristmas(_)
	return MatchmakingStore.getSelection().christmas
end

function class.getChallenge(_)
	return MatchmakingStore.getSelection().challenge
end

function class.getInvites(_)
	return MatchmakingStore.getInvites()
end

function class:getInvite(p)
	local invites = self:getInvites()

	for k, invite in pairs(invites) do
		if invite == p then
			return k
		end
	end

	return nil
end

function class:updateInvite(p, p2)
	local invite = self:getInvite(p)

	if not invite then
		return false, string.format("Player %q has not sent you an invite!", p and p.Name or "Unknown")
	end

	if self:isInParty() and p2 then
		return false, "You cannot accept invites while in a party!"
	end

	if not Network:inviteAction(invite, p2) then
		return false, "Failed to update invite"
	end

	MatchmakingStore.removeInvite(invite)

	if p2 and v == "" then
		ViewController:setView("Party")
	end

	return true
end

function class:createInvite(p)
	local party = self:getParty()

	if not party or party.leader ~= LocalPlayer then
		return false, "You must be in a party/be the party leader"
	end

	if table.find(party.players, p) then
		return false, "Player is already in your party!"
	end

	if self:getCurrentState() >= States.SEARCHING then
		return false, "You cannot invite players while searching for/in a match"
	end

	if not Network:invitePlayer(p) then
		return false, "Failed to invite player to your party"
	end

	ViewController:notify(string.format("You have invited %s to your party!", p.Name))
	return true
end

function class:createParty(p)
	local players = self:getParty().players

	if players and #players > 0 then
		return false, "You are already in a party!"
	end

	if Network:createParty(p) then
		return true
	end

	return false, "Failed to create party!"
end

function class:kickPlayer(p)
	local party = self:getParty()
	local currentState = self:getCurrentState(false)

	if not party or party.leader ~= LocalPlayer then
		return false, "You must be in a party/be the party leader"
	end

	if not table.find(party.players, p) then
		return false, "Player is not in your party"
	end

	if States.SEARCHING <= currentState and currentState ~= States.KICKING then
		return false, "You cannot kick players while searching for/in a match"
	end

	ViewController:notify(string.format("You have kicked %s from your party!", p.Name), 5, Color3.new(1, 0, 0))

	return Network:kickPlayer(p)
end

function class:leaveParty()
	local players = self:getParty().players

	if not players or #players < 1 then
		return false, "You are not in a party!"
	end

	if self:getCurrentState() >= States.SEARCHING then
		return false, "You cannot leave while searching for/paired in a match"
	end

	if Network:leaveParty() then
		return true
	end

	return false, "Failed to leave party!"
end

function class:startMatchmaking(mode, count, night, difficulty, challenge, story)
	local party = self:getParty()
	local state = self:getState()

	local players = party.players

	if not players or #players < 1 then
		return false, "You are not in a party!"
	end

	if party.leader ~= LocalPlayer then
		return false, "You are not the leader of the party!"
	end

	if States.SELECTING < state and state ~= States.KICKING then
		return false, "You are already searching/have found a match!"
	end

	MatchmakingStore.setMatchState(States.IDLE)

	v = "Matchmaking"

	local v4, v5 = Network:startMatchmaking({
		mode = mode,
		count = count,
		night = night,
		difficulty = difficulty,
		challenge = challenge,
		story = story
	})

	if v4 then
		return true
	end

	if type(v5) == "string" then
		return false, v5
	end

	if not v5 then
		return false
	end

	if v5.rejectedPlayers then
		local players2 = {}

		for _, rejectedPlayer in v5.rejectedPlayers do
			if rejectedPlayer.player ~= LocalPlayer then
				table.insert(players2, rejectedPlayer.player)
			end
		end

		MatchmakingStore.setMatchState(States.KICKING)
		ViewController:setView("KickingPlayers")

		self:setKickPlayers(players2)

		return true
	elseif v5.rejectionMessage then
		return v5.rejectionMessage
	end

	return false
end

function class:isV2()
	return Network:isV2()
end

function class:cancelMatchmaking()
	if self:getCurrentState(false) ~= States.SEARCHING then
		return false, "You are not searching for a match!"
	end

	if self:isV2() then
		return Network:stopMatchmaking()
	end

	local party = self:getParty()
	local singleParty = self:isSingleParty()

	if party.leader ~= LocalPlayer then
		return false, "You are not the leader of the party!"
	end

	if not Network:stopMatchmaking() then
		return false, "Failed to cancel matchmaking!"
	end

	if singleParty then
		MatchmakingStore.resetParty()
	end

	return true
end

return LazyLoader(class)