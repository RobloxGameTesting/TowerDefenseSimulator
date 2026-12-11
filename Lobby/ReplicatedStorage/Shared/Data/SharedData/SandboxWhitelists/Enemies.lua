local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local FFlagAtoms = require(ReplicatedStorage.Shared.Data.SharedData.FFlagAtoms)

local isServer = RunService:IsServer()

local v = {}

local content = Content("Gamemodes")

local v2 = nil
local enemyGameModes = content:FindFirstChild("EnemyGameModes")

if enemyGameModes and enemyGameModes:IsA("StringValue") then
	local success, result = pcall(HttpService.JSONDecode, HttpService, enemyGameModes.Value)

	if success then
		v2 = result
	end
end

local gamemodeWaves = isServer and ServerStorage:FindFirstChild("GamemodeWaves") or nil

for _, child in content:GetChildren() do
	local difficulties = child:FindFirstChild("Difficulties")

	if not difficulties then
		continue
	end

	for _, child2 in difficulties:GetChildren() do
		local formatted = `{child.Name}/{child2.Name}`
		local displayInfo = child2:FindFirstChild("DisplayInfo")

		if not displayInfo then
			continue
		end

		local module = require(displayInfo)

		local names = {}

		if v2 then
			local v3 = v2[child.Name]

			if v3 then
				names = v3[child2.Name] or {}
			else
				names = {}
			end
		elseif isServer and gamemodeWaves then
			local child3 = gamemodeWaves:FindFirstChild(child.Name)
			local child4 = child3 and child3:FindFirstChild(child2.Name)
			local waves = child4 and child4:FindFirstChild("Waves")

			if waves then
				local success, result = pcall(require, waves)

				if success and result and result.Waves then
					local nameSet = {}

					for _, wave in result.Waves do
						if not (wave.WaveTimeline and wave.WaveTimeline.Enemies) then
							continue
						end

						for _, enemy in wave.WaveTimeline.Enemies do
							if not enemy.Name or nameSet[enemy.Name] then
								continue
							end

							nameSet[enemy.Name] = true
							table.insert(names, enemy.Name)
						end
					end
				end
			end
		end

		v[formatted] = {
			Name = formatted,
			DisplayName = module.DisplayName or module.Name or child2.Name,
			Description = module.Description,
			Difficulty = child2.Name,
			Gamemode = child.Name,
			EnemyNames = names
		}
	end
end

local fFlagAtoms = FFlagAtoms("sandbox.whitelist_gamemodes", {})

local function getAdditiveEnemyWhitelist()
	local v3 = fFlagAtoms()

	local enemyNameSet = {}
	local additiveEnemyWhitelist = {}

	for k, v4 in v do
		if not table.find(v3, k) then
			continue
		end

		for _, enemyName in v4.EnemyNames do
			enemyNameSet[enemyName] = true
		end
	end

	for k in enemyNameSet do
		table.insert(additiveEnemyWhitelist, k)
	end

	return additiveEnemyWhitelist
end

return function(_)
	return getAdditiveEnemyWhitelist
end