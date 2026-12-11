local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local SoundService = game:GetService("SoundService")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Icons = require(ReplicatedStorage.Shared.Data.Icons)

local content = Content("Enemies")
local content2 = Content("NewEnemies")

local Assets = ReplicatedStorage:WaitForChild("Assets")
local Enemies = Assets:WaitForChild("Enemies")
local newEnemies = Assets:WaitForChild("NewEnemies")

local v = {}

local isClient = RunService:IsClient()
local isRunning = RunService:IsRunning()

local v2 = {
	Boss = Enum2.Modifier.Boss,
	NoStun = Enum2.Modifier.StunImmune,
	NoBurn = Enum2.Modifier.FireImmune,
	NoExplode = Enum2.Modifier.ExplosionImmune,
	NoFreeze = Enum2.Modifier.FreezeImmune
}

local function legacyToModernStats(module, model)
	local v3 = { Attributes = {}, ["MaxHealth"] = module.max_health, Speed = module.speed }

	for childName, v4 in v2 do
		if model:FindFirstChild(childName) then
			table.insert(v3.Attributes, v4)
		end
	end

	return v3
end

local v3 = GameState.NewGameModes == true
GameState.Replicator:GetStateChangedSignal("NewGameModes"):Connect(function()
	local v4 = v3
	v3 = GameState.NewGameModes == true

	if v4 ~= v3 then
		table.clear(v)
	end
end)

local function resolveEnemy(childName: string, flag: boolean?)
	if flag == nil then
		flag = v3
	end

	if string.find(childName, " Legacy") then
		flag = false
	end

	local v4 = (flag and newEnemies or Enemies):FindFirstChild(childName)

	if RunService:IsServer() then
		local v5

		if flag then
			v5 = ServerStorage.Assets:WaitForChild("Enemies"):FindFirstChild(childName)
		end

		v4 = v5
			or ServerStorage.Assets:WaitForChild("LegacyEnemies"):FindFirstChild(childName)
			or ServerStorage.Assets:WaitForChild("LegacyEnemies"):FindFirstChild(childName .. " Legacy")
	end

	if not v4 then
		return nil
	end

	local model = v4:FindFirstChild("Model")

	if not model then
		return nil
	end

	local enemies = SoundService:FindFirstChild("Enemies")

	for _, sound in model:GetDescendants() do
		if sound:IsA("Sound") then
			sound.SoundGroup = enemies
		end
	end

	local v5 = content:FindFirstChild(childName)
	v5 = flag and content2:FindFirstChild(childName) or v5

	if not v5 then
		if string.sub(childName, #childName - 6) == " Legacy" then
			childName = string.sub(childName, 1, #childName - 7)

			local v6 = content:FindFirstChild(childName)
			v5 = content2:FindFirstChild(childName)

			v6 = flag and content2:FindFirstChild(childName) or v6

			if v6 then
				v5 = v6
			end
		end

		if not v5 then
			return nil
		end
	end

	local stats = v5:FindFirstChild("Stats") or v4:FindFirstChild("Stats")

	if not stats then
		return nil
	end

	local module = require(stats)

	if module.max_health then
		module = legacyToModernStats(module, model)
	end

	local v6 = {
		Stats = module,
		Model = model,
		Icon = (flag and Icons.Enemies or Icons.LegacyEnemies)[childName] or "rbxassetid://15913919212",
		isLegacy = not flag
	}

	if workspace.Type.Value ~= "Lobby" then
		local animator = v5:FindFirstChild("Animator")

		if animator ~= nil and isClient and isRunning then
			v6.Animator = require(animator)
		end
	end

	local function updateStats() -- 1 equivalent call inferred from this helper
		local data = stats:GetAttribute("_DATA")

		if data then
			v6.Stats = HttpService:JSONDecode(data)
		end
	end

	stats:GetAttributeChangedSignal("_DATA"):Connect(updateStats)
	updateStats() -- inferred equivalent call
	return v6
end

return function(p: string, flag: boolean?)
	local v4

	if flag == nil then
		v4 = p
	else
		v4 = `{flag and "New" or "Legacy"}{p}`
	end

	local v5 = v[v4]

	if not v5 then
		v5 = resolveEnemy(p, flag)
		v[v4] = v5
	end

	return v5
end