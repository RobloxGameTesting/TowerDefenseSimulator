local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

local v = LegacyMiddleware.new({ dontClean = true })
local boundedness = v.Boundedness

local v2 = RunService:IsServer() and "Server" or "Client"
local color = Color3.fromRGB(180, 119, 255)
local v3 = { Screen = 10, Screen2 = 4, Screen3 = 4 }

v:Hook("DJ Booth", boundedness.Inbound, function(object, p: number)
	if v2 ~= "Client" then
		return
	end

	local model = object.Model
	local booth = model.Upgrades[tostring(p)]:FindFirstChild("Booth", true)

	if booth then
		for _, child in booth:GetChildren() do
			if v3[child.Name] then
				object:CreateVisualizer(child, v3[child.Name])
			end
		end
	end

	if p == 5 and booth then
		for _, child in pairs(booth:GetChildren()) do
			if child.Name == "Light" then
				child.AnimationController:LoadAnimation(model.Animations.Lights):Play()
			end
		end
	end
end)

v:Hook("Accelerator", boundedness.Outbound, function(state, p: number)
	if v2 ~= "Client" then
		return
	end

	local model = state.Model

	if model.Name == "Champion" then
		return
	end

	local upgrade = model.Upgrades[tostring(p)]

	if p == 5 then
		local beamColor = upgrade:GetAttribute("BeamColor") or model:GetAttribute("BeamColor") or color

		state.beamColor = beamColor

		if state.lightningBeam ~= nil then
			state.lightningBeam.Color = beamColor
		end

		for _, descendant in pairs(model:GetDescendants()) do
			if
				descendant:IsA("BasePart")
				and descendant.Material == Enum.Material.Neon
				and descendant.Name ~= "GridPart"
			then
				descendant.Color = beamColor
			elseif descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") then
				descendant.Color = ColorSequence.new(beamColor, beamColor)
			end
		end
	end
end)

v:Hook("Engineer", boundedness.Outbound, function(p, p2: number)
	if v2 ~= "Client" then
		return
	end

	local model = p.Model
	local upgrade = model.Upgrades[tostring(p2)]

	if p2 == 1 then
		local sight = upgrade:FindFirstChild("Sight")

		if sight then
			sight.Parent = model.Weapon.Gun
		end
	else
		local tank = p2 == 3 and upgrade:FindFirstChild("Tank")

		if tank then
			tank.Parent = model.Weapon.Gun
		end
	end
end)

v:Hook("Turret", boundedness.Inbound, function(p, p2: number)
	if v2 ~= "Client" then
		return
	end

	local folder = p.Model.Upgrades[tostring(p2)]

	for _, ropeConstraint in pairs(folder:GetDescendants()) do
		if ropeConstraint:IsA("RopeConstraint") then
			ropeConstraint.Visible = true
		end
	end
end)

v:Hook("Minigunner", boundedness.Inbound, function(p, p2: number)
	if v2 ~= "Client" then
		return
	end

	local model = p.Model
	local upgrade = model.Upgrades[tostring(p2)]

	if model.Name == "Golden" and p2 >= 4 then
		local SharedControllerFunctions = require(ReplicatedStorage.Client.Modules.SharedControllerFunctions)

		local v4 = { (upgrade:WaitForChild("Minigun"):WaitForChild("MaxBase"):WaitForChild("Handle")) }
		SharedControllerFunctions.AppendJoints(p, v4)
	end
end)

return v