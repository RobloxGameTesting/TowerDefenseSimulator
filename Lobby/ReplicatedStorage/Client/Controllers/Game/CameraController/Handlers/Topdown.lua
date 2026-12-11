local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Math = require(ReplicatedStorage.Shared.Modules.Utils.math)
require(ReplicatedStorage.Shared.Modules.Utils.table)

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Raycast = require(ReplicatedStorage.Shared.Modules.Raycast)
local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local CurrentCamera = workspace.CurrentCamera
local mouse = game.Players.LocalPlayer:GetMouse()

local function DescendantOf(instance, ancestor) -- 3 equivalent calls inferred from this helper
	local _, result = pcall(function()
		return instance:IsDescendantOf(ancestor)
	end)

	return result
end

local Topdown = {}
Topdown.__index = Topdown

function Topdown:CalculateApproximateCFrame()
	local vector3 = Vector3.new(self.Input.X, 0, self.Input.Y)

	self.TargetPosition += vector3 * self.Damp

	return CFrame.new(
		Vector3.new(self.TargetPosition.X, 7.5 * self.Zoom, self.TargetPosition.Z),
		(Vector3.new(self.TargetPosition.X, -10, self.TargetPosition.Z))
	)
end

function Topdown:FindSelection(object)
	local function setSelected(model)
		if self.Selected == model then
			self.Selected = nil
		else
			self.Selected = model
		end
	end

	local function findUlteriorModel(hit) -- 1 equivalent call inferred from this helper
		local function fn(p)
			if not p.Parent then
				return
			end

			if p.Parent:IsA("Model") then
				return fn(p.Parent)
			end

			return p
		end

		return fn(hit)
	end

	local v = object:CastMouse()

	if v and v.Hit then
		local model = findUlteriorModel(v.Hit) -- inferred equivalent call

		if model:IsA("Model") then
			if not model.PrimaryPart then
				return
			end
		else
			model = v.Hit:FindFirstAncestorWhichIsA("Model") or nil

			if not model then
				return
			end
		end

		if DescendantOf(model, workspace.Towers) or DescendantOf(model, workspace.Enemies) then -- inferred equivalent call
			return setSelected(model)
		end
	end

	if self.Selected == nil then
	end

	self.Selected = nil
end

