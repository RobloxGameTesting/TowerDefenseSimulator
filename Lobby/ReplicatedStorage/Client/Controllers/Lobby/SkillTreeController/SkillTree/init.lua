--!native
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local CameraPan = require(script.Parent.CameraPan)

local Charm = require(ReplicatedStorage.Packages.Charm)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local EvolvedTowerUnlocksUtil = require(ReplicatedStorage.Shared.Modules.EvolvedTowerUnlocksUtil)
require(ReplicatedStorage.Shared.Modules.FastSignal)
local HexCoordinate = require(script.HexTree.HexTile.HexCoordinate)
local HexTree = require(script.HexTree)
local Icons = require(ReplicatedStorage.Client.Interfaces.Icons)
local Skills = require(ReplicatedStorage.Shared.Data.Skills)
local TowerExpUtil = require(ReplicatedStorage.Shared.Modules.TowerExpUtil)
local TowerStatResolver = require(ReplicatedStorage.Shared.Modules.TowerStatResolver)

local WorldCursor = require(ReplicatedStorage.Client.Controllers.Lobby.SkillTreeController.WorldCursor)
local atom = Charm.atom
local subscribe = Charm.subscribe
local untracked = Charm.untracked

local Atmosphere = game.Lighting:FindFirstChild("Atmosphere")
local density = Atmosphere and Atmosphere.Density or 0

local SkillTree = {
	Atoms = {
		CurrentTree = atom(0),
		SelectedTile = atom(nil),
		Mode = atom("Skills"),
		ResearchTower = atom(nil)
	},
	Connections = { MouseEnter = nil, MouseLeave = nil, Activated = nil },
	PreviousMusic = "",
	BackgroundPart = Instance.new("Part"),
	Trees = {},
	ResearchTreeIndices = {},
	ResearchNodeData = {},
	NextResearchTreeIndex = 2,
	Enabled = false,
	RequestedTree = 1
}

local function toAssetId(value) -- 2 equivalent calls inferred from this helper
	if typeof(value) == "number" then
		return `rbxassetid://{value}`
	end

	return value
end

local function getPathLaneCoordinate(p: number, p2: number, p3: number) -- 1 equivalent call inferred from this helper
	local v = math.max(p2 - p, 0)

	if p3 == 1 then
		return HexCoordinate.new(p + v, -1)
	elseif p3 == 2 then
		return HexCoordinate.new(p - 1 + v, 1)
	end

	return HexCoordinate.new(p + v, p3 - 1)
end

local function getResearchCoordinate(defaultUnlockedThrough: number, level: number, path: number?, node)
	local coordinate = node and (node.Coordinate or node.Coordinates or node.HexCoordinate)

	if typeof(coordinate) == "table" then
		local q = coordinate.q or coordinate.Q or coordinate[1]
		local r = coordinate.r or coordinate.R or coordinate[2]

		if typeof(q) == "number" and typeof(r) == "number" then
			return HexCoordinate.new(q, r)
		end
	end

	if path and path > 0 then
		return getPathLaneCoordinate(defaultUnlockedThrough, level, path)
	end

	return HexCoordinate.new(level, 0)
end

local function getDefaultResearchNodeId(i: number, i2: number?) -- 2 equivalent calls inferred from this helper
	return `__DefaultUpgrade{EvolvedTowerUnlocksUtil.getUpgradeId(i, i2)}`
end

local function getUpgradePathCount(p: string, i: number)
	local upgradeStats = EvolvedTowerUnlocksUtil.getUpgradeStats(p, i)

	if typeof(upgradeStats) ~= "table" then
		return 0
	end

	local maxValue = 0

	for k, upgradeStat in upgradeStats do
		if not (typeof(k) == "number" and typeof(upgradeStat) == "table" and (upgradeStat.Title ~= nil or upgradeStat.Stats ~= nil)) then
			continue
		end

		maxValue = math.max(maxValue, k)
	end

	return if maxValue > 0 then maxValue else 1
end

