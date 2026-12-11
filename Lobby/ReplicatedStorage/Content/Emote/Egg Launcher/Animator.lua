local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local RobloxPhysics = require(ReplicatedStorage.Shared.Modules.RobloxPhysics)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local ToolTipKeybindStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.ToolTipKeybindStore)
local Animator = {}
Animator.__index = Animator

local _ = {
	intro = "rbxassetid://129529449582389",
	idle = "rbxassetid://83493986016638",
	fire = "rbxassetid://126047333734059"
}

local v = {
	Shoot = { Key = Enum.KeyCode.ButtonR2, ActionText = "Shoot", Layout = 1, ScaleMultiplier = 0.4 }
}

local v2 = {
	Shoot = {
		Key = Enum.UserInputType.MouseButton1,
		ActionText = "Shoot",
		Layout = 1,
		ScaleMultiplier = 0.4,
		Icon = "LMB",
		IconSize = 1.35
	}
}

local _ = { shoot = 121722393014270, explode = 124874441949847 }

function Animator:Initialize()
	local instance = self.Character.Instance
	local humanoidRootPart = instance:WaitForChild("HumanoidRootPart")
	local humanoid = instance:WaitForChild("Humanoid")
	local eggLauncher = instance:WaitForChild("EggLauncher")
	local launcherMotor = eggLauncher:WaitForChild("LauncherMotor")
	launcherMotor.Part0 = humanoidRootPart
	eggLauncher.projectile.Transparency = 1

	local shootSound = Create("Sound", {
		Name = "Shoot",
		Volume = 0.5,
		SoundId = `rbxassetid://{121722393014270}`,
		Parent = eggLauncher.gun
	})

	local SoundService = game:GetService("SoundService")
	shootSound.SoundGroup = SoundService.Emotes
	self.shootSound = shootSound

	if self.Preview then
		return
	end

	if self.Local then
		humanoid.AutoRotate = false
	end

	local preloadTrack = self:PreloadTrack("rbxassetid://126047333734059")
	local preloadTrack2 = self:PreloadTrack("rbxassetid://83493986016638")
	local flag = false
	self:OnTrackPlayed("rbxassetid://129529449582389", function(object)
		task.wait(0.9)
		object:Stop()
		preloadTrack2:Play()
		flag = true

		if self.Local then
			self:_enableShooting()
		end
	end)

	if self.Local then
		self.Maid:Mark(RunService.Heartbeat:Connect(function(dt: number)
			if flag then
				local position = self.Character.Instance.HumanoidRootPart.Position
				local mouseLocation = UserInputService:GetMouseLocation()

				local x = mouseLocation.X
				local v3 = mouseLocation.Y - GuiService:GetGuiInset().Y

				local viewportPointToRay = workspace.CurrentCamera:ViewportPointToRay(x, v3, 1)
				local raycastResult = workspace:Raycast(viewportPointToRay.Origin, viewportPointToRay.Direction * 200)

				local v4 = viewportPointToRay.Origin + viewportPointToRay.Direction * 200

				if raycastResult and raycastResult.Position then
					v4 = raycastResult.Position
				end

				local vector3 = Vector3.new(v4.X, position.Y, v4.Z)

				self.Character.Root.CFrame = self.Character.Root.CFrame:Lerp(CFrame.new(position, vector3), dt * 10)
			end
		end))

		ContextActionService:BindActionAtPriority("EggLauncherShoot", function(_, p)
			if not (flag and p == Enum.UserInputState.Begin) then
				return
			end

			flag = false
			self:_endShooting()
			preloadTrack:Play()
			self:_shoot()

			task.defer(function()
				task.wait(2.5)

				if self._ended then
					return
				end

				flag = true
				self:_enableShooting()
			end)

			return Enum.ContextActionResult.Pass
		end, false, Enum.ContextActionPriority.Low.Value, Enum.KeyCode.ButtonR2, Enum.UserInputType.MouseButton1, Enum.UserInputType.Touch)
	else
		self:OnTrackPlayed("rbxassetid://126047333734059", function()
			self:_shoot()
		end)
	end
