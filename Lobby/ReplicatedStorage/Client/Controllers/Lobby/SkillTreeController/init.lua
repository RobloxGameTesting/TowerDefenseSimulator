local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Cache = require(ReplicatedStorage.Client.Modules.Cache)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local EvolvedTowerUnlocksUtil = require(ReplicatedStorage.Shared.Modules.EvolvedTowerUnlocksUtil)
local SkillTree = require(script.SkillTree)
local Skills = require(ReplicatedStorage.Shared.Data.Skills)
local TowerExpUtil = require(ReplicatedStorage.Shared.Modules.TowerExpUtil)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)
local WorldCursor = require(script.WorldCursor)

local v = nil

local function _updateResearch(p: string, options)
	if not p then
		return
	end

	local v2 = {
		TowerExp = options or {}
	}

	local exp = TowerExpUtil.getExp(v2, p)
	SkillTree:UpdateResearchNodeStats(p, EvolvedTowerUnlocksUtil.getNodeLevels(v2, p), exp)
end

local function _updateSkills(p)
	for k, v2 in Enum2.SkillTreeNode do
		local node = Skills.nodes[v2]

		if not node then
			continue
		end

		SkillTree:UpdateNodeStats(k, p[k] or 0)

		local previousNode = node.previousNode

		if previousNode then
			local v3 = p[Enum2.SkillTreeNode.ToString(previousNode)] or 0
			local previousNodeLevel = node.previousNodeLevel or 1

			if v3 == 0 then
				SkillTree:UpdateNodeState(k, Enum2.SkillTileState.Locked)
				SkillTree:UpdateNodeLevelsNeeded(k, 0)
			elseif previousNodeLevel <= v3 then
				SkillTree:UpdateNodeState(k, Enum2.SkillTileState.Unlocked)
			elseif v3 < previousNodeLevel and v3 > 0 then
				SkillTree:UpdateNodeLevelsNeeded(k, v3)
			end
		else
			SkillTree:UpdateNodeState(k, Enum2.SkillTileState.Unlocked)
		end
	end
end

local SkillTreeController = {
	reset = function()
		Cache("MigratedSkills.Data"):Get():andThen(_updateSkills)
	end,
	openResearch = function(p: string)
		v = v or Cache("TowerExp")

		local research, v2 = SkillTree:OpenResearch(p)

		if not research then
			ViewController:notifyError(v2 or "Unable to open tower research.")
			return
		end

		v:Get():andThen(function(p2)
			_updateResearch(p, p2)
		end)

		ViewController:setView("TowerResearch")
	end,
	init = function()
		WorldCursor:Init()
		SkillTree:Init()

		RunService.RenderStepped:Connect(function(dt: number)
			SkillTree:Render(dt)
		end)

		local cache = Cache("MigratedSkills.Data")
		v = Cache("TowerExp")

		cache.Updated:Connect(_updateSkills)
		cache:Get():andThen(_updateSkills)
		v.Updated:Connect(function(p)
			local researchTower = SkillTree.Atoms.ResearchTower()

			if researchTower then
				_updateResearch(researchTower, p)
			end
		end)

		ViewController:onViewChange(function(p: string)
			if p == "Skills" then
				SkillTree:OpenSkills()
				SkillTree:Enable()
			elseif p == "TowerResearch" then
				SkillTree:Enable()
			else
				SkillTree:Disable()
			end
		end)
	end
}

task.spawn(SkillTreeController.init)
return SkillTreeController