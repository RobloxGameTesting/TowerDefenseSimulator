local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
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
		local value = self.Model.Configuration.VFX.SwordTrail.Value

		local connection = object:GetMarkerReachedSignal("Trail"):Connect(function(p)
			if p == "Enable" then
				value.Enabled = true
			else
				value.Enabled = false
			end
		end)
		object.Ended:Connect(function()
			connection:Disconnect()
		end)
	end

	local cframe = nil
	self._stateManager:addStates({
		{
			name = "Spawning",
			onEnter = function()
				self._animations.Spawn:Play(0)
			end
		},
		{
			name = "Walking",
			onEnter = function()
				self._animations.Walk:Play()
			end
		},
		{
			name = "Attack1",
			onEnter = function(p)
				cframe = self.Model.PrimaryPart.CFrame
				local face = self:_face(p)
				self.Rotation = CFrame.new() * face.Rotation

				self:_trackAnimationEvents((self._animations.Attack1:Play()))
			end
		},
		{
			name = "Attack2",
			onEnter = function(p)
				local face = self:_face(p)
				self.Rotation = CFrame.new() * face.Rotation

				self:_trackAnimationEvents((self._animations.Attack2:Play()))
			end
		},
		{
			name = "Attack3",
			onEnter = function(p)
				local face = self:_face(p)
				self.Rotation = CFrame.new() * face.Rotation

				self:_trackAnimationEvents((self._animations.Attack3:Play()))
			end
		},
		{
			name = "Death",
			onEnter = function()
				self._animations.Death:Play()
			end
		}
	})

	self.Executables = {
		AreaIndicator = function(p: number, radius: number, cframe2: CFrame, lifeTime: number)
			local guid = HttpService:GenerateGUID(false)
			AreaIndicatorStore.create(guid, {
				type = p > 0 and "normal" or "full",
				radius = radius,
				initialAngle = p > 0 and 0 or false,
				desiredAngle = p > 0 and p,
				color3 = Color3.fromRGB(255, 0, 64),
				cframe = p > 0 and cframe2,
				position = p == 0 and cframe2.Position,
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

	local timeSpawned = self.Replicator:WaitForState("TimeSpawned")

	if workspace:GetServerTimeNow() - timeSpawned < 0.5 then
		self._stateManager:changeState("Spawning")
	else
		self._stateManager:changeState("Walking")
	end
end

return Animator