local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage.Shared.Modules
local Interfaces = ReplicatedStorage.Client.Interfaces
local Shared = script.Parent.Parent.Shared
local EasySound = require(Modules.EasySound)
local MechaBaseUtils = require(Shared.MechaBaseUtils)
local ServerTicks = require(Modules.ServerTicks)
local Sounds = require(script.Parent.Sounds)
local TooltipStore = require(Interfaces.Stores.Shared.TooltipStore)

local ShockBarrierAnimator = {}
ShockBarrierAnimator.__index = ShockBarrierAnimator

ShockBarrierAnimator._barriers = {}

function ShockBarrierAnimator.new(data)
	local object = setmetatable({}, ShockBarrierAnimator)
	object._pathDistance = data.pathDistance
	object._tower = data.tower
	object.id = data.id
	object.pathName = data.pathName
	object.boundary = data.boundary

	local clone = MechaBaseUtils.getMechaBaseAsset("ShockBarrier", object._tower.Model.Name):Clone()

	for _, part in clone:GetDescendants() do
		if part:IsA("BasePart") then
			part.CanQuery = part == clone.PrimaryPart or part.Transparency < 1
		end
	end

	clone.PrimaryPart:AddTag("CanHitRay")
	clone.PrimaryPart.PivotOffset = clone.PrimaryPart.HeightOffset.CFrame
	clone:PivotTo(data.cframe)
	clone.Parent = workspace:FindFirstChild("Trash") or workspace
	object._model = clone
	object._removeTooltip = TooltipStore.registerModel(clone, function()
		return {
			tooltipType = "Health",
			tooltipValue = {
				Name = `{object._tower.OwnerName}'s Shock Barrier`,
				Model = clone,
				IsEnemy = false,
				NoHealth = true,
				TimeLeft = math.max(data.lifetime - (ServerTicks.getTime() - data.spawnedAt), 0),
				MaxTimeLeft = data.lifetime,
				Stats = { Damage = data.damage }
			}
		}
	end)

	local idle = (Sounds.ShockBarrier[object._tower.Model.Name] or Sounds.ShockBarrier.Default).Idle
	object._idleSound = EasySound.Play({
		id = idle.id,
		volume = idle.volume,
		emitter = idle.emitter,
		looped = idle.looped,
		parent = clone.PrimaryPart,
		audioGroup = "Towers"
	})

	ShockBarrierAnimator._barriers[object.id] = object
	return object
end

function ShockBarrierAnimator:zap()
	local model = self._model

	if not model then
		return
	end

	local zap = (Sounds.ShockBarrier[self._tower.Model.Name] or Sounds.ShockBarrier.Default).Zap
	EasySound.Play({
		id = zap.id,
		volume = zap.volume,
		emitter = zap.emitter,
		position = model:GetPivot().Position,
		audioGroup = "Towers",
		destroyOnEnd = true
	})
end

function ShockBarrierAnimator:Destroy()
	ShockBarrierAnimator._barriers[self.id] = nil

	if self._removeTooltip then
		self._removeTooltip()
		self._removeTooltip = nil
	end

	if self._idleSound then
		EasySound.Destroy(self._idleSound)
		self._idleSound = nil
	end

	if self._model then
		self._model:Destroy()
		self._model = nil
	end
end

return ShockBarrierAnimator