function Topdown.Enter(_, object)
	local character = game.Players.LocalPlayer.Character

	local humanoidRootPart = character:WaitForChild("HumanoidRootPart")

	humanoidRootPart.Anchored = true

	CurrentCamera.CameraType = Enum.CameraType.Scriptable

	local v = {
		Connections = Maid.new(),
		Clicked = Signal.new(),
		lastTouchScale = nil,
		lastThumbstickCoord = 0,
		Damp = 0.5,
		Zoom = 5,
		Input = Vector2.new(0, 0),
		TargetPosition = Vector3.new(character.PrimaryPart.Position.X, 0, character.PrimaryPart.Position.Z),
		Selected = nil,
		Keys = {},
		MouseCast = Raycast.new("Whitelist", { workspace.Towers, workspace.Enemies })
	}

	local function wipeTargeted() -- 4 equivalent calls inferred from this helper
		if v.Selected then
			v.Selected = nil
		end
	end

	v.Connections:Mark(character.Humanoid.Died:Connect(function()
		object:Halt()
	end))

	v.Connections:Mark(Scheduler.addDynamic("TopDown", RunService.RenderStepped, function(p)
		v.Zoom = Math.clamp(v.Zoom + v.lastThumbstickCoord, 4.5, 25)
		v.Damp = Math.clamp(v.Damp + v.lastThumbstickCoord, 0.25, 0.5)

		if not v.Selected then
			CurrentCamera.CFrame = CurrentCamera.CFrame:lerp(v:CalculateApproximateCFrame(), Math.min(p * 7.5, 1))
			return
		end

		if not DescendantOf(v.Selected, workspace) then -- inferred equivalent call
			v.Selected = nil

			return
		end

		if not v.Selected:IsA("Model") then
			v.Selected = nil
			return
		end

		if not v.Selected.PrimaryPart then
			v.Selected = nil
			return
		end

		local vector3 = Vector3.new(v.Selected.PrimaryPart.CFrame.p.X, 7.5 * v.Zoom, v.Selected.PrimaryPart.CFrame.p.Z)

		CurrentCamera.CFrame = CurrentCamera.CFrame:lerp(
			CFrame.new(vector3, v.Selected.PrimaryPart.CFrame.p),
			Math.min(p * 15, 1)
		)

		v.TargetPosition = Vector3.new(v.Selected.PrimaryPart.Position.X, 0, v.Selected.PrimaryPart.Position.Z)
	end))

	v.Connections:Mark(v.Clicked:Connect(function()
		v:FindSelection(v.MouseCast)
	end))

	v.Connections:Mark(UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then
			return
		end

		if input.KeyCode == Enum.KeyCode.W and not v.Keys.W then
			v.Keys.W = true
			v.Input += Vector2.new(1, 0)
			wipeTargeted() -- inferred equivalent call
		elseif input.KeyCode == Enum.KeyCode.S and not v.Keys.S then
			v.Keys.S = true
			v.Input += Vector2.new(-1, 0)
			wipeTargeted() -- inferred equivalent call
		elseif input.KeyCode == Enum.KeyCode.A and not v.Keys.A then
			v.Keys.A = true
			v.Input += Vector2.new(0, -1)
			wipeTargeted() -- inferred equivalent call
		elseif input.KeyCode == Enum.KeyCode.D and not v.Keys.D then
			v.Keys.D = true
			v.Input += Vector2.new(0, 1)
			wipeTargeted() -- inferred equivalent call
		end
	end))

	v.Connections:Mark(UserInputService.InputEnded:Connect(function(input, _)
		if input.KeyCode == Enum.KeyCode.W and v.Keys.W then
			v.Keys.W = false
			v.Input -= Vector2.new(1, 0)
		elseif input.KeyCode == Enum.KeyCode.S and v.Keys.S then
			v.Keys.S = false
			v.Input -= Vector2.new(-1, 0)
		elseif input.KeyCode == Enum.KeyCode.A and v.Keys.A then
			v.Keys.A = false
			v.Input -= Vector2.new(0, -1)
		elseif input.KeyCode == Enum.KeyCode.D and v.Keys.D then
			v.Keys.D = false
			v.Input -= Vector2.new(0, 1)
		end

		if input.KeyCode == Enum.KeyCode.Thumbstick1 then
			v.Input = Vector2.new(0, 0)
		end

		if input.KeyCode == Enum.KeyCode.Thumbstick2 then
			v.lastThumbstickCoord = 0
		end
	end))

	v.Connections:Mark(UserInputService.InputChanged:Connect(function(input, _)
		if input.KeyCode == Enum.KeyCode.Thumbstick1 then
			local x = input.Position.X
			local y = input.Position.Y

			local v2 = Math.abs(x) < 0.2 and 0 or x

			local v3 = Math.abs(y) < 0.2 and 0 or y

			v.Input = Vector2.new(Math.min(v3, 1), Math.min(v2, 1))
		end

		if input.KeyCode == Enum.KeyCode.Thumbstick2 then
			v.lastThumbstickCoord = input.Position.Y / 10
		end
	end))

	v.Connections:Mark(UserInputService.TouchPan:Connect(function(_, p, _, p2, p3)
		if p3 then
			return
		end

		if p2 == Enum.UserInputState.End then
			v.Input = Vector2.new(0, 0)
		else
			v.Input = Vector2.new(-p.Y, p.X) * 0.01
		end
	end))

	v.Connections:Mark(UserInputService.TouchPinch:Connect(function(_, lastTouchScale, _, p, _)
		if p == Enum.UserInputState.Change or p == Enum.UserInputState.End then
			local v2 = lastTouchScale - v.lastTouchScale

			v.Zoom = Math.clamp(v.Zoom * (1 + v2), 4.5, 25)
			v.Damp = Math.clamp(v.Damp * (0.1 + v2), 0.25, 0.5)
		end

		v.lastTouchScale = lastTouchScale
	end))

	v.Connections:Mark(mouse.WheelForward:Connect(function()
		v.Zoom = Math.clamp(v.Zoom - 1.25, 4.5, 25)
		v.Damp = Math.clamp(v.Damp + 0.025, 0.25, 0.5)
	end))

	v.Connections:Mark(mouse.WheelBackward:Connect(function()
		v.Zoom = Math.clamp(v.Zoom + 1.25, 4.5, 25)
		v.Damp = Math.clamp(v.Damp - 0.025, 0.25, 0.5)
	end))

	return (setmetatable(v, Topdown))
end

function Topdown.Exit(p)
	p.Connections:Sweep()

	CurrentCamera.CameraType = Enum.CameraType.Custom

	local humanoidRootPart = game.Players.LocalPlayer.Character:WaitForChild("HumanoidRootPart")

	humanoidRootPart.Anchored = false
end

return Topdown