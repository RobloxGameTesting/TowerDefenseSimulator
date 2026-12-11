local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)

local random = Random.new()

local _ = { Equip = 15679985630, Unbox = 15679996486, UnboxOutro = 15679988537 }

local v = { Cake = 15680003718, Candy = 15680008333, Coal = 15680005690, Cookie = 15680008333 }

local function flingLid(instance, gift)
	local top = gift:FindFirstChild("Top")
	gift.GiftRoot.Sound:Play()

	for _, emitter in pairs(gift.GiftRoot.Attachment:GetChildren()) do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		local emitCount = emitter:GetAttribute("EmitCount") or 1

		if emitCount then
			emitter:Emit(emitCount)
		end
	end

	if top then
		local v2 = instance.PrimaryPart.CFrame * CFrame.Angles(0, Random.new():NextNumber(0, 6.283185307179586), 0) * CFrame.new(0, 0, Random.new():NextNumber(2, 3.5))

		local clone = top:Clone()
		clone.Anchored = true
		clone.Parent = workspace.CurrentCamera
		clone.Transparency = 0

		for _, child in pairs(clone:GetChildren()) do
			if not (child:IsA("Weld") or child:IsA("WeldConstraint") or child:IsA("Motor6D")) then
				continue
			end

			child:Destroy()
		end

		top.Transparency = 1
		task.spawn(function()
			local number = Random.new():NextNumber()

			ItemDrop.Drop(top.Position, v2.Position, clone, 6, -1.5, 3, function(p, p2, p3)
				local v3 = CFrame.lookAt(p2, p3) * CFrame.Angles(number + p, number + p, 0)
				return v3 - v3.Position
			end):andThen(function(_)
				clone:Destroy()
			end)
		end)
	end
end

local Animator = {}

function Animator.GetState()
	local v2 = { "Cake", "Candy", "Coal", "Cookie" }
	local gift = v2[random:NextInteger(1, #v2)]

	return { Gifter = Players.LocalPlayer.UserId, Gift = gift }
end

function Animator:Initialize()
	local clientState = self.ClientState or {}

	local gifter = clientState.Gifter or 0
	local gift = clientState.Gift or "Coal"

	local player = self.Player
	local instance = self.Character.Instance
	local humanoid = instance:WaitForChild("Humanoid")

	local gift2 = instance:WaitForChild("Gift")
	local item = instance:WaitForChild("Item")
	local child = item:FindFirstChild(gift)

	self:OnTrackPlayed("rbxassetid://" .. 15679996486, function(object)
		local connection = object:GetMarkerReachedSignal("Unbox"):Connect(function(_)
			flingLid(instance, gift2)
		end)

		object.Stopped:Once(function()
			connection:Disconnect()
		end)
	end)

	if gifter == player.UserId then
		item:Destroy()
	else
		gift2:Destroy()

		if child then
			child.Transparency = 0
		end
	end

	if not self.Local then
		return
	end

	if gifter == player.UserId then
		self.thread = task.spawn(function()
			self.TargetUpdated:Wait()

			local walkSpeed = humanoid.WalkSpeed
			humanoid.WalkSpeed = 0

			self:PlayTrack("rbxassetid://" .. 15679996486).Stopped:Wait()
			self:PlayTrack("rbxassetid://" .. 15679988537).Stopped:Wait()

			self.thread = nil
			humanoid.WalkSpeed = walkSpeed

			self:Stop()
		end)
	else
		local walkSpeed = humanoid.WalkSpeed
		instance:PivotTo(Players:GetPlayerByUserId(gifter).Character:GetPivot() * CFrame.new(0, 0, -4) * CFrame.Angles(0, -3.141592653589793, 0))

		humanoid.WalkSpeed = 0

		self.thread = task.spawn(function()
			self:PlayTrack("rbxassetid://15680001328").Stopped:Wait()

			if gift == "Coal" then
				if item.ItemRoot:FindFirstChild("Sad") then
					item.ItemRoot.Sad:Play()
				end
			elseif item.ItemRoot:FindFirstChild("Happy") then
				item.ItemRoot.Happy:Play()
			end

			self:PlayTrack(`rbxassetid://{v[gift]}`).Stopped:Wait()

			self.thread = nil
			humanoid.WalkSpeed = walkSpeed

			self:Stop()
		end)
	end

	self:PlayTrack("rbxassetid://" .. 15679985630)
end

function Animator:Destroy()
	if self.thread then
		task.cancel(self.thread)
		self.thread = nil
	end
end

return Animator