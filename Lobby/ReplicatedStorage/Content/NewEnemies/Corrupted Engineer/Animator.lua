local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local CorruptedCommander = ReplicatedStorage.Assets.Effects.Mob.CorruptedCommander

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animator = self.Model.AnimationController.Animator

	self._animations = {}

	for _, child in self.Model.Animations:GetChildren() do
		self._animations[child.Name] = Animation.new({
			Track = child,
			Target = animator,
			IgnorePriority = true,
			IsPersistent = true,
			Preload = true
		})
	end

	self.Executables = {
		Fire = function(vector3: Vector3)
			self._animations.Fire:Play()
			self:Delay(0.5)
			self:Face(vector3, TweenInfo.new(0.25), true)
			local start = self.Model.PrimaryPart:FindFirstChild("Start", true)

			if start then
				self:Delay(0.25)
				local clone = CorruptedCommander.Bullet:Clone()

				clone.Parent = workspace.Trash
				clone.CFrame = CFrame.new(start.WorldPosition, vector3)

				local v = (start.WorldPosition - vector3).Magnitude / 40

				TweenService:Create(clone, TweenInfo.new(v, Enum.EasingStyle.Linear), {
					Position = vector3 + Vector3.new(0, 1, 0)
				}):Play()

				TimescaleUtilities.CleanUp(clone, v + 0.1)
			end

			self:Delay(0.85)
		end,
		Death = function()
			self._animations.Death:Play()
			self:Delay(1.33)
		end,
		PlaceSentry = function()
			self._animations.Sentry:Play()
			self:Delay(3)
		end
	}
end

return Animator