local function getDeltaTable(pathStats, pathStats2)
	local deltaTable = {}

	for k, item in pathStats2 do
		if type(item) == "table" then
			local v = pathStats[k]

			if type(v) == "table" then
				local v2 = getDeltaTable(v, item)

				if next(v2) then
					deltaTable[k] = v2
				end
			else
				deltaTable[k] = item
			end
		elseif pathStats[k] ~= item then
			deltaTable[k] = item
		end
	end

	return deltaTable
end

local function getPathStats(default, p: number, p2: number?)
	local v = {}
	TowerStatResolver.mergeStats(v, default.Defaults)

	if p < 1 then
		return v, nil, false
	end

	local v2 = false
	local v3 = nil

	for i = 1, p do
		v3 = default.Upgrades[i]

		if v3 and v3[1] then
			if p2 then
				v3 = v3[p2]
			else
				v3 = nil
			end

			v2 = true
		end

		if not v3 then
			return nil, nil, v2
		end

		TowerStatResolver.mergeStats(v, v3.Stats)
	end

	return v, v3, v2
end

local function processUpgradeText(value: string) -- 4 equivalent calls inferred from this helper
	return (value:gsub("<[^>]+>", ""):gsub("%-%>", "→"):gsub(">", "→"))
end

local function getResearchUpgradeStats(p: string, p2: number, p3: number?)
	local towerStats = EvolvedTowerUnlocksUtil.getTowerStats(p)
	local default = towerStats and towerStats.Stats and towerStats.Stats.Default

	if typeof(default) ~= "table" then
		return {}
	end

	local pathStats, _, v = getPathStats(default, p2 - 1, p3)
	local pathStats2, v2, v3 = getPathStats(default, p2, p3)

	if p3 and p3 > 1 and not (v or v3) or not (pathStats and pathStats2 and v2) then
		return {}
	end

	local deltaTable = getDeltaTable(pathStats, pathStats2)
	local result = {}

	if deltaTable.Detections and next(deltaTable.Detections) then
		for k, detection in deltaTable.Detections do
			local v4

			if type(k) == "string" then
				v4 = string.gsub(k, "Detection$", "")
			else
				v4 = Enum2.Modifier.ToString(k) or ""
			end

			local icon = Icons[v4]

			if detection == true and icon then
				table.insert(result, { Icon = icon, Text = `{v4} Detection` })
			end
		end
	end

	for k, v4 in deltaTable do
		local typeName = typeof(v4)

		if not (typeName ~= "table" and typeName ~= "boolean") then
			continue
		end

		local icon = Icons[k]

		if not icon then
			continue
		end

		local pathStat = pathStats[k]
		local v5

		if pathStat == nil then
			v5 = tostring(v4)
		else
			v5 = `{pathStat} → {v4}`
		end

		table.insert(result, { Icon = icon, Text = processUpgradeText(v5) }) -- inferred equivalent call
	end

	if pathStats2.Extras then
		for _, extra in pathStats2.Extras do
			table.insert(result, { Text = processUpgradeText(extra) }) -- inferred equivalent call
		end
	end

	if not v2.Tooltips then
		return result
	end

	for _, tooltip in v2.Tooltips do
		local v4 = {
			Text = processUpgradeText(tooltip.ButtonText), -- inferred equivalent call
			Expand = {}
		}

		for _, v5 in tooltip.Content do
			if v5.Text then
				table.insert(v4.Expand, processUpgradeText(v5.Text)) -- inferred equivalent call
			end
		end

		table.insert(result, v4)
	end

	return result
end

