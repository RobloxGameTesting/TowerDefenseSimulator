local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Icons = require(ReplicatedStorage.Shared.Data.Icons)

local Assets = ReplicatedStorage:WaitForChild("Assets")

local v = {}

return function(childName, p)
	local v2 = v[childName]

	if not v2 then
		local units = Assets:WaitForChild("Units")
		local towers = SoundService:WaitForChild("Towers")
		local child = units:WaitForChild(childName)

		v2 = { Stats = 0, Icon = 0 }
		v2.Stats = require(child:WaitForChild("Stats"))
		v2.Icon = Icons.Units[childName] or "rbxassetid://13333189485"

		v2.Skins = {}

		local skins = child:WaitForChild("Skins")

		for _, folder in ipairs(skins:GetChildren()) do
			local name = folder.Name

			for _, sound in ipairs(folder:GetDescendants()) do
				if sound:IsA("Sound") then
					sound.SoundGroup = towers
				end
			end

			v2.Skins[name] = folder
		end

		v[childName] = v2
	end

	if p then
		return v2.Skins[p] or v2.Skins.Default
	end

	return v2
end