local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local CatRom = require(ReplicatedStorage.Shared.Modules.CatRom)

local EventDoor = {}

local v = nil
local fn = nil

local begin = Instance.new("Sound")
begin.Name = "Begin"
begin.SoundId = "rbxassetid://118540128479164"
begin.Volume = 1.1
begin.Parent = workspace

task.spawn(function()
	ContentProvider:PreloadAsync({ begin })
end)

local function ease(p, p2, p3, p4) -- 10 equivalent calls inferred from this helper
	return TweenService:GetValue(math.clamp(p / p2, 0, 1), p3, p4)
end

function EventDoor.cleanUp()
	if v then
		v()
	end
end

function EventDoor.close(p: number?)
	if fn then
		fn(p)
	end
end

function EventDoor.play()
	EventDoor.cleanUp()

	local lobby = workspace:FindFirstChild("Lobby")
	local eventDoor = lobby and lobby:FindFirstChild("EventDoor")

	assert(eventDoor and eventDoor:IsA("Model"), "eventDoor.play requires workspace.Lobby.EventDoor")
	local key = eventDoor.Key
	local highlight = key.Highlight
	local gearKeyHole = eventDoor.GearKeyHole
	local gear = gearKeyHole.Gear
	local doorLeft = eventDoor.DoorLeft
	local doorRight = eventDoor.DoorRight
	local doorSounds = eventDoor:FindFirstChild("DoorSounds")
	local close = doorSounds and doorSounds:FindFirstChild("Close")

	if close then
		close:Stop()
	end

	local pivot = doorLeft:GetPivot()
	local pivot2 = doorRight:GetPivot()
	local cframe = gear.CFrame

	local cframe2 = CFrame.fromMatrix(
		cframe.Position - cframe.RightVector * 4.18 + cframe.UpVector * 0.07,
		cframe.LookVector,
		cframe.UpVector,
		cframe.RightVector
	)

	local v2 = {}
	local flag = false
	local v3 = nil
	local transparenciesByDescendant = {}
	local v4 = {}
	local v5 = {}
	local enabledsByDescendant = {}

	for k, v6 in {
		CFrame.new(0, 12, -5.7) * CFrame.Angles(1.2217304763960306, 0, 1.5707963267948966),
		CFrame.new(0, 6, -14) * CFrame.Angles(1.2217304763960306, 0, 0),
		CFrame.new(0, -2, -10) * CFrame.Angles(-0.3490658503988659, 0, -3.141592653589793),
		CFrame.new(0, -1, -4) * CFrame.Angles(-0.3490658503988659, 0, 6.283185307179586),
		CFrame.new(0, 0, 0.1) * CFrame.Angles(0.03490658503988659, 0, 6.283185307179586),
		CFrame.new(0, 0, 2),
		CFrame.new(0, 0, 3.6),
		CFrame.new(0, 0, 3.63)
	} do
		v2[k] = cframe2 * v6 * CFrame.Angles(0, 1.5707963267948966, 0) * CFrame.Angles(-1.5707963267948966, 0, 0)
	end

	local v6 = CatRom.new(v2)

	local random = Random.new()
	local assemblyLinearVelocity = nil
	local vector3 = nil

	local function randomizeKeyFling()
		assemblyLinearVelocity = -cframe.RightVector * random:NextNumber(14, 22) + cframe.LookVector * random:NextNumber(-7, 7) + cframe.UpVector * random:NextNumber(7, 12)
		vector3 = Vector3.new(
			random:NextNumber(5, 12) * (random:NextInteger(0, 1) * 2 - 1),
			random:NextNumber(3, 9) * (random:NextInteger(0, 1) * 2 - 1),
			random:NextNumber(4, 10) * (random:NextInteger(0, 1) * 2 - 1)
		)
	end

	randomizeKeyFling()

	local function releaseDebris()
		flag = true

		local eventDoorDebris = Instance.new("Model")
		eventDoorDebris.Name = "EventDoorDebris"
		v3 = eventDoorDebris

		local clone = key:Clone()
		local clone2 = gearKeyHole:Clone()
		local gear2 = clone2.Gear
		clone.Parent = eventDoorDebris
		clone2.Parent = eventDoorDebris

		for _, descendant in eventDoorDebris:GetDescendants() do
			if descendant:IsA("BasePart") then
				transparenciesByDescendant[descendant] = descendant.Transparency
				descendant.Anchored = false
				descendant.CanCollide = true
				descendant.CanTouch = false
				descendant.CanQuery = false
				descendant.CollisionGroup = "Default"

				if descendant:IsDescendantOf(clone2) then
					if descendant ~= gear2 then
						local weldConstraint = Instance.new("WeldConstraint")
						weldConstraint.Part0 = gear2
						weldConstraint.Part1 = descendant
						weldConstraint.Parent = gear2
					end

					local noCollisionConstraint = Instance.new("NoCollisionConstraint")
					noCollisionConstraint.Part0 = clone
					noCollisionConstraint.Part1 = descendant
					noCollisionConstraint.Parent = clone
				end
			elseif descendant:IsA("Highlight") or descendant:IsA("ParticleEmitter") then
				descendant.Enabled = false
			end
		end

		eventDoorDebris.Parent = workspace
		clone.AssemblyLinearVelocity = assemblyLinearVelocity
		clone.AssemblyAngularVelocity = key.CFrame:VectorToWorldSpace(vector3)
		gear2.AssemblyLinearVelocity = -cframe.RightVector * 8 + Vector3.new(0, 6, 0)
		gear2.AssemblyAngularVelocity = cframe.RightVector * 8
	end

	local v7 = {
		Enabled = highlight.Enabled,
		FillTransparency = highlight.FillTransparency,
		OutlineTransparency = highlight.OutlineTransparency
	}

	for _, descendant in eventDoor:GetDescendants() do
		if descendant:IsA("BasePart") then
			v4[descendant] = {
				CFrame = descendant.CFrame,
				Anchored = descendant.Anchored,
				CanCollide = descendant.CanCollide,
				Transparency = descendant.Transparency
			}

			descendant.Anchored = true

			if descendant.Name == "Key" then
				descendant.CanCollide = false
			end

			if descendant:IsDescendantOf(gearKeyHole) then
				v5[descendant] = cframe:ToObjectSpace(descendant.CFrame)
			end
		elseif descendant:IsA("ParticleEmitter") then
			enabledsByDescendant[descendant] = descendant.Enabled
			descendant.Enabled = false
		end
	end

	local heartbeatConnection = nil
	local flag2 = false
	local function cleanup(flag3: boolean?)
		if flag2 then
			return
		end

		flag2 = true

		if close and not flag3 then
			close:Stop()
		end

		if heartbeatConnection then
			heartbeatConnection:Disconnect()
		end

		if v3 then
			v3:Destroy()
			v3 = nil
		end

		table.clear(transparenciesByDescendant)

		if doorLeft.Parent then
			doorLeft:PivotTo(pivot)
		end

		if doorRight.Parent then
			doorRight:PivotTo(pivot2)
		end

		for k, v8 in v4 do
			if not k.Parent then
				continue
			end

			for k2, v9 in v8 do
				k[k2] = v9
			end
		end

		for k, enabled in enabledsByDescendant do
			if not k.Parent then
				continue
			end

			k:Clear()
			k.Enabled = enabled
		end

		if highlight.Parent then
			for k, v8 in v7 do
				highlight[k] = v8
			end
		end

		v6:Destroy()

		if v == cleanup then
			v = nil
			fn = nil
		end
	end

	v = cleanup
	local v8 = false
	fn = function(value: number?)
		if flag2 or v8 then
			return
		end

		local v9 = value or 1.5

		if v9 <= 0 then
			cleanup()
			return
		end

		v8 = true

		if close then
			close:Play()
		end

		if heartbeatConnection then
			heartbeatConnection:Disconnect()
		end

		local pivot3 = doorLeft:GetPivot()
		local pivot4 = doorRight:GetPivot()
		local total = 0
		heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
			if not (eventDoor:IsDescendantOf(workspace) and doorLeft.Parent and doorRight.Parent) then
				cleanup()
				return
			end

			total += dt

			local v10 = ease(total, v9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut) -- inferred equivalent call
			doorLeft:PivotTo(pivot3:Lerp(pivot, v10))
			doorRight:PivotTo(pivot4:Lerp(pivot2, v10))

			if v9 <= total then
				cleanup(true)
			end
		end)
	end

	local set = {}

	local function render(p)
		local v9 = 0

		if p >= 3.7 then
			v9 = 1
		elseif p >= 3.5 then
			v9 = 0.9 + 0.1 * ease(p - 3.5, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In) -- inferred equivalent call
		elseif p >= 3.1 then
			v9 = 0.93 - 0.03 * ease(p - 3.1, 0.4, Enum.EasingStyle.Back, Enum.EasingDirection.In) -- inferred equivalent call
		elseif p >= 1 then
			v9 = 0.93 * ease(p - 1, 2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut) -- inferred equivalent call
		end

		local v10 = 0

		if p >= 5 then
			v10 = 20 + 70 * ease(p - 5, 0.2, Enum.EasingStyle.Back, Enum.EasingDirection.In) -- inferred equivalent call
		elseif p >= 4 then
			local v11 = math.min((math.floor)((p - 4) / 0.1), 5)
			local v12 = v11 % 2 == 0 and 30 or 20
			local v13 = v11 == 0 and 0 or v11 % 2 == 0 and 20 or 30
			v10 = v13 + (v12 - v13) * math.clamp((p - 4 - v11 * 0.1) / 0.05, 0, 1)
		end

		local v11 = p - 5.23
		local v12 = 105 * ease(v11, 2, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out) -- inferred equivalent call
		local v13 = 123 * ease(v11 - 0.01, 2.8, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out) -- inferred equivalent call
		doorLeft:PivotTo(pivot * CFrame.Angles(0, -math.rad(v12), 0))
		doorRight:PivotTo(pivot2 * CFrame.Angles(0, math.rad(v13), 0))

		local v14 = cframe * CFrame.Angles(math.rad(v10), 0, 0)
		local cframe3 = v6:SolveRotCFrame((math.clamp(v9, 0, 1))) * CFrame.Angles(-math.rad(v10), 0, 0)

		local v15 = ease(v11 - 0.5, 2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut) -- inferred equivalent call

		if not flag then
			for k, v16 in v5 do
				k.CFrame = v14 * v16
			end

			key.CFrame = cframe3
			key.Transparency = 1 - ease(p - 1, 0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.Out) -- inferred equivalent call

			if v11 >= 0 then
				releaseDebris()
			end
		end

		if flag then
			key.Transparency = 1

			for k in v5 do
				k.Transparency = 1
			end

			for k, v16 in transparenciesByDescendant do
				if k.Parent then
					k.Transparency = v16 + (1 - v16) * v15
				end
			end

			if v15 >= 1 and v3 then
				v3:Destroy()
				v3 = nil
				table.clear(transparenciesByDescendant)
			end
		end

		local v16 = p - 3.63
		highlight.Enabled = v16 >= 0 and v16 < 0.48
		highlight.FillTransparency = v16 < 0.06 and 1 - (math.clamp)(v16 / 0.06, 0, 1)
			or ease(v16 - 0.06, 0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out) -- inferred equivalent call
		highlight.OutlineTransparency = 1

		for k in enabledsByDescendant do
			if not (3.63 + (k:GetAttribute("EmitDelay") or 0) <= p) or set[k] then
				continue
			end

			set[k] = true
			k:Emit(k:GetAttribute("EmitCount") or 5)
		end
	end

	render(0)
	task.delay(0.81, function()
		begin:Play()
	end)

	local total = 0

	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		if not eventDoor:IsDescendantOf(workspace) then
			cleanup()
			return
		end

		total += dt

		render(math.min(total, 9))

		if total >= 9 then
			heartbeatConnection:Disconnect()
		end
	end)

	return cleanup
end

return EventDoor