local function makeResearchSkillData(towerName: string, k: string, node)
	local upgradeStats = EvolvedTowerUnlocksUtil.getUpgradeStats(towerName, node.Level, node.Path)
	local requiredTowerLevel = node.RequiredTowerLevel or node.Level
	local towerDisplayName = EvolvedTowerUnlocksUtil.getTowerDisplayName(towerName)
	local upgradeId = EvolvedTowerUnlocksUtil.getUpgradeId(node.Level, node.Path)

	local researchSkillData = {
		mode = "Research",
		nodeId = k,
		towerName = towerName,
		upgradeLevel = node.Level,
		upgradePath = node.Path,
		requiredTowerLevel = requiredTowerLevel,
		upgradeStats = getResearchUpgradeStats(towerName, node.Level, node.Path),
		icon = toAssetId(node.Icon or upgradeStats and upgradeStats.Image), -- inferred equivalent call
		displayName = 0,
		category = 0,
		skillLevelCap = 1,
		previousNode = 0,
		previousNodeLevel = 0,
		costPerLevel = 0,
		valuePerLevel = 0,
		displayText = 0,
		description = 0
	}
	local displayName = node.DisplayName

	if not displayName then
		if upgradeStats then
			displayName = upgradeStats.Title or upgradeId
		else
			displayName = upgradeId
		end
	end

	researchSkillData.displayName = displayName
	researchSkillData.category = Enum2.SkillTreeCategory.Strategy

	researchSkillData.previousNode = node.PreviousNode
	researchSkillData.previousNodeLevel = requiredTowerLevel
	function researchSkillData.costPerLevel()
		return { currency = "coins", amount = requiredTowerLevel }
	end

	function researchSkillData.valuePerLevel(p: number)
		return p
	end

	function researchSkillData.displayText(p: number)
		return (tostring(p))
	end

	function researchSkillData.description()
		return `Unlocks {upgradeId} for {towerDisplayName}. Earn Tower EXP to reach Level {requiredTowerLevel}.`
	end

	return researchSkillData
end

local function makeDefaultResearchSkillData(towerName: string, defaultResearchNodeId: string, i: number, upgradePath: number?)
	local upgradeStats = EvolvedTowerUnlocksUtil.getUpgradeStats(towerName, i, upgradePath)
	local towerDisplayName = EvolvedTowerUnlocksUtil.getTowerDisplayName(towerName)
	local upgradeId = EvolvedTowerUnlocksUtil.getUpgradeId(i, upgradePath)

	local defaultResearchSkillData = {
		mode = "Research",
		nodeId = defaultResearchNodeId,
		towerName = towerName,
		upgradeLevel = i,
		upgradePath = upgradePath,
		requiredTowerLevel = 0,
		defaultUnlocked = true,
		upgradeStats = getResearchUpgradeStats(towerName, i, upgradePath),
		icon = 0,
		displayName = 0,
		category = -1,
		skillLevelCap = 1,
		previousNodeLevel = 1,
		costPerLevel = 0,
		valuePerLevel = 0,
		displayText = 0,
		description = 0
	}
	local image = upgradeStats and upgradeStats.Image
	image = toAssetId(image) -- inferred equivalent call
	defaultResearchSkillData.icon = image
	defaultResearchSkillData.displayName = upgradeStats and upgradeStats.Title or `Upgrade {upgradeId}`

	function defaultResearchSkillData.costPerLevel()
		return { currency = "coins", amount = 0 }
	end

	function defaultResearchSkillData.valuePerLevel(p: number)
		return p
	end

	function defaultResearchSkillData.displayText(p: number)
		return (tostring(p))
	end

	function defaultResearchSkillData.description()
		return `{towerDisplayName} upgrade {upgradeId} is available by default.`
	end

	return defaultResearchSkillData
end

local function makeResearchRootSkillData(towerName: string, defaultUnlockedThrough: number)
	local towerDisplayName = EvolvedTowerUnlocksUtil.getTowerDisplayName(towerName)

	return {
		mode = "Research",
		nodeId = "__ResearchRoot",
		towerName = towerName,
		requiredTowerLevel = 0,
		defaultUnlocked = true,
		displayName = "Base Tower",
		category = -1,
		skillLevelCap = 1,
		previousNodeLevel = 1,
		costPerLevel = function()
			return { currency = "coins", amount = 0 }
		end,
		valuePerLevel = function(p: number)
			return p
		end,
		displayText = function(p: number)
			return (tostring(p))
		end,
		description = function()
			return `{towerDisplayName} upgrade tiers 0-{defaultUnlockedThrough} are available by default.`
		end
	}
