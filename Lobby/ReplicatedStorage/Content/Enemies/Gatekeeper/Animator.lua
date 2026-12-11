game:GetService("Lighting")
game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
require(ReplicatedStorage.Client.Modules.Laser)
require(ReplicatedStorage.Shared.Modules.Projectile)
require(ReplicatedStorage.Client.Modules.Shaker)

require(ReplicatedStorage.Client.Modules.Replicators.ClientGameMiddleware)
require(ReplicatedStorage.Shared.Modules.EmitterManager)
require(ReplicatedStorage.Shared.Modules.Enum)
require(ReplicatedStorage.Shared.Modules.ItemDrop)
require(ReplicatedStorage.Shared.Modules.Lightning.LightningBolt)
require(ReplicatedStorage.Shared.Modules.Network)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

Random.new()

local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
ReplicatedStorage2.Assets.Effects.Mob:WaitForChild("Gatekeeper")

function Animator:Initialize()
	self.Shooting = false
	Random.new()

	function self.Face(p)
		local humanoidRootPart = self.Model.HumanoidRootPart

		return CFrame.new(humanoidRootPart.CFrame.Position, (Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z)))
	end

	function self.IgnoreList()
		local characters = {
			self.Model,
			workspace.Map.Boundaries,
			workspace.Towers,
			workspace.ClientUnits,
			workspace.CurrentCamera,
			workspace.Replicate
		}

		for _, child in pairs(game.Players:GetChildren()) do
			table.insert(characters, child.Character)
		end

		return characters
	end

	local v = Animation.new({
		Track = self.Model.Animations.Throw,
		Target = self.Model.AnimationController
	})

	local v2 = false
	local total = 0
	local v3 = CFrame.identity
	local v4 = 0

	local clone = self.Model.Handle:Clone()
	clone.Transparency = 1
	clone.Parent = workspace.Trash

	local _size = clone.Size
	self.Maid:Mark(clone)
	self._hitInfluence = 0

	self.Model:WaitForChild("Head")

	self.Maid:Mark(RunService.Heartbeat:Connect(function(dt)
		if not v2 then
			return
		end

		total += dt * 2.8

		local position = (v3 * CFrame.new(math.sin(-total) * v4, 0, math.cos(-total) * v4)).Position

		clone:PivotTo((self.Model.Handle.CFrame * CFrame.Angles(1.5707963267948966, 0, 0)):Lerp(
			CFrame.new(position) * CFrame.Angles(0, total * 6, 0),
			self._hitInfluence
		))

		clone.Transparency = 0

		if total > 6.283185307179586 then
			v2 = false
			clone.Transparency = 1
		end
	end))

	local function doSwing(p)
		total = 0
		local position = self.Model.Handle.Position
		self.Model.Handle.Transparency = 1

		v3 = CFrame.lookAt(position:Lerp(p, 0.5), p)
		v4 = (position - p).Magnitude * 0.5

		local face = self.Face(p)
		v2 = true

		spr.target(self, 1, 4, { _hitInfluence = 1 })
		TweenService:Create(
			self.Model.HumanoidRootPart,
			TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
			{ CFrame = face }
		):Play()

		self:Delay(1.7951958020513104)
		spr.target(self, 1, 3, { _hitInfluence = 0 })

		self:Delay(2.243994752564138)
	end

	local function endSwing()
		self.Model.Handle.Transparency = 0
	end

	self.Executables = {
		Death = function()
			Animation.new({
				Track = self.Model.Animations.Death,
				Target = self.Model.AnimationController
			}):Play()
		end,
		SwingStart = function()
			v:Play()
		end,
		SwingEnd = endSwing,
		Shoot = function(p)
			doSwing(p)
		end,
		Face = function(p)
			local face = self.Face(p)

			TweenService:Create(
				self.Model.HumanoidRootPart,
				TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
				{ CFrame = face }
			):Play()
		end
	}
end

return Animator