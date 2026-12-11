local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local ContentAssets = require(ReplicatedStorage.Shared.Modules.ContentAssets)

local contentAssets = ContentAssets("Troops")

local Towers = SoundService:WaitForChild("Towers")
local v = {}

local function resolveTroopModel(childName: string, childName2: string)
	local v2 = contentAssets:FindFirstChild(childName) or contentAssets:WaitForChild(childName, 30)

	if not v2 then
		return
	end

	local skins = v2:FindFirstChild("Skins") or v2:WaitForChild("Skins", 5)

	if not skins then
		return
	end

	local folder = skins:FindFirstChild(childName2) or skins:WaitForChild(childName2, 5)

	if not folder then
		return
	end

	for _, sound in folder:GetDescendants() do
		if sound:IsA("Sound") then
			sound.SoundGroup = Towers
		end
	end

	folder.Destroying:Connect(function()
		if not v[childName] or (not v[childName][childName2] or v[childName][childName2] ~= folder) then
			return
		end

		v[childName][childName2] = nil
	end)

	return folder
end

return function(p: string, value: string?)
	value = value or "Default"

	if not v[p] then
		v[p] = {}
	end

	if not v[p][value] then
		v[p][value] = resolveTroopModel(p, value)
	end

	return v[p][value]
end