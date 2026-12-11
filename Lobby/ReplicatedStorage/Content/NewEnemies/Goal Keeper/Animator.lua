local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	self._stateManager = StateManager.new()
	self._animations = {}

	for _, child in ipairs(animations:GetChildren()) do
		self._animations[child.Name] = Animation.new({
			Track = child,
			Target = animationController,
			Preload = true
		})
	end

	function self:_face(vector3: Vector3)
		local position = self.Model.PrimaryPart.Position
		local cframe = CFrame.new(position, (Vector3.new(vector3.X, position.Y, vector3.Z)))

		TweenService:Create(
			self.Model.PrimaryPart,
			TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
			{ CFrame = cframe }
		):Play()

		return cframe
	end

	function self:_trackAnimationEvents(object)
		local connection = object:GetMarkerReachedSignal("Trail"):Connect(function(p)
			if p == "Enable" then
				self.Model.Handle.Trail.Enabled = true
			else
				self.Model.Handle.Trail.Enabled = false
			end
		end)
		object.Ended:Connect(function()
			connection:Disconnect()
		end)
	end

	self._stateManager:addStates({
		{
			name = "Walking",
			onEnter = function()
				self._animations.Walk:Play()
			end
		},
		{
			name = "Attack",
			onEnter = function(p)
				local face = self:_face(p)
				self:_trackAnimationEvents((self._animations.Attack:Play()))
				EmitterManager.manualEmit(self.Model.VFX)
				self.Rotation = CFrame.new() * face.Rotation
			end
		}
	})

	self.Executables = {
		HitVFX = function(instance)
			if not (instance and instance.PrimaryPart) then
				return
			end

			local hitVFX = self.Model.VFX:FindFirstChild("HitVFX")

			if not (hitVFX and hitVFX:IsA("Attachment")) then
				return
			end

			local clone = hitVFX:Clone()
			clone.Parent = instance.PrimaryPart
			EmitterManager.manualEmit(clone)
			TimescaleUtilities.CleanUp(clone, 3)
		end,
		AreaIndicator = function(desiredAngle: number, radius: number, cframe: CFrame, lifeTime: number)
			local guid = HttpService:GenerateGUID(false)

			AreaIndicatorStore.create(guid, {
				type = "normal",
				radius = radius,
				initialAngle = 0,
				desiredAngle = desiredAngle,
				color3 = Color3.fromRGB(255, 0, 64),
				cframe = cframe * CFrame.new(0, -3.5, 0),
				tweenInfo = TweenInfo.new(0.25),
				lifeTime = lifeTime
			})

			TimescaleUtilities.Wait(lifeTime + 1)

			AreaIndicatorStore.remove(guid)
		end,
		ChangeState = function(p: string, ...)
			self._stateManager:changeState(p, ...)
		end
	}
end

return Animator