local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
game:GetService("TweenService")

local TowerReplicator = {}
TowerReplicator.__index = TowerReplicator

local effects = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects")
local particles = effects:WaitForChild("Particles")
local buffs = effects:WaitForChild("Buffs")

local AbilitiesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AbilitiesStore)
local AbilityAmmoStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AbilityAmmoStore)

local AbilityIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AbilityIndicatorStore)
local DebugController = require(ReplicatedStorage.Client.Controllers.Shared.DebugController)

local PathPlacementCursorController = require(ReplicatedStorage.Client.Controllers.Game.PathPlacementCursorController)
local TimeField = require(ReplicatedStorage.Shared.Modules.TimeField)
local TimeFieldParticles = require(ReplicatedStorage.Client.Modules.TimeFieldParticles)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TowerRangeRules = require(ReplicatedStorage.Shared.Modules.TowerRangeRules)
local TowerSignals = require(ReplicatedStorage.Shared.Modules.TowerSignals)
local TowerStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.TowerStore)
local TowerUpgradeUtils = require(ReplicatedStorage.Shared.Modules.TowerUpgradeUtils)
local Upgrades = require(ReplicatedStorage.Shared.Modules.Upgrades)
local UpgradesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.UpgradesStore)

local StatusEffectRenderer = require(ReplicatedStorage.Client.Modules.StatusEffects.StatusEffectRenderer)
local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)

local NPCReplicator = require(ReplicatedStorage.Client.Modules.Replicators.NPCReplicator)

local AbilityStateConfig = require(ReplicatedStorage.Shared.Modules.AbilityStateConfig)
local Content = require(ReplicatedStorage.Shared.Modules.Content)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameRules = require(ReplicatedStorage.Shared.Modules.GameRules)
local HumanoidUtil = require(ReplicatedStorage.Shared.Modules.HumanoidUtil)
require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)
local NPCUtils = require(ReplicatedStorage.Shared.Modules.NPCUtils)
local ParticleLODController = require(ReplicatedStorage.Client.Modules.ParticleLODController)
local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
local SkillsUtil = require(ReplicatedStorage.Shared.Modules.SkillsUtil)
local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)
local TaggedInstances = require(ReplicatedStorage.Shared.Modules.TaggedInstances)
local TransientVFX = require(ReplicatedStorage.Client.Modules.TransientVFX)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local channel = Network.Channel("Troops")
local USE_OWNER_ABILITY_STATE = AbilityStateConfig.USE_OWNER_ABILITY_STATE
local UserId = Players.LocalPlayer.UserId
local random = Random.new()

local function getAvailableAbilities(abilities, upgrade: number, path: number?)
	local availableAbilities = {}

	for _, v in abilities or {} do
		if (v.Level or 0) <= upgrade and TowerUpgradeUtils.matchesPath(v, path) then
			table.insert(availableAbilities, v)
		end
	end

	return availableAbilities
end

local v = {
	FrozenDeath = function(p)
		local clone = p.Model:Clone()

		for _, part in clone:GetDescendants() do
			if part:IsA("MeshPart") then
				part.TextureID = ""
			end

			if not part:IsA("BasePart") then
				continue
			end

			part.Anchored = true
			part.Material = Enum.Material.Foil
			part.Color = Color3.fromRGB(213, 255, 255)
			part.LocalTransparencyModifier = 0
		end

		clone.Parent = workspace.Trash

		debug.profilebegin("VFX_FrozenDeathTTL")
		TransientVFX.track(clone, { ttl = 5, profileName = "FrozenDeath" })
		debug.profileend()
	end
}

local v2 = {
	[Enum2.BuffType.Cooldown] = {
		Enter = function(state)
			if state.CooldownBuffEffect then
				return
			end

			state.CooldownBuffEffect = buffs.Cooldown:Clone()
			state.CooldownBuffEffect:PivotTo(CFrame.new(state.BottomPosition) * CFrame.Angles(0, 0, 3.141592653589793))

			state.CooldownBuffEffect.Parent = workspace.Trash
			TransientVFX.track(state.CooldownBuffEffect, { profileName = "CooldownBuff" })
		end,
		Exit = function(p)
			if not p.CooldownBuffEffect then
				return
			end

			p.CooldownBuffEffect:Destroy()
			p.CooldownBuffEffect = nil
		end
	},
	[Enum2.BuffType.Damage] = {
		Enter = function(state)
			if state.DamageBuffEffect then
				return
			end

			local clone = buffs.Damage:Clone()

			clone:PivotTo(CFrame.new(state.BottomPosition) * CFrame.Angles(0, 0, 3.141592653589793))
			clone.Parent = workspace.Trash
			TransientVFX.track(clone, { profileName = "DamageBuff" })

			state.DamageBuffEffect = clone
			state.Maid:Mark(clone)
		end,
		Exit = function(p)
			if not p.DamageBuffEffect then
				return
			end

			p.DamageBuffEffect:Destroy()
			p.DamageBuffEffect = nil
		end
	},
	[Enum2.BuffType.Range] = {
		Enter = function(state)
			if state.RangeBuffEffect or state.RangeBoostImmune then
				return
			end

			local clone = buffs.Range:Clone()
			clone:PivotTo(CFrame.new(state.BottomPosition) * CFrame.Angles(0, 0, 3.141592653589793))
			clone.Parent = workspace.Trash
			TransientVFX.track(clone, { profileName = "RangeBuff" })

			state.RangeBuffEffect = clone
			state.Maid:Mark(clone)
		end,
		Exit = function(p)
			if not p.RangeBuffEffect then
				return
			end

			p.RangeBuffEffect:Destroy()
			p.RangeBuffEffect = nil
		end
	},
	[Enum2.BuffType.FortifyReduction] = {
		Enter = function(state)
			if state.FortifyBuffEffect then
				return
			end

			local instance = buffs.Fortify

			if instance:IsA("Folder") then
				local folder = instance:FindFirstChild(state.Name)

				local model = folder and folder:IsA("Folder") and folder:FindFirstChild(state.Model.Name)

				if model and model:IsA("Model") then
					instance = model
				else
					instance = instance:FindFirstChild("Default")
				end

				if not (instance and instance:IsA("Model")) then
					return
				end
			end

			local clone = instance:Clone()
			local shield = clone:FindFirstChild("Shield")
			local deco = clone:FindFirstChild("Deco")
			local cframe = state.Model.PrimaryPart.CFrame

			if shield then
				shield.Anchored = true
				shield.CFrame = cframe
				shield.Parent = workspace.Trash
				TransientVFX.track(shield, { profileName = "FortifyShield" })
			end

			if deco then
				deco.Anchored = true
				deco.CFrame = cframe
				deco.Parent = workspace.Trash
				TransientVFX.track(deco, { profileName = "FortifyDeco" })
			end

			clone:Destroy()

			state.FortifyBuffEffect = { Shield = shield, Deco = deco }

			if shield then
				state.Maid:Mark(shield)
			end

			if deco then
				state.Maid:Mark(deco)
			end

			if shield then
				local emit = shield:FindFirstChild("Emit")
				local v2 = 0

				if emit then
					EmitterManager.manualEmit(emit)
				end

				state._fortifySpinConn = RunService.Heartbeat:Connect(function(dt)
					if not state.Model.PrimaryPart then
						return
					end

					cframe = state.Model.PrimaryPart.CFrame
					v2 = (v2 + dt * 3.141592653589793 / 2) % 6.283185307179586
					shield.CFrame = cframe

					if deco then
						deco.CFrame = cframe * CFrame.Angles(0, v2, 0)
					end
				end)
				state.Maid:Mark(state._fortifySpinConn)
			end
		end,
		Exit = function(state)
			if not state.FortifyBuffEffect then
				return
			end

			if state._fortifySpinConn then
				state._fortifySpinConn:Disconnect()
				state._fortifySpinConn = nil
			end

			if state.FortifyBuffEffect.Shield then
				state.FortifyBuffEffect.Shield:Destroy()
			end

			if state.FortifyBuffEffect.Deco then
				state.FortifyBuffEffect.Deco:Destroy()
			end

			state.FortifyBuffEffect = nil
		end
	}
}

