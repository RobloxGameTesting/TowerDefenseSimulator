local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharmUtil = require(ReplicatedStorage.Shared.Modules.CharmUtil)
local ClientAtoms = require(ReplicatedStorage.Shared.Modules.ClientAtoms)
local BossVisuals = {}

function BossVisuals.onAdded(p, _)
	if not p.Replicator then
		return
	end

	ClientAtoms.bosses(function(p2)
		return CharmUtil.set(p2, p.Replicator, p)
	end)

	return {}
end

function BossVisuals.onRemoved(p, _, _)
	if not p.Replicator then
		return
	end

	ClientAtoms.bosses(function(p2)
		return CharmUtil.deleteKey(p2, p.Replicator)
	end)
end

return BossVisuals