end

local create = Create("Sound", {
	Name = "Bounce",
	Volume = 0.4,
	SoundId = "rbxassetid://103938850658937"
})

local create2 = Create("Sound", {
	Name = "Explosion",
	Volume = 0.8,
	SoundId = `rbxassetid://{124874441949847}`
})

function Animator:_shoot()
	task.spawn(function()
		local instance = self.Character.Instance
		local eggLauncher = instance:WaitForChild("EggLauncher")

		task.delay(0.1, function()
			EmitterManager.manualEmit(eggLauncher.gun.Attachment)
		end)

		task.wait(0.3)

		self.shootSound:Play()
		local humanoidRootPart = instance:WaitForChild("HumanoidRootPart")

		local attachment = eggLauncher:FindFirstChildWhichIsA("Attachment", true)
		local lookVector = humanoidRootPart.CFrame.LookVector

		local clone = eggLauncher.projectile:Clone()
		clone.Parent = workspace
		clone.Anchored = true
		clone.Transparency = 0
		clone.Size *= 2.4

		for _, trail in clone:GetDescendants() do
			if trail:IsA("Trail") then
				trail.Enabled = true
			end
		end

		local object2 = Create("Part", {
			Name = "Projectile",
			AudioCanCollide = false,
			BottomSurface = Enum.SurfaceType.Smooth,
			CFrame = CFrame.identity,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(2, 2, 2),
			TopSurface = Enum.SurfaceType.Smooth,
			Transparency = 1
		})

		local excludedInstances = RobloxPhysics.getExcludedInstances()
		table.insert(excludedInstances, clone)

		local v3 = RobloxPhysics.new({
			blackList = excludedInstances,
			startPosition = attachment.WorldPosition,
			velocity = lookVector * 30 + Vector3.new(0, 10, 0),
			gravity = Vector3.new(0, 25, 0),
			lifeTime = 4,
			object = object2,
			noRotation = true,
			UID = HttpService:GenerateGUID(false),
			onHit = function(object, _)
				local clone2 = create:Clone()
				clone2.Parent = clone
				local SoundService = game:GetService("SoundService")
				clone2.SoundGroup = SoundService.Emotes
				clone2.PlaybackSpeed = 1 + math.random() * 0.4
				clone2:Play()
				TimescaleUtilities.CleanUp(clone2, 3)
				object:Bounce({ bounceFactor = 0.9 })
			end,
			onStep = function(p, _)
				clone.CFrame = CFrame.new(p.object.Position) * CFrame.Angles(
					-math.rad(p.elapsed * 445),
					math.rad(p.elapsed * 205),
					(math.rad(p.elapsed * 45))
				)
			end
		})

		local clone2 = create2:Clone()
		clone2.Parent = clone
		local SoundService = game:GetService("SoundService")
		clone2.SoundGroup = SoundService.Emotes

		task.delay(4, function()
			EmitterManager.manualEmit(clone)
			clone.Transparency = 1
			clone2:Play()
			TimescaleUtilities.CleanUp(clone, 2)
		end)

		v3:Initialize()
	end)
end

function Animator:_enableShooting()
	if self.Local then
		local addBinds = ToolTipKeybindStore.addBinds
		local v3

		if UserInputService.GamepadEnabled and UserInputService:GetLastInputType() == Enum.UserInputType.Gamepad1 then
			v3 = v
		else
			v3 = v2
		end

		addBinds(v3)
	end
end

function Animator:_endShooting()
	if self.Local then
		ToolTipKeybindStore.reset()
	end
end

function Animator:Destroy()
	self._ended = true

	if self.Local and not self.Preview then
		self.Character.Instance.Humanoid.AutoRotate = true

		self:_endShooting()
		ContextActionService:UnbindAction("EggLauncherShoot")
	end
end

return Animator