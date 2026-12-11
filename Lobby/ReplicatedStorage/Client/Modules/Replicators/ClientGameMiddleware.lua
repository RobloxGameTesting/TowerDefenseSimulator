local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)
local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)

local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local ModifiersStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.ModifiersStore)

local Misc = ReplicatedStorage.Assets.Effects.Misc

local replicatorEntityFromFolder = TagReplicator.getReplicatorEntityFromFolder(ReplicatedStorage:WaitForChild("Modifiers"))

local children = Misc.Confetti:GetChildren()
local children2 = Misc.Firework:GetChildren()
local HealthParticle = Misc.Health.HealthParticle

local clone = Misc.BloodDeathEffect:Clone()
clone.Parent = workspace.Trash

local v = {}
local v2 = { Gunslinger = true, Cavalry = true, ["Undead Miner"] = true, Husk = true }
local ClientGameMiddleware = {}

for _, emitter in pairs(clone.MainAttachment:GetChildren()) do
	if emitter:IsA("ParticleEmitter") then
		table.insert(v, { emitter, emitter:GetAttribute("EmitCount") or 1 })
	end
end

local random = Random.new()

local GameModifier = Enum2.GameModifier
local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Include

local function onMap(p) -- 2 equivalent calls inferred from this helper
	if not p then
		return
	end

	raycastParams.FilterDescendantsInstances = { p }
end

onMap(workspace:FindFirstChild("Map")) -- inferred equivalent call

workspace.ChildAdded:Connect(function(child)
	if child.Name == "Map" then
		onMap(child) -- inferred equivalent call
	end
end)

local UserGameSettings = UserSettings():GetService("UserGameSettings")

