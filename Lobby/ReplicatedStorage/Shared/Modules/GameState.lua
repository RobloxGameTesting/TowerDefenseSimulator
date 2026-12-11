local RunService = game:GetService("RunService")
local isServer = RunService:IsServer()

local ServerStorage = game:GetService("ServerStorage")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService2 = game:GetService("RunService")

local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
require(ReplicatedStorage.Shared.Modules.LinearPath)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Network = require(ReplicatedStorage.Shared.Modules.Network)

local v = workspace:WaitForChild("Type").Value == "Game"

local state = {
	GodMode = nil,
	Paths = {},
	RawPaths = {},
	PathsBlacklist = nil,
	PVPTemplarDefeated = {},
	RawPathsReady = false,
	Health = 100,
	Shield = 0,
	MedicOverHealLimits = {},
	HasDifficultyVote = false,
	HasDifficultyVoteCompleted = false,
	DifficultyVotes = {},
	MaxHealth = 100,
	HealthCap = nil,
	TimeScale = 1,
	TimeScaleLocked = true,
	PlayerCount = 0,
	Revives = 0,
	ServerTime = 0,
	RewardMultiplier = 1,
	PreIntermission = true,
	Invincible = false,
	Unsellable = false,
	CanVoteForModifiers = false,
	GlobalTrial = "",
	BannedTowers = {},
	BannedTowerMessages = {},
	BanningPlayers = {},
	BansPerPlayer = {},
	Banning = false,
	EquippingPVPTowers = false,
	VotingForMap = false,
	PVPArena = "UNSET",
	CanRestart = true,
	TimeScaleDisabled = false,
	Loadouts = nil,
	DisableCustomLoadout = nil,
	TowerLimits = {
		40,
		30,
		25,
		20,
		Max = 16
	},
	PlayerCountPerTeam = {},
	InputDisabled = false,
	TowerLimit = 0,
	TowerInteraction = false,
	ConsumablesDisabled = false,
	RevivesDisabled = false,
	GameOver = false,
	GameDuration = 0,
	WinningTeam = nil,
	HealthPerTeam = {},
	GlobalModifiers = {},
	GlobalModifiersEnabled = {},
	ClientModifiers = {},
	ShrineModifiers = {},
	Skills = {},
	SkillStates = {},
	Wave = 0,
	TotalWaves = 0,
	FinalWave = false,
	TotalEnemies = 0,
	GameStarted = false,
	BonusEligble = true,
	WaveChanged = Signal.new(),
	NewGameModes = false,
	GameMode = "",
	MapName = "",
	ChallengeTimestamp = nil,
	ConsumableUsed = false,
	CleanupMaid = Maid.new(),
	Objective = nil
}

local function getModifierLimitedHealth(value: number) -- 2 equivalent calls inferred from this helper
	if state.Replicator and state.Replicator.State.GlobalModifiersEnabled.Glass == true and value > 1 then
		return 1
	end

	return value
end

for _, v2 in Enum2.Team do
	state.HealthPerTeam[v2] = { Current = state.Health, Max = state.Health }
end

for _, v2 in Enum2.Team do
	state.HealthPerTeam[v2] = { Current = state.Health, Max = state.Health }
end

function state.getPath(p: number, p2: string)
	local v2 = state.Paths[p] or state.Paths[tostring(p)]

	if v2 then
		return v2[p2] or v2[tonumber(p2)]
	end

	return nil
end

function state.getBannedTowerMessage(p, p2: string)
	local bannedTowerMessage = state.BannedTowerMessages[p2]
	return bannedTowerMessage and bannedTowerMessage(p)
end

local function createLocalReplicator()
	local changed = Signal.new()

	return (setmetatable({
		State = state,
		Changed = changed,
		Get = function(_, p)
			return state[p]
		end,
		Set = function(self, p, p2)
			state[p] = p2
			changed:Fire(p, p2)
		end,
		Remove = function(_, p)
			state[p] = nil
			changed:Fire(p, nil)
		end,
		Hook = function() end,
		GetStateChangedSignal = function(self, p)
			local stateChangedSignal = Signal.new()

			changed:Connect(function(p2, p3)
				if p2 == p then
					stateChangedSignal:Fire(p3)
				end
			end)

			return stateChangedSignal
		end
	}, {
		__index = function(_, p)
			return state[p]
		end
	}))
end

