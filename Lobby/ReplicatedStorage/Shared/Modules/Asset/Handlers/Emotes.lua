local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

require(ReplicatedStorage.Shared.Modules.Utils.math)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local Assets = ReplicatedStorage:WaitForChild("Assets")
local emotes = Assets:WaitForChild("Emotes")

local v = {}

return function(childName)
	local v2 = v[childName]

	if v2 then
		return v2
	end

	local folder = emotes:WaitForChild(childName)

	local Data = folder:FindFirstChild("Data") and require(folder:WaitForChild("Data"))
	local Effects = folder:FindFirstChild("Effects") and require(folder:WaitForChild("Effects"))

	local emotes2 = SoundService:WaitForChild("Emotes")

	for _, sound in ipairs(folder:GetDescendants()) do
		if sound:IsA("Sound") then
			sound.SoundGroup = emotes2
		end
	end

	if childName == "Firework" then
		local firework = Assets:WaitForChild("Effects"):WaitForChild("Client"):WaitForChild("Firework")

		for _, sound in ipairs(firework:GetDescendants()) do
			if sound:IsA("Sound") then
				sound.SoundGroup = emotes2
			end
		end
	end

	v2 = tbl.merge({ Name = childName, Animation = folder, Effects = Effects }, Data)

	v[childName] = v2

	return v2
end