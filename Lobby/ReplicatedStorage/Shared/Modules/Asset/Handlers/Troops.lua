local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local content = Content("Tower")

local isClient = RunService:IsClient()
local isRunning = RunService:IsRunning()

local v = {}

local Icons = require(ReplicatedStorage:WaitForChild("Shared").Data:WaitForChild("Icons"))

local function createValue(p)
	local v2 = p

	return {
		get = function()
			return v2
		end,
		set = function(self, p2)
			v2 = p2
		end
	}
end

local function getEligible(price) -- 1 equivalent call inferred from this helper
	local value = createValue(false)

	if isClient and isRunning then
		task.spawn(function()
			local success, result = pcall(function()
				return price.Eligible(Players.LocalPlayer)
			end)

			value:set(success and result)
		end)
	end

	return value
end

local function getPaths(upgrades)
	local v2 = 0

	for _, item in pairs(upgrades) do
		if item[1] then
			if #item < v2 then
				warn("Upgrade path has less upgrades than the previous path")
			else
				v2 = #item
			end
		elseif v2 > 0 then
			warn("Multiple paths have been detected, and stat does not have multiple paths")
		end
	end

	return v2, upgrades
end

local function formatStats(items)
	for _, item in pairs(items) do
		item.Paths = getPaths(item.Upgrades)

		if not (item.Paths and item.Paths > 0) then
			tbl.sort(item.Upgrades or {}, function(p, p2): boolean
				return p.Cost < p2.Cost
			end)
		end
	end

	return items
end

local function resolveTroop(childName: string, value: string?)
	if not childName then
		return nil
	end

	local child = content:FindFirstChild(childName)
	local v2 = child and child:FindFirstChild("Stats")

	if not v2 then
		return nil
	end

	local module = require(v2)
	local towerInformation = child:FindFirstChild("TowerInformation")

	local animator = child and child:WaitForChild("Animator")
	local upgrade = child and child:FindFirstChild("Upgrade")
	local upgradeOptions = child and child:FindFirstChild("UpgradeOptions")

	v2 = GameState.GameMode == "PVP" and child and child:FindFirstChild("Stats-PVP") or v2

	v2 = value and child and child:FindFirstChild(`Stats-{value}`) or v2

	local module2 = require(v2)

	if workspace:FindFirstChild("Type").Value ~= "Lobby" then
		module2.Upgrades = upgrade and isRunning and require(upgrade)
		module2.Animator = not (isClient and isRunning) and {} or require(animator)
	end

	module2.Stats = formatStats(tbl.reconcile(module.Stats, module2.Stats))
	module2.TowerInformation = towerInformation and require(towerInformation) or {}

	local skins = { Default = true }

	for k in module2.Properties.SkinData or {} do
		skins[k] = true
	end

	local skinData = module2.Properties.SkinData or {}

	if not module2.Properties.SkinData then
		module2.Properties.SkinData = skinData
	end

	if not skinData.Default then
		skinData.Default = {
			Icon = module2.Properties.Preview.Icon,
			Rarity = Enum2.SkinRarity.Common
		}
	end

	if Icons.Towers[childName] then
		for k, v3 in skinData do
			local icon = Icons.Towers[childName][k]

			if icon then
				v3.Icon = icon
			end
		end

		if Icons.Towers[childName].Default then
			module2.Properties.Preview.Icon = Icons.Towers[childName].Default
		end
	end

	local price = module2.Properties.Price

	if price then
		if price.Eligible then
			price.IsEligible = getEligible(price) -- inferred equivalent call
		else
			price.IsEligible = createValue(true)
		end
	end

	local data = v2:GetAttribute("_DATA")

	if data then
		module2.Stats = formatStats(HttpService:JSONDecode(data))
	end

	if isRunning then
		v2:GetAttributeChangedSignal("_DATA"):Connect(function()
			local data2 = v2:GetAttribute("_DATA")

			if data2 then
				module2.Stats = formatStats(HttpService:JSONDecode(data2))
			end
		end)
	end

	module2.Skins = skins
	module2.UpgradeOptions = upgradeOptions and require(upgradeOptions) or {}

	return module2
end

return function(p: string, p2: string?, value: string?, flag: boolean?)
	local v2 = v[`{p}{value or ""}`]

	if not v2 or flag then
		v2 = resolveTroop(p, value)
		v[`{p}{value or ""}`] = v2
	end

	if p2 then
		return v2 and v2.Skins[p2]
	end

	return v2
end