game:GetService("TweenService")
local RunService = game:GetService("RunService")

local function fn()
	local characters = workspace:WaitForChild("Type").Value == "Lobby"
		and { workspace:WaitForChild("Barriers"), workspace:WaitForChild("MatchPrompts") }
		or {}

	for _, child in pairs(game.Players:GetChildren()) do
		table.insert(characters, child.Character)
	end

	return characters
end

local Effects = {}

function Effects.Freeze(_, _, object)
	object:AdjustSpeed(0)
end

function Effects.Throw(_, instance, object)
	local axe = instance:FindFirstChild("Axe")
	local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
	local parent = fakeAxe

	local function fn2() -- 1 equivalent call inferred from this helper
		axe.Handle.Transparency = 0
		axe.Handle.Return:Play()

		parent.Transparency = 1
		parent.Anchored = true
		game.Debris:AddItem(parent, 2)

		object:AdjustSpeed(1)
		object.TimePosition = 2.5
	end

	if axe and humanoidRootPart then
		local v = humanoidRootPart.CFrame * CFrame.new(0, 0, 34)
		local v2 = humanoidRootPart.Position - v.p

		local v3 = fn()
		local ray = Ray.new(humanoidRootPart.Position, v2)
		local part, v4 = workspace:FindPartOnRayWithIgnoreList(ray, v3)

		local fakeAxe = axe.Handle:Clone()

		for _, child in pairs(fakeAxe:GetChildren()) do
			if child:IsA("Attachment") or child:IsA("Trail") or child:IsA("ParticleEmitter") or child:IsA("Sound") then
				continue
			end

			child:Destroy()
		end

		local v5 = humanoidRootPart.CFrame - humanoidRootPart.Position

		fakeAxe.Name = "FakeAxe"
		fakeAxe.Parent = axe
		fakeAxe.CFrame = v5 * CFrame.Angles(0, 0, 1.5707963267948966) + axe.Handle.Position
		fakeAxe.Trail.Enabled = true

		local bodyPosition = Instance.new("BodyPosition")
		local bodyAngularVelocity = Instance.new("BodyAngularVelocity")

		bodyPosition.D = 600
		bodyPosition.Position = fakeAxe.CFrame.p
		bodyPosition.Parent = fakeAxe

		bodyAngularVelocity.AngularVelocity = Vector3.new(0, 20, 0)
		bodyAngularVelocity.Parent = fakeAxe

		axe.Handle.Spin:Play()
		axe.Handle.Transparency = 1

		local flag = false
		local position = v4

		local renderSteppedConnection = nil
		renderSteppedConnection = RunService.RenderStepped:Connect(function(_)
			if instance:FindFirstChild("Axe") == nil or instance:FindFirstChild("HumanoidRootPart") == nil then
				renderSteppedConnection:Disconnect()
				return
			end

			if flag then
				position = humanoidRootPart.Position
			end

			bodyPosition.Position = position

			if (fakeAxe.Position - position).Magnitude < 3 then
				if flag then
					fn2() -- inferred equivalent call
					renderSteppedConnection:Disconnect()
				else
					flag = true

					if part then
						fakeAxe.Hit:Play()
						fakeAxe.Spark:Emit(15)
					end
				end
			end
		end)
	end
end

return Effects