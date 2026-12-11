local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local module = require("@self/FarmSkins")
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

local Animator = {}
Animator.__index = Animator

local random = Random.new()

local function bezier(p, p2, position, total) -- 1 equivalent call inferred from this helper
	return (1 - total) ^ 2 * p + 2 * (1 - total) * total * p2 + total ^ 2 * position
end

function Animator:Initialize()
	local v = module[self.Model.Name] or {}
	local rootPart = self.Model:FindFirstChild("RootPart") or self.Model.HumanoidRootPart
	local effect = self.Model:FindFirstChild("Effect") or rootPart:FindFirstChild("Effect")
	local placementVFX = self.Model:FindFirstChild("PlacementVFX")

	if placementVFX then
		EmitterManager.manualEmit(placementVFX)
	end

	if v.onUpgrade then
		self.OnUpgrade:Connect(function(p)
			v.onUpgrade(self, p)
		end)
		v.onUpgrade(self, self:GetLevel())
	end

	if v.onInitialize then
		v.onInitialize(self)
	end

	self.Executables = {
		Cash = function(p)
			local coin = rootPart:FindFirstChild("Coin")

			if coin and coin:IsA("Sound") then
				EasySound.Play({
					id = coin.SoundId,
					parent = rootPart,
					audioGroup = "Towers",
					playbackSpeed = 1,
					destroyOnEnd = true
				})
			end

			local v2 = self.Model:FindFirstChild(`Effect_Lvl{self:GetLevel()}`) or effect

			if v2 then
				EmitterManager.manualEmit(v2)
			end

			local playerByUserId = Players:GetPlayerByUserId(self.Model.Owner.Value)

			local humanoidRootPart = playerByUserId
				and playerByUserId.Character
				and playerByUserId.Character:FindFirstChild("HumanoidRootPart")

			if v.onCash then
				self:_spawn(v.onCash, self, humanoidRootPart)
			end

			if humanoidRootPart and p > 0 and not v.replacesDefaultCash then
				local v3 = humanoidRootPart.CFrame * CFrame.new(
					humanoidRootPart.Size.X / 2 * random:NextNumber(-1, 1),
					humanoidRootPart.Size.Y / 2 * random:NextNumber(-1, 1),
					humanoidRootPart.Size.Z / 2 * random:NextNumber(-1, 1)
				)

				EffectsController.Cash(rootPart.Position, v3.Position)
			end
		end
	}
end

function Animator:_spawn(callback, ...)
	local thread = nil
	local function cancel()
		if thread and coroutine.status(thread) == "suspended" then
			task.cancel(thread)
		end
	end

	self.Maid:Mark(cancel)
	thread = task.spawn(function(...)
		callback(...)
		self.Maid:Unmark(cancel)
	end, ...)
end

function Animator._flyToOwner(p, instance, vector3: Vector3, p2, p3)
	local v = vector3 + Vector3.new(random:NextNumber(-20, 20), random:NextNumber(10, 25), random:NextNumber(-20, 20))
	local total = 0
	local heartbeatConnection = nil
	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		local position = p2.Position
		total += dt * GameState.TimeScale / 0.8

		if total >= 1 then
			heartbeatConnection:Disconnect()
			p.Maid:Unmark(heartbeatConnection)
			p.Maid:Unmark(instance)

			if p3.OnArrive then
				p3.OnArrive(position)
			end

			instance:Destroy()
		else
			p3.Move(bezier(vector3, v, position, total), total) -- inferred equivalent call
		end
	end)

	p.Maid:Mark(heartbeatConnection)
	p.Maid:Mark(instance)
end

return Animator