end

local function getResearchUnlockProgress(p: string, p2: number, p3: number)
	if p3 <= 0 then
		return 1
	end

	local totalExpForLevel = TowerExpUtil.getTotalExpForLevel(p, p3)

	if totalExpForLevel and not (totalExpForLevel <= 0) then
		return (math.clamp(p2 / totalExpForLevel, 0, 1))
	end

	return 0
end

function SkillTree:Init()
	self:_generateTree()
	self:_initializeBackground()
	self:_initializeSubscriptions()
	self:_initializeUserInput()
end

function SkillTree:Enable()
	if self.Enabled then
		return
	end

	self.Enabled = true

	WorldCursor:Enable()
	CameraPan:Enable()
	self:_setLevel(self.RequestedTree)

	self.PreviousMusic = workspace.Music.Value
	workspace.Music.Value = "Matchmaking"

	Atmosphere = game.Lighting:FindFirstChild("Atmosphere")

	if Atmosphere then
		TweenService:Create(Atmosphere, TweenInfo.new(1, Enum.EasingStyle.Exponential), {
			Density = 0
		}):Play()
	end

	local function fetchTile(p)
		if not p then
			return nil
		end

		local name = p.Name
		local v = untracked(self.Atoms.CurrentTree)
		local tree = self.Trees[v]
		local tile = tree.Tiles[name]

		if tile then
			return tile, tree
		end

		return nil
	end

	self.Connections.MouseEnter = WorldCursor.Events.MouseEnter:Connect(function(p)
		local v

		if p then
			local name = p.Name
			local v2 = untracked(self.Atoms.CurrentTree)
			v = self.Trees[v2].Tiles[name] or nil
		end

		if not v then
			return
		end

		v:SetHovering(true)
	end)

	self.Connections.MouseLeave = WorldCursor.Events.MouseLeave:Connect(function(p)
		local v

		if p then
			local name = p.Name
			local v2 = untracked(self.Atoms.CurrentTree)
			v = self.Trees[v2].Tiles[name] or nil
		end

		if not v then
			return
		end

		v:SetHovering(false)
	end)

	self.Connections.MouseDown = WorldCursor.Events.MouseDown:Connect(function(p)
		local v

		if p then
			local name = p.Name
			local v2 = untracked(self.Atoms.CurrentTree)
			v = self.Trees[v2].Tiles[name] or nil
		end

		if not v then
			return
		end

		v:SetHeldDown(true)
	end)

	self.Connections.MouseUp = WorldCursor.Events.MouseUp:Connect(function(p)
		local v

		if p then
			local name = p.Name
			local v2 = untracked(self.Atoms.CurrentTree)
			v = self.Trees[v2].Tiles[name] or nil
		end

		if not v then
			return
		end

		v:SetHeldDown(false)
	end)

	local v = nil
	self.Connections.Activated = WorldCursor.Events.Activated:Connect(function(p)
		local function unselectTile()
			local v2 = untracked(self.Atoms.SelectedTile)
			local v3 = untracked(CameraPan.Atoms.LastDragTick)
			local v4 = untracked(CameraPan.Atoms.DownInputTick)
			local v5 = untracked(CameraPan.Atoms.UpInputTick)
			local v6 = tick() - v3 > 0.15
			local v7 = v5 - v4 < 0.1

			if v6 and not v7 then
				return
			end

			local hexTileFromMesh = v2 and self:GetHexTileFromMesh(v2)

			if hexTileFromMesh then
				hexTileFromMesh:SetSelected(false)
			end

			self.Atoms.SelectedTile(nil)
			v = nil
		end

		local v2

		if p then
			local name = p.Name
			local v3 = untracked(self.Atoms.CurrentTree)
			v2 = self.Trees[v3].Tiles[name] or nil
		end

		if not v2 then
			unselectTile()
		elseif not v2:IsHovering() then
			unselectTile()
		elseif v2:Select() then
			v = nil
			self.Atoms.SelectedTile(nil)
		else
			if v then
				v:SetSelected(false)
			end

			self.Atoms.SelectedTile(v2.Mesh)

			v = v2
		end
	end)
