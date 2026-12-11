local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local Dependencies = require(script.Parent.Parent.Dependencies)
local trove = Dependencies.get("Trove")
local charm = Dependencies.get("Charm")
local fractalitySpring = Dependencies.get("FractalitySpring")

require(script.Parent.Parent.Types)
local Atoms = require(script.Parent.Parent.Atoms)
local Config = require(script.Parent.Parent.Config)

local NPC = {}
NPC.__index = NPC

local function peekAtom(state) -- 3 equivalent calls inferred from this helper
	local peek = charm.peek

	if peek then
		return peek(state)
	end

	return charm.untracked(state)
end

function NPC.new(config)
	local object = setmetatable({}, NPC)
	object.id = config.id
	object.config = config
	object.model = config.model
	object.trove = trove.new()
	object.bonesSprings = {}
	object.animations = { idle = nil, greet = nil, idleActions = {} }

	object.idleActionThread = nil
	object.isPlayingIdleActions = false
	object.proximityPrompt = nil
	object.atoms = { isActive = charm.atom(false), isPlayerNearby = charm.atom(false) }

	NPC._initLookBones(object)
	NPC._initAnimations(object)
	NPC._initProximityPrompt(object)
	NPC._initSubscribers(object)
	NPC._initRenderLoop(object)

	return object
end

function NPC._initLookBones(data)
	local lookBones = data.config.lookBones

	if not lookBones then
		return
	end

	for childName, lookBone in lookBones do
		local bone = data.model:FindFirstChild(childName, true)

		if not (bone and bone:IsA("Bone")) then
			continue
		end

		local v

		if typeof(lookBone.speed) == "number" then
			v = lookBone.speed
		else
			v = lookBone.speed()
		end

		local spring = fractalitySpring.new(lookBone.damper, v, CFrame.identity, CFrame.identity)

		table.insert(data.bonesSprings, { bone = bone, spring = spring, entry = lookBone })
	end
end

function NPC._initAnimations(p)
	local animationController = p.model:FindFirstChildOfClass("AnimationController")

	if not animationController then
		return
	end

	local animations = p.model:FindFirstChild("Animations")

	if not animations then
		return
	end

	local idle = animations:FindFirstChild("Idle")

	if idle and idle:IsA("Animation") then
		p.animations.idle = animationController:LoadAnimation(idle)
	end

	local greet = animations:FindFirstChild("Greet")

	if greet and greet:IsA("Animation") then
		p.animations.greet = animationController:LoadAnimation(greet)
	end

	local idleActions = animations:FindFirstChild("IdleActions")

	if idleActions then
		for _, animation in idleActions:GetChildren() do
			if not animation:IsA("Animation") then
				continue
			end

			local track = animationController:LoadAnimation(animation)
			table.insert(p.animations.idleActions, track)
		end
	end

	if p.animations.idle then
		p.animations.idle:Play()
	end
end

function NPC:_initProximityPrompt()
	local primaryPart = self.model.PrimaryPart or self.model:FindFirstChild("HumanoidRootPart")

	if not primaryPart then
		return
	end

	local attachment = Instance.new("Attachment")
	self.trove:Add(attachment)
	attachment.Parent = primaryPart

	local proximityPrompt = Instance.new("ProximityPrompt")
	self.trove:Add(proximityPrompt)
	proximityPrompt.ActionText = self.config.promptAction or "Talk"
	proximityPrompt.ObjectText = self.config.promptObject or ""
	proximityPrompt.MaxActivationDistance = 12
	proximityPrompt.HoldDuration = 0
	proximityPrompt.RequiresLineOfSight = false
	proximityPrompt.Parent = attachment

	self.proximityPrompt = proximityPrompt

	self.trove:Connect(proximityPrompt.Triggered, function(_)
		if peekAtom(Atoms.currentNpcId) == self.id then -- inferred equivalent call
			return
		end

		Atoms.currentNpcId(self.id)
	end)
end

function NPC._initSubscribers(data)
	local v = charm.subscribe(function()
		return Atoms.currentNpcId()
	end, function(p: string?)
		local v = p == data.id
		data.atoms.isActive(v)

		if data.proximityPrompt then
			data.proximityPrompt.Enabled = not v
		end

		if v then
			NPC._stopIdleActions(data)

			if data.animations.greet then
				data.animations.greet:Play()
			end
		else
			NPC._playIdleActions(data)
		end
	end)
	data.trove:Add({
		Disconnect = function(_)
			v()
		end
	})

	NPC._playIdleActions(data)
