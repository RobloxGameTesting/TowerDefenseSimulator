local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local CustomProjectile = require(ReplicatedStorage.Shared.Modules.CustomProjectile)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local NullGuardianSounds = require(script.Parent:WaitForChild("NullGuardianSounds"))
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local NullGuardian = ReplicatedStorage.Assets.Effects.Mob.NullGuardian

return {
	{
		name = "Walk",
		onEnter = function(object)
			object:animate("WalkAnimation")
		end
	},
	{
		name = "RageWalk",
		onEnter = function(object)
			object:animate("RageWalkAnimation")
		end
	},
	{
		name = "RageIntro",
		onEnter = function(object)
			object:animate("RageIntro")
			Shaker:Shake({ 1, 15, 0, 1.5 }, 0.5, 1, {
				position = object.Model:GetPivot().Position,
				radius = 100
			})

			object:Wait(2.7)
		end
	},
	{
		name = "Death",
		onEnter = function(object)
			if not object._isDead then
				if object._nullBubbleEffect then
					object._nullBubbleEffect:Destroy()
				end

				local nullAura = object.Model:FindFirstChild("NullAura")

				if nullAura then
					nullAura:Destroy()
				end

				object._isDead = true
				object:animate("Death")
			end
		end
	},
	{
		name = "SwitchPath",
		onEnter = function(instance, p: number, _: number, p2, _: number)
			local worldCFrame = instance.PrimaryPart.PortalPosition.WorldCFrame
			local cframe = worldCFrame * CFrame.new(0, 2, 0)
			instance:Face(p2.endPosition, TweenInfo.new(0.6), true)
			instance:animate("Teleport")
			local function transparencyTween(p3: number)
				for _, part in instance.Model:GetDescendants() do
					if not (part.Name ~= "Hitbox" and part.Name ~= "RootPart" and part:IsA("BasePart")) then
						continue
					end

					if p3 == 1 and not part:GetAttribute("OriginalTransparency") then
						part:SetAttribute("OriginalTransparency", part.Transparency)
					end

					local transparency

					if p3 == 0 and part:GetAttribute("OriginalTransparency") then
						transparency = part:GetAttribute("OriginalTransparency")
					else
						transparency = p3
					end

					TweenService:Create(part, TweenInfo.new(TimescaleUtilities.GetScaledTime(0.5)), {
						Transparency = transparency
					}):Play()
				end
			end

			local scalar = GameState.Paths[instance.PathTeam][p]:GetScalar(instance.PathDistance + 5, 1)
			instance.Rotation = CFrame.new() * CFrame.new(instance.Position, scalar).Rotation

			local clone = NullGuardian.LaneSwitchDoor:Clone()
			clone:PivotTo(worldCFrame)
			clone.Parent = workspace.CurrentCamera

			EasySound.Play({
				id = NullGuardianSounds.SwitchPathIntro,
				audioGroup = "Enemies",
				parent = instance.Model.PrimaryPart,
				volume = 1,
				destroyOnEnd = true
			})

			local tween = TweenService:Create(
				clone,
				TweenInfo.new(TimescaleUtilities.GetScaledTime(0.5), Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
				{ Transparency = 0.5 }
			)

			tween:Play()
			tween.Completed:Wait()
			EmitterManager.toggle(clone, true)
			local tween2 = TweenService:Create(
				clone,
				TweenInfo.new(TimescaleUtilities.GetScaledTime(1), Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
				{ CFrame = cframe, Transparency = 1 }
			)

			EmitterManager.toggle(instance.Model, false)
			transparencyTween(1)
			tween2:Play()
			tween2.Completed:Wait()
			local clone2 = NullGuardian.LaneSwitchParticle:Clone()
			clone2:PivotTo(instance.Model.PrimaryPart.CFrame)
			clone2:SetAttribute("OriginalTransparency", 1)
			clone2.Parent = instance.Model
			transparencyTween(0)
			EasySound.Play({
				id = NullGuardianSounds.SwitchPath,
				audioGroup = "Enemies",
				parent = instance.Model.PrimaryPart,
				volume = 1,
				destroyOnEnd = true
			})

			EmitterManager.toggle(instance.Model, true)
			EmitterManager.manualEmit(clone2)
			clone:Destroy()
			TimescaleUtilities.Wait(0.5)
			clone2:Destroy()
		end
	},
	{
		name = "LaneSwitch",
		onEnter = function(_) end
	},
	{
		name = "SummonClones",
		onEnter = function(object, p: number, p2: number)
			for _ = 1, p2 do
				EasySound.Play({
					id = NullGuardianSounds.SummonClones,
					audioGroup = "Enemies",
					parent = object.Model.PrimaryPart,
					volume = 1,
					destroyOnEnd = true
				})

				object:animate("SummonClones")
				object:Wait(p)
			end
		end
	},
	{
		name = "NullBubble",
		onEnter = function(object)
			object:animate("NullBubble")
			object:Wait(2)
		end
	},
	{
		name = "CosmicSpear",
		onEnter = function(object, list)
			local function stepProjectile(data)
				local v = math.min(data.elapsedTime / data.timeToDest, 1)
				return CFrame.lookAt(data.start:Lerp(data.goal, v), data.goal) * CFrame.Angles(1.5707963267948966, 0, 0)
			end

			local random = Random.new()
			local fireRate = object.Stats.Moveset.CosmicSpear.FireRate
			local timeToLand = object.Stats.Moveset.CosmicSpear.TimeToLand
			local scaledTime = TimescaleUtilities.GetScaledTime(1)
			local v = math.floor(fireRate * #list / scaledTime)
			local v2 = fireRate * #list - (scaledTime * v - 1)
			local lastTime = nil

			for _, position in list do
				if not object:IsAlive() then
					break
				end

				local clone = NullGuardian.CosmicSpear:Clone()
				local transparency = clone.Transparency
				clone.Transparency = 1
				TweenService:Create(clone, TweenInfo.new(TimescaleUtilities.GetScaledTime(0.3)), {
					Transparency = transparency
				}):Play()
				clone.Anchored = true
				clone.CFrame = object.Model:GetPivot() * CFrame.new(
					math.pow(-1, (random:NextInteger(0, 1))) * Random.new():NextNumber(150, 250),
					100,
					math.pow(-1, (random:NextInteger(0, 1))) * Random.new():NextNumber(150, 250)
				)

				clone.CFrame = CFrame.new(clone.Position, position) * CFrame.Angles(1.5707963267948966, 0, 0)
				clone.Transparency = 0
				clone.Parent = workspace.CurrentCamera
				EmitterManager.toggle(clone, true)

				if v > 0 and (not lastTime or scaledTime < TimescaleUtilities.GetScaledTime(tick() - lastTime)) then
					local v3 = object:animate("CosmicSpear")

					v3:AdjustSpeed(scaledTime > 0 and v3.Length / (v == 1 and v2 or scaledTime) or 0)
					object:Face(position, TweenInfo.new(fireRate), true)
					lastTime = tick()
					v -= 1
				end

				CustomProjectile:ThrowProjectile(clone.Position, position, timeToLand, clone, stepProjectile, function()
					EasySound.Play({
						id = NullGuardianSounds.CosmicSpear,
						audioGroup = "Enemies",
						position = position,
						volume = 1,
						destroyOnEnd = true
					})

					EmitterManager.Emit(
						"PurpleExplosion",
						CFrame.new(position),
						object.Stats.Moveset.CosmicSpear.ExplosionRadius / 6
					)

					Shaker:Shake({ 0.75, 10, 0, 0.5 }, 0.5, 1, { position = position, radius = 100 })

					EmitterManager.toggle(clone, false, "ParticleEmitter")
					clone.Transparency = 1
					Debris:AddItem(clone, 2)
				end)

				object:Wait(fireRate)
			end
		end
	}
}