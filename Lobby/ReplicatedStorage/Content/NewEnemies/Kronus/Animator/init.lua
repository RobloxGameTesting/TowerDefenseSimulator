local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local random = Random.new()
local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	self._stateManager = StateManager.new()
	self._animations = {}
	self._beamEnabled = false

	local KronusAnimatorStates = require(script:WaitForChild("KronusAnimatorStates"))

	for _, kronusAnimatorState in pairs(KronusAnimatorStates) do
		self._stateManager:addState(kronusAnimatorState)
	end

	for _, child in ipairs(animations:GetChildren()) do
		local v = Animation.new({
			Track = child,
			Target = animationController,
			IgnorePriority = true,
			Preload = true,
			Entity = self
		})

		self._animations[child.Name] = v
	end

	self.Executables = {
		IceStorm = function(items)
			for _, item in items do
				local clone = ReplicatedStorage.Assets.Effects.Mob.FrostSpirit.Shards:GetChildren()[random:NextInteger(1, 2)]:Clone()

				clone.CFrame = CFrame.new(item.startPosition)
				clone.Parent = workspace

				TimescaleUtilities.Delay(item.delay, function()
					ItemDrop.Drop(
						item.startPosition,
						item.endPosition,
						clone,
						item.dtMultiplier,
						item.gravity,
						item.velocity,
						function(_, p, p2)
							return CFrame.new(p2, p).Rotation * CFrame.Angles(1.5707963267948966, 0, 0)
						end
					):andThen(function()
						for _, effect in clone:GetDescendants() do
							if effect:IsA("Beam") or effect:IsA("Trail") then
								effect.Enabled = false
							end
						end

						clone.Transparency = 1
						TimescaleUtilities.CleanUp(clone, 3)
						EmitterManager.Emit("FrostExplosion", CFrame.new(item.endPosition), 1)
					end)
				end)
			end
		end,
		ChangeState = function(p: string, ...)
			self._stateManager:changeState(p, self, ...)
		end,
		AreaIndicator = function(p: number, radius: number, cframe: CFrame, lifeTime: number)
			local guid = HttpService:GenerateGUID(false)
			AreaIndicatorStore.create(guid, {
				type = p > 0 and "normal" or "full",
				radius = radius,
				initialAngle = p > 0 and 0 or false,
				desiredAngle = p > 0 and p,
				color3 = Color3.fromRGB(255, 0, 64),
				cframe = p > 0 and cframe,
				position = p == 0 and cframe.Position,
				tweenInfo = TweenInfo.new(0.25),
				lifeTime = lifeTime
			})

			self:Wait(lifeTime + 1)
			AreaIndicatorStore.remove(guid)
		end
	}

	self:changeState("Walk")
end

function Animator:changeState(p: string, ...)
	self._stateManager:changeState(p, self, ...)
end

function Animator:playAnimation(p: string, p2: number?)
	local animation = self._animations[p]

	if animation then
		return animation:Play(p2)
	end

	warn(`{p} is not a valid animation of Frost Spirit`)
	return nil
end

function Animator.face(p, vector3: Vector3, value: number)
	if not vector3 then
		return p.Model.PrimaryPart.CFrame
	end

	local position = p.Model.PrimaryPart.Position
	local cframe = CFrame.lookAt(position, (Vector3.new(vector3.X, position.Y, vector3.Z)))

	TweenService:Create(
		p.Model.PrimaryPart,
		TweenInfo.new(value or 0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
		{ CFrame = cframe }
	):Play()

	return cframe
end

function Animator:getCurrentStateName()
	return self._stateManager.currentState.name
end

return Animator