local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Modules = ReplicatedStorage.Shared.Modules
local modules = ReplicatedStorage.Client.Modules

local Bezier = require(Modules.Bezier)
local EasySound = require(Modules.EasySound)
local EmitterManager = require(Modules.EmitterManager)
local GameState = require(Modules.GameState)
local NewTween = require(Modules.NewTween)
local Shaker = require(modules.Shaker)
require(modules.StateManager)

local FrostChampion = ReplicatedStorage.Assets.Effects.Mob.FrostChampion

local function setupThrownBannerCollision(part)
	if part:IsA("BasePart") then
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
	end

	for _, part2 in part:GetDescendants() do
		if not part2:IsA("BasePart") then
			continue
		end

		part2.Anchored = true
		part2.CanCollide = false
		part2.CanQuery = false
		part2.CanTouch = false
	end
end

local function getBeamTransparencies(folder)
	local transparenciesByBeam = {}

	for _, beam in folder:GetDescendants() do
		if beam:IsA("Beam") then
			transparenciesByBeam[beam] = beam.Transparency
		end
	end

	return transparenciesByBeam
end

local function setBeamTransparency(folder, value: number, beamTransparencies)
	local v = (math.clamp)(value, 0, 1)

	for _, beam in folder:GetDescendants() do
		if not beam:IsA("Beam") then
			continue
		end

		local v2 = beamTransparencies[beam]
		local numberSequenceKeypoints = table.create(#v2.Keypoints)

		for k, keypoint in v2.Keypoints do
			numberSequenceKeypoints[k] = NumberSequenceKeypoint.new(
				keypoint.Time,
				math.lerp(keypoint.Value, 1, v),
				keypoint.Envelope * (1 - v)
			)
		end

		beam.Transparency = NumberSequence.new(numberSequenceKeypoints)
	end
end

local function getBannerApex(position: Vector3, vector3: Vector3, p: number, throwPower: number) -- 1 equivalent call inferred from this helper
	return position:Lerp(vector3, 0.5) + Vector3.new(0, 1, 0) * throwPower * p
end

return {
	Walking = {
		name = "Walking",
		onEnter = function(p)
			p._animations.Walk:Play()
		end
	},
	FrozenBanner = {
		name = "FrozenBanner",
		onEnter = function(object, position: Vector3, p: number)
			local frozenBanner = object.Stats.Moveset.FrozenBanner
			local primaryPart = object.Model.PrimaryPart
			local value = object.Model.BannerBone.Value
			local v = position + Vector3.new(0, 3, 0)
			local bannerApex = getBannerApex(value.TransformedWorldCFrame.Position, v, p, frozenBanner.ThrowPower) -- inferred equivalent call

			local v2 = bannerApex - object._upperTorsoBone.TransformedWorldCFrame.Position
			local magnitude = Vector3.new(v2.X, 0, v2.Z).Magnitude
			local v3 = math.atan2(v2.Y, magnitude)
			object._bannerAimSpring:setGoal(CFrame.Angles(v3, 0, 0))

			object._animations.Walk:Stop(0.3)
			object:Face(position, TweenInfo.new(0.5))

			local bannerWindUp = object._animations.BannerWindUp
			bannerWindUp:AdjustSpeed(bannerWindUp.Controller.Length / frozenBanner.BannerWindupTime * GameState.TimeScale)

			bannerWindUp:Play()
			object:Delay(frozenBanner.BannerWindupTime)

			object._animations.BannerThrow:Play()
			EasySound.Play({
				id = 81283152768143,
				parent = primaryPart,
				destroyOnEnd = true,
				soundGroupName = "Enemies"
			})

			object:Delay(frozenBanner.BannerThrowDelay)
			object._bannerAimSpring:setGoal(CFrame.identity)

			local banner = object.Model:WaitForChild("Banner")
			local transformedWorldCFrame = value.TransformedWorldCFrame
			local v4 = transformedWorldCFrame.Position

			local clone = banner:Clone()
			local motor6D = clone:FindFirstChildOfClass("Motor6D")

			if motor6D then
				motor6D:Destroy()
			end

			setupThrownBannerCollision(clone)
			clone.CFrame = transformedWorldCFrame
			clone.Transparency = 0
			clone.Parent = workspace.CurrentCamera
			object.Maid:Mark(clone)
			banner.Transparency = 1

			local v5 = Bezier.new(v4, bannerApex, v)

			local v6 = math.max(p, 1 / 60)
			local v7 = 0
			local total = 0
			local total2 = 0

			while v7 < 1 do
				local v8 = RunService.RenderStepped:Wait()

				if not clone.Parent then
					return
				end

				local v9 = v8 * GameState.TimeScale
				total += v9
				v7 = math.min(total / v6, 1)

				local v10 = 1 - TweenService:GetValue(v7, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
				total2 += 12.566370614359172 * v9 * v10

				local v11 = v5:Get(v7)

				if v11 ~= v4 then
					local cframe = CFrame.Angles(total2, 0, 0)
					clone:PivotTo((CFrame.lookAt(v4, v11) * CFrame.fromEulerAnglesYXZ(
						1.5707963267948966,
						1.5707963267948966,
						0
					) * cframe).Rotation + v11)
				end

				v4 = v11
			end

			EasySound.Play({
				id = 115069517614734,
				parent = clone,
				destroyOnEnd = true,
				soundGroupName = "Enemies"
			})

			Shaker:Shake({ 0.8, 10, 0.05, 1.5 }, 0.35, 1, { position = position, radius = 90 })

			banner.Transparency = 0

			local clone2 = FrostChampion.FlagArea:Clone()
			local flagArea = Instance.new("Model")
			flagArea.Name = "FlagArea"
			clone2.Anchored = true
			clone2.CanCollide = false
			clone2.CanQuery = false
			clone2.CanTouch = false
			clone2.Parent = flagArea
			flagArea.PrimaryPart = clone2
			local beamTransparencies = getBeamTransparencies(flagArea)

			local beamTop = clone2:FindFirstChild("BeamTop")
			local x

			if beamTop then
				x = beamTop.Position.X
			end

			flagArea:ScaleTo(frozenBanner.BannerRadius * 2 * 0.05)

			if beamTop and x then
				beamTop.Position = Vector3.new(x, beamTop.Position.Y, beamTop.Position.Z)
			end

			flagArea:PivotTo(CFrame.new(position.X, position.Y + 0.001, position.Z) * clone2.CFrame.Rotation)

			setBeamTransparency(flagArea, 1, beamTransparencies)
			EmitterManager.toggle(flagArea, false, "ParticleEmitter")
			flagArea.Parent = workspace.CurrentCamera
			EmitterManager.toggle(flagArea, true, "ParticleEmitter")
			NewTween(flagArea, TweenInfo.new(0.5), function(p2)
				setBeamTransparency(flagArea, 1 - p2, beamTransparencies)
			end)

			local v8 = EasySound.Play({
				id = 76505350284876,
				parent = flagArea.PrimaryPart,
				looped = true,
				soundGroupName = "Enemies",
				volume = 0.25
			})

			local flag = false
			local function cleanupBannerVFX()
				if flag then
					return
				end

				flag = true

				v8:Destroy()
				EmitterManager.toggle(flagArea, false, "ParticleEmitter")
				local beamTransparencies2 = getBeamTransparencies(flagArea)
				NewTween(flagArea, TweenInfo.new(2), function(p2)
					setBeamTransparency(flagArea, p2, beamTransparencies2)
				end)
				object:Delay(2)
				flagArea:Destroy()
			end
			object.Maid:Mark(cleanupBannerVFX)

			task.spawn(function()
				object:Delay(frozenBanner.BannerLifetime)
				cleanupBannerVFX()
			end)
		end
	},
	Summon = {
		name = "Summon",
		onEnter = function(object)
			object._animations.Walk:Stop(0.3)
			object._animations.Summon:Play()

			EasySound.Play({
				id = 113231626975707,
				parent = object.Model.PrimaryPart,
				name = "Summon",
				volume = 1,
				destroyOnEnd = true,
				soundGroupName = "Enemies"
			})

			object:Wait(object.Stats.Moveset.Summon.Delay)
			EmitterManager.manualEmit(object.Model.SpawnEffect)
		end
	},
	SpearThrust = {
		name = "SpearThrust",
		onEnter = function(object, vector3: Vector3)
			local spearThrust = object.Stats.Moveset.SpearThrust
			local primaryPart = object.Model.PrimaryPart
			local introTime = spearThrust.IntroTime

			object._animations.Walk:Stop(0.3)
			object:Face(vector3, TweenInfo.new(0.5))

			local spearWindUp = object._animations.SpearWindUp
			spearWindUp:AdjustSpeed(spearWindUp.Controller.Length / introTime)
			spearWindUp:Play()
			EasySound.Play({
				id = 88251306556118,
				parent = primaryPart,
				destroyOnEnd = true,
				soundGroupName = "Enemies"
			})

			local hitboxSize = spearThrust.HitboxSize
			local clone = FrostChampion.SpearIndicator:Clone()
			clone.Anchored = true
			clone.CanCollide = false
			clone.CanQuery = false
			clone.CanTouch = false
			clone.Size = Vector3.new(hitboxSize.X, 0.001, hitboxSize.Z)

			local _1 = clone["1"]
			local _2 = clone["2"]
			_1.CFrame = CFrame.new(0, 0, -hitboxSize.Z / 2) * _1.CFrame.Rotation
			_2.CFrame = CFrame.new(0, 0, hitboxSize.Z / 2) * _2.CFrame.Rotation

			local v = (vector3 - primaryPart.Position) * Vector3.new(1, 0, 1)
			clone.CFrame = CFrame.lookAlong(primaryPart.Position, v) * CFrame.new(
				0,
				primaryPart.Node.CFrame.Y + 0.1,
				-hitboxSize.Z / 2
			)
			clone.Parent = workspace.CurrentCamera

			local beamTransparencies = getBeamTransparencies(clone)
			setBeamTransparency(clone, 1, beamTransparencies)
			NewTween(clone, TweenInfo.new(introTime), function(p)
				setBeamTransparency(clone, 1 - p, beamTransparencies)
			end)

			object:Delay(introTime)

			object._animations.SpearStab:Play()
			EasySound.Play({
				id = 135833058688585,
				parent = primaryPart,
				destroyOnEnd = true,
				soundGroupName = "Enemies"
			})

			Shaker:Shake({ 0.5, 12, 0.05, 1.5 }, 0.25, 1, {
				position = primaryPart.Position,
				radius = 95
			})

			task.spawn(function()
				object:Delay(spearThrust.MoveDuration)

				NewTween(clone, TweenInfo.new(spearThrust.OutroTime), function(p)
					setBeamTransparency(clone, p, beamTransparencies)
				end, function()
					clone:Destroy()
				end)
			end)
		end
	},
	Death = {
		name = "Death",
		onEnter = function(p)
			p._animations.Walk:Stop(0.3)
			p._animations.Death:Play()
		end
	}
}