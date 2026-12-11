local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

local function playAnimation(model, childName)
	local animations = model:FindFirstChild("Animations")
	local animationController = model:FindFirstChild("AnimationController")

	if not (animations and animationController) then
		return
	end

	local child = animations:FindFirstChild(childName)

	if not child then
		return
	end

	Animation.new({ Track = child, Target = animationController }):Play()
end

function Animator:Initialize()
	self.Executables = {
		Stomp = function(position, p)
			self:Face(position)
			playAnimation(self.Model, "Stomp")

			self:Delay(0.75, function()
				if p then
					EffectsController.GroundSmash(CFrame.new(position), p)

					Shaker:Shake({ 5, 10, 0, 1.5 }, 0.5, 1, {
						position = position,
						radius = p * 8
					})
				end

				local hitVFX = self.Model:FindFirstChild("HitVFX")

				if hitVFX then
					local clone = hitVFX:Clone()
					clone.Position = position
					clone.Parent = workspace
					EmitterManager.manualEmit(clone)
					self:Delay(0.5, function()
						clone:Destroy()
					end)
				end
			end)
		end,
		Death = function()
			playAnimation(self.Model, "Death")
			EasySound.Play({
				id = "rbxassetid://79908583643458",
				parent = self.Model.PrimaryPart,
				audioGroup = "Enemies",
				destroyOnEnd = true
			})
		end,
		LaneSwitch = function(p, p2, duration)
			local path = GameState.Paths[self.PathTeam]
			local v = path and path[p]
			local primaryPart = self.Model.PrimaryPart or self.Model:FindFirstChild("RootPart")

			if not (v and primaryPart) then
				return
			end

			local scalar = v:GetScalar(p2)
			local scalar2 = v:GetScalar(p2 + 1)

			self:Face(scalar, TweenInfo.new((math.min(duration, 0.35))), true)
			EasySound.Play({
				id = "rbxassetid://85325609576956",
				parent = self.Model.PrimaryPart,
				audioGroup = "Enemies",
				destroyOnEnd = true
			})

			playAnimation(self.Model, "Jump")

			TweenService:Create(
				primaryPart,
				TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
				{
					CFrame = CFrame.new(scalar, scalar2) * CFrame.new(0, self.Height, 0)
				}
			):Play()
		end,
		PathChange = function(pathName, pathDistance)
			self.PathName = pathName
			self.PathDistance = pathDistance

			self:RefreshPath(nil, nil, true)
		end
	}
end

return Animator