local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local nerdDuck = ReplicatedStorage.Assets.Effects.Mob["Nerd Duck"]

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animator = self.Model.AnimationController.Animator

	local v = Animation.new({
		Track = self.Model.Animations.Jump,
		Target = animator,
		IgnorePriority = true,
		IsPersistent = true,
		Preload = true
	})

	self.Executables = {
		PathChange = function(pathName, pathDistance)
			self.PathName = pathName
			self.PathDistance = pathDistance

			self:RefreshPath(nil, nil, true)
		end,
		SwitchPath = function(p: number, _: number, data, _: number)
			self:Face(data.endPosition, TweenInfo.new(0.6), true)

			v:Play()

			local scalar = GameState.Paths[self.PathTeam][p]:GetScalar(self.PathDistance + 5, 1)
			self.Rotation = CFrame.new() * CFrame.new(self.Position, scalar).Rotation

			local primaryPart = self.Model.PrimaryPart
			local node = primaryPart:FindFirstChild("Node")

			if not node then
				return
			end

			TimescaleUtilities.Delay(0.2, function()
				local rotation = CFrame.new(data.startPosition, data.endPosition).Rotation
				ItemDrop.Drop(
					data.startPosition,
					data.endPosition,
					primaryPart,
					data.dtMultiplier,
					data.gravity,
					data.velocity,
					function()
						return rotation
					end
				):andThen(function()
					local clone = nerdDuck.LandVFX:Clone()
					clone.Parent = workspace.Terrain
					clone.Position = node.WorldPosition - Vector3.new(0, 3, 0)
					EmitterManager.manualEmit(clone)
					TimescaleUtilities.CleanUp(clone, 3)
				end)
			end)
		end
	}
end

return Animator