local v3 = {
	[Enum2.StunType.Boomer] = {
		Enter = function(state)
			local clone = ReplicatedStorage.Assets.Effects.Particles.BoomerSmoke:Clone()

			clone:ScaleTo(state.Model.Head.Size.Y * 2)
			clone:PivotTo(state.Model.Head.CFrame)

			local weldConstraint = Instance.new("WeldConstraint")
			weldConstraint.Part0 = state.Model.Head
			weldConstraint.Part1 = clone.Effect
			weldConstraint.Parent = clone.Effect

			clone.Parent = workspace.Trash
			TransientVFX.track(clone, { profileName = "BoomerStun" })
			state.Maid:Mark(clone)
			state._boomerDebuffEffect = clone
		end,
		Exit = function(p)
			local boomerDebuffEffect = p._boomerDebuffEffect

			if boomerDebuffEffect then
				boomerDebuffEffect:Destroy()
			end
		end
	},
	[Enum2.StunType.Normal] = {
		Enter = function() end,
		Exit = function() end
	},
	[Enum2.StunType.Legacy] = {
		Enter = function(state)
			if state.LegacyStunParticles then
				return
			end

			state.LegacyStunParticles = particles.Stun:Clone()
			state.LegacyStunParticles.Enabled = true
			state.LegacyStunParticles.Parent = state.Model.Head
		end,
		Exit = function(p)
			if not p.LegacyStunParticles then
				return
			end

			p.LegacyStunParticles:Destroy()
			p.LegacyStunParticles = nil
		end
	},
	[Enum2.StunType.Golden] = {
		Enter = function(state)
			if state.GoldenStunParticles then
				return
			end

			local clone = ReplicatedStorage.Assets.Effects.Mob.GoldSpike.Ice2:Clone()

			clone.Transparency = 0.5
			clone.Position = state.Model:GetPivot().Position + Vector3.new(0, clone.Size.Y / 2, 0)
			clone.Parent = workspace.Trash
			TransientVFX.track(clone, { profileName = "GoldenStun" })

			state.GoldenStunParticles = clone
			state.Maid:Mark(clone)
		end,
		Exit = function(p)
			if not p.GoldenStunParticles then
				return
			end

			local goldenStunParticles = p.GoldenStunParticles
			p.GoldenStunParticles = nil

			TweenService:Create(
				goldenStunParticles,
				TweenInfo.new(0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false, 0),
				{ Transparency = 1 }
			):Play()

			TimescaleUtilities.Delay(1, function()
				goldenStunParticles:Destroy()
			end)
		end
	},
	[Enum2.StunType.Ducky] = {
		Enter = function(state)
			if state.DuckyParticles then
				return
			end

			state.DuckyParticles = particles.Duck:Clone()
			state.DuckyParticles.Enabled = true
			state.DuckyParticles.Parent = state.Model.Head
		end,
		Exit = function(p)
			if not p.DuckyParticles then
				return
			end

			p.DuckyParticles:Destroy()
			p.DuckyParticles = nil
		end
	},
	[Enum2.StunType.Poison] = {
		Enter = function(state)
			if state.PoisonParticles then
				return
			end

			state.PoisonParticles = particles.Poison:Clone()
			state.PoisonParticles.Enabled = true
			state.PoisonParticles.Parent = state.Model.Head
		end,
		Exit = function(p)
			if not p.PoisonParticles then
				return
			end

			p.PoisonParticles:Destroy()
			p.PoisonParticles = nil
		end
	},
	[Enum2.StunType.Fire] = {
		Enter = function(state)
			if state.FireParticles then
				return
			end

			local torso = state.Model:FindFirstChild("Torso") or state.Model.PrimaryPart

			if not torso then
				return
			end

			state.FireParticles = {}

			local flames = effects:WaitForChild("Particles"):WaitForChild("Flames")

			for _, child in pairs(flames:GetChildren()) do
				local clone = child:Clone()
				clone.Parent = torso
				clone.Enabled = true
				table.insert(state.FireParticles, clone)
			end
		end,
		Exit = function(p)
			if not p.FireParticles then
				return
			end

			for _, fireParticle in pairs(p.FireParticles) do
				fireParticle:Destroy()
			end

			p.FireParticles = nil
		end
	},
	[Enum2.StunType.Frozen] = {
		Enter = function(state)
			if state.FrozenParts then
				return
			end

			state.FrozenParts = {}
			state.AnchoredParts = {}
			state.DestroyConnection = state.OnDestroy:Connect(function()
				for _, frozenPart in pairs(state.FrozenParts) do
					frozenPart:Destroy()
				end
			end)

			local function fn(part)
				if not part:IsA("BasePart") then
					return nil
				end

				local clone = part:Clone()
				clone.Anchored = true
				clone.CFrame = part.CFrame
				clone.Size = Vector3.new(part.Size.X * 1.1, part.Size.Y * 1.1, part.Size.Z * 1.1)

				clone.BrickColor = BrickColor.new("Pastel light blue")
				clone.Material = Enum.Material.Glass
				clone.Transparency = 0.25

				if clone:IsA("MeshPart") then
					clone.TextureID = ""
				end

				local specialMesh = clone:FindFirstChildWhichIsA("SpecialMesh")

				if specialMesh then
					specialMesh.Scale = Vector3.new(
						specialMesh.Scale.X * 1.1,
						specialMesh.Scale.Y * 1.1,
						specialMesh.Scale.Z * 1.1
					)

					specialMesh.TextureId = ""
				end

				for _, decal in pairs(clone:GetDescendants()) do
					if decal:IsA("Decal") then
						decal:Destroy()
					end
				end

				clone.Parent = workspace.Trash
				TransientVFX.track(clone, { profileName = "FrozenStatusPart" })

				return clone
			end

			for _, part in pairs(state.Model:GetDescendants()) do
				if not (part:IsA("BasePart") and part.Anchored == false and part.Transparency == 0) then
					continue
				end

				part.Anchored = true
				local v3 = fn(part)
				table.insert(state.FrozenParts, v3)
				table.insert(state.AnchoredParts, part)
			end
		end,
		Exit = function(state)
			if not state.FrozenParts then
				return
			end

			state.DestroyConnection:Disconnect()

			for _, frozenPart in pairs(state.FrozenParts) do
				frozenPart:Destroy()
			end

			for _, anchoredPart in pairs(state.AnchoredParts) do
				anchoredPart.Anchored = false
			end

			state.FrozenParts = nil
			state.AnchoredParts = nil
		end
	},
	[Enum2.StunType.Spooky] = {
		Enter = function(state)
			if not state.Spooked and state.Model:FindFirstChild("AnimationController") then
				state.Spooked = Animation.new({
					Id = 15046387335,
					Target = state.Model.AnimationController,
					Looped = true
				}):Play()
			end

			if not state.SpookedSound and state.Model.PrimaryPart then
				state.SpookedSound = Create("Sound", {
					SoundId = "rbxassetid://4678640322",
					Looped = true
				})

				state.SpookedSound.Parent = state.Model.PrimaryPart
				state.SpookedSound:Play()
			end
		end,
		Exit = function(state)
			if state.Spooked then
				state.Spooked:Stop()
				state.Spooked = nil
			end

			if state.SpookedSound then
				state.SpookedSound:Destroy()
				state.SpookedSound = nil
			end
		end
	}
}

