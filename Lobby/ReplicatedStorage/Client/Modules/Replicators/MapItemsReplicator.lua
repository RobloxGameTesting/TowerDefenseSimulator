local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local NPCReplicator = require(script.Parent.NPCReplicator)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)
local UnitReplicator = require(script.Parent.UnitReplicator)

local items = {}

local channel = NewNetwork.Channel("MapItemsReplicate")

local function cleanupMapItem(p) -- 2 equivalent calls inferred from this helper
	local v = items[p]

	if v then
		if v.Destroy then
			v:Destroy()
		end

		items[p] = nil
	end
end

local function newMapItem(parent, object)
	local name = object:Get("Name") or parent.Name
	local asset = Asset("MapItem", name)

	local animator = asset.animator.new(parent, asset.stats, object)

	function animator.CleanUp(_)
		cleanupMapItem(parent) -- inferred equivalent call
	end

	function animator.FindTarget(_)
		local target = object:Get("Target")

		if target then
			return NPCReplicator.GetNPCFromFolder(target) or UnitReplicator.GetNPCFromFolder(target)
		end

		return nil
	end

	function animator.ReplicateAction(_, p: string, ...)
		channel:fireServer("MapItemAction", parent, p, ...)
	end

	function animator.ReplicateUnreliableAction(_, p: string, ...)
		channel:fireUnreliableServer("MapItemActionUnreliable", parent, p, ...)
	end

	items[parent] = animator

	if animator.Initialize then
		task.spawn(function()
			animator:Initialize()
		end)
	end

	return {
		Destroy = function()
			cleanupMapItem(parent) -- inferred equivalent call
		end
	}
end

TagReplicator.hook("MapItem", function(p, p2)
	return newMapItem(p.Parent, p2)
end)

Scheduler.add("MapItemsLoop", RunService.Heartbeat, function(p)
	for _, v in items do
		if not v.Step or v.runningThread then
			continue
		end

		task.spawn(function()
			v.runningThread = true
			v:Step(p)
			v.runningThread = false
		end)
	end
end)

channel:onEvent("MapItemAction", function(p, p2, ...)
	local v = items[p]
	local v2 = v and v.Executables and v.Executables[p2]

	if v2 then
		v2(...)
	end
end)

channel:onUnreliableEvent("MapItemActionUnreliable", function(p, p2, ...)
	local v = items[p]
	local v2 = v and v.Executables and v.Executables[p2]

	if v2 then
		v2(...)
	end
end)

return { items = items }