end

function SkillTree:Disable()
	if not self.Enabled then
		return
	end

	self.Enabled = false

	local v = untracked(self.Atoms.SelectedTile)

	if v then
		self:GetHexTileFromMesh(v):SetSelected(false)
	end

	self.Atoms.SelectedTile(nil)

	WorldCursor:Disable()
	CameraPan:Disable()
	self:_setLevel(0)

	workspace.Music.Value = self.PreviousMusic

	local atmosphere = game.Lighting:FindFirstChild("Atmosphere")

	if atmosphere then
		TweenService:Create(atmosphere, TweenInfo.new(1, Enum.EasingStyle.Exponential), {
			Density = density
		}):Play()
	end

	for _, connection in self.Connections do
		connection:Disconnect()
	end
end

function SkillTree:Render(...)
	debug.profilebegin("SkillTree")

	for _, tree in self.Trees do
		tree:Render(...)
	end

	debug.profileend()
end

function SkillTree:OpenSkills()
	self.Atoms.Mode("Skills")
	self.Atoms.ResearchTower(nil)
	self.RequestedTree = 1
	self:DeselectTile()

	if self.Enabled then
		self:_setLevel(1)
	end
end

function SkillTree:OpenResearch(p: string)
	local researchTree, v = self:_generateResearchTree(p)

	if not researchTree then
		return false, v
	end

	self.Atoms.Mode("Research")
	self.Atoms.ResearchTower(p)
	self.RequestedTree = researchTree
	self:DeselectTile()

	if self.Enabled then
		self:_setLevel(researchTree)
	end

	return true, nil
end

function SkillTree.UpdateNodeState(p, p2: string, p3)
	local tile = p.Trees[1].Tiles[Enum2.SkillTreeNode[p2]]

	if tile then
		tile:SetState(p3)
	else
		warn("Tried to update state for missing tile:", p2)
	end
end

function SkillTree.UpdateNodeLevelsNeeded(p, p2: string, p3: number)
	local tile = p.Trees[1].Tiles[Enum2.SkillTreeNode[p2]]

	if tile then
		tile:SetLevelsNeeded(p3)
	else
		warn("Tried to update levels needed for missing tile:", p2)
	end
end

function SkillTree.UpdateNodeStats(p, p2: string, p3: number)
	local tree = p.Trees[1]
	local v = Enum2.SkillTreeNode[p2]
	local tile = tree.Tiles[v]

	if not tile then
		warn("Tried to update stats for missing tile:", p2)
		return
	end

	local node = Skills.nodes[v]
	local costPerLevel = node.costPerLevel(p3 + 1)

	tile:SetSkillcap(node.skillLevelCap)
	tile:SetLevel(p3)
	tile:SetPrice((math.floor(costPerLevel.amount)))
	tile:SetSkillPointCost((math.floor(costPerLevel.amount)))
	tile:SetSkillPriceNumber((math.floor(costPerLevel.amount)))
end