if RunService2:IsServer() and RunService2:IsRunning() and v then
	local SkillsUtil = require(ReplicatedStorage.Shared.Modules.SkillsUtil)
	local GameRules = require(script.Parent.GameRules)
	local ServerTagReplicator = require(ServerStorage.Server.Modules.ServerTagReplicator)

	Network.Channel("StatePaths"):On("RequestPaths", function()
		while state.RawPathsReady == false do
			task.wait()
		end

		local rawPaths = {}

		for k, rawPath in state.RawPaths do
			rawPaths[tostring(k)] = rawPath
		end

		return rawPaths
	end)

	local healthPerTeam = {}
	local playerCountPerTeam = {}

	for _, v2 in Enum2.Team do
		healthPerTeam[v2] = { Current = state.Health, Max = state.Health }

		playerCountPerTeam[v2] = 0
	end

	state.Replicator = ServerTagReplicator.new("GameState", {
		Health = state.Health,
		MaxHealth = state.Health,
		HealthPerTeam = healthPerTeam,
		PlayerCountPerTeam = playerCountPerTeam,
		TimeScale = state.TimeScale,
		TimeScaleLocked = state.TimeScaleLocked,
		NewGameModes = state.NewGameModes,
		GameStarted = false,
		GameOver = false,
		Wave = state.Wave,
		ServerTime = state.ServerTime,
		WaveAdd = 0,
		WaveGlitch = false,
		HealthTaken = false,
		ReviveAllowed = true,
		GlitchEffect = false,
		TimeScaleDisabled = false,
		CanVoteForModifiers = state.CanVoteForModifiers,
		GlobalTrial = state.GlobalTrial,
		ClientModifiers = state.ClientModifiers,
		ShrineModifiers = state.ShrineModifiers,
		Skills = state.Skills,
		SkillStates = state.SkillStates,
		GlobalModifiersEnabled = state.GlobalModifiersEnabled
	})

	if ReplicatedStorage:FindFirstChild("State") then
		ReplicatedStorage.State.Health.Current.Changed:Connect(function()
			local value = ReplicatedStorage.State.Health.Current.Value
			local modifierLimitedHealth = getModifierLimitedHealth(value) -- inferred equivalent call

			if modifierLimitedHealth ~= value then
				ReplicatedStorage.State.Health.Current.Value = modifierLimitedHealth
			end

			state.Replicator:Set("Health", modifierLimitedHealth)
			state.HealthPerTeam[Enum2.Team.Player].Current = modifierLimitedHealth
			state.Replicator:Set("HealthPerTeam", state.HealthPerTeam)
		end)

		ReplicatedStorage.State.Health.Max.Changed:Connect(function()
			local value = ReplicatedStorage.State.Health.Max.Value
			local modifierLimitedHealth = getModifierLimitedHealth(value) -- inferred equivalent call

			if modifierLimitedHealth ~= value then
				ReplicatedStorage.State.Health.Max.Value = modifierLimitedHealth
			end

			state.Replicator:Set("MaxHealth", modifierLimitedHealth)
			state.HealthPerTeam[Enum2.Team.Player].Max = modifierLimitedHealth
			state.Replicator:Set("HealthPerTeam", state.HealthPerTeam)
		end)
	end

	state.Replicator:GetStateChangedSignal("TowerInteraction"):Connect(function(towerInteraction)
		state.TowerInteraction = towerInteraction
	end)

	state.WaveChanged:Connect(function()
		state.Replicator:Set("Wave", state.Wave)
	end)

	function state.IsModifierEnabled(p: string): boolean
		return state.Replicator.State.GlobalModifiersEnabled[p] == true
	end

	function state.SetGlobalModifierEnabled(p, p2)
		state.GlobalModifiersEnabled[p] = p2 or false
		state.Replicator:Set("GlobalModifiersEnabled", state.GlobalModifiersEnabled)
	end

	function state.GetTowerCount(p)
		local v2 = state.PlayerCountPerTeam[p] or 0

		local manualTowerLimit = GameRules.Get("ManualTowerLimit") or state.TowerLimits[v2] or state.TowerLimits.Max

		if state.IsModifierEnabled("The Star") then
			manualTowerLimit += 5
		end

		return manualTowerLimit
	end

	function state.IncrementTeamHealth(p, p2, value)
		if p2 <= 0 and GameRules.Has("Invincible") then
			return
		end

		local v2 = 0
		local TowerClass = require(ServerStorage.Server.Modules.TowerClass)

		if not state.IsModifierEnabled("Glass") then
			if GameRules.HasSkill(Enum2.SkillTreeNode.Overhealing) then
				v2 = SkillsUtil.avgSkillEval(Enum2.SkillTreeNode.Overhealing)
			end

			for k, medicOverHealLimit in state.MedicOverHealLimits do
				local towerByModel = TowerClass.getTowerByModel(k)

				if towerByModel and towerByModel.Team == p then
					v2 += medicOverHealLimit
				end
			end
		end

		local v3 = state.HealthPerTeam[p].Max + v2

		local v4 = typeof(value) ~= "number" and 0 or math.clamp(value, 0, v3)

		state.HealthPerTeam[p].Current = math.clamp(state.HealthPerTeam[p].Current + p2, v4, v3)

		if p ~= Enum2.Team.Player then
			state.Replicator:Set("HealthPerTeam", state.HealthPerTeam)
			return state.HealthPerTeam[p].Current
		end

		state.Health = state.HealthPerTeam[p].Current
		state.Replicator:Set("Health", state.Health)

		ReplicatedStorage.State.Health.Current.Value = state.Health

		return state.Health
	end

	function state.GetMaxHealth()
		local total = 0

		for _, medicOverHealLimit in state.MedicOverHealLimits do
			total += medicOverHealLimit
		end

		return state.HealthPerTeam[Enum2.Team.Player].Max + total
	end

	function state.SetTeamHealth(p: number, p2: number, p3: number?)
		local v2 = state.GodMode and 9000000000 or p2

		v2 = p3 and math.min(v2, p3) or v2
		local v3

		if p3 then
			v3 = math.max(p3, v2) or v2
		else
			v3 = v2
		end

		if p == Enum2.Team.Player then
			state.Health = v2
			state.MaxHealth = v3

			state.Replicator:Set("Health", state.Health)
			state.Replicator:Set("MaxHealth", state.MaxHealth)

			ReplicatedStorage.State.Health.Current.Value = state.Health
			ReplicatedStorage.State.Health.Max.Value = state.MaxHealth
		else
			state.HealthPerTeam[p].Current = v2
			state.HealthPerTeam[p].Max = v3

			state.Replicator:Set("HealthPerTeam", state.HealthPerTeam)
		end
	end

	function state.IncrementHealth(p)
		warn("IncrementHealth is deprecated, use IncrementTeamHealth instead", debug.traceback())

		if p <= 0 and GameRules.Has("Invincible") then
			return
		end

		local v2 = 0

		if not state.IsModifierEnabled("Glass") then
			if GameRules.HasSkill(Enum2.SkillTreeNode.Overhealing) then
				v2 = SkillsUtil.avgSkillEval(Enum2.SkillTreeNode.Overhealing)
			end

			for _, medicOverHealLimit in state.MedicOverHealLimits do
				v2 += medicOverHealLimit
			end
		end

		state.Health = math.clamp(state.Health + p, 0, state.MaxHealth + v2)

		state.HealthPerTeam[Enum2.Team.Player].Current = state.Health
		state.HealthPerTeam[Enum2.Team.Player].Max = state.MaxHealth + v2

		state.Replicator:Set("Health", state.Health)
		state.Replicator:Set("HealthPerTeam", state.HealthPerTeam)
	end

	function state.SetHealth(p)
		local v2 = state.GodMode and 1e999 or p

		local v3 = (state.IsModifierEnabled("Glass") or not GameRules.HasSkill(Enum2.SkillTreeNode.Overhealing))
			and 0
			or SkillsUtil.avgSkillEval(Enum2.SkillTreeNode.Overhealing)

		warn("SetHealth is deprecated, use SetTeamHealth instead", debug.traceback())
		state.Health = v2
		state.MaxHealth = v2 + v3

		state.HealthPerTeam[Enum2.Team.Player] = { Current = v2, Max = v2 }

		state.Replicator:Set("Health", state.Health)
		state.Replicator:Set("MaxHealth", state.MaxHealth)
		state.Replicator:Set("HealthPerTeam", state.HealthPerTeam)
	end

	function state.Get(p)
		return state[p]
	end

	state.Replicator.ReplicationFolder.Name = "GameStateReplicator"
	state.Replicator:Hook(state)
	return state
