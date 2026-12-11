local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local CustomProjectile = require(ReplicatedStorage.Shared.Modules.CustomProjectile)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local NewTween = require(ReplicatedStorage.Shared.Modules.NewTween)
require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local CurrentCamera = workspace.CurrentCamera
local DuckyD00M3 = ReplicatedStorage.Assets.Effects.Mob.DuckyD00M3

local function stepProjectile(data)
	local timeToDest = data.timeToDest
	local alpha = data.alpha
	local position = data.lastCFrame.Position
	local start = data.start
	local goal = data.goal
	local cframe = CFrame.lookAt(start, goal)
	local lerped = cframe:Lerp(CFrame.lookAlong(goal, cframe.LookVector), alpha)

	local v = (goal - start).Magnitude / 4
	local v2 = math.sin(alpha * 3.141592653589793)
	local v3 = math.min(math.sin(alpha * 3.141592653589793) * 2, 1)
	local v4 = data.elapsedTime * 10
	local v5 = math.pow(-1, data.fireCount % 2)
	local v6 = lerped * CFrame.new(v5 * 1.5 * math.cos(v4) * v3, v * v2 + math.sin(v4) * 1.5 * v3, 0)
	local unit = (v6.Position - position).Unit
	return CFrame.new(v6.Position, v6.Position + unit) * CFrame.Angles(
		0,
		0,
		v5 * -12.566370614359172 * timeToDest * alpha
	)
end

local function projectileFinished(p)
	local part = p.part
	local clone = DuckyD00M3.RocketExplosion:Clone()
	clone.Position = p.goal
	clone.Parent = CurrentCamera
	Debris:AddItem(clone, 2)

	EmitterManager.manualEmit(clone.Attachment)

	EasySound.Play({
		id = clone.Sound.SoundId,
		audioGroup = "Enemies",
		volume = 0.5,
		destroyOnEnd = true,
		parent = clone
	})

	part.Transparency = 1
	EmitterManager.toggle(part.Flame, false)
	Debris:AddItem(part, 1)
end

local function clearParticles(folder)
	for _, emitter in folder:GetDescendants() do
		if emitter:IsA("ParticleEmitter") then
			emitter:Clear()
		end
	end
end

