local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NewsFeedWindow = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.NewsFeedWindow)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReleaseVersion = require(ReplicatedStorage.Shared.Modules.ReleaseVersion)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)
local useFFlag = require(ReplicatedStorage.Client.Interfaces.Hooks.useFFlag)
local useMerchStore = require(ReplicatedStorage.Client.Interfaces.Hooks.useMerchStore)
local useMerchStoreEnabled = require(ReplicatedStorage.Client.Interfaces.Hooks.useMerchStoreEnabled)

local createElement = React.createElement
local useEffect = React.useEffect
local useMemo = React.useMemo
local useState = React.useState

local function sortVersions(p, p2): boolean
	return ReleaseVersion.compare(p.Name, p2.Name) > 0
end

local function isVersionActive(version: string, p: string): boolean -- 1 equivalent call inferred from this helper
	return ReleaseVersion.compare(version, p) <= 0
end

local function getSelectedVersion(list) -- 3 equivalent calls inferred from this helper
	return if list[1] then list[1].Version else ""
end

local children = ReplicatedStorage.Shared.Data.Newsfeeds:GetChildren()
table.sort(children, sortVersions)

local v = {}

for _, moduleScript in children do
	local module = require(moduleScript)
	table.insert(v, {
		Version = moduleScript.Name,
		Title = module.UpdateName,
		ImageId = module.ImageId,
		Sections = module.Sections
	})
end

local function isViewEnabled(): boolean -- 2 equivalent calls inferred from this helper
	local currentView = ViewController:getCurrentView()
	return currentView == "" or currentView == "News"
end

return function()
	local state, setState = useState(function()
		return isViewEnabled() -- inferred equivalent call
	end)

	local v2 = useFFlag("release.activeVersion", nil, { enabled = state })
	local commerceEnabled = useMerchStore((useMerchStoreEnabled()))
	local newsFeed = useMemo(function()
		local result = {}

		if not ReleaseVersion.isValid(v2) then
			return result
		end

		for _, v3 in v do
			if isVersionActive(v3.Version, v2) then -- inferred equivalent call
				table.insert(result, v3)
			end
		end

		return result
	end, { v2 })

	local state2, setState2 = useState(function()
		return getSelectedVersion(newsFeed) -- inferred equivalent call
	end)

	useEffect(function()
		setState2(getSelectedVersion(newsFeed)) -- inferred equivalent call
	end, { newsFeed })

	useEffect(function()
		return (ViewController:onViewChange(function(_)
			setState(isViewEnabled()) -- inferred equivalent call
		end))
	end, {})
	local selectedVersion = getSelectedVersion(newsFeed) -- inferred equivalent call

	if selectedVersion == "" then
		return nil
	end

	local v3 = {
		visible = state,
		closed = function()
			ViewController:setView("Hotbar")
			setState2(selectedVersion)
		end,
		onSectionClicked = function(p)
			setState2(p)
		end,
		useLatest = true,
		commerceEnabled = commerceEnabled,
		newsFeed = newsFeed,
		selectedVersion = 0
	}

	if state2 == "" then
		state2 = selectedVersion
	end

	v3.selectedVersion = state2
	return createElement(NewsFeedWindow, v3)
end