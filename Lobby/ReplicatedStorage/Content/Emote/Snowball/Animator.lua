local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Projectile = require(ReplicatedStorage.Shared.Modules.Projectile)

local ToolTipKeybindStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.ToolTipKeybindStore)
local Animator = {}
Animator.__index = Animator

local _ = {
	Intro = "rbxassetid://89626371958346",
	Build = "rbxassetid://135442035625469",
	NormalIdle = "rbxassetid://75044813168237",
	NormalPickup = "rbxassetid://111530667632123",
	NormalThrow = "rbxassetid://91238533488886",
	HeavyIdle = "rbxassetid://138703553968470",
	HeavyThrow = "rbxassetid://108751444564624"
}

local v = {
	Throw = { Key = Enum.KeyCode.ButtonR2, ActionText = "Throw", Layout = 1, ScaleMultiplier = 0.4 }
}

local v2 = {
	Throw = {
		Key = Enum.UserInputType.MouseButton1,
		ActionText = "Throw",
		Layout = 1,
		ScaleMultiplier = 0.4,
		Icon = "LMB",
		IconSize = 1.35
	}
}

function Animator:Initialize()
	if self.Preview then
		return
	end

	self.Executables = {
		Throw = function(data)
			if self.Local then
				return
			end

			local clone = ReplicatedStorage.Assets.Emotes.Snowball.Accessories.Snowball.Handle:Clone()
			clone.Size = Vector3.new(1.102, 1.102, 1.102) + Vector3.new(self._size, self._size, self._size)

			clone.Parent = workspace

			Projectile:throwWithPhysics({
				start = data.start,
				target = data.target,
				gravity = Vector3.new(0, -30, 0),
				velocity = data.direction * 180,
				duration = 4,
				asset = clone,
				include = { workspace },
				onHit = function(p)
					if game.Players:GetPlayerFromCharacter(p.Parent) == game.Players.LocalPlayer then
					end
				end
			}):andThen(function(...)
				clone:Destroy()
			end)
		end
	}

	local preloadTrack = self:PreloadTrack("rbxassetid://135442035625469")
	local preloadTrack2 = self:PreloadTrack("rbxassetid://138703553968470")

	local preloadTrack3 = self:PreloadTrack("rbxassetid://108751444564624")
	local preloadTrack4 = self:PreloadTrack("rbxassetid://91238533488886")

	if self.Local then
		self.Character.Instance.Humanoid.AutoRotate = false
		local v3 = self:PlayTrack("rbxassetid://89626371958346", 0)
		self.Maid:Mark(v3.Stopped:Connect(function()
			preloadTrack:Play(0)

			self.Maid:Mark(preloadTrack.Stopped:Connect(function()
				self.Character.Instance.Humanoid.WalkSpeed = 4

				if self._size >= 1.1 then
					preloadTrack2:Play(0)
				end
			end))
		end))

		local addBinds = ToolTipKeybindStore.addBinds
		local v4

		if UserInputService.GamepadEnabled and UserInputService:GetLastInputType() == Enum.UserInputType.Gamepad1 then
			v4 = v
		else
			v4 = v2
		end

		addBinds(v4)

		local flag = false

		ContextActionService:BindActionAtPriority("ThrowSnowBall", function(_, p)
			if flag or p ~= Enum.UserInputState.Begin or not self._size then
				return
			end

			flag = true

			self:ReplicateAction("StopBuilding")

			preloadTrack:Stop()

			local v5 = self._size >= 1.1 and preloadTrack3 or preloadTrack4

			v5:Play(0)
			v5:GetMarkerReachedSignal("Throw"):Wait()

			task.defer(function()
				task.wait(0.2)
				self:Stop()
			end)

			local mouseLocation = UserInputService:GetMouseLocation()
			local x = mouseLocation.X
			local v6 = mouseLocation.Y - GuiService:GetGuiInset().Y
			local viewportPointToRay = workspace.CurrentCamera:ViewportPointToRay(x, v6, 1)

			local raycastResult = workspace:Raycast(viewportPointToRay.Origin, viewportPointToRay.Direction * 200) or {
				Position = viewportPointToRay.Origin + viewportPointToRay.Direction * 200
			}

			local clone = ReplicatedStorage.Assets.Emotes.Snowball.Accessories.Snowball.Handle:Clone()
			local position = self.Character.Instance.HumanoidRootPart.Position

			clone.Size = Vector3.new(1.102, 1.102, 1.102) + Vector3.new(self._size, self._size, self._size)

			clone.Parent = workspace

			Projectile:throwWithPhysics({
				start = position,
				target = raycastResult.Position,
				gravity = Vector3.new(0, -30, 0),
				velocity = viewportPointToRay.Direction * 180,
				duration = 4,
				asset = clone,
				include = { workspace },
				onHit = function(p2)
					if game.Players:GetPlayerFromCharacter(p2.Parent) == game.Players.LocalPlayer then
					end
				end
			}):andThen(function(...)
				clone:Destroy()
			end)

			self:ReplicateAction("Throw", {
				start = position,
				target = raycastResult.Position,
				direction = viewportPointToRay.Direction
			})

			return Enum.ContextActionResult.Pass
		end, false, Enum.ContextActionPriority.Low.Value, Enum.KeyCode.ButtonR2, Enum.UserInputType.MouseButton1, Enum.UserInputType.Touch)
	end

	self.Maid:Mark(RunService.Heartbeat:Connect(function(dt)
		self:update(dt)
	end))
end

function Animator:update(p: number)
	if self.Local then
		local position = self.Character.Instance.HumanoidRootPart.Position
		local mouseLocation = UserInputService:GetMouseLocation()

		local x = mouseLocation.X
		local v3 = mouseLocation.Y - GuiService:GetGuiInset().Y

		local viewportPointToRay = workspace.CurrentCamera:ViewportPointToRay(x, v3, 1)
		local raycastResult = workspace:Raycast(viewportPointToRay.Origin, viewportPointToRay.Direction * 200)

		local v4 = viewportPointToRay.Origin + viewportPointToRay.Direction * 200

		if raycastResult.Position then
			v4 = raycastResult.Position
		end

		local vector3 = Vector3.new(v4.X, position.Y, v4.Z)

		self.Character.Root.CFrame = self.Character.Root.CFrame:Lerp(CFrame.new(position, vector3), p * 10)
	end

	if workspace:GetServerTimeNow() - self.Started > 1 then
		local v3 = workspace:GetServerTimeNow() - self.Started - 1

		local snowball = self.Character.Instance:FindFirstChild("Snowball")

		if snowball and self.Player:GetAttribute("BuildingSnowball") then
			local size = math.min(1.6, v3 / 6 * 1.6)
			snowball.Handle.Size = Vector3.new(1.102, 1.102, 1.102) + Vector3.new(size, size, size)

			self._size = size
		end
	end
end

function Animator:Destroy()
	if self.Local and not self.Preview then
		self.Character.Instance.Humanoid.AutoRotate = true

		ToolTipKeybindStore.reset()
		ContextActionService:UnbindAction("ThrowSnowBall")
	end
end

return Animator