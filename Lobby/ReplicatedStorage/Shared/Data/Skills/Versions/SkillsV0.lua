local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Math = require(ReplicatedStorage.Shared.Modules.Utils.math)

local function costPerEV(currency: string, p: number, p2: number)
	return {
		currency = currency,
		calculate = function(p3: number)
			local v = math.floor((p * p3) ^ p2)
			return (Math.roundToNearest(v, 5))
		end
	}
end
local v = 9
local v2 = 1.78
local SkillsV0 = {
	[Enum2.SkillTreeNode.EnhancedOptics] = {
		currency = "coins",
		calculate = function(p: number)
			local v3 = math.floor((v * p) ^ v2)
			return (Math.roundToNearest(v3, 5))
		end
	}
}
local ResellValue = Enum2.SkillTreeNode.ResellValue
local v3 = 7
local v4 = 1.74
SkillsV0[ResellValue] = {
	currency = "coins",
	calculate = function(p: number)
		local v5 = math.floor((v3 * p) ^ v4)
		return (Math.roundToNearest(v5, 5))
	end
}
local Scholar = Enum2.SkillTreeNode.Scholar
local v5 = 9
local v6 = 1.85
SkillsV0[Scholar] = {
	currency = "coins",
	calculate = function(p: number)
		local v7 = math.floor((v5 * p) ^ v6)
		return (Math.roundToNearest(v7, 5))
	end
}
local Fortify = Enum2.SkillTreeNode.Fortify
local v7 = 5
local v8 = 1.425
SkillsV0[Fortify] = {
	currency = "coins",
	calculate = function(p: number)
		local v9 = math.floor((v7 * p) ^ v8)
		return (Math.roundToNearest(v9, 5))
	end
}
local Overhealing = Enum2.SkillTreeNode.Overhealing
local v9 = 8
local v10 = 1.65
SkillsV0[Overhealing] = {
	currency = "coins",
	calculate = function(p: number)
		local v11 = math.floor((v9 * p) ^ v10)
		return (Math.roundToNearest(v11, 5))
	end
}
local FightDirty = Enum2.SkillTreeNode.FightDirty
local v11 = 8
local v12 = 1.78
SkillsV0[FightDirty] = {
	currency = "coins",
	calculate = function(p: number)
		local v13 = math.floor((v11 * p) ^ v12)
		return (Math.roundToNearest(v13, 5))
	end
}
local ExtremeConditioning = Enum2.SkillTreeNode.ExtremeConditioning
local v13 = 8
local v14 = 1.7
SkillsV0[ExtremeConditioning] = {
	currency = "coins",
	calculate = function(p: number)
		local v15 = math.floor((v13 * p) ^ v14)
		return (Math.roundToNearest(v15, 5))
	end
}
local Stonks = Enum2.SkillTreeNode.Stonks
local v15 = 10
local v16 = 1.8
SkillsV0[Stonks] = {
	currency = "coins",
	calculate = function(p: number)
		local v17 = math.floor((v15 * p) ^ v16)
		return (Math.roundToNearest(v17, 5))
	end
}
local ExpandedBarracks = Enum2.SkillTreeNode.ExpandedBarracks
local v17 = 9
local v18 = 1.85
SkillsV0[ExpandedBarracks] = {
	currency = "coins",
	calculate = function(p: number)
		local v19 = math.floor((v17 * p) ^ v18)
		return (Math.roundToNearest(v19, 5))
	end
}
local SplashDamage = Enum2.SkillTreeNode.SplashDamage
local v19 = 7
local v20 = 1.78
SkillsV0[SplashDamage] = {
	currency = "coins",
	calculate = function(p: number)
		local v21 = math.floor((v19 * p) ^ v20)
		return (Math.roundToNearest(v21, 5))
	end
}
local BeefedUpMinions = Enum2.SkillTreeNode.BeefedUpMinions
local v21 = 9
local v22 = 1.7
SkillsV0[BeefedUpMinions] = {
	currency = "coins",
	calculate = function(p: number)
		local v23 = math.floor((v21 * p) ^ v22)
		return (Math.roundToNearest(v23, 5))
	end
}
local Precision = Enum2.SkillTreeNode.Precision
local v23 = 11
local v24 = 1.98
SkillsV0[Precision] = {
	currency = "coins",
	calculate = function(p: number)
		local v25 = math.floor((v23 * p) ^ v24)
		return (Math.roundToNearest(v25, 5))
	end
}
local Scavenger = Enum2.SkillTreeNode.Scavenger
local v25 = 10
local v26 = 1.85
SkillsV0[Scavenger] = {
	currency = "coins",
	calculate = function(p: number)
		local v27 = math.floor((v25 * p) ^ v26)
		return (Math.roundToNearest(v27, 5))
	end
}
local SkillAccelerator = Enum2.SkillTreeNode.SkillAccelerator
local v27 = 6
local v28 = 1.8
SkillsV0[SkillAccelerator] = {
	currency = "coins",
	calculate = function(p: number)
		local v29 = math.floor((v27 * p) ^ v28)
		return (Math.roundToNearest(v29, 5))
	end
}
local Reenforcements = Enum2.SkillTreeNode.Reenforcements
local v29 = 100
local v30 = 1.5
SkillsV0[Reenforcements] = {
	currency = "coins",
	calculate = function(p: number)
		local v31 = math.floor((v29 * p) ^ v30)
		return (Math.roundToNearest(v31, 5))
	end
}
local BiggerBudget = Enum2.SkillTreeNode.BiggerBudget
local v31 = 7
local v32 = 1.775
SkillsV0[BiggerBudget] = {
	currency = "coins",
	calculate = function(p: number)
		local v49 = math.floor((v31 * p) ^ v32)
		return (Math.roundToNearest(v49, 5))
	end
}
local Bandages = Enum2.SkillTreeNode.Bandages
local v50 = 8
local v51 = 1.685
SkillsV0[Bandages] = {
	currency = "coins",
	calculate = function(p: number)
		local v52 = math.floor((v50 * p) ^ v51)
		return (Math.roundToNearest(v52, 5))
	end
}
return SkillsV0