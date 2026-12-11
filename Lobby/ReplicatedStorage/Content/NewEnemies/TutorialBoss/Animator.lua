local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local walkTrack = self.WalkTrack
	local v = true

	task.spawn(function()
		while not walkTrack do
			walkTrack = self.WalkTrack
			task.wait()
		end

		walkTrack.KeyframeReached:Connect(function()
			v = not v
			local model = self.Model

			if not workspace.CurrentCamera then
				return
			end

			local leftHand = v and model["Left Hand"] or model["Right Hand"]

			local position = leftHand.CFrame:ToWorldSpace(CFrame.new(0, -leftHand.Size.Y * 0.5, 0)).Position

			Shaker:Shake({ 0.25, 20, 0.1, 1 }, 0.2, 0.25)
			model.Head.Stomp:Play()
			EmitterManager.Emit("BileExplosionQuietSound", CFrame.lookAt(position, position + Vector3.new(0, 1, 0)), 1)
		end)
	end)

	self.Executables = {
		Death = function()
			walkTrack:Stop()
			Animation.new({
				Track = self.Model.Animations.Death,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Head.Revive:Play()
		end
	}
end

return Animator