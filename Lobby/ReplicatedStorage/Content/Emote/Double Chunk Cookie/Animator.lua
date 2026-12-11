local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)

local ToolTipKeybindStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.ToolTipKeybindStore)
local v = {
	Equip = "rbxassetid://74339336653791",
	Idle1 = "rbxassetid://74345818336217",
	Idle2 = "rbxassetid://75709290651502",
	Idle3 = "rbxassetid://138461045303576",
	Bite1 = "rbxassetid://108008057637454",
	Bite2 = "rbxassetid://97546413060588",
	Bite3 = "rbxassetid://133091448212956",
	Bite4 = "rbxassetid://75654353584855"
}

local v2 = {
	Eat = { Key = Enum.KeyCode.ButtonR2, ActionText = "Eat", Layout = 1, ScaleMultiplier = 0.4 }
}

local v3 = {
	Eat = {
		Key = Enum.UserInputType.MouseButton1,
		ActionText = "Eat",
		Layout = 1,
		ScaleMultiplier = 0.4,
		Icon = "LMB",
		IconSize = 1.35
	}
}

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	if self.Local and not self.Preview then
		self._loadedAnimations = {}

		for k, v4 in v do
			self._loadedAnimations[k] = self:PreloadTrack(v4)
		end

		self._loadedAnimations.Equip:Play()

		self._eating = false
		self._on = 0

		local addBinds = ToolTipKeybindStore.addBinds
		local v4

		if UserInputService.GamepadEnabled and UserInputService:GetLastInputType() == Enum.UserInputType.Gamepad1 then
			v4 = v2
		else
			v4 = v3
		end

		addBinds(v4)

		ContextActionService:BindActionAtPriority("Eat", function(_, p)
			if p ~= Enum.UserInputState.Begin or self._eating then
				return
			end

			self._eating = true
			self._on += 1

			if self._idle then
				self._idle:Stop(0)
			end

			local loadedAnimation = self._loadedAnimations[`Bite{self._on}`]

			if self._loadedAnimations[`Idle{self._on}`] then
				self._idle = self._loadedAnimations[`Idle{self._on}`]
			end

			task.delay(0.5, function()
				self:ReplicateAction("Eat")
			end)

			self._idle:Play()
			loadedAnimation:Play()
			loadedAnimation.Stopped:Wait()
			self._eating = false

			if self._on >= 4 then
				self:Stop()
			end

			return Enum.ContextActionResult.Pass
		end, false, Enum.ContextActionPriority.Low.Value, Enum.KeyCode.ButtonR2, Enum.UserInputType.MouseButton1, Enum.UserInputType.Touch)
	end

	if not self.Preview then
		local replicator = self:GetReplicator()
		local cookie = self.Character.Instance:FindFirstChild("Cookie")

		EasySound.Play({
			id = 134157663418834,
			parent = self.Character.Instance.HumanoidRootPart,
			volume = 0.8,
			soundGroupName = "Emotes",
			timeScaled = false
		})

		replicator:GetStateChangedSignal("Eaten"):Connect(function(p)
			EasySound.Play({
				id = 133507272627456,
				parent = self.Character.Instance.HumanoidRootPart,
				volume = 0.5,
				playbackSpeed = Random.new():NextNumber(0.9, 1.1),
				soundGroupName = "Emotes",
				timeScaled = false
			})

			if cookie:FindFirstChild(`Cookie{p}`) then
				cookie[`Cookie{p}`].Transparency = 1
			end
		end)
	end
end

function Animator.update(_, _: number) end

function Animator.Destroy(_)
	ToolTipKeybindStore.reset()
	ContextActionService:UnbindAction("Eat")
end

return Animator