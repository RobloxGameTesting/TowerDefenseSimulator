local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local upperTorso = self.Character.Instance:WaitForChild("UpperTorso")
	local PVP_Wings = self.Character.Instance:WaitForChild("PVP_Wings")
	local groundSmash = PVP_Wings:WaitForChild("GroundSmash")
	groundSmash.Parent = nil

	for _, childName in { "L_Wing_Base", "R_Wing_Base" } do
		local motor6D = PVP_Wings:FindFirstChild(childName)

		if motor6D and motor6D:IsA("Motor6D") and motor6D.Part0 == nil then
			motor6D.Part0 = upperTorso
		end
	end

	if not self.preview then
		if not self.groundSmash then
			self.groundSmash = ReplicatedStorage.Assets.Effects.Particles:FindFirstChild("GroundSmash")

			if not self.groundSmash then
				self.groundSmash = groundSmash:Clone()
				self.groundSmash.Parent = ReplicatedStorage.Assets.Effects.Particles
			end
		end

		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.FilterDescendantsInstances = { self.Character.Instance }

		self:OnTrackPlayed("rbxassetid://71859085992356", function(object)
			local raycastResult = workspace:Raycast(
				self.Character.Instance.PrimaryPart.Position,
				Vector3.new(0, -10, 0),
				raycastParams
			)

			if raycastResult and raycastResult.Position then
				self._connection = object:GetMarkerReachedSignal("Smash"):Connect(function()
					EffectsController.GroundSmash(CFrame.new(raycastResult.Position), 5)
				end)
			end
		end)
	end

	groundSmash:Destroy()
end

function Animator:Destroy()
	if self._connection then
		self._connection:Disconnect()
		self._connection = nil
	end
end

return Animator