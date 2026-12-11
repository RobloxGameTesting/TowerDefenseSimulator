local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local v = {
	Player = {
		Equip = "rbxassetid://127864522375028",
		Idle = "rbxassetid://96552146652571",
		Walk = "rbxassetid://135440700509905",
		Jump = "rbxassetid://107510129856963"
	},
	Rig = {
		Equip = "rbxassetid://128224588975378",
		Idle = "rbxassetid://96546106027603",
		Walk = "rbxassetid://91499157202242",
		Jump = "rbxassetid://97450631824401"
	}
}

local _ = {
	Equip = 88749169834824,
	RightStep = 132283898354568,
	LeftStep = 128289635378856,
	Jump = 88749169834824
}

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local instance = self.Character.Instance
	local humanoidRootPart = instance:WaitForChild("HumanoidRootPart")
	local humanoid = instance:FindFirstChild("Humanoid")
	local bunnyMechEmoteRig = instance:WaitForChild("BunnyMechEmoteRig")
	local body = bunnyMechEmoteRig:WaitForChild("Body")

	local animator = bunnyMechEmoteRig:WaitForChild("AnimationController"):WaitForChild("Animator")

	local function playRigAnimation(p: string) -- 5 equivalent calls inferred from this helper
		return self:PlayTrack(p, nil, nil, nil, animator)
	end

	playRigAnimation(v.Rig.Idle) -- inferred equivalent call

	if self.Preview then
		humanoid.HipHeight = 2
		return
	end

	local walkSpeed = humanoid.WalkSpeed
	local v2 = true
	local v3 = true
	local lastTime = tick()
	local scale = instance:GetScale()
	local replicator = self:GetReplicator()

	EasySound.Play({
		id = 88749169834824,
		volume = 0.5,
		destroyOnEnd = true,
		soundGroupName = "Emotes",
		timeScaled = false,
		parent = body
	})

	if self.Local then
		humanoid.WalkSpeed = 0
		spr.target(humanoid, 0.3, 1, {
			CameraOffset = Vector3.new(0, 3, 0) * scale
		})
	end

	playRigAnimation(v.Rig.Equip) -- inferred equivalent call
	self:PlayTrack(v.Player.Equip).Stopped:Wait()

	local v4 = SpringClass.new(0, 1, 12)
	local v5 = playRigAnimation(v.Rig.Walk) -- inferred equivalent call
	local v6 = self.Local and self:PlayTrack(v.Player.Walk)

	local v7 = EasySound.Create({
		id = 128289635378856,
		volume = 0.5,
		soundGroupName = "Emotes",
		timeScaled = false,
		parent = body
	})

	local v8 = EasySound.Create({
		id = 128289635378856,
		volume = 0.5,
		soundGroupName = "Emotes",
		timeScaled = false,
		parent = body
	})

	local v9 = EasySound.Create({
		id = 88749169834824,
		volume = 0.5,
		playbackSpeed = 2,
		soundGroupName = "Emotes",
		timeScaled = false,
		parent = body
	})

	humanoid.WalkSpeed = walkSpeed

	v5:GetMarkerReachedSignal("Sound"):Connect(function(p: string)
		if humanoidRootPart.AssemblyLinearVelocity.Magnitude > 5 then
			if p == "LeftStep" then
				v7:Play()
			else
				v8:Play()
			end
		end
	end)

	if self.Local then
		self._humanoidConn = humanoid.StateChanged:Connect(function(_, p)
			if p == Enum.HumanoidStateType.Jumping then
				playRigAnimation(v.Rig.Jump) -- inferred equivalent call

				if self.Local then
					v2 = false
					v3 = false

					self:PlayTrack(v.Player.Jump)
					v9:Play()

					humanoid.WalkSpeed = 35
					self:ReplicateAction("Jump")

					humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
				end
			elseif p == Enum.HumanoidStateType.Landed then
				EasySound.Play({
					id = 132283898354568,
					volume = 0.5,
					destroyOnEnd = true,
					soundGroupName = "Emotes",
					timeScaled = false,
					parent = body
				})

				self:ReplicateAction("Land")

				v3 = true
				humanoid.WalkSpeed = walkSpeed
				lastTime = tick()
			end
		end)
	else
		replicator:GetStateChangedSignal("Jump"):Connect(function(p)
			if not p then
				EasySound.Play({
					id = 132283898354568,
					volume = 0.5,
					destroyOnEnd = true,
					soundGroupName = "Emotes",
					timeScaled = false,
					parent = body
				})

				return
			end

			playRigAnimation(v.Rig.Jump) -- inferred equivalent call
			self:PlayTrack(v.Player.Jump)
			v9:Play()
		end)
	end

	self._walkConn = RunService.PostSimulation:Connect(function()
		v4.t = humanoidRootPart.AssemblyLinearVelocity.Magnitude / 16

		local p = v4.p
		local v10 = humanoid:GetState() ~= Enum.HumanoidStateType.Freefall and math.clamp(p, 0.0001, 0.9999) or 0.001

		local v11 = math.max(2 - scale, 1)

		v5:AdjustWeight(v10)
		v5:AdjustSpeed(v10 * v11)

		if self.Local then
			v6:AdjustWeight(v10)
			v6:AdjustSpeed(v10 * v11)

			if not v2 and v3 and tick() - lastTime > 2 then
				humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
				v2 = true
			end
		end
	end)
end

function Animator:Destroy()
	if self.Preview then
		return
	end

	local humanoid = self.Character.Instance.Humanoid

	if self._walkConn then
		self._walkConn:Disconnect()
		self._walkConn = nil
	end

	if self._humanoidConn then
		self._humanoidConn:Disconnect()
		self._humanoidConn = nil
	end

	if self.Local then
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
		spr.target(humanoid, 1, 2, { CameraOffset = Vector3.new() })
	end
end

return Animator