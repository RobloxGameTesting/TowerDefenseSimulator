local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local ui = ReplicatedStorage.Shared.UI

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Icons = require(ReplicatedStorage.Shared.Data.Icons)
local parentModule = require(script.Parent)

local React = require(ui.React)
local ReactRoblox = require(ui.ReactRoblox)

local createElement = React.createElement
local useEffect = React.useEffect
local useBinding = React.useBinding

local function getMilitaryBaseTowerContent()
	local hacker = ServerStorage:WaitForChild("Content"):WaitForChild("Tower"):WaitForChild("Hacker")
	local Stats = require(hacker:WaitForChild("Stats"))
	local TowerInformation = require(hacker:WaitForChild("TowerInformation"))
	return Stats, TowerInformation, {}
end

local function render(p)
	local level = math.max(0, (math.floor(p.controls.level)))
	local towerInformationEnabled, v = useBinding(p.controls.enabled)
	local militaryBaseTowerContent, v2, upgradeOptions = getMilitaryBaseTowerContent()
	local properties = militaryBaseTowerContent.Properties

	useEffect(function()
		v(p.controls.enabled)
	end, { p.controls.enabled })

	local v3 = {
		plotData = v2[level] or v2[4] or v2[0],
		upgradeOptions = upgradeOptions,
		towerAsset = militaryBaseTowerContent,
		towerIcon = Icons.Towers.Hacker.Default,
		towerName = properties.DisplayName or "Hacker",
		towerRole = 0,
		towerStats = 0,
		towerInformationEnabled = 0,
		level = 0
	}
	local towerRole

	if properties.Role then
		towerRole = Enum2.TowerRole.ToString(properties.Role)
	end

	v3.towerRole = towerRole
	v3.towerStats = militaryBaseTowerContent.Stats.Default.Defaults
	v3.towerInformationEnabled = towerInformationEnabled
	v3.level = level
	return createElement(parentModule, v3)
end

local function Story(p)
	return createElement(render, p)
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = { enabled = true, level = 4 },
	story = Story
}