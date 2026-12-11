local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local PhysicsUtils = require(ReplicatedStorage.Shared.Modules.PhysicsUtils)

local Animator = {}
Animator.__index = Animator

local _ = { loop = 73931467975388, bump = 96775454942603 }

function Animator:ToggleSkate(p: string, enabled: boolean)
	local v = if p == "left" then self._leftSkate else self._rightSkate
	local trail

	if v then
		trail = v:FindFirstChildWhichIsA("Trail", true)
	end

	if trail then
		trail.Enabled = enabled
	end
end

function Animator:Initialize()
	local v = 0
	local instance = self.Character.Instance

	local humanoid = instance:WaitForChild("Humanoid")
	local humanoidRootPart = instance:WaitForChild("HumanoidRootPart")

	local iceSkates = instance:WaitForChild("Ice Skates")
	local iceSkateBlades_L = iceSkates:WaitForChild("IceSkateBlades_L")
	local iceSkateBlades_R = iceSkates:WaitForChild("IceSkateBlades_R")

	if self.Preview then
		return
	end

	self._root = humanoidRootPart
	self._leftSkate = iceSkateBlades_L
	self._rightSkate = iceSkateBlades_R

	if self.Local then
		self._walking = false
		self._moving = false

		self._humanoid = humanoid
		self._hipHeight = humanoid.HipHeight
		humanoid.HipHeight += 0.3

		self._linearVelocity = PhysicsUtils.createLinearVelocity({
			attachment0 = humanoidRootPart:FindFirstChild("RootRigAttachment"),
			maxAxesForce = Vector3.new(1e999, 0, 1e999)
		})

		self._alignOrientation = PhysicsUtils.createAlignOrientation({
			attachment0 = humanoidRootPart:FindFirstChild("RootRigAttachment"),
			responsiveness = 50
		})

		self._linearVelocity.Parent = humanoidRootPart
		self._alignOrientation.CFrame = humanoidRootPart.CFrame.Rotation
		self._alignOrientation.Parent = humanoidRootPart

		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.FilterDescendantsInstances = { instance }
		raycastParams.RespectCanCollide = true

		self._thread = RunService.Heartbeat:Connect(function(dt)
			local v2 = humanoid.MoveDirection * Vector3.new(1, 0, 1)
			v = math.lerp(v, 30, dt * 1.5)

			humanoidRootPart.AssemblyAngularVelocity *= Vector3.new(0, 1, 0)
			self._linearVelocity.VectorVelocity = humanoidRootPart.CFrame.LookVector * Vector3.new(1, 0, 1) * v

			if math.abs(v2.X) > 0 then
				self._alignOrientation.CFrame = self._alignOrientation.CFrame:Lerp(
					CFrame.lookAt(humanoidRootPart.Position, humanoidRootPart.Position + v2),
					dt * 4
				)
			end

			local blockcast = workspace:Blockcast(
				humanoidRootPart.CFrame,
				humanoidRootPart.Size,
				humanoidRootPart.CFrame.LookVector * 1,
				raycastParams
			)

			if blockcast then
				self:Stop()

				local lookVector = CFrame.lookAt(humanoidRootPart.Position, blockcast.Position).LookVector

				EasySound.Play({
					id = 96775454942603,
					parent = humanoidRootPart,
					position = blockcast.Position,
					volume = 1,
					soundGroupName = "Emotes",
					timeScaled = false,
					destroyOnEnd = true
				})

				EmitterManager.Emit("IceSkateBump", CFrame.new(blockcast.Position), 2)

				humanoidRootPart.AssemblyLinearVelocity = (-lookVector * Vector3.new(1, 0, 1) + Vector3.new(0, 0.4, 0)) * 10 * humanoidRootPart.AssemblyMass
			end
		end)
	end

	self:OnTrackPlayed("rbxassetid://93573822223548", function(object)
		local v2 = EasySound.Create({
			id = 73931467975388,
			looped = true,
			parent = self._root,
			volume = 0.5,
			soundGroupName = "Emotes",
			timeScaled = false
		})

		v2:Play()

		self.Maid:Mark(function()
			v2:Destroy()
		end)

		for _, v3 in { "Left", "Right" } do
			object:GetMarkerReachedSignal(`Enable{v3}`):Connect(function()
				self:ToggleSkate(v3:lower(), true)
			end)
			object:GetMarkerReachedSignal(`Disable{v3}`):Connect(function()
				self:ToggleSkate(v3:lower(), false)
			end)
		end
	end)
end

function Animator:Destroy()
	if self._thread and self._thread.Connected then
		self._thread:Disconnect()
	end

	if self._humanoid and self._hipHeight then
		self._humanoid.HipHeight = self._hipHeight
	end

	if self._linearVelocity then
		self._linearVelocity:Destroy()
	end

	if self._alignOrientation then
		self._alignOrientation:Destroy()
	end
end

return Animator