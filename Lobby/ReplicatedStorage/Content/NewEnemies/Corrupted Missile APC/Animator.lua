local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

require(ReplicatedStorage.Shared.Modules.Animation)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local connections = {}
local c0s = {}
local Animator = {}
Animator.__index = Animator

function Animator:_face(p, state)
	local lookVector = state.Part1.CFrame.lookVector
	local unit = (p - state.Part1.Position).Unit

	local v = math.deg(math.atan2(lookVector.Z, lookVector.X) - math.atan2(unit.Z, unit.X)) * 0.017453292519943295

	local c0 = state.C0

	if not c0s[state] then
		c0s[state] = state.C0
	end

	if connections[state] then
		spr.stop(state)
		connections[state]:Disconnect()
	end

	state.C0 = c0 * CFrame.Angles(0, v, 0)

	local lastTime = tick()

	connections[state] = RunService.Heartbeat:Connect(function(_)
		if (tick() - lastTime) * GameState.TimeScale > 4 then
			spr.target(state, 1, 0.5 * GameState.TimeScale, { C0 = c0s[state] })
			connections[state]:Disconnect()
		end
	end)
end

function Animator:_aimVertical(data)
	local v = ItemDrop.StepWithGV(
		data.start,
		data.goal,
		0.5,
		data.gravity,
		data.velocity,
		ItemDrop.GetNominalTimeToDestinationWithGV(data.start, data.goal, data.gravity, data.velocity)
	)

	local v2 = math.atan2((self.Model.Weapon.Head.Position - v).magnitude, (data.start - data.goal).magnitude) * 2
	local cframe = CFrame.Angles(v2, 0, 0)

	for i = 1, 2 do
		local v3 = self.Model.Weapon.Head["AimAt" .. i]

		if connections[v3] then
			spr.stop(v3)
			connections[v3]:Disconnect()
		end

		if not c0s[v3] then
			c0s[v3] = v3.C0
		end

		v3.C0 = c0s[v3] * cframe

		local lastTime = tick()
		connections[v3] = RunService.Heartbeat:Connect(function(_)
			if (tick() - lastTime) * GameState.TimeScale > 4 then
				spr.target(v3, 1, 0.5 * GameState.TimeScale, { C0 = c0s[v3] })
				connections[v3]:Disconnect()
			end
		end)
	end
end

function Animator:_fireMissile(state, p: number)
	self:_face(state.goal, self.Model.Chasis.HeadRotate)

	local create = Create("Sound", {
		SoundId = "rbxassetid://17363713462",
		Volume = 1,
		Parent = self.Model.PrimaryPart
	})

	create.PlaybackSpeed = Random.new():NextNumber(0.9, 1.1)
	create:Play()
	create.Ended:Connect(function()
		create:Destroy()
	end)

	local v = self.Model.Weapon.Head["Start" .. p]
	state.start = v.WorldPosition

	local rocket = self.Model.Weapon.Rockets["Rocket" .. p]
	local clone = rocket:Clone()
	clone.Anchored = true
	clone.Trail.Enabled = true
	clone.Attachment.Flames.Enabled = true
	clone.Parent = workspace
	clone.CFrame = CFrame.new(state.start)
	clone.CanCollide = false

	ItemDrop.Drop(state.start, state.goal, clone, state.dtMultiplier, state.gravity, state.velocity, function(_, p2, p3)
		CFrame.new()
		local cframe = CFrame.lookAt(p2, p3)

		return (cframe - cframe.Position) * CFrame.Angles(0, 3.141592653589793, 0)
	end):andThen(function()
		local goal = state.goal

		clone:Destroy()

		EmitterManager.Emit("PurpleExplosion", CFrame.new(goal), state.radius / 2)
	end)

	self:_aimVertical(state)

	for _, child in v:GetChildren() do
		child:Emit(child:GetAttribute("EmitAmount") or 10)
	end

	rocket.Transparency = 1

	if p == 4 then
		self:Delay(0.4)

		for _, child in ipairs(self.Model.Weapon.Rockets:GetChildren()) do
			child.Transparency = 0
		end
	end
end

local function LeftOrRight(): number -- 1 equivalent call inferred from this helper
	return if Random.new():NextInteger(0, 1) then 1 else -1
end

function Animator:Initialize()
	self.PathOffset = 0

	if self.Model.Name == "Fallen" then
		for _, part in self.Model:GetDescendants() do
			if part:IsA("BasePart") and part.CanCollide then
				part.CanCollide = false
			end
		end
	end

	self.Executables = {
		Missile = function(p, p2: number)
			self:_fireMissile(p, p2)
		end,
		Death = function(p)
			self.Dead = true

			local number = Random.new():NextNumber(-40, 40)
			local cframe = self.Model.HumanoidRootPart.CFrame * CFrame.new(LeftOrRight() * 2.5, -0.5, 0) * CFrame.Angles(0, math.rad(number), 0) -- inferred equivalent call

			for _, descendant in pairs(self.Model:GetDescendants()) do
				if descendant:IsA("SpecialMesh") then
					descendant.TextureId = ""
				elseif descendant:IsA("BasePart") then
					descendant.BrickColor = BrickColor.new("Black")
					descendant.Material = Enum.Material.CorrodedMetal

					if descendant:IsA("MeshPart") then
						descendant.TextureID = ""
					end
				end
			end

			EffectsController.Explosion({ Position = self.Model.Hitbox.Position, Radius = 4 })

			for _, child in ReplicatedStorage.Assets.Effects.Client.VehicleFlames:GetChildren() do
				local clone = child:Clone()
				clone.Parent = self.Model.Hitbox
			end

			local numberValue = Instance.new("NumberValue")
			numberValue.Value = 1

			spr.target(self.Model.HumanoidRootPart, 0.36, 2, { CFrame = cframe })
			spr.target(numberValue, 1, 3, { Value = 0.8 })

			local renderSteppedConnection = RunService.RenderStepped:Connect(function(_)
				self.Model:ScaleTo(numberValue.Value)
			end)

			self:Delay(p)

			spr.stop(numberValue)
			numberValue:Destroy()

			if self.Model and self.Model.Parent and self.Model:FindFirstChild("HumanoidRootPart") then
				spr.stop(self.Model.HumanoidRootPart)
			end

			renderSteppedConnection:Disconnect()
		end
	}
end

return Animator