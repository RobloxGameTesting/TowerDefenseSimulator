local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local CurrentCamera = workspace.CurrentCamera
local random = Random.new()
local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self._markerEffect = {
		ShowSnowball = function()
			local ammo = self.Model.Weapon:WaitForChild("Weapon"):FindFirstChild("Ammo")

			if ammo then
				ammo.Transparency = 0
			end
		end,
		HideSnowball = function()
			local ammo = self.Model.Weapon:WaitForChild("Weapon"):FindFirstChild("Ammo")

			if ammo then
				ammo.Transparency = 1
			end
		end
	}

	self.Executables = {
		Projectile = function(data)
			local goal = data.goal
			self:Face(goal)

			local delay = data.delay

			if delay then
				local v = math.max(delay - (workspace:GetServerTimeNow() - data.serverTime), 0)
				self:Animate("Windup")
				self:Wait(v)
			end

			local v = self:Animate("Fire")

			if self.Replicator:Get("Upgrade") < 3 then
				self:_trackAnimationEvents(v)
			end

			local weapon = self.Model.Weapon:WaitForChild("Weapon")
			local clone = weapon.Ammo:Clone()
			clone.Parent = CurrentCamera
			clone.Anchored = true

			for _, descendant in ipairs(clone:GetDescendants()) do
				if descendant:IsA("WeldConstraint") then
					descendant:Destroy()
				elseif descendant:IsA("Trail") then
					descendant.Enabled = true
				end
			end

			local handle = weapon:FindFirstChild("Handle")
			local position = handle and handle.Start.WorldCFrame.Position or weapon.Ammo.Position
			local number = random:NextNumber()

			if handle then
				local size = clone.Size
				clone.Size = Vector3.new(0.1, 0.1, 0.1)
				spr.target(clone, 0.6, 2, { Size = size })

				local start = handle.Start
				EmitterManager.manualEmit(start)

				local _fire = handle.Fire
			end

			ItemDrop.Drop(
				position,
				goal,
				clone,
				data.dtMultiplier,
				data.gravity,
				data.velocity,
				function(p: number, p2, p3)
					return (CFrame.lookAt(p3, p2) * CFrame.Angles(number - p, 0, 0)).Rotation
				end
			):andThen(function()
				if data.radius >= 4 then
					EmitterManager.Emit("SnowballAoeBlast", clone.CFrame)
				else
					EmitterManager.Emit("SnowballHit", clone.CFrame, data.radius * 0.5)
				end

				clone:Destroy()
			end)
		end
	}
end

function Animator:_trackAnimationEvents(object)
	local v = {}

	local function cleanUp()
		for _, connection in pairs(v) do
			connection:Disconnect()
		end
	end

	v.Marker = object:GetMarkerReachedSignal("Effect"):Connect(function(p: string)
		local v2 = self._markerEffect[p]

		if v2 then
			v2()
		end
	end)

	v.Ended = object.Ended:Connect(cleanUp)
	v.Stopped = object.Stopped:Connect(cleanUp)
end

return Animator