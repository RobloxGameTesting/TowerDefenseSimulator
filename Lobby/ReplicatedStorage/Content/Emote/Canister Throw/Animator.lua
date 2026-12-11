local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local RobloxPhysics = require(ReplicatedStorage.Shared.Modules.RobloxPhysics)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	if self.Preview then
		return
	end

	local instance = self.Character.Instance
	local canisterEmoteAccessory = instance:WaitForChild("CanisterEmoteAccessory")
	local handle = canisterEmoteAccessory.Handle
	local clone = instance:WaitForChild("SunflowerEmoteAccessory"):Clone()
	local animationController = clone:WaitForChild("AnimationController")

	local raycastParams = RaycastParams.new()

	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.RespectCanCollide = true
	raycastParams.IgnoreWater = true

	local function shatter(position: Vector3, normal: Vector3, flag: boolean)
		canisterEmoteAccessory:Destroy()

		EasySound.Play({
			id = 77545498887140,
			destroyOnEnd = true,
			volume = 0.5,
			position = position,
			soundGroupName = "Emotes",
			timeScaled = false
		})

		local v = CFrame.lookAlong(position, normal) * CFrame.Angles(-1.5707963267948966, 0, 0)

		EmitterManager.Emit("PlantGrow", v, 1.5)

		if flag then
			local sunDirection = Lighting:GetSunDirection()
			local extentsSize = clone:GetExtentsSize()
			local cframe = CFrame.lookAlong(
				position + Vector3.new(0, 1, 0) * extentsSize.Y / 2,
				(Vector3.new(sunDirection.X, 0, sunDirection.Z))
			)

			clone:PivotTo(cframe - Vector3.new(0, 2, 0))
			TweenService:Create(clone.Sunflower, TweenInfo.new(1), { CFrame = cframe }):Play()
			clone.Parent = workspace

			animationController:LoadAnimation(animationController.Animation):Play()

			Debris:AddItem(clone, 15)
		end

		self:Destroy()
	end

	self:OnTrackPlayed("rbxassetid://97453355718435", function(object)
		self._animEventConn = object:GetMarkerReachedSignal("Event"):Connect(function(p: string)
			if p == "Throw" then
				EasySound.Play({
					id = 133029099265014,
					destroyOnEnd = true,
					volume = 0.5,
					soundGroupName = "Emotes",
					parent = handle,
					timeScaled = false
				})

				raycastParams.FilterDescendantsInstances = RobloxPhysics.getExcludedInstances()

				local v = handle.Position
				self._throwConn = RunService.PostSimulation:Connect(function()
					local position = handle.Position
					local v2 = (position - v).Unit
					v = position

					if v2 ~= v2 then
						v2 = Vector3.new()
					end

					if v2.Magnitude == 0 then
						return
					end

					local raycastResult = workspace:Raycast(position, v2 * 2, raycastParams)

					if raycastResult then
						shatter(
							raycastResult.Position,
							raycastResult.Normal,
							raycastResult.Normal:FuzzyEq(Vector3.new(0, 1, 0), 0.5)
						)
					end
				end)
			end
		end)
	end)
end

function Animator:Destroy()
	if self._animEventConn then
		self._animEventConn:Disconnect()
		self._animEventConn = nil
	end

	if self._throwConn then
		self._throwConn:Disconnect()
		self._throwConn = nil
	end
end

return Animator