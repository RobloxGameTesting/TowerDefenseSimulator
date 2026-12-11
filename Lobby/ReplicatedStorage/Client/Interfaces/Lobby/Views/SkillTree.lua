local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Controllers = ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers

require(ReplicatedStorage.Client.Controllers.Lobby.SkillTreeController.CameraPan)
local Charm = require(ReplicatedStorage.Packages.Charm)
require(ReplicatedStorage.Shared.Modules.Enum)
local EvolvedTowerUnlocksUtil = require(ReplicatedStorage.Shared.Modules.EvolvedTowerUnlocksUtil)
require(ReplicatedStorage.Client.Interfaces.Icons)
local Network = require(ReplicatedStorage.Shared.UI.Network)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)
local SkillTree = require(ReplicatedStorage.Client.Controllers.Lobby.SkillTreeController.SkillTree)
require(ReplicatedStorage.Shared.Data.Skills)
require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)
local ViewController = require(Controllers.ViewController)

local WorldCursor = require(ReplicatedStorage.Client.Controllers.Lobby.SkillTreeController.WorldCursor)
local useAtom = require(ReplicatedStorage.Client.Interfaces.Hooks.useAtom)
local useAtomBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useAtomBinding)
local useCache = require(ReplicatedStorage.Client.Interfaces.Hooks.useCache)
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)

local createElement = React.createElement
local useCallback = React.useCallback
local useBinding = React.useBinding
local useEffect = React.useEffect
local useState = React.useState
local useMemo = React.useMemo

local untracked = Charm.untracked

local SkillTreeWindow = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.SkillTreeWindow)
local SkillsUtil = require(ReplicatedStorage.Shared.Modules.SkillsUtil)
local TowerExpUtil = require(ReplicatedStorage.Shared.Modules.TowerExpUtil)
local channel = Network.Channel("Shop")

local function isViewEnabled(): boolean -- 2 equivalent calls inferred from this helper
	local currentView = ViewController:getCurrentView()
	return currentView == "" or currentView == "Skills" or currentView == "TowerResearch"
end

return function()
	local skillEnum = useAtomBinding(WorldCursor.Atoms.SkillEnum)
	local hoverObject = useAtomBinding(WorldCursor.Atoms.Object)
	local mode = useAtom(SkillTree.Atoms.Mode)
	local researchTower = useAtom(SkillTree.Atoms.ResearchTower)

	local v = useCache("MigratedSkills.Refunds", 0)
	local userSkillPoints = useCache("Values.SkillCredits", 0)
	local v2 = useCache("MigratedSkills.Data", {})
	local towerExp = useCache("TowerExp", {})

	local refundUpfrontCost = SkillsUtil.getRefundUpfrontCost(v)
	local researchTowerDisplayName = useMemo(function()
		return researchTower and EvolvedTowerUnlocksUtil.getTowerDisplayName(researchTower) or nil
	end, { researchTower })
	local buyAllTowerLevelsProductId = useMemo(function()
		return researchTower and TowerExpUtil.getBuyAllLevelsProductId(researchTower) or nil
	end, { researchTower })
	local showBuyAllTowerLevelsButton = useMemo(function(): boolean
		if
			mode ~= "Research"
			or not researchTower
			or (type(buyAllTowerLevelsProductId) ~= "number" or buyAllTowerLevelsProductId <= 0)
		then
			return false
		end

		local maxLevel = TowerExpUtil.getMaxLevel(researchTower)

		if maxLevel then
			return TowerExpUtil.getLevel({ TowerExp = towerExp }, researchTower) < maxLevel
		end

		return false
	end, { mode, researchTower, towerExp, buyAllTowerLevelsProductId })
	local refundSkillPoints = useMemo(function()
		return SkillsUtil.getRefund(v2)
	end, { v2 })
	local resetWindowVisible, v3 = useBinding(false)
	local state, setState = useState(function()
		return isViewEnabled() -- inferred equivalent call
	end)

	useEffect(function()
		return (ViewController:onViewChange(function(_)
			setState(isViewEnabled()) -- inferred equivalent call
		end))
	end, {})

	useReactBindings(function(p)
		if p then
			WorldCursor:Disable()
		else
			WorldCursor:Enable()
		end
	end, { resetWindowVisible })

	useReactBindings(function(p)
		if p then
			SkillTree:DeselectTile()
		end
	end, { resetWindowVisible })

	local function onExitActivated()
		ViewController:setView("Hotbar")
	end

	local function onResetActivated()
		v3(true)
	end

	local function onPurchaseSkill()
		local v4 = untracked(SkillTree.Atoms.SelectedTile)

		if not v4 then
			return
		end

		local hexTileFromMesh = SkillTree:GetHexTileFromMesh(v4)

		if not hexTileFromMesh then
			return
		end

		local v5, v6 = NewNetwork.Channel("Skills"):invokeServer("Purchase", hexTileFromMesh.SkillEnum)

		if not v5 then
			ViewController:notifyError(v6)

			return
		end

		local v7 = untracked(SkillTree.Atoms.CurrentTree)
		SkillTree.Trees[v7]:RippleFromTile_Distance(hexTileFromMesh, false)
		hexTileFromMesh:PlayUnlockAnimation()
	end

	local function onRefundSkills()
		local v4, v5 = NewNetwork.Channel("Skills"):invokeServer("Refund")

		v3(false)

		if not v4 then
			ViewController:notifyError(v5)

			return
		end

		local v6 = untracked(SkillTree.Atoms.CurrentTree)
		local tree = SkillTree.Trees[v6]

		tree:RippleFromTile_Distance(tree:GetTileAt(0, 0), true)
	end

	local function onBuyAllTowerLevels()
		if not researchTower then
			return
		end

		local v4, v5 = channel:InvokeServer("PromptBuyAllTowerLevels", researchTower)

		if not v4 then
			ViewController:notifyError(v5)
		end
	end

	return createElement(SkillTreeWindow, {
		Visible = state,
		SkillData = mode == "Research" and {} or v2,
		Mode = mode,
		ResearchTower = researchTower,
		ResearchTowerDisplayName = researchTowerDisplayName,
		ShowResetButton = mode ~= "Research",
		ResetWindowVisible = resetWindowVisible,
		exitClicked = onExitActivated,
		setResetWindowClosed = function()
			v3(false)
		end,
		resetClicked = onResetActivated,
		onPurchaseSkill = onPurchaseSkill,
		onRefundSkills = onRefundSkills,
		onBuyAllTowerLevels = onBuyAllTowerLevels,
		ShowBuyAllTowerLevelsButton = showBuyAllTowerLevelsButton,
		BuyAllTowerLevelsProductId = buyAllTowerLevelsProductId,
		SkillEnum = skillEnum,
		HoverObject = hoverObject,
		SelectedTile = SkillTree.Atoms.SelectedTile,
		userSkillPoints = userSkillPoints,
		refundSkillPoints = refundSkillPoints,
		refundCost = refundUpfrontCost
	})
end