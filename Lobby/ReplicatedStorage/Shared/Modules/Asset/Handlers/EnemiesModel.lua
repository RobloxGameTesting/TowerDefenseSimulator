local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local SoundService = game:GetService("SoundService")

local isRunning = RunService:IsRunning()
local isServer = RunService:IsServer()

local Enemies = SoundService:WaitForChild("Enemies")
local v = {}

local function getModelKey(p: string, flag: boolean) -- 2 equivalent calls inferred from this helper
	return `{flag and "Legacy" or "New"}:{p}`
end

local function resolveEnemyModel(childName: string, flag: boolean?)
	local modelKey = getModelKey(childName, flag == true) -- inferred equivalent call
	local v2 = flag and "Enemies" or "NewEnemies"
	local v3

	if isRunning then
		v3 = isServer and ServerStorage.Assets:WaitForChild(v2)
			or ReplicatedStorage:WaitForChild("Assets"):WaitForChild(v2)
	else
		v3 = ServerStorage.Assets[`Dev{v2}`]
	end

	local folder = v3:WaitForChild(childName, 5)

	if not folder then
		return
	end

	for _, sound in folder:GetDescendants() do
		if sound:IsA("Sound") then
			sound.SoundGroup = Enemies
		end
	end

	folder.Destroying:Connect(function()
		if not v[modelKey] or v[modelKey] ~= folder then
			return
		end

		v[modelKey] = nil
	end)

	return folder
end

return function(p: string, flag: boolean?)
	local v2 = flag == true
	local modelKey = getModelKey(p, v2) -- inferred equivalent call

	if not v[modelKey] then
		v[modelKey] = resolveEnemyModel(p, v2)
	end

	return v[modelKey]
end