end

function NPC:_playIdleActions()
	if self.isPlayingIdleActions or #self.animations.idleActions == 0 then
		return
	end

	self.isPlayingIdleActions = true
	self.idleActionThread = task.spawn(function()
		while self.isPlayingIdleActions do
			local v = math.random(4, 10)
			task.wait(v)

			if not self.isPlayingIdleActions then
				break
			end

			local v2 = math.random(1, #self.animations.idleActions)
			local idleAction = self.animations.idleActions[v2]
			idleAction:Play()
			idleAction.Stopped:Wait()
		end
	end)
end

function NPC:_stopIdleActions()
	self.isPlayingIdleActions = false

	if self.idleActionThread then
		task.cancel(self.idleActionThread)
		self.idleActionThread = nil
	end

	for _, idleAction in self.animations.idleActions do
		idleAction:Stop()
	end
end

function NPC._handleIsPlayerNearby(p)
	local localPlayer = Players.LocalPlayer

	if not (localPlayer and localPlayer.Character) then
		p.atoms.isPlayerNearby(false)
		return
	end

	local humanoidRootPart = localPlayer.Character:FindFirstChild("HumanoidRootPart")
	local primaryPart = p.model.PrimaryPart or p.model:FindFirstChild("HumanoidRootPart")

	if not (humanoidRootPart and primaryPart) then
		p.atoms.isPlayerNearby(false)
		return
	end

	local v = humanoidRootPart.Position - primaryPart.Position

	if v.Magnitude > 25 then
		p.atoms.isPlayerNearby(false)
		return
	end

	local dot = primaryPart.CFrame.LookVector:Dot(v.Unit)

	p.atoms.isPlayerNearby(dot > -0.2)
end

function NPC._applyLookSpring(p, cframe: CFrame)
	for _, bonesSpring in p.bonesSprings do
		local entry = bonesSpring.entry
		local spring = bonesSpring.spring

		local axisMask = entry.axisMask
		local v

		if axisMask == Vector3.new(1, 1, 1) then
			v = cframe
		else
			local eulerAnglesXYZ, v2, v3 = cframe:ToEulerAnglesXYZ()
			v = CFrame.fromEulerAnglesXYZ(eulerAnglesXYZ * axisMask.X, v2 * axisMask.Y, v3 * axisMask.Z)
		end

		spring:setGoal((CFrame.identity:Lerp(v, entry.weight)))

		local speed = entry.speed

		if typeof(speed) ~= "number" then
			spring:setFrequency(speed())
		end
	end
end

function NPC._renderNPCMovement(p, p2: number)
	for _, bonesSpring in p.bonesSprings do
		bonesSpring.bone.Transform = bonesSpring.spring:step(p2)
	end
end

function NPC._resetLookSprings(p, p2: number)
	for _, bonesSpring in p.bonesSprings do
		local spring = bonesSpring.spring
		spring:setGoal(CFrame.identity)
		bonesSpring.bone.Transform = spring:step(p2)
	end
end

function NPC._initRenderLoop(data)
	data.trove:Connect(RunService.RenderStepped, function(p: number)
		NPC._handleIsPlayerNearby(data)

		local localPlayer = Players.LocalPlayer

		local humanoidRootPart = localPlayer
			and localPlayer.Character
			and localPlayer.Character:FindFirstChild("HumanoidRootPart")
		local primaryPart = data.model.PrimaryPart or data.model:FindFirstChild("HumanoidRootPart")

		if
			peekAtom(data.atoms.isActive) -- inferred equivalent call
			and humanoidRootPart
			and primaryPart
			and (humanoidRootPart.Position - primaryPart.Position).Magnitude > Config.MaxDialogDistance
		then
			Atoms.currentNpcId(nil)
		end

		local v = peekAtom(data.atoms.isPlayerNearby) -- inferred equivalent call
		local isWatchingPlayer = data.config.isWatchingPlayer ~= false

		if v and isWatchingPlayer and humanoidRootPart and primaryPart and #data.bonesSprings > 0 then
			local inverse = CFrame.lookAt(primaryPart.Position, humanoidRootPart.Position):ToObjectSpace(primaryPart.CFrame):Inverse()
			NPC._applyLookSpring(data, inverse)
			NPC._renderNPCMovement(data, p)
		elseif #data.bonesSprings > 0 then
			NPC._resetLookSprings(data, p)
		end
	end)
end

function NPC.destroy(p)
	NPC._stopIdleActions(p)
	p.trove:Destroy()
end

return NPC