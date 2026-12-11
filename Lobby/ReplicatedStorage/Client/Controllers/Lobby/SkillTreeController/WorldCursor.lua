--!native
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Charm = require(ReplicatedStorage.Packages.Charm)
local FastSignal = require(ReplicatedStorage.Shared.Modules.FastSignal)
local ViewStateStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.ViewStateStore)

local atom = Charm.atom
local subscribe = Charm.subscribe
local untracked = Charm.untracked

local CurrentCamera = workspace.CurrentCamera

local WorldCursor = {
	WorldObjects = {},
	Atoms = {
		Enabled = atom(false),
		Object = atom(nil),
		SkillEnum = atom(nil),
		IsActive = atom(false),
		IsHovering = atom(false),
		IsHeldDown = atom(false),
		_heldDown = atom(false)
	},
	Events = {
		Activated = FastSignal.new(),
		MouseEnter = FastSignal.new(),
		MouseLeave = FastSignal.new(),
		MouseDown = FastSignal.new(),
		MouseUp = FastSignal.new()
	},
	Input = {},
	RenderConnection = nil
}

function WorldCursor:Init()
	self:_initSubscriptions()
end

function WorldCursor.AddWorldObject(p, p2)
	table.insert(p.WorldObjects, p2)
end

function WorldCursor:Enable()
	self.Atoms.Enabled(true)

	self:ResumeInput()

	self.Input.InputBegan = UserInputService.InputBegan:Connect(function(input, gameProcessed: boolean)
		if not untracked(self.Atoms.IsActive) then
			return
		end

		if input.KeyCode == Enum.KeyCode.ButtonA then
			self.Atoms._heldDown(true)
			return
		end

		if gameProcessed then
			return
		end

		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
			or input.KeyCode == Enum.KeyCode.ButtonA
		then
			self.Atoms._heldDown(true)
		end
	end)

	self.Input.InputEnded = UserInputService.InputEnded:Connect(function(input, gameProcessed: boolean)
		if not untracked(self.Atoms.IsActive) then
			return
		end

		if input.KeyCode == Enum.KeyCode.ButtonA then
			self.Atoms._heldDown(false)
			return
		end

		if gameProcessed then
			return
		end

		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
			or input.KeyCode == Enum.KeyCode.ButtonA
		then
			self.Atoms._heldDown(false)
		end
	end)
end

function WorldCursor.Disable(p)
	p.Atoms.Enabled(false)
end

function WorldCursor:PauseInput(flag: boolean?)
	self.OverridenByUI = flag or false
	self.Atoms.IsActive(false)
end

function WorldCursor:ResumeInput()
	self.OverridenByUI = false
	self.Atoms.IsActive(true)
end

function WorldCursor.IsHovering(p)
	return untracked(p.Atoms.IsHovering)
end

function WorldCursor:_initSubscriptions()
	subscribe(self.Atoms.Enabled, function(p, _)
		if p then
			self:_setEnabled()
		else
			self:_setDisabled()
		end
	end)

	subscribe(self.Atoms.IsHeldDown, function(p, _)
		if not untracked(self.Atoms.IsActive) then
			return
		end

		if p then
			self.Events.MouseDown:Fire(untracked(self.Atoms.Object))
			return
		end

		self.Events.MouseUp:Fire(untracked(self.Atoms.Object))
		self.Events.Activated:Fire(untracked(self.Atoms.Object))
	end)

	subscribe(self.Atoms.Object, function(p, p2)
		if p2 then
			self.Events.MouseLeave:Fire(p2)
		end

		if p then
			self.Atoms.IsHovering(true)
			self.Atoms.SkillEnum(p.Name)
			self.Events.MouseEnter:Fire(untracked(self.Atoms.Object))
		else
			self.Atoms.IsHovering(false)
			self.Atoms.SkillEnum(nil)
			self.Events.MouseLeave:Fire()
		end
	end)

	subscribe(self.Atoms.IsActive, function(p, _)
		if not p then
			self.Atoms._heldDown(false)
			self.Atoms.IsHovering(false)
			self.Atoms.IsHeldDown(false)
			self.Atoms.Object(nil)
		end
	end)
end

function WorldCursor:_getRayResult(vector2: Vector2)
	local screenPointToRay = CurrentCamera:ScreenPointToRay(vector2.X, vector2.Y)

	local raycastParams = RaycastParams.new()
	raycastParams.FilterDescendantsInstances = self.WorldObjects
	raycastParams.FilterType = Enum.RaycastFilterType.Include

	return workspace:Raycast(screenPointToRay.Origin, screenPointToRay.Direction * 1000, raycastParams)
end

function WorldCursor:_setEnabled()
	self.RenderConnection = RunService.RenderStepped:Connect(function()
		if untracked(self.Atoms.IsActive) then
			local v = nil

			if UserInputService:GetMouseDelta() then
				v = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
			elseif UserInputService.TouchEnabled then
				local touches = UserInputService:GetTouches()

				if #touches > 0 then
					v = touches[1].Position
				end
			end

			if not v then
				return
			end

			local v2 = #ViewStateStore.getPrompts()
			local rayResult = self:_getRayResult(Vector2.new(v.X, v.Y))

			if rayResult and v2 == 0 then
				self.Atoms.Object(rayResult.Instance)
				self.Atoms.IsHovering(true)
			else
				self.Atoms.Object(nil)
				self.Atoms.IsHovering(false)
			end

			if untracked(self.Atoms._heldDown) then
				self.Atoms.IsHeldDown(true)
			else
				self.Atoms.IsHeldDown(false)
			end
		else
			self.Atoms.Object(nil)
			self.Atoms.IsHovering(false)
			self.Atoms.IsHeldDown(false)
		end
	end)
end

function WorldCursor:_setDisabled()
	if self.RenderConnection then
		self.RenderConnection:Disconnect()
	end

	self.Atoms.Object(nil)
	self.RenderConnection = nil
end

return WorldCursor