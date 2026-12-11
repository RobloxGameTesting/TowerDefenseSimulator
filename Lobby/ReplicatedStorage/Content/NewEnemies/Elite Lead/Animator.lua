local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)

local Animator = {}
Animator.__index = Animator

local function removeArmorPiece(model, childName: string) -- 1 equivalent call inferred from this helper
	local armor = model:FindFirstChild("Armor")
	local part = armor and armor:FindFirstChild(childName)

	if part and part:IsA("BasePart") then
		part:Destroy()
	end
end

function Animator:Initialize()
	local primaryPart = self.Model.PrimaryPart
	local sound

	if primaryPart then
		sound = primaryPart:FindFirstChild("Break")
	else
		sound = nil
	end

	if sound and not sound:IsA("Sound") then
		sound = nil
	end

	self.Executables = {
		RemoveArmorPiece = function(childName: string)
			removeArmorPiece(self.Model, childName) -- inferred equivalent call

			if primaryPart and sound then
				if sound.Parent ~= primaryPart then
					sound.Parent = primaryPart
				end

				EasySound.Play({
					id = sound.SoundId,
					parent = primaryPart,
					volume = sound.Volume,
					playbackSpeed = sound.PlaybackSpeed,
					destroyOnEnd = true,
					audioGroup = "Enemies"
				})
			end
		end,
		PlayLeadBlockSound = function()
			if primaryPart and sound then
				if sound.Parent ~= primaryPart then
					sound.Parent = primaryPart
				end

				EasySound.Play({
					id = sound.SoundId,
					parent = primaryPart,
					volume = sound.Volume,
					playbackSpeed = sound.PlaybackSpeed,
					destroyOnEnd = true,
					audioGroup = "Enemies"
				})
			end
		end
	}
end

return Animator