elseif RunService2:IsRunning() and v then
	local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)
	local GameRules = require(ReplicatedStorage.Shared.Modules.GameRules)
	local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
	local Promise

	if isServer then
		Promise = require(ServerStorage.Server.Modules.Session.DataStore2.Promise)
	else
		Promise = require(ReplicatedStorage.Shared.Modules.Promise)
	end

	local Enum2_2 = require(ReplicatedStorage.Shared.Modules.Enum)
	local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)
	local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)

	local gameStateReplicator = ReplicatedStorage:WaitForChild("StateReplicators"):WaitForChild("GameStateReplicator")

	local v2 = { Updated = Signal.new(), Paths = {}, PlayerCountPerTeam = {}, GlobalModifiers = {} }

	local replicatorEntityFromFolder = TagReplicator.getReplicatorEntityFromFolder(gameStateReplicator)
	v2.Replicator = replicatorEntityFromFolder
	v2.State = replicatorEntityFromFolder

	replicatorEntityFromFolder:Hook(replicatorEntityFromFolder)
	replicatorEntityFromFolder:Hook(v2)
	replicatorEntityFromFolder:GetStateChangedSignal("Wave"):Connect(function(p)
		LegacyMiddleware:RunFunction(Enum2_2.HookType.OnNextWave, nil, function()
			return p
		end)
	end)

	task.defer(function()
		v2.Updated:Fire(replicatorEntityFromFolder)
	end)

	function v2.GetState()
		return Promise.resolve(replicatorEntityFromFolder)
	end

	function state.Get(p)
		return state.Replicator:Get(p)
	end

	function v2.GetTowerCount(p)
		local v3 = v2.PlayerCountPerTeam[p] or 0
		return GameRules.Get("ManualTowerLimit") or state.TowerLimits[v3] or state.TowerLimits.Max
	end

	v2.Replicator:Set("TowerLimit", 0)

	local function refreshTowerLimit(team) -- 4 equivalent calls inferred from this helper
		v2.Replicator:Set("TowerLimit", v2.GetTowerCount(team))
	end

	PlayerReplicator.GetLocalPlayer():andThen(function(p)
		p.Replicator:GetStateChangedSignal("Team"):Connect(refreshTowerLimit)
		GameRules.GetRuleChangedEvent("ManualTowerLimit"):Connect(function()
			refreshTowerLimit(p.Team) -- inferred equivalent call
		end)

		v2.Replicator:GetStateChangedSignal("TowerLimits"):Connect(function(towerLimits)
			state.TowerLimits = towerLimits
			refreshTowerLimit(p.Team) -- inferred equivalent call
		end)

		v2.Replicator:GetStateChangedSignal("PlayerCountPerTeam"):Connect(function()
			refreshTowerLimit(p.Team) -- inferred equivalent call
		end)

		refreshTowerLimit(p.Team) -- inferred equivalent call
	end)

	function v2.IsModifierEnabled(p: string): boolean
		return v2.Replicator.State.GlobalModifiersEnabled[p] == true
	end

	function v2.GetAsync(p)
		return TypedPromise.new(function(callback, _, callback2)
			local v3 = false

			callback2(function()
				v3 = true
			end)

			if v2.Replicator:Get(p) == nil then
				local v4

				repeat
					v4 = v2.Replicator:Get(p)

					if not v4 then
						task.wait()
					end
				until v4 or v3

				callback(v4)
			else
				callback(v2.Replicator:Get(p))
			end
		end)
	end

	function v2.getPath(p: number, p2: number)
		local path = v2.Paths[p][p2]
		local count = 0

		while path == nil and count < 5 do
			task.wait(0.1)
			path = v2.Paths[p][p2]
			count += 1
		end

		return path
	end

	return v2
else
	local Promise = require(ReplicatedStorage.Shared.Modules.Promise)

	state.Replicator = createLocalReplicator()
	state.State = state

	function state.GetState()
		return Promise.resolve(state.Replicator)
	end

	function state.GetAsync(p)
		return Promise.resolve(state[p])
	end

	function state.Get(p)
		return state[p]
	end

	function state.IsModifierEnabled(p: string): boolean
		return state.GlobalModifiersEnabled[p] == true
	end

	function state.SetGlobalModifierEnabled(p, p2)
		state.GlobalModifiersEnabled[p] = p2 or false
		state.Replicator:Set("GlobalModifiersEnabled", state.GlobalModifiersEnabled)
	end

	function state.GetTowerCount(p)
		local v2 = state.PlayerCountPerTeam[p] or 0
		return state.TowerLimits[v2] or state.TowerLimits.Max
	end

	return state
end