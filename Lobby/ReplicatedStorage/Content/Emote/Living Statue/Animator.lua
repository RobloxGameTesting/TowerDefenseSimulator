local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local Animator = {}
Animator.__index = Animator

local _ = { bodyStatue = 131886008909730, bodyTrack = "rbxassetid://131886008909730" }

function Animator:Initialize()
	local instance = self.Character.Instance

	self:OnTrackPlayed("rbxassetid://131886008909730", function(object)
		task.wait(0.4)
		object:AdjustSpeed(0)
	end)
	local folder

	if self.Preview then
		folder = instance:Clone()
		self._bodyClone = folder
		folder.Name = "BodyClone_" .. instance.Name
		folder.Parent = instance.Parent

		for _, descendant in folder:GetDescendants() do
			if descendant:IsA("BasePart") then
				descendant.Material = Enum.Material.Slate
				descendant.Color = Color3.fromRGB(163, 162, 165)
			elseif
				descendant:IsA("Decal")
				or descendant:IsA("Shirt")
				or descendant:IsA("Pants")
				or descendant:IsA("ShirtGraphic")
				or descendant:IsA("SurfaceAppearance")
				or descendant:IsA("Sound")
				or descendant:IsA("ParticleEmitter")
			then
				descendant:Destroy()
			end

			if descendant:IsA("MeshPart") then
				descendant.TextureID = ""
			end
		end

		for _, descendant in instance:GetDescendants() do
			if not (descendant:IsA("BasePart") or descendant:IsA("Decal")) then
				continue
			end

			descendant:SetAttribute("EmoteLivingStatue_OriginalTransparency", descendant.Transparency)
			descendant.Transparency = 1
		end

		self._bodyClone = folder
	else
		folder = workspace:WaitForChild("BodyClone_" .. instance.Name)
	end

	local humanoid = folder:WaitForChild("Humanoid")
	local v = Animation.new({
		Id = 131886008909730,
		Target = humanoid:WaitForChild("Animator"),
		Preload = true
	})

	v:Play()
	task.wait(0.35)
	v:AdjustSpeed(0)
end

function Animator:Destroy()
	if self._bodyClone then
		self._bodyClone:Destroy()

		for _, descendant in self.Character.Instance:GetDescendants() do
			if not (descendant:IsA("BasePart") or descendant:IsA("Decal")) then
				continue
			end

			local emoteLivingStatue_OriginalTransparency = descendant:GetAttribute("EmoteLivingStatue_OriginalTransparency")

			if not emoteLivingStatue_OriginalTransparency then
				continue
			end

			descendant.Transparency = emoteLivingStatue_OriginalTransparency
			descendant:SetAttribute("EmoteLivingStatue_OriginalTransparency", nil)
		end
	end
end

return Animator