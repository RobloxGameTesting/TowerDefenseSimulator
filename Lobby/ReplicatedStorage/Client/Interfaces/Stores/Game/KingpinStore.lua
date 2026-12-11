local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local KingpinStore = {}

local function getDefaultBountySelection() -- 2 equivalent calls inferred from this helper
	return {
		enabled = false,
		selected = nil,
		enemyName = nil,
		reward = nil,
		canSelect = false
	}
end

KingpinStore.bountySelection = Charm.atom(getDefaultBountySelection()) -- inferred equivalent call
KingpinStore.kingpinBounties = Charm.atom({})

local function createBountyEntry(amount: number) -- 1 equivalent call inferred from this helper
	return { amount = amount }
end

function KingpinStore.setBountySelection(p)
	KingpinStore.bountySelection(p)
end

function KingpinStore.clearBountySelection()
	KingpinStore.bountySelection(getDefaultBountySelection()) -- inferred equivalent call
end

function KingpinStore.getBounty(p)
	return KingpinStore.kingpinBounties()[p]
end

function KingpinStore.hasBounty(p): boolean
	return KingpinStore.getBounty(p) ~= nil
end

function KingpinStore.createBounty(p, amount: number)
	KingpinStore.kingpinBounties(function(p2)
		local clone = table.clone(p2)
		clone[p] = createBountyEntry(amount) -- inferred equivalent call

		return clone
	end)
end

function KingpinStore.removeBounty(p)
	KingpinStore.kingpinBounties(function(p2)
		local clone = table.clone(p2)
		clone[p] = nil

		return clone
	end)
end

return KingpinStore