local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local module = require("./ChampionTemplarSounds")
local CustomProjectile = require(ReplicatedStorage.Shared.Modules.CustomProjectile)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local NewTween = require(ReplicatedStorage.Shared.Modules.NewTween)

local ChampionTemplar = ReplicatedStorage.Assets.Effects.Mob.ChampionTemplar

local _ = { Minigun = "Minigun", Hammer = "Hammer" }

local tweenInfo = TweenInfo.new(3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 2)

return {
	{
		name = "Death",
		onEnter = function(object)
			object:stopAllAnimations()
			local v = object.Replicator:Get("CurrentWeapon") == "Minigun"

			local minigunDeath = v and object.animations.MinigunDeath or object.animations.HammerDeath
			local minigunDeath2 = v and object.sounds.MinigunDeath or object.sounds.HammerDeath

			minigunDeath:Play()
			minigunDeath2:Play()

			return { object }
		end
	},
	{
		name = "MinigunWalk",
		onEnter = function(object)
			object:stopAllAnimations()
			object.animations.MinigunWalk:Play()
			return { object }
		end
	},
	{
		name = "HammerWalk",
		onEnter = function(object)
			object:stopAllAnimations()
			object.animations.HammerWalk:Play()
			return { object }
		end
	},
	{
		name = "HammerToMinigun",
		onEnter = function(object)
			object:stopAllAnimations()

			local hammer_Handle = object.Model.PrimaryPart.Hammer_Handle
			local hammerToMinigun = object.animations.HammerToMinigun
			local v = hammerToMinigun:Play()
			hammerToMinigun:AdjustSpeed(1 / (object.Stats.ModeTransitionTime / v.Length))

			object:setWeaponTransparency("Minigun", 0)

			object.sounds.HammerToMinigun:Play()

			object:Delay(v.Length * 0.95, function()
				local clone = object.Model.HAMMER:Clone()
				clone.Transparency = 0
				local motor6D = clone:FindFirstChildOfClass("Motor6D")

				if motor6D then
					motor6D:Destroy()
				end

				clone.Anchored = true
				clone.Parent = workspace.CurrentCamera

				local objectSpace = hammer_Handle.WorldCFrame:ToObjectSpace(clone.CFrame)
				clone.CFrame = hammer_Handle.TransformedWorldCFrame * objectSpace

				local tween = TweenService:Create(clone, tweenInfo, { Transparency = 1 })

				tween:Play()
				tween.Completed:Once(function()
					clone:Destroy()
				end)
			end)

			v.Stopped:Wait()

			object:setWeaponTransparency("Hammer", 1)

			return { object }
		end
	},
	{
		name = "MinigunToHammer",
		onEnter = function(object)
			object:stopAllAnimations()

			local minigun_BODY = object.Model.PrimaryPart.ROOT.Minigun_BODY
			local minigunToHammer = object.animations.MinigunToHammer
			minigunToHammer:AdjustSpeed(1 / (object.Stats.ModeTransitionTime / minigunToHammer.Controller.Length))

			local v = minigunToHammer:Play()

			object:setWeaponTransparency("Hammer", 0)

			object.sounds.MinigunToHammer:Play()

			object:Delay(v.Length * 0.95, function()
				local clone = object.Model.MINIGUN:Clone()
				clone.Transparency = 0
				local motor6D = clone:FindFirstChildOfClass("Motor6D")

				if motor6D then
					motor6D:Destroy()
				end

				clone.Anchored = true
				clone.Parent = workspace.CurrentCamera

				local objectSpace = minigun_BODY.WorldCFrame:ToObjectSpace(clone.CFrame)
				clone.CFrame = minigun_BODY.TransformedWorldCFrame * objectSpace

				local tween = TweenService:Create(clone, tweenInfo, { Transparency = 1 })

				tween:Play()
				tween.Completed:Once(function()
					clone:Destroy()
				end)
			end)

			v.Stopped:Wait()

			object:setWeaponTransparency("Minigun", 1)

			return { object }
		end
	},
	{
		name = "FocusedFire",
		onEnter = function(object, vector3: Vector3)
			local focusedFire = object.Stats.Moveset.FocusedFire
			local hitboxSize = focusedFire.HitboxSize
			local primaryPart = object.Model.PrimaryPart

			object:stopAllAnimations()
			object:Face(vector3, TweenInfo.new(0.5))

			local fireIntro = object.animations.FireIntro
			local fireLoop = object.animations.FireLoop
			local fireOutro = object.animations.FireOutro

			local fireIntroTime = focusedFire.FireIntroTime
			local fireDuration = focusedFire.FireDuration
			local fireOutroTime = focusedFire.FireOutroTime

			local v = 1 / (fireIntroTime / fireIntro.Controller.Length)
			fireIntro:AdjustSpeed(v)
			fireIntro:Play()

			local minigunIntro = object.sounds.MinigunIntro
			minigunIntro:SetAttribute("PlaybackSpeed", v - 0.2)
			minigunIntro:Play()

			local v2 = primaryPart.Node.CFrame.Y + 0.1

			local clone = ReplicatedStorage.Assets.Effects.Mob.ChampionTemplar.MinigunGround:Clone()
			clone.Size = Vector3.new(hitboxSize.X, 0.1, hitboxSize.Z)
			clone.Front.CFrame = CFrame.new(0, 0, -hitboxSize.Z / 2)
			clone.End.CFrame = CFrame.new(0, 0, hitboxSize.Z / 2)
			local v3 = (vector3 - primaryPart.Position) * Vector3.new(1, 0, 1)
			clone.CFrame = CFrame.lookAlong(primaryPart.Position, v3) * CFrame.new(0, v2, -6)
			clone.Parent = workspace.CurrentCamera

			local function getNumSeq1(p: number)
				local v4 = math.lerp(1, 0, p)
				return NumberSequence.new({ NumberSequenceKeypoint.new(0, v4), NumberSequenceKeypoint.new(1, v4) })
			end

			local function getNumSeq2(p: number)
				local v4 = math.lerp(1, 0.5, p)
				return NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.0646, v4),
					NumberSequenceKeypoint.new(1, 1)
				})
			end

			local function getNumSeq3(p: number)
				local v4 = math.lerp(1, 0.5, p)
				return NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.2, v4),
					NumberSequenceKeypoint.new(0.8, v4),
					NumberSequenceKeypoint.new(1, 1)
				})
			end

			NewTween(clone, TweenInfo.new(fireIntroTime), function(p)
				clone.IndicatorBeam.Transparency = getNumSeq1(p)
				clone.Beam1.Transparency = getNumSeq2(p)
				clone.Beam2.Transparency = getNumSeq3(p)
			end)

			object:Delay(fireIntroTime)

			fireLoop:Play()
			EmitterManager.toggle(object.vfx.minigunShoot, true)

			local minigunLoop = object.sounds.MinigunLoop
			minigunLoop:Play()

			object:Delay(fireDuration)

			fireLoop:Stop()
			EmitterManager.toggle(object.vfx.minigunShoot, false)
			EmitterManager.toggle(clone, false, "ParticleEmitter")
			minigunLoop:Stop()

			local v4 = 1 / (fireOutroTime / fireOutro.Controller.Length)
			fireOutro:AdjustSpeed(v4)
			fireOutro:Play()

			local minigunOutro = object.sounds.MinigunOutro
			minigunOutro:SetAttribute("PlaybackSpeed", v4)
			minigunOutro:Play()

			NewTween(clone, TweenInfo.new(fireOutroTime), function(p)
				local v5 = 1 - p
				clone.IndicatorBeam.Transparency = getNumSeq1(v5)
				clone.Beam1.Transparency = getNumSeq2(v5)
				clone.Beam2.Transparency = getNumSeq3(v5)
			end, function()
				clone:Destroy()
			end)

			return { object }
		end
	},
	{
		name = "HammerThrow",
		onEnter = function(object, position: Vector3, p: number, p2)
			object:stopAllAnimations()

			local totalDuration = object.Stats.Moveset.HammerThrow.TotalDuration
			local hammerThrow = object.animations.HammerThrow
			hammerThrow:AdjustSpeed(1 / (totalDuration / hammerThrow.Controller.Length))

			local v = hammerThrow:Play()

			object.sounds.Throw:Play()
			object:Face(position, TweenInfo.new(0.5))

			local connection = v:GetMarkerReachedSignal("Throw"):Connect(function()
				object:setWeaponTransparency("Hammer", 1)

				local transformedWorldCFrame = object.Model.PrimaryPart.Hammer_Handle.TransformedWorldCFrame
				local position2 = transformedWorldCFrame.Position
				local clone = object.Model.HAMMER:Clone()
				local motor6D = clone:FindFirstChildOfClass("Motor6D")

				if motor6D then
					motor6D:Destroy()
				end

				clone.Transparency = 0
				clone.Anchored = true
				clone.Parent = workspace.CurrentCamera

				local v2 = CFrame.lookAlong(position, (position - position2) * Vector3.new(1, 0, 1)) * CFrame.new(-1, 2, 1) * CFrame.fromEulerAnglesXYZ(
					3.6651914291880923,
					0,
					-0.4363323129985824
				)

				CustomProjectile:ThrowProjectile(position2, position, p, clone, function(p3)
					return transformedWorldCFrame:Lerp(v2, p3.alpha) * CFrame.Angles(-6.283185307179586 * p3.alpha, 0, 0)
				end, function()
					local tween = TweenService:Create(clone, tweenInfo, { Transparency = 1 })

					tween:Play()
					tween.Completed:Once(function()
						clone:Destroy()
					end)

					Shaker:Shake({ 1, 7, 0, 1.5 }, 0.5, 1, { position = position, radius = 100 })

					local clone2 = ReplicatedStorage.Assets.Effects.Mob.ChampionTemplar.HammerExplosion:Clone()
					clone2:PivotTo(CFrame.new(position))
					clone2:ScaleTo(p2)
					clone2.Parent = workspace.CurrentCamera
					EmitterManager.manualEmit(clone2.PrimaryPart)
					Debris:AddItem(clone2, 3)

					EasySound.Play({
						id = module.ThrowImpact,
						parent = clone2.PrimaryPart,
						volume = 2,
						soundGroupName = "Enemies"
					})
				end)
			end)

			local connection2 = v:GetMarkerReachedSignal("Catch"):Connect(function()
				object:setWeaponTransparency("Hammer", 0)
			end)

			object:Delay(totalDuration)

			connection:Disconnect()
			connection2:Disconnect()

			return { object }
		end
	},
	{
		name = "FieryBoon",
		onEnter = function(object, p: number)
			local fieryBoon = object.Stats.Moveset.FieryBoon
			object:stopAllAnimations()

			local hammerSlam = object.animations.HammerSlam
			hammerSlam:AdjustSpeed(1 / (fieryBoon.TotalDuration / hammerSlam.Controller.Length))
			local v = hammerSlam:Play()
			local connection = v:GetMarkerReachedSignal("ShowTrail"):Connect(function()
				object:hammerEffects(true)
			end)
			local connection2 = v:GetMarkerReachedSignal("HideTrail"):Connect(function()
				object:hammerEffects(false)
			end)

			object.sounds.HammerSlam:Play()

			local clone = ChampionTemplar.IndicatorArea:Clone()
			clone.Size = Vector3.new(p * 2, 0.1, p * 2)
			clone.CFrame = object.Model.PrimaryPart.CFrame * CFrame.new(0, -object.Height, 0)
			clone.Parent = workspace.CurrentCamera
			EmitterManager.toggle(clone, true)

			object:Wait(fieryBoon.ImpactTime)

			local clone2 = ChampionTemplar.HammerSmash:Clone()
			clone2:ScaleTo(p)
			clone2:PivotTo(object.Model.PrimaryPart.CFrame * CFrame.new(0, -object.Height, 0))
			clone2.PrimaryPart.Smash.CFrame = CFrame.new(0, 0, -6)
			clone2.Parent = workspace.CurrentCamera
			EmitterManager.manualEmit(clone2.PrimaryPart)
			Debris:AddItem(clone2, 2)
			Debris:AddItem(clone, 2)

			v.Stopped:Wait()

			EmitterManager.toggle(clone, false)
			connection:Disconnect()
			connection2:Disconnect()

			return { object }
		end
	}
}