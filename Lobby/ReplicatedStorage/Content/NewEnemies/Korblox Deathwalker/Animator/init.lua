local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local Animator = {}
Animator.__index = Animator

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Include
raycastParams.FilterDescendantsInstances = { workspace.Map, workspace.Ground }

local function createAreaIndicator(data)
	local guid = HttpService:GenerateGUID(false)
	AreaIndicatorStore.create(guid, {
		type = data.angle < 360 and "normal" or "full",
		radius = data.radius,
		initialAngle = data.angle < 360 and 0 or false,
		desiredAngle = data.angle < 360 and data.angle,
		color3 = Color3.fromRGB(255, 0, 64),
		cframe = data.angle < 360 and data.cframe,
		position = data.angle == 360 and data.cframe.Position,
		tweenInfo = TweenInfo.new(0.25),
		lifeTime = data.openTime
	})

	TimescaleUtilities.Delay(data.openTime + 1, function()
		AreaIndicatorStore.remove(guid)
	end)
end

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	self._animations = {}
	self._stateManager = StateManager.new()

	for _, child in animations:GetChildren() do
		local v = Animation.new({ Track = child, Target = animationController })

		self._animations[child.Name] = v
	end

	local KorbloxDeathwalkerAnimatorStates = require(script:WaitForChild("KorbloxDeathwalkerAnimatorStates"))
	self._stateManager:addStates(KorbloxDeathwalkerAnimatorStates)

	self.Executables = {
		AreaIndicators = function(list)
			for _, item in ipairs(list) do
				createAreaIndicator(item)
			end
		end,
		ChangeState = function(p: string, ...)
			self._stateManager:changeState(p, self, ...)
		end
	}
end

function Animator:animate(p: string)
	local animation = self._animations[p]

	if animation then
		animation:Play()
	else
		warn(`{p} is not an animation`)
	end
end

function Animator.face(p, vector3: Vector3, value: number)
	local primaryPart = p.Model.PrimaryPart
	local cframe = CFrame.lookAt(primaryPart.Position, (Vector3.new(vector3.X, primaryPart.Position.Y, vector3.Z)))

	TweenService:Create(primaryPart, TweenInfo.new(value or 0.5), { CFrame = cframe }):Play()

	return cframe
end

return Animator