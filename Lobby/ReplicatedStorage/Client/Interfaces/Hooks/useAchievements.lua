local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Components = ReplicatedStorage.Client.Interfaces.Lobby.Components

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local React = require(ReplicatedStorage.Shared.UI.React)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local useMemo = React.useMemo

local folder = Content("Achievement")

local v = {
	"Defender",
	"Breached",
	"Interdimensional Explorer",
	"Cosmic Drifter",
	"Cult Destroyer",
	"Exos Nemesis",
	"Evil Within",
	"Death Touched",
	"Against The Odds",
	"First Contact",
	"Decimator",
	"Doom-bringer",
	"Harbinger",
	"Scorched Earth",
	"Living Weapon",
	"Recruit",
	"Average Joe",
	"Battle Hardened",
	"Warlord",
	"Usurper",
	"Security Guard",
	"Buckshot",
	"Plague Doctor",
	"Doctor",
	"Cursed Soul",
	"Outlaw",
	"The Cure",
	"Student",
	"Undergrad",
	"Scholar",
	"Keeper of Knowledge",
	"Officer",
	"Warhawk",
	"The Gambit",
	"Mastermind",
	"Commander in Chief",
	"Paladin",
	"Slayer",
	"Sentinel",
	"Ascended",
	"tH3 GL1tcH",
	"Fully Loaded",
	"Arsenal",
	"Weaponsmith",
	"Master of Arms",
	"Thrifty",
	"Stylist",
	"Hype Beast",
	"Collector",
	"The Vault",
	"One of a kind",
	"Errand Boy",
	"Special Agent",
	"Black Ops",
	"Commander’s Favorite",
	"Task Master"
}

local function _sortAchievements(items)
	local v2 = {}
	local v3 = {}
	local v4 = {}

	for k in items do
		v2[k] = {}
	end

	for k, item in items do
		if item.lockedBehind then
			tbl.insert(v2[item.lockedBehind], k)
		end
	end

	for _, v5 in v2 do
		tbl.sort(v5)
	end

	for k, item in items do
		if not item.lockedBehind then
			tbl.insert(v3, k)
		end
	end

	tbl.sort(v3)
	local function dfs(name)
		tbl.insert(v4, { name = name, value = items[name] })

		for _, v5 in pairs(v2[name]) do
			dfs(v5)
		end
	end

	for _, v5 in pairs(v3) do
		dfs(v5)
	end

	return v4
end

local function tempSortAchievements(items, p)
	local v2 = {}

	for k, item in items do
		tbl.insert(v2, { name = k, value = item })
	end

	tbl.sort(v2, function(p2, p3)
		local v3 = tbl.find(v, p2.name)
		local v4 = tbl.find(v, p3.name)

		-- [DEDUP] synthesized from 3 duplicated terminal regions
		local function deduplicatedTail(): boolean
			if v3 and v4 then
				return v3 < v4
			end

			if v3 then
				return true
			end

			return not v4 and p2.name < p3.name
		end

		local v5 = p[p2.name]
		local v6 = p[p3.name]
		local v7 = v5 == true
		local v8 = v6 == true
		local completed = not v7 and v5 and v5.completed
		local completed2 = not v8 and v6 and v6.completed

		if completed and completed2 then
			return deduplicatedTail()
		end

		if completed and not completed2 then
			return true
		end

		if not completed and completed2 then
			return false
		end

		if v7 and v8 then
			return deduplicatedTail()
		else
			if v7 and not v8 then
				return false
			end

			if not v7 and v8 then
				return true
			end

			local amount = v5 and v5.amount or 0
			local amount2 = v6 and v6.amount or 0

			if amount > 0 or amount2 > 0 then
				return amount2 < amount
			end

			return deduplicatedTail()
		end
	end)

	return v2
end

local function useAchievements(p)
	local v2 = useMemo(function()
		local v2 = {}

		for _, moduleScript in folder:GetDescendants() do
			if moduleScript:IsA("ModuleScript") then
				tbl.insert(v2, moduleScript)
			end
		end

		return tbl.reduce(v2, function(modulesByName, moduleScript)
			local name = moduleScript.Name
			local module = require(moduleScript)
			modulesByName[name] = module
			return modulesByName
		end, {})
	end, {})

	return v2, useMemo(function()
		return tempSortAchievements(v2, p)
	end, { p })
end

return useAchievements