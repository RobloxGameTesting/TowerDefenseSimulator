local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local SoundService = game:GetService("SoundService")

local Towers = SoundService:WaitForChild("Towers")
local v = {}
local v2 = { KingpinBodyGuard = "KingpinHenchman" }

local function resolveUnitFolder(instance, childName: string)
	if RunService:IsServer() then
		return instance:FindFirstChild(childName) or v2[childName] and instance:FindFirstChild(v2[childName])
	end

	local child = instance:FindFirstChild(childName)

	if child then
		return child
	end

	local v3 = v2[childName]

	if v3 then
		return instance:WaitForChild(childName, 0.2) or instance:WaitForChild(v3)
	end

	return instance:WaitForChild(childName)
end

local function resolveUnitModel(p: string, childName: string)
	local v3

	if RunService:IsServer() then
		v3 = ServerStorage.Assets:WaitForChild("Units")
	else
		v3 = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Units")
	end

	local unitFolder = resolveUnitFolder(v3, p)

	if not unitFolder then
		return
	end

	local folder

	if RunService:IsServer() then
		local skins = unitFolder:FindFirstChild("Skins")

		folder = skins:FindFirstChild(childName) or skins:FindFirstChild("Default")
	else
		local skins = unitFolder:WaitForChild("Skins")

		folder = skins:WaitForChild(childName, 0.2) or skins:WaitForChild("Default")
	end

	if not folder then
		return
	end

	for _, sound in folder:GetDescendants() do
		if sound:IsA("Sound") then
			sound.SoundGroup = Towers
		end
	end

	folder.Destroying:Connect(function()
		if not v[p] or (not v[p][childName] or v[p][childName] ~= folder) then
			return
		end

		v[p][childName] = nil
	end)

	return folder
end

return function(p: string, value: string?)
	value = value or "Default"

	if not v[p] then
		v[p] = {}
	end

	if not v[p][value] then
		v[p][value] = resolveUnitModel(p, value)
	end

	return v[p][value]
end