local modifiers = {
	[GameModifier.Boss] = {
		Icon = 10044911963,
		Name = "Boss",
		Description = "All mobs spawn with a boss stat and are buffed.",
		Multiplier = 0.4,
		ServerIdentifier = "Boss",
		RunFunction = function()
			local function fn(_, object)
				object:ScaleBy(1.5, 100)

				return object
			end

			LegacyMiddleware:Hook(LegacyMiddleware.HookType.SpawnEnemy, LegacyMiddleware.Boundedness.Outbound, fn)

			return function()
				LegacyMiddleware:RemoveHook(
					LegacyMiddleware.HookType.SpawnEnemy,
					LegacyMiddleware.Boundedness.Outbound,
					fn
				)
			end
		end
	},
	[GameModifier.BanFarm] = {
		Icon = 135791172420130,
		Name = "Farm Banned",
		Description = "Farms will not give cash."
	},
	[GameModifier.BanGatlingGun] = {
		Icon = 108137113182163,
		Name = "Gatling Gun Banned",
		Description = "Gatling Gun is not allowed."
	},
	[GameModifier.BanWarMachine] = {
		Icon = 108137113182163,
		Name = "War Machine Banned",
		Description = "War Machine is not allowed."
	},
	[GameModifier.BanMechaBase] = {
		Icon = 108137113182163,
		Name = "Mecha Base Banned",
		Description = "Mecha Base is not allowed."
	},
	[GameModifier.AllPaths] = {
		Icon = 10983083186,
		Name = "All Paths",
		Description = "Enemies spawn on all paths.",
		Multiplier = 0.1,
		ServerIdentifier = "AllPaths"
	},
	[GameModifier.Glass] = {
		Icon = 10044862083,
		Name = "Glass",
		Description = "You have 1 HP.",
		Multiplier = 0.5
	},
	[GameModifier.Weekend] = {
		Icon = 16671756946,
		Name = "XP Boost",
		Description = "Enjoy a boost to your earned EXP!",
		Multiplier = GameState.Replicator:Get("WeekendMultiplier") or 1
	},
	[GameModifier.Battlepass] = {
		Icon = 16671756946,
		Name = "Battlepass Boost",
		Description = "Enjoy a boost to your battle pass EXP!",
		Multiplier = GameState.Replicator:Get("BattlepassMultiplier") or 1
	},
	[GameModifier.ClassicDeath] = {
		Icon = 269363975,
		Name = "Retro Deaths",
		Description = "Classic roblox styled deaths.",
		ServerIdentifier = "MessyDeath",
		RunFunction = function()
			local function fn(_, p)
				p.OnDestroy:Connect(function()
					local Projectile = require(ReplicatedStorage.Shared.Modules.Projectile)

					local position = p.Model:GetPivot().Position
					local clone2 = p.Model:Clone()
					clone2.Parent = workspace
					clone2:BreakJoints()

					for _, part in ipairs(clone2:GetChildren()) do
						if not (part:IsA("BasePart") and part.Transparency < 1) then
							continue
						end

						local v3 = part.Position - position
						part.Anchored = true
						part.CanQuery = false
						part.CanCollide = false
						part.CanTouch = false

						part.CollisionGroup = "Players"

						local total = 0
						local number = random:NextNumber()

						Projectile:throwWithPhysics({
							start = part.Position,
							velocity = v3 * random:NextNumber(10, 20),
							gravity = -Vector3.new(0, 30, 0),
							asset = part,
							include = {
								workspace:FindFirstChild("Map"),
								workspace:FindFirstChild("Ground"),
								workspace:FindFirstChild("Cliff")
							},
							rotation = function(vector3: Vector3)
								total += 0.1 * vector3.Magnitude / 10
								return CFrame.Angles(number + total, number + total, 0)
							end
						}):andThen(function()
							part.CanCollide = true
							part.Anchored = false
						end):catch(function() end)
					end

					TimescaleUtilities.CleanUp(clone2, 5)
				end)

				return p
			end

			LegacyMiddleware:Hook(LegacyMiddleware.HookType.SpawnEnemy, LegacyMiddleware.Boundedness.Outbound, fn)

			return function()
				LegacyMiddleware:RemoveHook(
					LegacyMiddleware.HookType.SpawnEnemy,
					LegacyMiddleware.Boundedness.Outbound,
					fn
				)
			end
		end
	},
	[GameModifier.ClassicOof] = {
		Icon = 269363975,
		Name = "Classic Oof",
		Description = "Classic roblox styled oofs.",
		ServerIdentifier = "Oof",
		RunFunction = function()
			local function fn(_, p)
				p.OnDestroy:Connect(function()
					local parent = Create("Attachment", {
						WorldPosition = p.Model:GetPivot().Position,
						Parent = workspace.Terrain
					})

					local create = Create("Sound", {
						SoundId = "rbxassetid://17564423313",
						Volume = 0.2,
						PlaybackSpeed = 1 * GameState.TimeScale,
						Parent = parent
					})

					create.Ended:Connect(function()
						parent:Destroy()
					end)
					create:Play()
				end)

				return p
			end

			LegacyMiddleware:Hook(LegacyMiddleware.HookType.SpawnEnemy, LegacyMiddleware.Boundedness.Outbound, fn)

			return function()
				LegacyMiddleware:RemoveHook(
					LegacyMiddleware.HookType.SpawnEnemy,
					LegacyMiddleware.Boundedness.Outbound,
					fn
				)
			end
		end
	},
	[GameModifier.BadTranslation] = {
		Icon = 35395285,
		Name = "Translated",
		Description = "Questionable translations.",
		ServerIdentifier = "BadTranslation"
	},
	[GameModifier.HealthLock] = {
		Icon = 10045657037,
		Name = "HP Locked",
		Description = "Base health is capped."
	},
	[GameModifier.Mutation] = {
		Icon = 10046408505,
		Name = "Mutation",
		Description = "Mobs will gain more HP per wave after being introduced.",
		Multiplier = 0.2,
		ServerIdentifier = "Mutation"
	},
	[GameModifier.Birthday] = {
		Icon = 10044810289,
		Name = "Birthday",
		Description = "Confetti.. EVERYWHERE.",
		ServerIdentifier = "Birthday",
		RunFunction = function()
			local function fn(_, instance)
				local sound = Instance.new("Sound")
				sound.SoundId = "rbxassetid://5759274072"
				sound.PlayOnRemove = true
				sound.PlaybackSpeed = random:NextNumber(0.8, 1.2)
				sound.Parent = instance.PrimaryPart

				instance:EquipHat(Misc.PartyHat, true)

				for _, child in ipairs(children) do
					local clone2 = child:Clone()
					clone2.Parent = instance.Effect.MainAttachment
					table.insert(instance.Particles, clone2)
				end

				return instance
			end

			LegacyMiddleware:Hook(LegacyMiddleware.HookType.SpawnEnemy, LegacyMiddleware.Boundedness.Outbound, fn)

			return function()
				LegacyMiddleware:RemoveHook(
					LegacyMiddleware.HookType.SpawnEnemy,
					LegacyMiddleware.Boundedness.Outbound,
					fn
				)
			end
		end
	},
	[GameModifier.JulyFourth] = {
		Icon = 10044810289,
		Name = "Fireworks",
		Description = "Happy Fourth of July!",
		ServerIdentifier = "JulyFourth",
		RunFunction = function()
			local function fn(_, instance)
				local sound = Instance.new("Sound")
				sound.SoundId = "rbxassetid://269146157"
				sound.PlayOnRemove = true
				sound.PlaybackSpeed = random:NextNumber(0.8, 1.2)
				sound.Parent = instance.PrimaryPart

				instance:EquipHat(Misc.UncleSamHat, true)

				for _, child in ipairs(children2) do
					local clone2 = child:Clone()
					clone2.Parent = instance.Effect.MainAttachment
					table.insert(instance.Particles, clone2)
				end

				return instance
			end

			LegacyMiddleware:Hook(LegacyMiddleware.HookType.SpawnEnemy, LegacyMiddleware.Boundedness.Outbound, fn)

			return function()
				LegacyMiddleware:RemoveHook(
					LegacyMiddleware.HookType.SpawnEnemy,
					LegacyMiddleware.Boundedness.Outbound,
					fn
				)
			end
		end
	},
	[GameModifier.PirateHat] = {
		Icon = 10045192886,
		Name = "Talk Like a Pirate Day",
		Description = "Arrr!",
		ServerIdentifier = "Pirate",
		RunFunction = function()
			local function fn(_, object)
				if not object then
					return nil
				end

				object:EquipHat(Misc.PirateHat, true)

				return object
			end

			LegacyMiddleware:Hook(LegacyMiddleware.HookType.SpawnEnemy, LegacyMiddleware.Boundedness.Outbound, fn)

			return function()
				LegacyMiddleware:RemoveHook(
					LegacyMiddleware.HookType.SpawnEnemy,
					LegacyMiddleware.Boundedness.Outbound,
					fn
				)
			end
		end
	},
	[GameModifier.Halloween] = {
		Icon = 11416875715,
		Name = "Halloween",
		Description = "Happy Halloween! Enemies spawn with pumpkin heads.",
		ServerIdentifier = "Halloween"
	},
	[GameModifier.Scuba] = {
		Icon = 10119865337,
		Name = "Scuba Gear",
		Description = "In the depths of the ocean.",
		ServerIdentifier = "Scuba",
		RunFunction = function()
			local function fn(_, instance)
				if not instance then
					return nil
				end

				instance:EquipHat(Misc.ScubaHelmet, true)
				local clone = Misc.Bubbles.Particle:Clone()
				clone.Parent = instance.PrimaryPart

				local sound = Instance.new("Sound")
				sound.SoundId = "rbxassetid://5852470908"
				sound.Volume = 2
				sound.PlayOnRemove = true
				sound.PlaybackSpeed = random:NextNumber(0.8, 1.2)
				sound.Parent = instance.PrimaryPart

				local clone2 = Misc.BubblesDeath.Particle:Clone()
				clone2.Parent = instance.Effect.MainAttachment
				table.insert(instance.Particles, clone2)

				return instance
			end

			LegacyMiddleware:Hook(LegacyMiddleware.HookType.SpawnEnemy, LegacyMiddleware.Boundedness.Outbound, fn)

			return function()
				LegacyMiddleware:RemoveHook(
					LegacyMiddleware.HookType.SpawnEnemy,
					LegacyMiddleware.Boundedness.Outbound,
					fn
				)
			end
		end
	},
	[GameModifier.Legacy] = {
		Icon = 17113206952,
		Name = "Legacy",
		Description = "Replaces all enemies with legacy variants.",
		ServerIdentifier = "Legacy"
	},
	[GameModifier.Astronaut] = {
		Icon = 10120744749,
		Name = "Space Suit",
		Description = "Oxygen-powered.",
		ServerIdentifier = "Astronaut",
		RunFunction = function()
			local function fn(_, object)
				if not object then
					return nil
				end

				object:EquipHat(Misc.AstronautHelmet, true)

				return object
			end

			LegacyMiddleware:Hook(
				LegacyMiddleware.HookType.SpawnEnemy,
				LegacyMiddleware.Boundedness.Outbound,
				fn,
				nil,
				99
			)

			return function()
				LegacyMiddleware:RemoveHook(
					LegacyMiddleware.HookType.SpawnEnemy,
					LegacyMiddleware.Boundedness.Outbound,
					fn
				)
			end
		end
	},
	[GameModifier.Blood] = {
		Icon = 11416875395,
		Name = "Blood",
		Description = "It's actually pizza sauce!",
		ServerIdentifier = "Blood",
		RunFunction = function()
			local v3 = {
				[Enum.SavedQualitySetting.QualityLevel2] = 1,
				[Enum.SavedQualitySetting.QualityLevel3] = 1,
				[Enum.SavedQualitySetting.QualityLevel4] = 1,
				[Enum.SavedQualitySetting.QualityLevel5] = 2,
				[Enum.SavedQualitySetting.QualityLevel6] = 2,
				[Enum.SavedQualitySetting.QualityLevel7] = 2,
				[Enum.SavedQualitySetting.QualityLevel8] = 2,
				[Enum.SavedQualitySetting.QualityLevel9] = 2,
				[Enum.SavedQualitySetting.QualityLevel10] = 4,
				[Enum.SavedQualitySetting.Automatic] = 2,
				[Enum.SavedQualitySetting.QualityLevel1] = 0
			}

			local function fn(_, npc)
				if not npc then
					return nil
				end

				npc.OnDestroy:Connect(function()
					local amount = v3[UserGameSettings.SavedQualityLevel]

					if amount == 0 then
						return
					end

					EffectsController.BloodDrop({
						npc = npc,
						amount = amount,
						range = 10,
						dtMultiplier = 5,
						gravity = -4,
						velocity = NumberRange.new(1, 4),
						direction = Vector3.new(4, 0, 4)
					})
				end)

				return npc
			end

			LegacyMiddleware:Hook(
				LegacyMiddleware.HookType.SpawnEnemy,
				LegacyMiddleware.Boundedness.Outbound,
				fn,
				nil,
				99
			)

			return function()
				LegacyMiddleware:RemoveHook(
					LegacyMiddleware.HookType.SpawnEnemy,
					LegacyMiddleware.Boundedness.Outbound,
					fn
				)
			end
		end
	},
	[GameModifier.Cowboy] = {
		Icon = 10045192886,
		Name = "Cowboy",
		Description = "Yeehaw!",
		ServerIdentifier = "Cowboy",
		RunFunction = function()
			local function fn(_, object)
				if object and not v2[object.Name] then
					object:EquipHat(Misc.CowboyHat, true)
				end

				return object
			end

			LegacyMiddleware:Hook(
				LegacyMiddleware.HookType.SpawnEnemy,
				LegacyMiddleware.Boundedness.Outbound,
				fn,
				nil,
				99
			)

			return function()
				LegacyMiddleware:RemoveHook(
					LegacyMiddleware.HookType.SpawnEnemy,
					LegacyMiddleware.Boundedness.Outbound,
					fn
				)
			end
		end
	},
	[GameModifier.DoubleHealth] = {
		Icon = 1565113310,
		Name = "Double Health",
		Description = "You have double health.",
		RunFunction = function()
			local function fn(_, instance)
				if not instance then
					return nil
				end

				local clone = HealthParticle:Clone()
				clone.Parent = instance.PrimaryPart

				return instance
			end

			LegacyMiddleware:Hook(LegacyMiddleware.HookType.SpawnEnemy, LegacyMiddleware.Boundedness.Outbound, fn)

			return function()
				LegacyMiddleware:RemoveHook(
					LegacyMiddleware.HookType.SpawnEnemy,
					LegacyMiddleware.Boundedness.Outbound,
					fn
				)
			end
		end
	},
	[GameModifier.NewModels] = {
		Icon = 10045879046,
		Name = "Enemies Beta",
		Description = "Mob models are replaced with refreshed models.",
		ServerIdentifier = "NewModels"
	},
	[GameModifier.BadlandsEnemies] = {
		Icon = 10044911963,
		Name = "Badlands",
		Description = "Mobs are replaced with western variants.",
		Multiplier = 0.2,
		ServerIdentifier = "BadlandsEnemies",
		RunFunction = function()
			local music = workspace:WaitForChild("Music")

			local v3 = {}
			local v4 = nil
			local v5 = ""

			for _, v6 in pairs({ 10981954022, 10981954769, 10981955568 }) do
				local sound = Instance.new("Sound")
				sound.SoundId = "rbxassetid://" .. v6
				sound.Volume = 0.5
				sound.Parent = workspace
				sound.SoundGroup = SoundService.Music

				table.insert(v3, sound)
			end

			local function shuffleSound()
				local v6 = v3[random:NextInteger(1, #v3)]

				while v6 == v4 do
					v6 = v3[random:NextInteger(1, #v3)]
				end

				v4 = v6

				return v6
			end

			local function fn(_, p)
				if p % 10 ~= 0 and p ~= 1 then
					return p
				end

				if music.Value ~= "" then
					v5 = music.Value
					music.Value = ""
				end

				local v6 = shuffleSound()
				v6:Play()
				task.wait(v6.TimeLength * 1.5)

				if music.Value == "" then
					music.Value = v5
				end

				v5 = ""

				return p
			end

			LegacyMiddleware:Hook(LegacyMiddleware.HookType.OnNextWave, LegacyMiddleware.Boundedness.Outbound, fn)

			return function()
				LegacyMiddleware:RemoveHook(
					LegacyMiddleware.HookType.OnNextWave,
					LegacyMiddleware.Boundedness.Outbound,
					fn
				)
			end
		end
	},
	[GameModifier.PollutedWasteland] = {
		Icon = 10044769819,
		Name = "Nuclear",
		Description = "Mobs are replaced with nuclear variants.",
		Multiplier = 0.3,
		ServerIdentifier = "PollutedWasteland"
	},
	[GameModifier.PizzaParty] = {
		Icon = 11416882364,
		Name = "Pizza Party",
		Description = "Mobs are replaced with pizzeria variants.",
		Multiplier = 0.1,
		ServerIdentifier = "PizzaParty"
	},
	[GameModifier.MemeMode] = {
		Icon = 16972125270,
		Name = "Brain Rot",
		Description = "Dop dop yes yes",
		Multiplier = 0.5,
		ServerIdentifier = "MemeMode",
		RunFunction = function()
			local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)

			local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)

			local create = Create("Sound", {
				Name = "Fart",
				SoundId = "rbxassetid://6445594239",
				Volume = 1,
				Parent = workspace.CurrentCamera
			})

			local create2 = Create("ScreenGui", {
				Name = "VignetteGui",
				IgnoreGuiInset = true,
				ResetOnSpawn = false,
				ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
				ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
				Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
				(Create("ImageLabel", {
					Name = "Vignette",
					Image = "rbxassetid://8052577310",
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					ImageTransparency = 1,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(1, 1)
				}))
			})

			create:Play()

			TweenService:Create(create2.Vignette, TweenInfo.new(1, Enum.EasingStyle.Exponential), {
				ImageTransparency = 0
			}):Play()

			Shaker:Shake({ 1.5, 20, 0.1, 1 }, 0.2, 0.5)

			task.delay(1, function()
				TweenService:Create(create2.Vignette, TweenInfo.new(5, Enum.EasingStyle.Exponential), {
					ImageTransparency = 1
				}):Play()
			end)

			Notification.Create({ Text = "The brain rot has begun!" })

			TimescaleUtilities.CleanUp(create2, 6)
			TimescaleUtilities.CleanUp(create, 6)

			workspace.Music.Value = "Skibidi"
		end
	},
	[GameModifier.Redemption] = {
		Icon = 11417699882,
		Name = "Lost Souls",
		Description = "The game just got harder.",
		ServerIdentifier = "Redemption"
	},
	[GameModifier.Fallen] = {
		Icon = 6739682029,
		Name = "Fallen",
		Description = "You are a fallen angel. You have a chance to get a special hat."
	},
	[GameModifier.Small] = {
		Icon = 4830003493,
		Name = "Small",
		Description = "You are a small enemy. You have a chance to get a special hat.",
		ServerIdentifier = "Small",
		RunFunction = function()
			local function fn(_, object)
				if not object then
					return nil
				end

				object:ScaleBy(0.5, 100)

				return object
			end

			LegacyMiddleware:Hook(LegacyMiddleware.HookType.SpawnEnemy, LegacyMiddleware.Boundedness.Outbound, fn)

			return function()
				LegacyMiddleware:RemoveHook(
					LegacyMiddleware.HookType.SpawnEnemy,
					LegacyMiddleware.Boundedness.Outbound,
					fn
				)
			end
		end
	},
	[GameModifier.Juggernaut] = {
		Icon = 10044810289,
		Name = "Juggernaut",
		Description = "All enemies have high defenses, tank and bloated modifiers."
	},
	[GameModifier.Vanguard] = {
		Icon = 10044810289,
		Name = "Vanguard",
		Description = "All enemies have Nimble."
	},
	[GameModifier.OopsAllSlimes] = {
		Icon = 10044810289,
		Name = "Oops all slimes!",
		Description = "All enemies have Slime."
	},
	[GameModifier.ClassicRoblox] = {
		Icon = 10044810289,
		Name = "Classic Roblox",
		Description = "Enemies spawn with Classic Roblox event 2024 modifiers."
	},
	[GameModifier.BackToBasics] = {
		Icon = 10044810289,
		Name = "Back to Basics",
		Description = "Players start out only using beginner towers. Players receive a full refund when selling towers."
	},
	[GameModifier.BossRush] = {
		Icon = 10044810289,
		Name = "Boss Rush",
		Description = "Players are given a lot of cash after each wave and progress through fighting boss waves from each mode each wave."
	},
	[GameModifier.Legion] = {
		Icon = 10044810289,
		Name = "Legion",
		Description = "AOE focused challenge that pits the player against swarms of enemies."
	},
	[GameModifier.JailedTower] = {
		Icon = 17833795233,
		Name = "Jailed Towers",
		Description = "Once per wave, a tower type will be jailed."
	}
}

local v3 = {}

local function makeIcon(_: number, data)
	ModifiersStore.add({
		Type = data.Name,
		Name = data.Name,
		Icon = data.Icon,
		Title = data.Name,
		Description = data.Description,
		AdditionalText = data.Multiplier and `x{1 + data.Multiplier}`
	})
end

local function removeIcon(_: number, data) -- 1 equivalent call inferred from this helper
	ModifiersStore.remove({
		Name = data.Name,
		Type = data.Name,
		Icon = data.Icon,
		Title = data.Name,
		Description = data.Description
	})
end

local function onModifierAdded(p)
	if p == nil then
		return
	end

	if modifiers[p] then
		if modifiers[p].RunFunction then
			v3[p] = modifiers[p].RunFunction()
		end

		if modifiers[p].Icon then
			makeIcon(p, modifiers[p])
		else
			warn("No icon for modifier \"" .. tostring(p) .. "\", not adding to display")
		end
	end
end

local function onModifierRemoved(p) -- 1 equivalent call inferred from this helper
	if p == nil then
		return
	end

	if modifiers[p] then
		if v3[p] then
			v3[p]()
		end

		if modifiers[p].Icon then
			removeIcon(nil, modifiers[p]) -- inferred equivalent call
		else
			warn("No icon for modifier \"" .. tostring(p) .. "\", not adding to display")
		end
	end
end

for k in pairs(replicatorEntityFromFolder:GetAllStates()) do
	onModifierAdded(k)
end

local function updateBoostModifiers()
	local weekendMultiplier = GameState.Replicator:Get("WeekendMultiplier") or 1
	local battlepassMultiplier = GameState.Replicator:Get("BattlepassMultiplier") or 1

	modifiers[GameModifier.Weekend].Multiplier = weekendMultiplier
	modifiers[GameModifier.Battlepass].Multiplier = battlepassMultiplier

	ModifiersStore.update("XP Boost", {
		AdditionalText = `x{1 + weekendMultiplier}`
	})

	ModifiersStore.update("Battlepass Boost", {
		AdditionalText = `x{1 + battlepassMultiplier}`
	})
end

updateBoostModifiers()
GameState.Replicator:GetStateChangedSignal("WeekendMultiplier"):Connect(updateBoostModifiers)
GameState.Replicator:GetStateChangedSignal("BattlepassMultiplier"):Connect(updateBoostModifiers)

if not RunService:IsServer() then
	replicatorEntityFromFolder.Changed:Connect(function(p, p2)
		if p2 ~= nil then
			onModifierAdded(p)
			return
		end

		onModifierRemoved(p) -- inferred equivalent call
	end)
end

ClientGameMiddleware.Modifiers = modifiers
ClientGameMiddleware.Replicator = replicatorEntityFromFolder

return ClientGameMiddleware