return {
	{
		name = "Walk",
		onEnter = function(p)
			EmitterManager.toggle(p.Model.TrackVFX, true, "ParticleEmitter")

			p.sounds.Drive:Play()

			return { p }
		end,
		onLeave = function(p)
			EmitterManager.toggle(p.Model.TrackVFX, false, "ParticleEmitter")

			p.sounds.Drive:Stop()
		end
	},
	{
		name = "RocketBarrage",
		onEnter = function(object, vector3: Vector3, p: number, items)
			local DEF_BODY = object.Model.PrimaryPart.ROOT_MASTER.DEF_BODY
			local count = 0
			local clone = DuckyD00M3.RocketExplosion:Clone()
			clone.Parent = CurrentCamera

			local function fireRocket(item)
				local clone2 = DuckyD00M3.Missile:Clone()
				clone2.Parent = CurrentCamera
				local start

				if count % 2 == 0 then
					start = DEF_BODY["DEF_WING.L"]["DEF_CANNON.L"].Start
				else
					start = DEF_BODY["DEF_WING.R"]["DEF_CANNON.R"].Start
				end

				local worldPosition = start.WorldPosition

				clone2.Position = worldPosition
				EmitterManager.manualEmit(start)

				count += 1
				CustomProjectile:ThrowProjectile(
					worldPosition,
					item.position,
					item.timeToDest,
					clone2,
					stepProjectile,
					projectileFinished,
					{ fireCount = count }
				)
			end

			object:Face(vector3, TweenInfo.new(0.8))

			local windup = object.Stats.Moveset.RocketBarrage.Windup
			local missileIntro = object.animations.MissileIntro
			local v = 1 / (windup / missileIntro.Controller.Length)
			missileIntro:Play()
			missileIntro:AdjustSpeed(v)

			local clone2 = DuckyD00M3.Warning:Clone()
			clone2.Parent = CurrentCamera
			clone2.Position = vector3 + Vector3.new(0, 0.3, 0)
			EmitterManager.manualEmit(clone2.Windup)

			EmitterManager.toggle(DEF_BODY.DEF_HEAD.DEF_EXHAUST.AttackSmoke, true)

			EasySound.Play({
				id = 82225998249777,
				parent = object.Model.PrimaryPart,
				soundGroupName = "Enemies"
			})

			TimescaleUtilities.Wait(windup)

			if not object:IsAlive() then
				return
			end

			EmitterManager.toggle(clone2.Active, true)

			local missileLoop = object.animations.MissileLoop
			local v2 = 1 / (p * 2 / missileLoop.Controller.Length)
			missileLoop:Play()
			missileLoop:AdjustSpeed(v2)

			object.sounds.MissileLoop:SetAttribute("PlaybackSpeed", v2)
			object.sounds.MissileLoop:Play()

			for _, item in items do
				object:Face(item.position, TweenInfo.new(0.25))
				TimescaleUtilities.Wait(p)
				fireRocket(item)
			end

			local rest = object.Stats.Moveset.RocketBarrage.Rest
			local missileOutro = object.animations.MissileOutro
			local v3 = 1 / (rest / missileOutro.Controller.Length)
			missileOutro:Play()
			missileOutro:AdjustSpeed(v3)
			missileLoop:Stop()

			object.sounds.MissileLoop:Stop()
			EasySound.Play({
				id = 81513641587574,
				parent = object.Model.PrimaryPart,
				soundGroupName = "Enemies"
			})

			EmitterManager.toggle(clone2.Active, false)
			EmitterManager.toggle(DEF_BODY.DEF_HEAD.DEF_EXHAUST.AttackSmoke, false)

			Debris:AddItem(clone2, 5)
			Debris:AddItem(clone, 3)
		end
	},
	{
		name = "ChainsawSlash",
		onEnter = function(object, vector3: Vector3, p: number, angle: number, radius: number)
			local face = object:Face(vector3, nil, false)
			local windup = object.Stats.Moveset.ChainsawSlash.Windup
			local DEF_BODY = object.Model.PrimaryPart.ROOT_MASTER.DEF_BODY
			local DEF_CHAINSAWL = DEF_BODY["DEF_RAIL_02.L"]["DEF_CHAINSAW.L"]
			local DEF_CHAINSAWR = DEF_BODY["DEF_RAIL_02.R"]["DEF_CHAINSAW.R"]

			object:CreateAreaIndicator({
				angle = angle,
				radius = radius,
				openTime = windup + p,
				cframe = face * CFrame.new(0, object.Model.PrimaryPart.Node.Position.Y, 0)
			})

			local chainsawIntro = object.animations.ChainsawIntro
			local v = 1 / (windup / chainsawIntro.Controller.Length)
			chainsawIntro:Play()
			chainsawIntro:AdjustSpeed(v)

			object.Model.Chainsaw.Transparency = object.Model.Ducky.Transparency

			local cframe = face * CFrame.Angles(0, math.rad(-angle / 2), 0)
			TweenService:Create(object.Model.PrimaryPart, TweenInfo.new(windup), { CFrame = cframe }):Play()

			EmitterManager.toggle(DEF_BODY.DEF_HEAD.DEF_EXHAUST.AttackSmoke, true)
			EmitterManager.toggle(DEF_CHAINSAWL.ChainsawSmoke, true)
			EmitterManager.toggle(DEF_CHAINSAWR.ChainsawSmoke, true)

			EasySound.Play({
				id = 118299768927070,
				parent = object.Model.PrimaryPart,
				soundGroupName = "Enemies"
			})

			TimescaleUtilities.Wait(windup)

			EmitterManager.toggle(DEF_BODY.DEF_HEAD.FireBreath, true)
			EmitterManager.toggle(DEF_CHAINSAWL.ChainsawVFX, true)
			EmitterManager.toggle(DEF_CHAINSAWR.ChainsawVFX, true)

			local cframe2 = face * CFrame.Angles(0, math.rad(angle / 2), 0)
			local tween = TweenService:Create(
				object.Model.PrimaryPart,
				TweenInfo.new(p / 2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
				{ CFrame = cframe2 }
			)

			tween:Play()
			tween.Completed:Once(function()
				TweenService:Create(
					object.Model.PrimaryPart,
					TweenInfo.new(p / 2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					{ CFrame = cframe }
				):Play()
			end)

			object.Rotation = CFrame.new() * cframe.Rotation

			local chainsawLoop = object.animations.ChainsawLoop
			chainsawLoop:Play()
			chainsawIntro:Stop()

			object.sounds.ChainsawLoop:Play()

			TimescaleUtilities.Wait(p)

			local rest = object.Stats.Moveset.ChainsawSlash.Rest
			local chainsawOutro = object.animations.ChainsawOutro
			local v2 = 1 / (rest / chainsawOutro.Controller.Length)
			chainsawOutro:Play()
			chainsawOutro:AdjustSpeed(v2)
			chainsawLoop:Stop()

			EmitterManager.toggle(DEF_BODY.DEF_HEAD.FireBreath, false)
			EmitterManager.toggle(DEF_BODY.DEF_HEAD.DEF_EXHAUST.AttackSmoke, false)
			EmitterManager.toggle(DEF_CHAINSAWL.ChainsawSmoke, false)
			EmitterManager.toggle(DEF_CHAINSAWL.ChainsawVFX, false)
			EmitterManager.toggle(DEF_CHAINSAWR.ChainsawSmoke, false)
			EmitterManager.toggle(DEF_CHAINSAWR.ChainsawVFX, false)

			clearParticles(DEF_CHAINSAWL.ChainsawVFX)
			clearParticles(DEF_CHAINSAWR.ChainsawVFX)

			object.sounds.ChainsawLoop:Stop()
			EasySound.Play({
				id = 108391628339605,
				parent = object.Model.PrimaryPart,
				soundGroupName = "Enemies"
			})

			TimescaleUtilities.Wait(rest)

			object.Model.Chainsaw.Transparency = 1
		end
	},
	{
		name = "MinigunSpray",
		onEnter = function(object, vector3: Vector3)
			local DEF_BODY = object.Model.PrimaryPart.ROOT_MASTER.DEF_BODY
			local minigunSpray = object.Stats.Moveset.MinigunSpray
			local windup = minigunSpray.Windup
			local hitboxSize = minigunSpray.HitboxSize
			local growTime = minigunSpray.GrowTime

			object:Face(vector3, TweenInfo.new(0.3))

			local minigunIntro = object.animations.MinigunIntro
			local v = 1 / (windup / minigunIntro.Controller.Length)
			minigunIntro:Play()
			minigunIntro:AdjustSpeed(v)

			object.Model.Minigun.Transparency = object.Model.Ducky.Transparency

			EmitterManager.toggle(DEF_BODY.DEF_HEAD.DEF_EXHAUST.AttackSmoke, true)

			EasySound.Play({
				id = 137081029360001,
				parent = object.Model.PrimaryPart,
				soundGroupName = "Enemies"
			})

			TimescaleUtilities.Wait(windup)

			local minigunLoop = object.animations.MinigunLoop
			minigunLoop:Play()

			object.sounds.MinigunLoop:Play()

			EmitterManager.toggle(object.Model.MinigunVFX, true)

			local clone = ReplicatedStorage.Assets.Effects.Mob.DuckyD00M3.MinigunGround:Clone()
			clone:PivotTo(object.Model.PrimaryPart.CFrame * CFrame.new(0, -2.1, 0))
			clone.Size = Vector3.new(hitboxSize.X, 0.1, 0)
			clone.Parent = CurrentCamera

			local renderSteppedConnection = nil
			local total = 0
			renderSteppedConnection = RunService.RenderStepped:Connect(function(dt: number)
				total += dt * GameState.TimeScale
				local v2 = total / growTime

				local v3 = math.lerp(0, hitboxSize.Z, v2)
				local lEnd = clone.LEnd
				local rEnd = clone.REnd
				local midEnd = clone.MidEnd

				clone.Size = Vector3.new(hitboxSize.X, 0.1, v3)
				lEnd.Position = Vector3.new(lEnd.Position.X, 0.1, -v3 / 2)
				rEnd.Position = Vector3.new(rEnd.Position.X, 0.1, -v3 / 2)
				midEnd.Position = Vector3.new(midEnd.Position.X, 0.1, -v3 / 2)

				if v2 >= 1 then
					renderSteppedConnection:Disconnect()
				end
			end)

			NewTween(clone, TweenInfo.new(2), function(p)
				local v2 = 1 - p

				local numberSequence = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5, (math.lerp(0.25, 1, v2))),
					NumberSequenceKeypoint.new(1, 1)
				})

				local numberSequence2 = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.2, (math.lerp(0.5, 1, v2))),
					NumberSequenceKeypoint.new(0.8, (math.lerp(0.5, 1, v2))),
					NumberSequenceKeypoint.new(1, 1)
				})

				clone.LEnd.Beam.Transparency = numberSequence
				clone.REnd.Beam.Transparency = numberSequence
				clone.MidStart.Beam.Transparency = numberSequence2
			end)

			TimescaleUtilities.Wait(minigunSpray.AttackTime)

			EmitterManager.toggle(object.Model.MinigunVFX, false)
			EmitterManager.toggle(clone, false, "ParticleEmitter")

			local rest = minigunSpray.Rest
			local minigunOutro = object.animations.MinigunOutro
			local v2 = 1 / (rest / minigunOutro.Controller.Length)
			minigunOutro:Play()
			minigunOutro:AdjustSpeed(v2)
			minigunLoop:Stop()

			NewTween(clone, TweenInfo.new(3), function(p)
				local numberSequence = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5, (math.lerp(0.25, 1, p))),
					NumberSequenceKeypoint.new(1, 1)
				})

				local numberSequence2 = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.2, (math.lerp(0.5, 1, p))),
					NumberSequenceKeypoint.new(0.8, (math.lerp(0.5, 1, p))),
					NumberSequenceKeypoint.new(1, 1)
				})

				clone.LEnd.Beam.Transparency = numberSequence
				clone.REnd.Beam.Transparency = numberSequence
				clone.MidStart.Beam.Transparency = numberSequence2
			end, function()
				clone:Destroy()
			end)

			EmitterManager.toggle(DEF_BODY.DEF_HEAD.DEF_EXHAUST.AttackSmoke, false)

			object.sounds.MinigunLoop:Stop()
			EasySound.Play({
				id = 134787782657711,
				parent = object.Model.PrimaryPart,
				soundGroupName = "Enemies"
			})

			TimescaleUtilities.Wait(rest)

			object.Model.Minigun.Transparency = 1
		end
	},
	{
		name = "Death",
		onEnter = function(p)
			for _, animation in p.animations do
				animation:Stop()
			end

			p.animations.Death:Play()
		end
	}
}