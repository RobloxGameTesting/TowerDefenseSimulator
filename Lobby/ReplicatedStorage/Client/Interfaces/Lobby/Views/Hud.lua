local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")

local Controllers = ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers
local Components = ReplicatedStorage.Client.Interfaces.Lobby.Components
local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local ClientAtoms = require(ReplicatedStorage.Shared.Modules.ClientAtoms)
local Experience = require(ReplicatedStorage.Shared.Modules.Experience)
local PartyStore = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.PartyStore)
local Quill = require(ReplicatedStorage.Packages.Quill)
local atoms = Quill.atoms
local React = require(ReplicatedStorage.Shared.UI.React)
local ViewController = require(Controllers.ViewController)
local useAtom = require(ReplicatedStorage.Client.Interfaces.Hooks.useAtom)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)

local useCache = require(Hooks.useCache)

local Hud = require(Components.Hud)

local createElement = React.createElement
local useCallback = React.useCallback
local useEffect = React.useEffect
local useState = React.useState
local useMemo = React.useMemo

local function showCurrencies(): boolean -- 2 equivalent calls inferred from this helper
	return ViewController:getCurrentView() == "Skills"
end

local function isViewEnabled(): boolean -- 2 equivalent calls inferred from this helper
	local currentView = ViewController:getCurrentView()
	return currentView == "" or currentView == "Hotbar"
end

local function useParty()
	local v = useCharmSelector(PartyStore.getState, function(p)
		return p.party
	end)

	local members = useMemo(function()
		return v and v.players or {}
	end, { v })

	return { members = members, leader = members[1] }
end

return function()
	local v = useAtom(ClientAtoms.elevatorAtom) == nil
	local v2 = useAtom(atoms.inDialogMode)

	local state, setState = useState(function()
		return showCurrencies() -- inferred equivalent call
	end)

	local state2, setState2 = useState(function()
		return isViewEnabled() -- inferred equivalent call
	end)

	local achievements = useCache("Achievements", {})
	local coins = useCache("Values.Coins", nil)
	local gems = useCache("Values.Gems", nil)
	local skillCredits = useCache("Values.SkillCredits", 0)
	local level = useCache("Values.Level", 0)
	local exp = useCache("Values.Experience", 0)
	local maxExp = Experience(level + 1)

	local v3 = useParty()

	useEffect(function()
		return (ViewController:onViewChange(function(_)
			setState2(isViewEnabled()) -- inferred equivalent call
			setState(showCurrencies()) -- inferred equivalent call
		end))
	end, {})

	if state or state2 then
		state2 = not v2
	end

	return createElement(Hud, {
		Visible = state2,
		buttonClicked = useCallback(function(p)
			if p == "Skills" and not v then
				return
			end

			ViewController:setView(p)
		end, { v }),
		achievements = achievements,
		level = level,
		exp = exp,
		maxExp = maxExp,
		coins = coins,
		gems = gems,
		skillCredits = skillCredits,
		onlyShowCurrencies = state,
		partyLeader = v3.leader,
		partyMembers = v3.members,
		partyClicked = useCallback(function()
			ViewController:setView("Party")
		end, {}),
		showPlayButton = v and not v2
	}, {})
end