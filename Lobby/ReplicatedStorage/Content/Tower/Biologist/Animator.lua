local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local CustomProjectile = require(ReplicatedStorage.Shared.Modules.CustomProjectile)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Biologist = ReplicatedStorage.Assets.Effects.Projectile.Biologist

local Animator = {}
Animator.__index = Animator

local function stepProjectile(data)
	local alpha = data.alpha
	local elapsedTime = data.elapsedTime
	local start = data.start
	local goal = data.goal
	local magnitude = (start - goal).Magnitude
	local lerped = start:Lerp(goal, alpha)
	local v = math.sin(alpha * 3.141592653589793) * magnitude / 2

	local v2 = lerped + Vector3.new(0, 1, 0) * v
	local v3 = data.originalRotation * CFrame.Angles(elapsedTime * 4, elapsedTime * 4, 0)

	return CFrame.new(v2) * v3
end

function Animator:Initialize()
	local name = self.Model.Name
	local primaryPart = self.Model.PrimaryPart
	local root = primaryPart:WaitForChild("ROOT")

	self._originalDirection = self.Model.PrimaryPart.CFrame.LookVector

	self.Executables = {
		Throw = function(_: Vector3, position: Vector3, p: number, p2: number, flag: boolean)
			local v = p2 + p
			local start = root["MCH_INT_SHOULDER_SOCKET.R"]["ARM.R"]["DEF_ARM.R"].Start

			local DEF_CANISTER_1 = root["MCH_INT_SHOULDER_SOCKET.L"]["ARM.L"]["DEF_ARM.L"].DEF_CANISTER_1

			local clone = (flag and Biologist[`{name}MaxCanister`] or Biologist[`{name}BaseCanister`]):Clone()
			clone.Parent = workspace.CurrentCamera

			self:Face(position)
			local v2 = self:Animate("Throw")
			v2:AdjustSpeed(1 / (p * 3.2 / v2.Length))

			self.Model.PrimaryPart.Summon:Play()

			TimescaleUtilities.Delay(v / 2, function()
				v2:Stop()
				local v3 = self:Animate("Fire")
				v3:AdjustSpeed(1 / (v / v3.Length))
			end)

			self:Wait(p)

			if not self:IsAlive() then
				return
			end

			local worldCFrame = DEF_CANISTER_1.WorldCFrame
			CustomProjectile:ThrowProjectile(
				worldCFrame.Position,
				position,
				p2,
				clone.PrimaryPart,
				stepProjectile,
				function()
					clone:Destroy()

					if not self:IsAlive() then
						return
					end

					local soundId = primaryPart.Shatter.SoundId
					EasySound.Play({
						id = soundId,
						position = position,
						volume = primaryPart.Shatter.Volume,
						audioGroup = "Towers",
						destroyOnEnd = true
					})

					EmitterManager.Emit("PlantGrow", CFrame.new(position - Vector3.new(0, 0.5, 0)))

					self:_createBeam(start.WorldPosition, position)
				end,
				{ originalRotation = worldCFrame.Rotation }
			)
		end
	}
end

function Animator:_createBeam(worldPosition: Vector3, worldPosition2: Vector3)
	local primaryPart = self.Model.PrimaryPart
	local magnitude = (worldPosition2 - worldPosition).Magnitude

	local attachment = Create("Attachment", {
		Name = "BeamEnd",
		WorldPosition = worldPosition2,
		Parent = workspace.Terrain
	})

	local clone = primaryPart.BeamStart:Clone()

	for _, beam in clone:GetChildren() do
		if not beam:IsA("Beam") then
			continue
		end

		beam.Attachment1 = attachment
		beam.Enabled = true
	end

	clone.WorldPosition = worldPosition
	clone.Parent = workspace.Terrain

	local v = magnitude / 15
	local tween = TweenService:Create(clone, TweenInfo.new(v), { WorldPosition = worldPosition2 })

	tween:Play()
	tween.Completed:Once(function()
		clone:Destroy()
		attachment:Destroy()
	end)
end

return Animator