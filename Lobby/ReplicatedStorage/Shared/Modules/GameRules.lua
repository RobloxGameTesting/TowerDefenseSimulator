local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local isServer = RunService:IsServer()
local v = workspace:WaitForChild("Type").Value == "Game"

local v2 = {
	Invincible = false,
	InfiniteCash = false,
	InfiniteTowers = false,
	InfiniteConsumables = false,
	NoConsumableCooldowns = false,
	GoldenPerks = true,
	ProgressionDisabled = false,
	NoBumPenalty = false,
	GroupTax = true,
	EconomyOnHit = false,
	MusicEnabled = true,
	VoteSkipEnabled = true,
	HiddenWave = false,
	PVPEcoOnQueue = true,
	SkillsEnabled = true,
	Skills = {},
	ManualTowerLimit = nil,
	UpgradeCostMultiplier = 1,
	TowerRangeMultiplier = 1
}

local v3 = {}
local v4 = nil

local GameRules = {
	["Get"] = nil,
	["Get"] = nil,
	["Get"] = nil,
	["Get"] = nil,
	Get = function(p: string)
		return v2[p]
	end,
	GetAll = function()
		local clones = {}

		for k, clone in v2 do
			if k == "Skills" then
				clone = table.clone(clone)
			end

			clones[k] = clone
		end

		table.freeze(clones)
		return clones
	end,
	GetSkill = function(p)
		return v2.SkillsEnabled and v2.Skills[Enum2.SkillTreeNode.ToString(p)]
	end,
	SetSkill = function(p, flag: boolean)
		local skills = v2.Skills
		local str = Enum2.SkillTreeNode.ToString(p)

		if not skills then
			v2.Skills = {}
			skills = v2.Skills
		end

		if skills[str] == flag then
			return
		end

		skills[str] = flag

		if isServer and v4 then
			v4:Set("Skills", skills)
		end
	end,
	Set = function(p: string, p2)
		assert(p ~= "Skills", "Use GameRules.SetSkill to set skills")
		v3[p] = (v3[p] or 0) + 1
		v2[p] = p2

		if isServer and v4 then
			v4:Set(p, p2)
		end
	end
}

function GameRules.Override(p: string, p2)
	local v5 = GameRules.Get(p)
	GameRules.Set(p, p2)
	local v6 = v3[p]
	return function()
		if v3[p] == v6 then
			GameRules.Set(p, v5)
		end
	end
end

function GameRules.HasSkill(p)
	return v2.SkillsEnabled and v2.Skills and v2.Skills[Enum2.SkillTreeNode.ToString(p)] == true
end

function GameRules.Has(p: string): boolean
	return v2[p] == true
end

function GameRules.Changed()
	return v4.Changed
end

function GameRules.GetRuleChangedEvent(p: string)
	return v4:GetStateChangedSignal(p)
end

if not (RunService:IsRunning() and v) then
	return GameRules
end

if isServer then
	local ServerTagReplicator = require(ServerStorage.Server.Modules.ServerTagReplicator)

	for k, _ in Enum2.SkillTreeNode do
		v2.Skills[k] = true
	end

	v4 = ServerTagReplicator.new("GameRules", v2)
	v4.ReplicationFolder.Name = "GameRulesReplicator"
else
	local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)

	local gameRulesReplicator = ReplicatedStorage:WaitForChild("StateReplicators"):WaitForChild("GameRulesReplicator")

	v4 = TagReplicator.getReplicatorEntityFromFolder(gameRulesReplicator)
	v4:Hook(v2)
end

return GameRules