function SkillTree.UpdateResearchNodeStats(data, p: string, p2, p3: number)
	local researchTreeIndice = data.ResearchTreeIndices[p]
	local v = researchTreeIndice and data.Trees[researchTreeIndice]
	local v2 = data.ResearchNodeData[p]

	if not (v and v2) then
		return
	end

	for k, v3 in v2 do
		local tile = v.Tiles[k]

		if not tile then
			continue
		end

		local requiredTowerLevel = v3.requiredTowerLevel or 1
		local v4 = v3.defaultUnlocked and 1 or p2[k] or 0
		local v5 = v4 > 0
		local v6

		if v5 or requiredTowerLevel <= 0 then
			v6 = 1
		else
			local totalExpForLevel = TowerExpUtil.getTotalExpForLevel(p, requiredTowerLevel)
			v6 = (not totalExpForLevel or totalExpForLevel <= 0) and 0 or math.clamp(p3 / totalExpForLevel, 0, 1)
		end

		tile:SetSkillcap(v3.skillLevelCap or 1)
		tile:SetPrice(requiredTowerLevel)
		tile:SetSkillPointCost(0)
		tile:SetSkillPriceNumber(requiredTowerLevel)
		tile:SetLevelsNeeded(v6)
		tile:SetLevel(v4)
		local v7

		if v5 then
			v7 = Enum2.SkillTileState.Unlocked
		else
			v7 = Enum2.SkillTileState.Locked
		end

		tile:SetState(v7)
	end
end

function SkillTree:GetHexTileFromMesh(p)
	local v = untracked(self.Atoms.CurrentTree)
	local tree = self.Trees[v]

	if not tree then
		return nil
	end

	local tileIndexFromMesh = tree:GetTileIndexFromMesh(p)
	return tree.Tiles[tileIndexFromMesh]
end

function SkillTree.GetSkillDataForNode(p, p2)
	local v = untracked(p.Atoms.CurrentTree)
	local tree = p.Trees[v]
	local v2 = tree and tree.Tiles[p2]

	return v2 and v2.SkillData or Skills.nodes[p2]
end

function SkillTree:DeselectTile()
	local v = untracked(self.Atoms.SelectedTile)

	local hexTileFromMesh = v and self:GetHexTileFromMesh(v)

	if hexTileFromMesh then
		hexTileFromMesh:SetSelected(false)
	end

	self.Atoms.SelectedTile(nil)
end

function SkillTree:_setLevel(p: number)
	self.Atoms.CurrentTree(p)
end

function SkillTree:_generateTree()
	local skillTreeNode = Enum2.SkillTreeNode

	local v = {
		[skillTreeNode.EnhancedOptics] = HexCoordinate.new(-1, 1),
		[skillTreeNode.SplashDamage] = HexCoordinate.new(-2, 2),
		[skillTreeNode.FightDirty] = HexCoordinate.new(-3, 2),
		[skillTreeNode.Precision] = HexCoordinate.new(-3, 3),
		[skillTreeNode.ResellValue] = HexCoordinate.new(-1, 0),
		[skillTreeNode.BiggerBudget] = HexCoordinate.new(-1, -1),
		[skillTreeNode.Stonks] = HexCoordinate.new(-2, -1),
		[skillTreeNode.Scavenger] = HexCoordinate.new(-2, -2),
		[skillTreeNode.SkillAccelerator] = HexCoordinate.new(0, 0),
		[skillTreeNode.Scholar] = HexCoordinate.new(1, 0),
		[skillTreeNode.ExpandedBarracks] = HexCoordinate.new(0, 1),
		[skillTreeNode.Reenforcements] = HexCoordinate.new(0, 2),
		[skillTreeNode.Fortify] = HexCoordinate.new(0, -1),
		[skillTreeNode.Overhealing] = HexCoordinate.new(1, -1),
		[skillTreeNode.Bandages] = HexCoordinate.new(2, -2),
		[skillTreeNode.ExtremeConditioning] = HexCoordinate.new(3, -2),
		[skillTreeNode.BeefedUpMinions] = HexCoordinate.new(4, -3)
	}

	local v2 = HexCoordinate.new(0, 0)
	local v3 = HexTree.new(self.Atoms, v2.q, v2.r, v)

	self.Trees[1] = v3

	for k, _ in v do
		v3.Tiles[k]:SetState(Skills.nodes[k].previousNode == nil and Enum2.SkillTileState.Unlocked or Enum2.SkillTileState.Locked)
	end
end

