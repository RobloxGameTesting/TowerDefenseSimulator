local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Bezier = require(ReplicatedStorage.Shared.Modules.Bezier)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local Animator = {}

Animator.__index = Animator

local riftWalker = ReplicatedStorage.Assets.Effects.Mob["Rift Walker"]
local VoidReaper = ReplicatedStorage.Assets.Effects.Mob.VoidReaper

function Animator:_playAnimation(p)
	local animation = self._animations[p]

	if animation then
		animation:Play()
	end
end

function Animator:Initialize()
	local create = Create("Sound", {
		Name = "SummonPortal",
		SoundId = "rbxassetid://131219069628768",
		Volume = 0.75,
		Parent = self.Model.PrimaryPart
	})

	create.SoundGroup = SoundService.Enemies

	self._dead = false

	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	self._stateManager = StateManager.new()
	self._animations = {}

	for _, child in animations:GetChildren() do
		if child.Name ~= "Walk" then
			self._animations[child.Name] = Animation.new({
				Track = child,
				Target = animationController,
				Preload = true
			})
		end
	end

	self._stateManager:addStates({
		{
			name = "Walking",
			onEnter = function() end
		},
		{
			name = "Portal",
			onEnter = function(p)
				self:Face(p, TweenInfo.new(0.75), true)
				self:_playAnimation("SpellThrow")

				self:Delay(0.1)

				for _ = 1, 4 do
					local clone = riftWalker.Trail:Clone()

					local clone2 = create:Clone()
					clone2.PlaybackSpeed = Random.new():NextNumber(0.9, 1.1)
					clone2.Volume = 0.45
					clone2.Parent = clone
					clone2:Play()

					local v = {
						self.Model.scepterObject.Position,
						self.Model.scepterObject.Position:Lerp(p, 0.5) + Vector3.new(0, 10, 0),
						p + Vector3.new(0, 1.25, 0)
					}

					local v2 = Bezier.new(unpack(v))

					clone.Position = v2:Get(0)

					local total = 0
					local heartbeatConnection = nil
					local v3 = Random.new():NextNumber(1.3, 2.1) / 1.25
					heartbeatConnection = RunService.Heartbeat:Connect(function(dt: number)
						total += dt * v3 * GameState.TimeScale
						local v4 = math.clamp(total, 0, 1)

						clone.Position = v2:Get(v4)

						if v4 >= 1 then
							heartbeatConnection:Disconnect()
							TimescaleUtilities.CleanUp(clone, 2)
						end
					end)

					clone.Parent = workspace.Trash
					TimescaleUtilities.Wait(Random.new():NextNumber(0.08, 0.1))
				end
			end
		},
		{
			name = "Summon",
			onEnter = function()
				self:_playAnimation("Summon")
			end
		},
		{
			name = "Death",
			onEnter = function()
				self:_playAnimation("Death")
			end
		}
	})

	self.Executables = {
		ChangeState = function(p: string, ...)
			self._stateManager:changeState(p, ...)
		end,
		Effect = function()
			self:Delay(1)

			local clone = VoidReaper.NewSummonVFX:Clone()
			clone.CFrame = CFrame.new(self.Model.PrimaryPart.Node.WorldPosition + Vector3.new(0, 0.1, 0))
			EmitterManager.manualEmit(clone)
			clone.Parent = workspace

			TimescaleUtilities.CleanUp(clone, 3)
		end
	}
end

return Animator