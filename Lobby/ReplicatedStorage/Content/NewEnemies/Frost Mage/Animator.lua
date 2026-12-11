local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local CurrentCamera = workspace.CurrentCamera
local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	self._stateManager = StateManager.new()
	self._animations = {}

	for _, child in ipairs(animations:GetChildren()) do
		self._animations[child.Name] = Animation.new({ Track = child, Target = animationController })
	end

	self._stateManager:addStates({
		{
			name = "Fire",
			onEnter = function(vector3: Vector3)
				local face = self:_face(vector3)
				self.Rotation = CFrame.new() * face.Rotation

				self._animations.Fire:Play()
				TimescaleUtilities.Delay(0.7, function()
					EmitterManager.manualEmit(self.Model.RuneRoot.MagicCircle)
				end)
			end
		},
		{
			name = "Death",
			onEnter = function()
				local primaryPart = self.Model.PrimaryPart
				self._animations.Death:Play()
				TweenService:Create(primaryPart, TweenInfo.new(0.5, Enum.EasingStyle.Linear), {
					CFrame = primaryPart.CFrame + Vector3.new(0, 1, 0) * (primaryPart.Node.CFrame.Y + 1.6)
				}):Play()
			end
		}
	})

	self.Executables = {
		ChangeState = function(p: string, ...)
			self._stateManager:changeState(p, ...)
		end,
		FireProjectile = function(state)
			local clone = ReplicatedStorage.Assets.Effects.Mob.FrostSpiritBomb:Clone()
			clone.Parent = CurrentCamera

			state.start = self.Model.RuneRoot.Position

			ItemDrop.Drop(
				state.start,
				state.goal,
				clone,
				state.dtMultiplier,
				state.gravity,
				state.velocity,
				function(_, p, p2)
					return CFrame.lookAt(p2, p).Rotation * CFrame.Angles(1.5707963267948966, 0, 0)
				end
			):andThen(function()
				clone:Destroy()

				EmitterManager.Emit("FrostExplosion", CFrame.new(state.goal))
			end)
		end
	}
end

function Animator:_face(vector3: Vector3, value: number)
	local position = self.Model.PrimaryPart.Position
	local cframe = CFrame.new(position, (Vector3.new(vector3.X, position.Y, vector3.Z)))

	TweenService:Create(
		self.Model.PrimaryPart,
		TweenInfo.new(value or 0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
		{ CFrame = cframe }
	):Play()

	return cframe
end

return Animator