function SkillTree:_generateResearchTree(towerName: string)
	local researchTreeIndice = self.ResearchTreeIndices[towerName]

	if researchTreeIndice then
		return researchTreeIndice, nil
	end

	local unlockTree = EvolvedTowerUnlocksUtil.getUnlockTree(towerName)

	if not unlockTree then
		return nil, "This tower does not have a research tree."
	end

	local defaultUnlockedThrough = unlockTree.DefaultUnlockedThrough or 0
	local v = { __ResearchRoot = HexCoordinate.new(0, 0) }

	local v2 = {
		__ResearchRoot = makeResearchRootSkillData(towerName, defaultUnlockedThrough)
	}

	for i = 1, defaultUnlockedThrough do
		local upgradePathCount = getUpgradePathCount(towerName, i)

		if upgradePathCount == 0 then
			continue
		end

		if upgradePathCount == 1 then
			local defaultResearchNodeId = getDefaultResearchNodeId(i) -- inferred equivalent call
			v[defaultResearchNodeId] = HexCoordinate.new(i, 0)
			v2[defaultResearchNodeId] = makeDefaultResearchSkillData(towerName, defaultResearchNodeId, i, nil)
		else
			for j = 1, upgradePathCount do
				local defaultResearchNodeId = getDefaultResearchNodeId(i, j) -- inferred equivalent call
				local v3

				if j and j > 0 then
					v3 = getPathLaneCoordinate(defaultUnlockedThrough, i, j) -- inferred equivalent call
				else
					v3 = HexCoordinate.new(i, 0)
				end

				v[defaultResearchNodeId] = v3

				v2[defaultResearchNodeId] = makeDefaultResearchSkillData(towerName, defaultResearchNodeId, i, j)
			end
		end
	end

	for k, node in unlockTree.Nodes do
		v[k] = getResearchCoordinate(defaultUnlockedThrough, node.Level, node.Path, node)
		v2[k] = makeResearchSkillData(towerName, k, node)
	end

	local nextResearchTreeIndex = self.NextResearchTreeIndex
	self.NextResearchTreeIndex += 1

	local v3 = HexTree.new(self.Atoms, 0, 0, v, v2)
	self.Trees[nextResearchTreeIndex] = v3
	self.ResearchTreeIndices[towerName] = nextResearchTreeIndex
	self.ResearchNodeData[towerName] = v2

	for k, v4 in v2 do
		local tile = v3.Tiles[k]

		if not tile then
			continue
		end

		tile:SetSkillcap(v4.skillLevelCap or 1)
		tile:SetPrice(v4.requiredTowerLevel or 0)
		tile:SetSkillPointCost(0)
		tile:SetSkillPriceNumber(v4.requiredTowerLevel or 0)
		local v5

		if v4.defaultUnlocked then
			v5 = Enum2.SkillTileState.Unlocked
		else
			v5 = Enum2.SkillTileState.Locked
		end

		tile:SetState(v5)

		tile:SetLevel(v4.defaultUnlocked and 1 or 0)
	end

	return nextResearchTreeIndex, nil
end

function SkillTree:_initializeBackground()
	self.BackgroundPart.Size = Vector3.new(2048, 1, 2048)
	self.BackgroundPart.Material = Enum.Material.Neon
	self.BackgroundPart.Color = Color3.fromRGB(50, 50, 50)
	self.BackgroundPart.Position = Vector3.new(0, -1100, 0)
	self.BackgroundPart.Anchored = true
	self.BackgroundPart.Parent = workspace
	self.BackgroundPart.Name = "SkillTreeBackground"

	local clone = ReplicatedStorage.Assets.Effects.Client.SkillTreeBackgroundVFX:Clone()
	clone.Parent = self.BackgroundPart
end

function SkillTree:_initializeSubscriptions()
	subscribe(self.Atoms.CurrentTree, function(p, p2)
		if p > 0 then
			self.Trees[p]:SetActive(true)
		end

		if p2 and p2 > 0 then
			self.Trees[p2]:SetActive(false)
		end
	end)
end

function SkillTree:_initializeUserInput() end

return SkillTree