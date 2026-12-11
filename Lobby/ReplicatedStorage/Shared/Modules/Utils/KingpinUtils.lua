local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

local KingpinUtils = {}

function KingpinUtils.hasOwner(data): boolean
	if data.Owner ~= nil or (data.OwnerId ~= nil or data.OwnerName ~= nil) then
		return true
	end

	local replicator = data.Replicator

	return replicator ~= nil and (replicator:Get("OwnerId") ~= nil or replicator:Get("OwnerName") ~= nil)
end

function KingpinUtils.getReplicatorFolder(p)
	local replicator = p.Replicator

	if RunService:IsServer() then
		return if replicator then replicator.ReplicationFolder else nil
	else
		if replicator and replicator.Folder then
			return replicator.Folder
		end

		local folderPointer = p.FolderPointer

		if folderPointer and folderPointer.Value and folderPointer.Value:IsA("Folder") then
			return folderPointer.Value
		end

		return nil
	end
end

function KingpinUtils.getTargetCashReward(p)
	if typeof(p.Reward) == "number" then
		return p.Reward
	end

	local stats = p.Stats

	if not stats then
		return 0
	end

	local reward = stats.Reward
	local v = stats.Difficulty and stats.Difficulty[GameState.Difficulty]

	if v and v.Reward ~= nil then
		reward = v.Reward
	end

	local v2 = 5

	if typeof(reward) == "number" then
		v2 = reward
	else
		v2 = typeof(reward) == "table" and reward[GameState.Difficulty] or v2
	end

	local selected = stats.RewardPerGamemode and stats.RewardPerGamemode[GameState.GameMode]

	if not selected or stats.IgnoreRewardPerGamemode then
		return v2
	end

	if typeof(selected) == "number" then
		return selected
	end

	return typeof(selected) == "table" and selected[GameState.Difficulty] or v2
end

function KingpinUtils.getBountyRewardFromTarget(p, p2)
	local bountyCashRewardMult = p2.BountyCashRewardMult

	if not bountyCashRewardMult then
		return 0
	end

	local v = math.max(GameState.PlayerCount or 1, 1)

	local v2 = math.ceil(KingpinUtils.getTargetCashReward(p) / v * bountyCashRewardMult)
	local bountyRewardCap = p2.BountyRewardCap

	if bountyRewardCap and bountyRewardCap > 0 then
		return (math.min(v2, bountyRewardCap))
	end

	return v2
end

function KingpinUtils.isTargetInRange(p, p2, p3: number): boolean
	local position, position2

	if RunService:IsServer() then
		position = p.Position or p.Model and p.Model:GetPivot().Position
		position2 = p2.Position or p2.Model and p2.Model:GetPivot().Position
	else
		if p.Model then
			position = p.Model:GetPivot().Position
		else
			position = p.Position
		end

		if p2.Model then
			position2 = p2.Model:GetPivot().Position
		else
			position2 = p2.Position
		end
	end

	if position and position2 then
		return ((position - position2) * Vector3.new(1, 0, 1)).Magnitude <= p3
	end

	return false
end

return KingpinUtils