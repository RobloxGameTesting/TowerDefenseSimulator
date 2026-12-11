local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local NPCReplicator = require(ReplicatedStorage.Client.Modules.Replicators.NPCReplicator)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local Explosion = ReplicatedStorage.Assets.Effects.Mob.MoonShade.Explosion
local Aura = ReplicatedStorage.Assets.Effects.Mob.MoonShade.Aura

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")
	local v = Animation.new({
		Track = animations:WaitForChild("Pray"),
		Target = animationController,
		Preload = true,
		Entity = self
	})

	local v2 = Animation.new({
		Track = animations:WaitForChild("Death"),
		Target = animationController,
		Preload = true,
		Entity = self
	})

	function self:_addAura(parent)
		local npc = NPCReplicator.GetNPCFromModel(parent)

		if not npc or parent:FindFirstChild("MoonShadeAura") then
			return
		end

		local moonShadeAura = Aura:Clone()

		local model = Instance.new("Model")
		moonShadeAura.Parent = model
		model:ScaleTo(npc.Height * 2 / moonShadeAura.Size.Y)
		moonShadeAura.Parent = nil
		model:Destroy()

		moonShadeAura.Name = "MoonShadeAura"
		moonShadeAura.CFrame = npc.PrimaryPart.CFrame

		local weldConstraint = Instance.new("WeldConstraint")
		weldConstraint.Part0 = moonShadeAura
		weldConstraint.Part1 = npc.PrimaryPart
		weldConstraint.Parent = moonShadeAura

		moonShadeAura.Parent = parent
		EmitterManager.toggle(moonShadeAura, true)

		local changedConnection = nil
		changedConnection = npc.StatusEffectRenderer.Changed:Connect(function(_, p)
			if p then
				return
			end

			for _, v3 in self.Stats.ModifiersGiven do
				if npc.StatusEffectRenderer:has(Enum2.Modifier.ToString(v3)) then
					return
				end
			end

			changedConnection:Disconnect()
			EmitterManager.toggle(moonShadeAura, false)
			TimescaleUtilities.Delay(2, function()
				if moonShadeAura and moonShadeAura.Parent then
					moonShadeAura:Destroy()
				end
			end)
		end)
	end

	self._stateManager = StateManager.new()
	self.Maid:Mark(function()
		self._stateManager:Destroy()
	end)

	self._stateManager:addStates({
		{ name = "Walk" },
		{
			name = "Pray",
			onEnter = function()
				v:Play(0)
			end,
			onLeave = function()
				v:Stop(0)
			end
		}
	})

	self._stateManager:changeState("Walk")

	self.Executables = {
		ChangeState = function(p: string)
			self._stateManager:changeState(p)
		end,
		Death = function()
			if self.WalkTrack then
				self.WalkTrack:Stop(0)
			end

			v2:Play(0)
		end,
		Explosion = function(position: Vector3, p: number, items)
			local clone = Explosion:Clone()
			clone:PivotTo(CFrame.new(position))
			clone:ScaleTo(p * 2 / clone.PrimaryPart.Size.X)
			clone.Parent = workspace:FindFirstChild("Trash")

			EmitterManager.manualEmit(clone.PrimaryPart)

			TimescaleUtilities.Delay(3, function()
				if clone and clone.Parent then
					clone:Destroy()
				end
			end)

			for _, model in items do
				if model:IsA("Model") then
					self:_addAura(model)
				end
			end
		end
	}
end

return Animator