local v4 = {
	[Enum2.StatusEffect.Frozen] = {
		Enter = function(state)
			local primaryPart = state.Model.PrimaryPart
			local children = ReplicatedStorage.Assets.Effects.Misc.IceModels:GetChildren()

			state.freezeWelds = {}
			state.freezeParts = {}

			for _, motor6D in pairs(state.Model:GetDescendants()) do
				if not (motor6D:IsA("Motor6D") and motor6D.Part1 ~= primaryPart) then
					continue
				end

				local part1 = motor6D.Part1
				local weldConstraint = Instance.new("WeldConstraint")
				weldConstraint.Part0 = primaryPart
				weldConstraint.Part1 = part1
				weldConstraint.Name = part1.Name .. "_ICE_WELD"
				weldConstraint.Enabled = true

				local clone = children[math.random(1, #children)]:Clone()

				weldConstraint.Parent = clone

				local size = part1.Size + Vector3.new(0.25, 0.25, 0.25)
				clone.Parent = workspace.Trash
				TransientVFX.track(clone, { profileName = "FreezeStatusIce" })
				clone.Size = Vector3.new(0, 0, 0)
				clone.CFrame = part1.CFrame
				clone.Weld.Part1 = part1

				TweenService:Create(
					clone,
					TweenInfo.new(
						Random.new():NextNumber(0.1, 0.25),
						Enum.EasingStyle.Cubic,
						Enum.EasingDirection.Out,
						0,
						false,
						0
					),
					{ Size = size }
				):Play()

				state.Maid:Mark(clone)
				table.insert(state.freezeWelds, weldConstraint)
				table.insert(state.freezeParts, clone)
			end

			EmitterManager.Emit("Freeze", primaryPart.CFrame, nil, nil, nil, nil, {
				priority = "GameplayCritical"
			})
		end,
		Exit = function(p)
			if p.freezeParts then
				for _, instance in pairs(p.freezeParts) do
					local number = Random.new():NextNumber(0.1, 0.25)
					TweenService:Create(
						instance,
						TweenInfo.new(number, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
						{ Transparency = 1 }
					):Play()

					game.Debris:AddItem(instance, number)
				end
			end

			if p.freezeWelds then
				for _, freezeWeld in pairs(p.freezeWelds) do
					freezeWeld:Destroy()
				end
			end
		end
	},
	[Enum2.StatusEffect.Cursed] = {
		Enter = function(state)
			local curseTower = not state.Model:FindFirstChild("CurseTower")
				and ReplicatedStorage.Assets.Effects.Buffs:FindFirstChild("CurseTower")

			if curseTower then
				local y = math.abs(state.Model.PrimaryPart.HeightOffset.Position.Y)
				local v4 = (not (y > 1.15) and 5.5 or y * 2) * 2
				local clone = curseTower:Clone()
				clone:ScaleTo(v4)
				clone:PivotTo(state.Model:GetPivot() * CFrame.new(0, y, 0))
				clone.Parent = state.Model
				state._cursedEffect = clone
				state.Maid:Mark(clone)
			end
		end,
		Exit = function(p)
			local cursedEffect = p._cursedEffect

			if cursedEffect then
				cursedEffect:Destroy()
			end
		end
	},
	[Enum2.StatusEffect.Jailed] = {
		Enter = function(state)
			if state.Model:GetAttribute("SuppressJailedVFX") then
				if state._jailedEffect then
					state._jailedEffect:Destroy()
					state._jailedEffect = nil
				end
			else
				local jailed = not state.Model:FindFirstChild("Jail")
					and not state.Model:FindFirstChild("CurseTower")
					and ReplicatedStorage.Assets.Effects.Buffs:FindFirstChild("Jailed")

				if jailed then
					local y = math.abs(state.Model.PrimaryPart.HeightOffset.Position.Y)
					local v4 = not (y > 1.15) and 5.5 or y * 2
					local v5 = v4 * 2
					local clone = jailed:Clone()
					clone:ScaleTo(v5)
					clone:PivotTo(state.Model:GetPivot() * CFrame.new(0, y, 0))
					clone.Parent = workspace.Trash
					TransientVFX.track(clone, { profileName = "JailedStatus" })
					state._jailedEffect = clone
					state.Maid:Mark(clone)

					local v6 = { progress = 0 }
					spr.target(v6, 0.55, 1, { progress = 1 })

					local v7 = Scheduler.addDynamic("JailedModifier", RunService.RenderStepped, function()
						local v7 = v5 - v4
						local numberSequence = NumberSequence.new(1 - v6.progress)
						clone:ScaleTo(v5 - v7 * v6.progress)
						clone.Part.Chain1.Beam1.Transparency = numberSequence
						clone.Part.Chain1.Beam2.Transparency = numberSequence
						clone.Part.Chain2.Beam1.Transparency = numberSequence
						clone.Part.Chain2.Beam2.Transparency = numberSequence
					end)

					spr.completed(v6, function()
						v7()
					end)
				end
			end
		end,
		Exit = function(p)
			local jailedEffect = p._jailedEffect

			if jailedEffect then
				jailedEffect:Destroy()
				p._jailedEffect = nil
			end
		end
	}
}

local v5 = {}
local towers = {}
local v6 = {}

local v7 = {}
local v8 = {}
local v9 = {}
local heartbeatConnection = nil

local function scheduleAbilityStateFlush() -- 1 equivalent call inferred from this helper
	if heartbeatConnection then
		return
	end

	heartbeatConnection = RunService.Heartbeat:Connect(function()
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil

		debug.profilebegin("AbilityState_ClientFlush")

		local v10 = {}

		for _, v11 in v8 do
			table.insert(v10, v11)
		end

		v8 = {}

		local v11 = {}

		for _, v12 in v9 do
			table.insert(v11, v12)
		end

		v9 = {}

		if #v10 > 0 then
			AbilitiesStore.updateAbilities(v10)
		end

		if #v11 > 0 then
			AbilityAmmoStore.bulkUpdate(v11)
		end

		debug.profileend()
	end)
end

local function queueAbilityStateUpdate(data)
	local v10 = v6[data.uid]

	if v10 then
		if v10.Replicator:Get("OwnerId") ~= UserId then
			return
		end

		if data.cooldownEnd ~= nil or data.cooldownDuration ~= nil then
			local name = data.name:gsub("[^%w]", "")
			v8[tostring(data.uid) .. "\0" .. name] = {
				model = v10.Model,
				name = name,
				deltaTime = data.cooldownEnd or 0,
				maxDeltaTime = data.cooldownDuration or 0
			}
		end

		if
			data.ammo ~= nil
			or data.maxAmmo ~= nil
			or data.interval ~= nil
			or data.startTick ~= nil
			or data.syncPoint ~= nil
		then
			local id = data.name .. tostring(data.uid)
			local v11 = v9[id]
			local v12

			if v11 then
				v12 = v11.payload
			else
				v12 = AbilityAmmoStore.getState()[id] or {}
			end

			local v13 = v9
			local ammo

			if data.ammo == nil then
				ammo = v12.ammo
			else
				ammo = data.ammo
			end

			local maxAmmo

			if data.maxAmmo == nil then
				maxAmmo = v12.maxAmmo
			else
				maxAmmo = data.maxAmmo
			end

			local interval

			if data.interval == nil then
				interval = v12.interval
			else
				interval = data.interval
			end

			local startTick

			if data.startTick == nil then
				startTick = v12.startTick
			else
				startTick = data.startTick
			end

			local syncPoint

			if data.syncPoint == nil then
				syncPoint = v12.syncPoint
			else
				syncPoint = data.syncPoint
			end

			v13[id] = {
				id = id,
				payload = {
					ammo = ammo,
					maxAmmo = maxAmmo,
					interval = interval,
					startTick = startTick,
					syncPoint = syncPoint
				}
			}
		end

		scheduleAbilityStateFlush() -- inferred equivalent call
	else
		local data2 = v7[data.uid]

		if not data2 then
			data2 = {}
			v7[data.uid] = data2
		end

		table.insert(data2, data)
	end
end

local function flushBufferedAbilityState(uid) -- 1 equivalent call inferred from this helper
	local v10 = v7[uid]

	if not v10 then
		return
	end

	v7[uid] = nil

	for _, v11 in v10 do
		queueAbilityStateUpdate(v11)
	end
end

local function scanReplace(models)
	local UnitReplicator = require(ReplicatedStorage.Client.Modules.Replicators.UnitReplicator)
	local v10 = true

	for k, folder in pairs(models) do
		if typeof(folder) == "table" and not scanReplace(folder) then
			v10 = false
		end

		if not (typeof(folder) == "Instance" and folder:IsA("Folder")) then
			continue
		end

		local v11 = NPCReplicator.GetNPCFromFolder(folder) or UnitReplicator.GetNPCFromFolder(folder)

		if v11 then
			models[k] = v11.Model
		elseif CollectionService:HasTag(folder, "Enemies") or CollectionService:HasTag(folder, "Units") then
			v10 = false
		end
	end

	return v10
end

local channel2 = Network.Channel("Replicate")

channel2:On("TowerInstance", function(items)
	for _, list in items do
		task.spawn(function()
			local item = list[2]
			local item2 = list[1]
			local v10 = { table.unpack(list, 3) }

			local v11 = towers[item]

			if not scanReplace(v10) then
				return
			end

			if v11 and v11.Executables then
				v11.Executables[item2](unpack(v10))
			end
		end)
	end
end)

channel2:On("SetTowerStats", function(childName, p, p2, p3, p4, p5)
	local child = Content("Tower"):FindFirstChild(childName)
	assert(child, `Tower with name {childName} does not exist`)

	local Stats = require(child.Stats)
	assert(Stats, `Tower with name {childName} does not have stats`)

	local v10 = Stats.Stats[p and "Golden" or "Default"] or Stats.Stats.Default

	if p5 then
		if p2 == "Defaults" then
			v10.Defaults[p5][p3] = p4
		else
			v10.Upgrades[p2][p5].Stats[p3] = p4
		end
	elseif p2 == "Defaults" then
		v10.Defaults[p3] = p4
	else
		v10.Upgrades[p2].Stats[p3] = p4
	end

	TowerSignals.StatsChanged:Fire(childName)
end)

channel2:On("SetTowerDetection", function(childName, p, p2, p3, p4, p5)
	local child = Content("Tower"):FindFirstChild(childName)
	assert(child, `Tower with name {childName} does not exist`)

	local Stats = require(child.Stats)
	assert(Stats, `Tower with name {childName} does not have stats`)

	local v10 = Stats.Stats[p and "Golden" or "Default"] or Stats.Stats.Default

	if p5 then
		if p2 == "Defaults" then
			local detections = v10.Defaults[p5].Detections or {}
			detections[p3] = p4

			v10.Defaults[p5].Detections = detections
		else
			local detections = v10.Upgrades[p2][p5].Stats.Detections or {}
			detections[p3] = p4

			v10.Upgrades[p2][p5].Stats.Detections = detections
		end
	elseif p2 == "Defaults" then
		local detections = v10.Defaults.Detections or {}
		detections[p3] = p4

		v10.Defaults.Detections = detections
	else
		local detections = v10.Upgrades[p2].Stats.Detections or {}
		detections[p3] = p4

		v10.Upgrades[p2].Stats.Detections = detections
	end

	TowerSignals.StatsChanged:Fire(childName)
end)

local Gizmo = DebugController.Gizmo
DebugController.createGizmo("Tower Targets", function()
	Gizmo.PushProperty(Gizmo.Styles.Color, Color3.fromRGB(255, 250, 93))

	for _, v10 in towers do
		local target = v10:FindTarget()

		if target then
			Gizmo.Ray:Draw(v10.Model.PrimaryPart.Position, target:GetPivot().Position)
		end
	end
end)

DebugController.createGizmo("Tower Hitboxes", function()
	Gizmo.PushProperty(Gizmo.Styles.Color, Color3.fromRGB(149, 255, 141))

	for k in towers do
		local boundingBox, v10 = k:GetBoundingBox()
		Gizmo.Box:Draw(boundingBox, v10, false)
	end
end)

function TowerReplicator.getTowerByModel(p)
	return towers[p]
end

function TowerReplicator.getTowerByUID(p)
	return v6[p]
end

function TowerReplicator.getTowers()
	return towers
end

TimeField.setImmunityCheck(function(p): boolean
	local tower = towers[p]
	return tower ~= nil and tower.Replicator:Get("TimeFieldImmune") == true
end)

function TowerReplicator.waitForTowerByModel(p)
	while not towers[p] do
		task.wait()
	end

	return towers[p]
end

if USE_OWNER_ABILITY_STATE then
	channel:On("AbilityState", function(items)
		debug.profilebegin("AbilityState_ClientReceive")

		for _, item in items do
			queueAbilityStateUpdate(item)
		end

		debug.profileend()
	end)

	task.defer(function()
		channel:FireServer("AbilityStateReady")
	end)
end

function TowerReplicator.new(p, replicator)
	local name = replicator:WaitForState("Name")
	local asset = Asset("Troops", name)

	if not asset then
		return
	end

	local object = setmetatable({ Model = p.Parent }, (setmetatable(asset.Animator, TowerReplicator)))

	object.Name = name
	object.Path = replicator:Get("Path") or 0
	object.FBXModel = HumanoidUtil.findFirstRigBone(object.Model)

	local animationHost, animationAnimator = HumanoidUtil.createAnimationHost(object.Model, object.FBXModel ~= nil)
	object.AnimationController = animationHost
	object.AnimationAnimator = animationAnimator

	object.BoneVFX = object.Model:FindFirstChild("BoneVFX")
	object.UID = replicator:Get("UID")

	object.Maid = Maid.new()
	object.Maid:Mark(TimeFieldParticles.track(object.Model))
	object.Reposition = Maid.new()

	local function clearSuppressedJailedVFX() -- 2 equivalent calls inferred from this helper
		if object.Model:GetAttribute("SuppressJailedVFX") and object._jailedEffect then
			object._jailedEffect:Destroy()
			object._jailedEffect = nil
		end
	end

	object.Maid:Mark(object.Model:GetAttributeChangedSignal("SuppressJailedVFX"):Connect(function()
		clearSuppressedJailedVFX() -- inferred equivalent call
	end))
	clearSuppressedJailedVFX() -- inferred equivalent call
	object.Replicator = replicator

	object.OnDestroy = Signal.new()
	object.OnUpgrade = Signal.new()
	object.OnAbilitiesUpdated = Signal.new()

	object.Queues = TagReplicator.getReplicatorEntityFromFolder(object.Model:WaitForChild("Queues"))

	object.Maid:Mark(object.OnUpgrade)
	object.Maid:Mark(object.Queues)

	object.PrimaryPart = object.Model.PrimaryPart

	object.AllOptions = asset.UpgradeOptions or {}
	object.Options = {}
	object.Tagged = TaggedInstances.getTaggedInstances(object.Model)

	for _, allOption in object.AllOptions do
		object.Options[allOption.Name] = allOption.Default
	end

	towers[object.Model] = object
	v6[object.UID] = object
	flushBufferedAbilityState(object.UID) -- inferred equivalent call
	ParticleLODController.registerModel(object.Model, function()
		return object.Model.PrimaryPart and object.Model.PrimaryPart.Position or Vector3.new(0, 0, 0)
	end)

	object.Maid:Mark(function()
		object.PrimaryPart = nil
		towers[object.Model] = nil

		if v6[object.UID] == object then
			v6[object.UID] = nil
		end

		ParticleLODController.unregisterModel(object.Model)
	end)

	replicator:Hook(object)

	object.Asset = asset
	object.RangeBoostImmune = TowerRangeRules.isBoostImmune(asset)
	local golden = object.GoldenPerks and asset.Stats.Golden and asset.Stats.Golden or asset.Stats.Default

	object.Sellback = golden.Defaults.Sellback
	object.Stats = golden
	object.TowerName = name
	object.Deadzone = object.Stats.Attributes and object.Stats.Attributes.Deadzone or 0
	object.Buildzone = object.Stats.Attributes
		and (object.Stats.Attributes.Buildzone or object.Stats.Attributes.FortifyRadius or 0)
		or 0

	object.CFrame = (object.Model:FindFirstChild("HumanoidRootPart") or object.Model.PrimaryPart).CFrame
	object.UpdatedCFrame = false

	object.Target = object.Model:FindFirstChild("Target")
	object.Upgrades = object.Model:WaitForChild("Upgrades")
	object.Animations = object.Model:WaitForChild("Animations")
	local position = object.Model.PrimaryPart.Position
	local _ = object.Model:GetPivot().Position.Y - position.Y
	object.BottomPosition = object.Model.PrimaryPart.HeightOffset.WorldPosition

	object.Maid:Mark(object.Model.PrimaryPart:GetPropertyChangedSignal("Position"):Connect(function()
		object.BottomPosition = object.Model.PrimaryPart.HeightOffset.WorldPosition
		local v10 = CFrame.new(object.BottomPosition) * CFrame.Angles(0, 0, 3.141592653589793)

		if object.DamageBuffEffect then
			object.DamageBuffEffect:PivotTo(v10)
		end

		if object.CooldownBuffEffect then
			object.CooldownBuffEffect:PivotTo(v10)
		end

		if object.RangeBuffEffect then
			object.RangeBuffEffect:PivotTo(v10)
		end
	end))

	object.Upgrade = replicator:Get("Upgrade")

	object.State = {
		Type = replicator:Get("Name"),
		Owner = replicator:Get("Owner"),
		Target = replicator:Get("Target"),
		Upgrade = replicator:Get("Upgrade"),
		Cooldown = replicator:Get("Cooldown"),
		TargetingMode = replicator:Get("TargetingMode")
	}

	local statusEffects = replicator.Folder:WaitForChild("StatusEffects")

	if statusEffects then
		object.StatusEffectRenderer = StatusEffectRenderer.new(object, statusEffects)
		object.StatusEffects = object.StatusEffectRenderer
		object.Maid:Mark(object.StatusEffectRenderer)
	end

	object.Stuns = TagReplicator.getReplicatorEntityFromFolder(replicator.Folder:WaitForChild("Stuns"))
	object.BuffEffects = TagReplicator.getReplicatorEntityFromFolder(replicator.Folder:WaitForChild("AbilityEffects"))

	object.Attributes = TagReplicator.getReplicatorEntityFromFolder(replicator.Folder:WaitForChild("Attributes"))
	object.Abilities = TagReplicator.getReplicatorEntityFromFolder(replicator.Folder:WaitForChild("Abilities"))
	object.AbilityDataReplicator = TagReplicator.getReplicatorEntityFromFolder(replicator.Folder:WaitForChild("AbilityData"))
	object.Maid:Mark(object.Stuns)
	object.Maid:Mark(object.BuffEffects)
	object.Maid:Mark(object.Attributes)
	object.Maid:Mark(object.Abilities)
	object.Maid:Mark(object.AbilityDataReplicator)

	object.AvailableAbilities = {}
	object.AbilityCallbacks = {}
	object.AvailableAbilities = getAvailableAbilities(golden.Defaults.Abilities, object.State.Upgrade, object.Path)

	for k, v10 in pairs(object.State) do
		object.State[k] = v10
	end

	object.Maid:Mark(replicator.Changed:Connect(function(p2, value)
		object.State[p2] = value
		object.Stats[p2] = value

		if p2 == "Path" then
			object.Path = value or 0
			object.AvailableAbilities = getAvailableAbilities(golden.Defaults.Abilities, object.Upgrade, object.Path)
			object.OnAbilitiesUpdated:Fire(object.AvailableAbilities)
		end
	end))

	object.Maid:Mark(object.Attributes.Changed:Connect(function(p2, p3)
		object.Stats.Attributes[p2] = p3
	end))

	if not USE_OWNER_ABILITY_STATE then
		object.Maid:Mark(object.Abilities.Changed:Connect(function(p2, value)
			local v10, v11

			if value then
				v10, v11 = value:match("^([^,]+),([^,]+)$")
			else
				v10 = 0
				v11 = 0
			end

			AbilitiesStore.updateAbility(object.Model, p2, tonumber(v10), (tonumber(v11)))
		end))
	end

	object.Animations = {}

	local animationController = object.Model:FindFirstChild("AnimationController")

	if animationController then
		local function register(name2: string, p2: string, animation)
			local v10 = object.Animations[name2]

			if not v10 then
				v10 = {}
				object.Animations[name2] = v10
			end

			if v10[p2] then
				return
			end

			v10[p2] = Animation.new({
				Track = animation,
				Target = animationController,
				IgnorePriority = true,
				IsPersistent = true,
				Preload = true,
				Entity = object
			})
		end

		local animations = object.Model:WaitForChild("Animations")

		for _, animation in animations:GetChildren() do
			if animation:IsA("Animation") then
				register(animation.Name, "0", animation)
			else
				for _, animation2 in animation:GetChildren() do
					if animation2:IsA("Animation") then
						register(animation.Name, animation2.Name, animation2)
					end
				end
			end
		end

		for _, child in animations:GetChildren() do
			for _, animation in child:GetChildren() do
				if animation:IsA("Animation") then
					continue
				end

				for _, animation2 in animation:GetChildren() do
					if animation2:IsA("Animation") then
						register(animation2.Name, animation.Name, animation2)
					end
				end
			end
		end
	end

	object.Upgrades_D = asset.Upgrades

	object.Stats = {}
	object.Stats.Attributes = {}

	for k, v10 in replicator:GetAllStates() do
		object.Stats[k] = v10
	end

	for k, v10 in object.Attributes:GetAllStates() do
		object.Stats.Attributes[k] = v10
	end

	if not USE_OWNER_ABILITY_STATE then
		for k, v10 in object.Abilities:GetAllStates() do
			local match, v11 = v10:match("^([^,]+),([^,]+)$")

			AbilitiesStore.updateAbility(object.Model, k, tonumber(match), (tonumber(v11)))
		end
	end

	object._idleAnimation = nil

	object:Initialize()

	object.Maid:Mark(object.Replicator:GetStateChangedSignal("Position"):Connect(function(_)
		object.CFrame = (object.Model:FindFirstChild("HumanoidRootPart") or object.Model.PrimaryPart).CFrame
		object.UpdatedCFrame = true
	end))

	local count = 0
	local function applyUpgradesThrough(p2: number) -- 2 equivalent calls inferred from this helper
		while count < p2 do
			count += 1
			object:DoUpgrade(count, object.Path)
		end
	end

	object.Maid:Mark(object.Replicator:GetStateChangedSignal("Upgrade"):Connect(function(upgrade)
		local availableAbilities = getAvailableAbilities(golden.Defaults.Abilities, upgrade, object.Path)

		object.Upgrade = upgrade
		object.AvailableAbilities = availableAbilities
		object.OnAbilitiesUpdated:Fire(availableAbilities)
		applyUpgradesThrough(upgrade or 0) -- inferred equivalent call
		object:Animate("Idle", { Priority = Enum.AnimationPriority.Core })
	end))

	local path = object.Path
	local upgrade = object.Upgrade

	object.UpgradeFolder = object.Model.Upgrades:FindFirstChild(`{upgrade}{path}`)

	if not object.UpgradeFolder then
		object.UpgradeFolder = object.Model.Upgrades:FindFirstChild((tostring(upgrade)))
	end

	object.Maid:Mark(object.Model.ChildAdded:Connect(function(child)
		if child.Name == "Target" then
			object.Target = child
		end
	end))

	local function updateHidenModel(hideModel)
		if not object.Replicator:Get(Enum2.StatusEffect.Hologram) then
			return
		end

		if hideModel then
			object.Model:SetAttribute("Flying", true)

			for _, descendant in object.Model:GetDescendants() do
				if not (descendant:IsA("BasePart") or descendant:IsA("Decal") or descendant:IsA("Texture") or descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") or descendant:IsA("Trail")) then
					continue
				end

				descendant.LocalTransparencyModifier = 1

				if descendant:IsA("BasePart") then
					descendant.CanQuery = false
				end
			end
		else
			object.Model:SetAttribute("Flying", false)

			for _, descendant in object.Model:GetDescendants() do
				if not (descendant:IsA("BasePart") or descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") or descendant:IsA("Trail")) then
					continue
				end

				if descendant:IsA("BasePart") then
					descendant.CanQuery = true
				end

				TimescaleUtilities.Delay(Random.new():NextNumber(0, 1.25), function()
					TweenService:Create(
						descendant,
						TweenInfo.new(2, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out),
						{ LocalTransparencyModifier = 0 }
					):Play()
				end)
			end
		end
	end

	object.Maid:Mark(object.Replicator:GetStateChangedSignal("HideModel"):Connect(updateHidenModel))
	updateHidenModel(object.Replicator:Get("HideModel"))

	if object.StatusEffectRenderer then
		for k, v10 in v4 do
			if not v10 then
				continue
			end

			object.Maid:Mark(object.StatusEffectRenderer.Changed:Connect(function(p2, p3)
				if p2 ~= k then
					return
				end

				if p3 then
					v10.Enter(object)
				else
					v10.Exit(object)
				end
			end))

			if object.StatusEffectRenderer:has(k) then
				v10.Enter(object)
			end
		end
	end

	for _, v10 in pairs(Enum2.BuffType) do
		if v2[v10] then
			object.Maid:Mark(object.BuffEffects:GetStateChangedSignal(v10):Connect(function(p2)
				if p2 then
					v2[v10].Enter(object)
				else
					v2[v10].Exit(object)
				end
			end))

			if object.BuffEffects:Get(v10) then
				v2[v10].Enter(object)
			end
		else
			warn("Missing buff function for " .. tostring(v10))
		end
	end

	for _, v10 in pairs(Enum2.StunType) do
		if v3[v10] then
			object.Maid:Mark(object.Stuns:GetStateChangedSignal(v10):Connect(function(p2)
				if p2 then
					v3[v10].Enter(object)
				else
					v3[v10].Exit(object)
				end
			end))
		else
			warn("Missing stun function for " .. tostring(v10))
		end
	end

	applyUpgradesThrough(replicator:Get("Upgrade")) -- inferred equivalent call

	object:Animate("Idle", { Priority = Enum.AnimationPriority.Core })

	v5[object] = object

	object.Maid:Mark(function()
		TowerStore.removeTower(object.Model, object)
		AbilitiesStore.removeTower(object.Model)
		AbilityAmmoStore.removeTower(object.UID)

		v5[object] = nil
	end)

	TowerStore.addTower(object.Model, replicator, object)
	return object
end

function TowerReplicator.ScanReplace(_, p)
	scanReplace(p)
	return p
end

function TowerReplicator:toggleFigure8(figure: boolean)
	UpgradesStore.setFigure8Enabled(figure)
	self.Figure8 = figure
end

function TowerReplicator.StopPlacement(_)
	local SharedGameFunctions = require(ReplicatedStorage.Shared.Modules.SharedGameFunctions)
	SharedGameFunctions.StopPlacement()
end

function TowerReplicator.DeselectTowers(_)
	local NewPlacementController = require(ReplicatedStorage.Client.Controllers.Game.NewPlacementController)

	AbilityIndicatorStore.update({})

	UpgradesStore.updateTower({
		enabled = false,
		showBoundaries = false,
		valid = false,
		model = nil,
		flightRange = nil,
		range = 0,
		boundary = 0,
		deadzone = 0,
		buildzone = 0
	})

	NewPlacementController:Stop()
end

function TowerReplicator.GetExplosionRadiusMultiplier(p)
	local explosionRadiusMultiplier = 1

	if p.OwnerId then
		local v10 = { UserId = p.OwnerId }

		if GameRules.HasSkill(Enum2.SkillTreeNode.SplashDamage) then
			explosionRadiusMultiplier += SkillsUtil.skillEval(v10, Enum2.SkillTreeNode.SplashDamage) / 100
		end
	end

	return explosionRadiusMultiplier
end

function TowerReplicator.ToggleReposition(data, data2)
	data.Reposition:Sweep()

	local name = data2.towerData and data2.towerData.Name or data.Name

	local NewPlacementController = require(ReplicatedStorage.Client.Controllers.Game.NewPlacementController)

	if data2.enabled then
		local SharedGameFunctions = require(ReplicatedStorage.Shared.Modules.SharedGameFunctions)

		data.Reposition:Mark(Scheduler.addDynamic("TowerReposition", RunService.Heartbeat, function(_)
			local currentPosition = PathPlacementCursorController.CurrentPosition
			local v10, _ = SharedGameFunctions.CheckTowerCollisions(
				name,
				currentPosition,
				data.Team,
				nil,
				data2.ignoredTower
			)

			PathPlacementCursorController.CantPlace = not v10
		end))

		Sound("Click"):Play()

		local range = data2.range

		local updateTower = UpgradesStore.updateTower
		local model

		if range then
			model = data.Model
		end

		updateTower({
			enabled = false,
			showBoundaries = true,
			valid = true,
			model = model,
			tower = name,
			range = 0,
			flightRange = 0,
			boundary = not range and 0 or range * 2,
			deadzone = 0,
			buildzone = 0
		})

		NewPlacementController:ShowHighlights(data2.towerData and data2.towerData.Class or Enum2.TowerType.Ground)
	else
		UpgradesStore.updateTower({
			enabled = false,
			showBoundaries = false,
			valid = false,
			model = nil,
			flightRange = nil,
			range = 0,
			boundary = 0,
			deadzone = 0,
			buildzone = 0
		})

		NewPlacementController:CleanHighlights()
	end
end

function TowerReplicator:Frozen(ttl)
	local function fn(part, ttl2)
		if not part:IsA("BasePart") then
			return nil
		end

		local clone = part:Clone()
		clone.Anchored = true
		clone.CFrame = part.CFrame
		clone.Size = Vector3.new(part.Size.X * 1.1, part.Size.Y * 1.1, part.Size.Z * 1.1)

		clone.BrickColor = BrickColor.new("Pastel light blue")
		clone.Material = Enum.Material.Glass
		clone.Transparency = 0.25

		if clone:IsA("MeshPart") then
			clone.TextureID = ""
		end

		local specialMesh = clone:FindFirstChildWhichIsA("SpecialMesh")

		if specialMesh then
			specialMesh.Scale = Vector3.new(
				specialMesh.Scale.X * 1.1,
				specialMesh.Scale.Y * 1.1,
				specialMesh.Scale.Z * 1.1
			)

			specialMesh.TextureId = ""
		end

		for _, decal in pairs(clone:GetDescendants()) do
			if decal:IsA("Decal") then
				decal:Destroy()
			end
		end

		clone.Parent = workspace.CurrentCamera
		TransientVFX.track(clone, { ttl = ttl2, profileName = "TowerFreezeClone" })
		game.Debris:AddItem(clone, ttl2)

		return clone
	end

	local parts = {}

	for _, part in pairs(self.Model:GetDescendants()) do
		if not (part:IsA("BasePart") and part.Anchored == false and part.Transparency == 0) then
			continue
		end

		table.insert(parts, part)
		part.Anchored = true
		fn(part, ttl)
	end

	self:Delay(ttl, function()
		for _, v10 in pairs(parts) do
			v10.Anchored = false
		end
	end)
end

function TowerReplicator.Face(p, vector: Vector3, tweenInfo, flag: boolean, flag2: boolean?)
	local primaryPart = p.Model.PrimaryPart

	local position = primaryPart.Position

	if not flag2 then
		vector = Vector3.new(vector.X, position.Y, vector.Z)
	end

	local cframe = CFrame.lookAt(position, vector)

	if vector:FuzzyEq(position, 0.00001) then
		return
	end

	if flag == false then
		return cframe
	end

	if tweenInfo then
		TweenService:Create(primaryPart, tweenInfo, { CFrame = cframe }):Play()
		return cframe
	end

	p.Model.PrimaryPart.CFrame = cframe

	return cframe
end

function TowerReplicator:UpdateCFrame(cframe: CFrame)
	self.CFrame = cframe
	self.UpdatedCFrame = true
end

function TowerReplicator:Thread(threadFunction)
	self.ThreadFunction = threadFunction
	self._threadCo = nil
	self._threadDelayRemaining = 0
end

function TowerReplicator.Wait(_, p)
	return TimescaleUtilities.Wait(p)
end

function TowerReplicator:Delay(p, p2)
	if p2 then
		return TimescaleUtilities.Delay(p, p2)
	end

	self:Wait(p)
end

function TowerReplicator.Tween(_, instance, data, goal)
	return TweenService:Create(
		instance,
		TweenInfo.new(
			data.Time / GameState.TimeScale,
			data.EasingStyle,
			data.EasingDirection,
			data.RepeatCount,
			data.Reverses,
			data.DelayTime / GameState.TimeScale
		),
		goal
	)
end

function TowerReplicator:FindTarget(p)
	if not self.Target then
		return
	end

	if p then
		return self.Target.Value
	end

	local npc = NPCReplicator.GetNPCFromFolder(self.Target.Value)
	return npc and npc.Model or nil
end

function TowerReplicator.GetLevel(p)
	return p.Upgrade
end

function TowerReplicator:GetBuffCount(p)
	return self.Replicator:Get(p .. "Buff") or 0
end

local function getEnhancedOpticsRangeBonus(object)
	if object.OwnerId and GameRules.HasSkill(Enum2.SkillTreeNode.EnhancedOptics) then
		local v10 = { UserId = object.OwnerId }
		return object.Stats.Range * SkillsUtil.skillEval(v10, Enum2.SkillTreeNode.EnhancedOptics) / 100
	end

	return 0
end

function TowerReplicator:GetRange()
	return TowerRangeRules.calculate({
		baseRange = self.Replicator:Get("Range"),
		rangeBuffPercent = self:GetBuffCount("Range"),
		scaredPercent = self:GetBuffCount("Scared"),
		skillBonus = getEnhancedOpticsRangeBonus(self),
		fogEnabled = GameState.IsModifierEnabled("Fog"),
		towerRangeMultiplier = GameRules.Get("TowerRangeMultiplier") or 1,
		boostImmune = self.RangeBoostImmune == true
	})
end

function TowerReplicator.GetCooldown(data)
	local v10 = data.Cooldown * (data.CooldownBuff / 100)
	local v11 = data.Cooldown * (data.FatigueBuff / 100)

	return (math.clamp(data.Cooldown - v10 + v11, 0.02, 1e999))
end

function TowerReplicator.Bullet(_, data)
	if data.End == nil or data.Start == nil then
		return
	end

	local magnitude = (data.Start - data.End).Magnitude
	local v10 = CFrame.new(data.Start, data.End) * CFrame.Angles(
		math.rad(random:NextNumber(-data.Spread, data.Spread) / magnitude),
		math.rad(random:NextNumber(-data.Spread, data.Spread) / magnitude),
		0
	)

	local v11 = {}
	v11.Start = v10.p
	v11.Pos = v10 * CFrame.new(0, 0, -magnitude).Position
	local color

	if not data.NoColor then
		color = data.Color or BrickColor.new("Cork").Color
	end

	v11.Color = color
	v11.Transparency = data.Transparency or 0.1
	v11.Size = data.Size or 0.04
	v11.Fade = data.Speed or 90
	v11.Type = "Bullet"
	v11.Bullet = data.Bullet or "Normal"
	v11.Reversed = data.Reversed

	Laser:Cast(v11)
end

function TowerReplicator.GetMaxAmmo(p)
	return p.MaxAmmo
end

function TowerReplicator:GetAnimation(p)
	local animation = self.Animations[p]

	if not animation then
		return nil
	end

	local v10

	if self.Path and self.Path > 0 then
		v10 = string.char(96 + self.Path)
	end

	local v11 = nil

	for i = 0, self.Upgrade do
		if v10 and animation[`{i}{v10}`] then
			v11 = animation[`{i}{v10}`]
		elseif animation[tostring(i)] then
			v11 = animation[tostring(i)]
		end
	end

	return v11
end

function TowerReplicator:Animate(p, items, list)
	if p == "Idle" and self._idleAnimation then
		self._idleAnimation:Stop()
		self._idleAnimation = nil
	end

	local animation = self:GetAnimation(p)

	if not animation then
		return
	end

	if items then
		for k, item in pairs(items) do
			animation[k] = item
		end
	end

	if p == "Idle" then
		self._idleAnimation = animation
	end

	return animation:Play(list and unpack(list))
end

function TowerReplicator:DoUpgrade(p: number, p2: number)
	local v10 = nil

	if self.Model:FindFirstChild("UpgradesModule") then
		v10 = Upgrades.upgrade(self, p, "tower")
	elseif self.Asset.Upgrades then
		local upgrade = self.Asset.Upgrades[p]

		v10 = upgrade and upgrade(self.Model, self.Model.Upgrades:FindFirstChild((tostring(p))), self)
	end

	local v11

	if p2 and p2 > 0 then
		v11 = string.char(p2 + 96)
	end

	self.UpgradeFolder = self.Model.Upgrades:FindFirstChild(`{p}{v11}`)

	if not self.UpgradeFolder then
		self.UpgradeFolder = self.Model.Upgrades:FindFirstChild((tostring(p)))
	end

	self.OnUpgrade:Fire(p, p2)
	return v10
end

local function currentTimeScale() -- 1 equivalent call inferred from this helper
	local state = GameState.State

	return state and state.TimeScale or GameState.TimeScale or 1
end

function TowerReplicator:Step(p)
	if self.OnStepFunction then
		debug.profilebegin("TowerOnStepFunction")
		self.OnStepFunction(p)
		debug.profileend()
	end

	debug.profilebegin("TowerThreadStep")
	NPCUtils.stepThread(self, p * currentTimeScale()) -- inferred equivalent call
	debug.profileend()
end

function TowerReplicator:InvokeServer(p, ...)
	local v10 = { ... }

	if #v10 == 0 then
		return
	end

	return channel:InvokeServer("TowerServerEvent", p, self.Model, table.unpack(v10))
end

function TowerReplicator:FireServer(p, ...)
	local v10 = { ... }

	if #v10 == 0 then
		return
	end

	channel:FireServer("TowerServerEvent", p, self.Model, table.unpack(v10))
end

function TowerReplicator.IsAlive(p): boolean
	return p.Maid ~= nil
end

function TowerReplicator:Destroy()
	local deathEffect = self.Replicator:Get("DeathEffect")

	if deathEffect and v[deathEffect] then
		v[deathEffect](self)
	end

	for _, v10 in pairs(Enum2.BuffType) do
		if v2[v10] then
			v2[v10].Exit(self)
		end
	end

	for _, v10 in pairs(Enum2.StunType) do
		if v3[v10] then
			v3[v10].Exit(self)
		end
	end

	for _, v10 in v4 do
		v10.Exit(self)
	end

	if self.Maid then
		self.OnDestroy:Fire()
		self.Maid:Sweep()
		self.Maid = nil
	end

	if self._threadCo then
		coroutine.close(self._threadCo)
		self._threadCo = nil
	end
end

Scheduler.bindToSimulation("TowerReplicator", function(p)
	debug.profilebegin("TowerReplicator")

	debug.profilebegin("TowerReplicatorStepLoop")
	local count = 0
	local primaryParts = {}
	local cframes = {}
	local flag = false

	for _, v10 in v5 do
		v10.UpdatedCFrame = false
		v10:Step(p)

		if not v10.UpdatedCFrame then
			continue
		end

		count += 1

		primaryParts[count] = v10.Model.PrimaryPart
		cframes[count] = v10.CFrame
		flag = true
	end

	debug.profileend()

	if flag then
		debug.profilebegin("TowerReplicatorBulkMoveTo")
		workspace:BulkMoveTo(primaryParts, cframes, Enum.BulkMoveMode.FireCFrameChanged)

		debug.profileend()
	end

	debug.profileend()
end, Enum.StepFrequency.Hz15)

TagReplicator.hook("Tower", function(p, p2)
	return (TowerReplicator.new(p, p2))
end)

return TowerReplicator