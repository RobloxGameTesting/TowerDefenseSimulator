local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RunService = game:GetService("RunService")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local NPCReplicator = require(ReplicatedStorage.Client.Modules.Replicators.NPCReplicator)
require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

local random = Random.new()

function Animator:Initialize()
	local humanoidRootPart = self.Model:WaitForChild("HumanoidRootPart")
	local head = self.Model.Head
	local torso = self.Model.Torso
	local torso2 = self.Model:WaitForChild("HumanoidRootPart"):WaitForChild("Torso")

	local number = random:NextNumber(0, 6.283185307179586)
	local number2 = random:NextNumber(0, 6.283185307179586)
	local number3 = random:NextNumber(0, 6.283185307179586)
	local v = -5
	local v2 = 0
	local v3 = 0
	local v4 = 1
	local total = 0

	EasySound.Play({
		name = "Intro",
		id = 92112356230050,
		playbackSpeed = random:NextNumber(0.8, 1.2),
		parent = humanoidRootPart,
		destroyOnEnd = true,
		soundGroupName = "Enemies"
	})

	local v5 = EasySound.Play({
		name = "Loop",
		id = 96121327067512,
		volume = 0.25,
		parent = humanoidRootPart,
		looped = true,
		delay = 1,
		destroyOnEnd = true,
		soundGroupName = "Enemies"
	})

	local color = head.Color
	local color2 = torso.Color
	head.Color = Color3.new()
	torso.Color = Color3.new()
	TweenService:Create(head, TweenInfo.new(1), { Color = color }):Play()
	TweenService:Create(torso, TweenInfo.new(1), { Color = color2 }):Play()

	self.Maid:Mark(RunService.RenderStepped:Connect(function(dt: number)
		local v6 = dt * GameState.TimeScale

		v = math.lerp(v, v2, v6)
		v3 = math.lerp(v3, v4, v6)

		torso2.C0 = CFrame.new(0, v + math.sin(number3 + total * 2) * 0.5, 0) * CFrame.Angles(
			0,
			1.0471975511965976 * (number + total),
			math.cos(number2 + total * 2) * 0.17453292519943295
		)

		total += v6 * v3
	end))

	self.Executables = {
		Death = function()
			v2 = -2.5
			v4 = 0

			EmitterManager.manualEmit(humanoidRootPart.Explosion)

			for _, descendant in ipairs(self.Model:GetDescendants()) do
				if descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") then
					descendant.Enabled = false
				elseif descendant:IsA("BasePart") then
					TweenService:Create(descendant, TweenInfo.new(2), { Color = Color3.new() }):Play()
				end
			end

			v5:Stop()
			EasySound.Play({
				name = "Shutdown",
				id = 123578756399413,
				parent = humanoidRootPart,
				playbackSpeed = random:NextNumber(0.8, 1.2),
				destroyOnEnd = true,
				soundGroupName = "Enemies"
			})
		end
	}

	local function updateTarget(target)
		if not target then
			return
		end

		local npc = NPCReplicator.GetNPCFromFolder(target)

		if not npc then
			return
		end

		local beamAttachment = head:WaitForChild("BeamAttachment")
		local beamAttachment2 = npc.Model.PrimaryPart:FindFirstChild("BeamAttachment")

		if not beamAttachment2 then
			return
		end

		for _, beam in ipairs(beamAttachment:GetChildren()) do
			if beam:IsA("Beam") then
				beam.Attachment1 = beamAttachment2
			end
		end
	end

	local target = self.Replicator:WaitForState("Target")

	if target then
		updateTarget(target)
	end

	self.Replicator:GetStateChangedSignal("Target"):Connect(updateTarget)
end

return Animator