local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)

local ToolTipKeybindStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.ToolTipKeybindStore)

local v = {
	Attack = {
		Key = Enum.KeyCode.ButtonR2,
		ActionText = "Jumpscare",
		Layout = 1,
		ScaleMultiplier = 0.4
	}
}

local v2 = {
	Attack = {
		Key = Enum.UserInputType.MouseButton1,
		ActionText = "Jumpscare",
		Layout = 1,
		ScaleMultiplier = 0.4,
		Icon = "LMB",
		IconSize = 1.35
	}
}

local v3 = {
	Attack = {
		Key = Enum.UserInputType.Touch,
		ActionText = "Jumpscare",
		Layout = 1,
		ScaleMultiplier = 0.4
	}
}

local v4 = {
	Intro = "rbxassetid://83239922523391",
	Idle = "rbxassetid://82583221752536",
	Attack = "rbxassetid://117003891176650"
}

local channel = NewNetwork.Channel("ScaryCoffin")

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	if self.Preview then
		return
	end

	self._attacking = false

	if self.Local then
		local function scare()
			if self._attacking then
				return
			end

			self._attacking = true

			ToolTipKeybindStore.reset()

			channel:fireServer("scare")

			self:PlayTrack("rbxassetid://117003891176650", 0).Stopped:Wait()
			self:Stop()
		end

		local function update()
			if self._attacking then
				return
			end

			if UserInputService:GetLastInputType() == Enum.UserInputType.Touch then
				ToolTipKeybindStore.addBinds(v3)
				return
			end

			local v5

			if
				UserInputService.GamepadEnabled
				and UserInputService:GetLastInputType() == Enum.UserInputType.Gamepad1
			then
				v5 = v
			else
				v5 = v2
			end

			local clones = {}

			for k, v6 in v5 do
				local clone = table.clone(v6)
				function clone.CallBack(p)
					if p or self._attacking then
						return
					end

					self._attacking = true

					ToolTipKeybindStore.reset()

					channel:fireServer("scare")

					self:PlayTrack(v4.Attack, 0).Stopped:Wait()
					self:Stop()
				end
				clones[k] = clone
			end

			ToolTipKeybindStore.addBinds(clones)
		end

		update()

		ContextActionService:BindAction("ScaryCoffinScare", function(_, p)
			if p == Enum.UserInputState.End then
				task.spawn(scare)
			end

			return Enum.ContextActionResult.Pass
		end, true)

		ContextActionService:SetTitle("ScaryCoffinScare", "Jumpscare")
		self.Maid:Mark(function()
			ContextActionService:UnbindAction("ScaryCoffinScare")
		end)

		self.Maid:Mark(UserInputService.LastInputTypeChanged:Connect(update))
		self.Maid:Mark(UserInputService.GamepadConnected:Connect(update))
		self.Maid:Mark(UserInputService.GamepadDisconnected:Connect(update))
	end

	self.Maid:Mark(channel:onEvent("Effect", function()
		if self.Character.Instance:FindFirstChild("Coffin") then
			for _, emitter in self.Character.Instance.Coffin:GetDescendants() do
				if emitter:IsA("ParticleEmitter") then
					task.delay(emitter:GetAttribute("EmitDelay") or 0, function()
						emitter:Emit(emitter:GetAttribute("EmitCount"))
					end)
				end
			end
		end
	end))

	self:PlayTrack("rbxassetid://83239922523391", 0)
end

function Animator.update(_, _: number) end

function Animator:Destroy()
	self._attacking = false

	if self.Local then
		ToolTipKeybindStore.reset()
	end
end

return Animator