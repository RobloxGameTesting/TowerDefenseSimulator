local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local VRService = game:GetService("VRService")

local CrosshairStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.CrosshairStore)
local TooltipStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.TooltipStore)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)
local NPCReplicator = require(ReplicatedStorage.Client.Modules.Replicators.NPCReplicator)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local TowerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.TowerReplicator)
local TowerDisplayName = require(ReplicatedStorage.Shared.Modules.TowerDisplayName)
local UnitReplicator = require(ReplicatedStorage.Client.Modules.Replicators.UnitReplicator)
require(ReplicatedStorage.Client.Modules.Replicators.SpotLightReplicator)

local LocalPlayer = Players.LocalPlayer
local GameInputController = {
	init = function()
		local upgradeHandler = require(ReplicatedStorage.Client.Controllers.Game.LegacyGameInterfaceController.Upgrade.upgradeHandler)

		local NewPlacementController = require(ReplicatedStorage.Client.Controllers.Game.NewPlacementController)

		local PathPlacementCursorController = require(ReplicatedStorage.Client.Controllers.Game.PathPlacementCursorController)

		local TowerSelectionCursorController = require(ReplicatedStorage.Client.Controllers.Game.TowerSelectionCursorController)

		local EnemySelectionCursorController = require(ReplicatedStorage.Client.Controllers.Game.EnemySelectionCursorController)

		local Charm = require(ReplicatedStorage.Packages.Charm)

		local UsernameFromId = require(ReplicatedStorage.Shared.Modules.UsernameFromId)
		local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
		local ClientAtoms = require(ReplicatedStorage.Shared.Modules.ClientAtoms)
		local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)

		local mouse = LocalPlayer:GetMouse()

		local v = {
			Units = workspace:WaitForChild("ClientUnits"),
			Towers = workspace:WaitForChild("Towers"),
			Enemies = workspace:WaitForChild("NPCs")
		}

		local v2 = {
			Spring = function()
				local lighting = game.Lighting
				local map = workspace:WaitForChild("Map")
				local environment = map:WaitForChild("Environment")
				local flowers = environment:WaitForChild("Flowers")
				local portal = environment:WaitForChild("Portal")

				portal.PortalEffect.ParticleEmitter.Enabled = false
				portal.PortalEffect.Attachment.Bolts.Enabled = false
				portal.PortalEffect.Attachment.Fire.Enabled = false

				for _, instance in pairs(flowers:GetChildren()) do
					local number = Random.new():NextNumber(3, 6)

					TweenService:Create(
						instance,
						TweenInfo.new(number, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
						{
							CFrame = instance.CFrame + Vector3.new(0, 4, 0),
							Transparency = 0
						}
					):Play()
				end

				TweenService:Create(lighting, TweenInfo.new(10, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
					ClockTime = 14
				}):Play()

				TweenService:Create(
					portal.PortalEffect.Decal,
					TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					{ Transparency = 1 }
				):Play()

				for _, part in pairs(map:GetDescendants()) do
					if not (part:IsA("BasePart") and part.Material == Enum.Material.Sand and part.Color == Color3.fromRGB(231, 231, 236)) then
						continue
					end

					local clone = part:Clone()
					clone.Material = Enum.Material.Grass
					clone.Color = Color3.fromRGB(96, 209, 76)
					clone.CFrame = part.CFrame * CFrame.new(0, -0.001, 0)
					clone.Parent = part.Parent

					TweenService:Create(part, TweenInfo.new(10, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
						Transparency = 1
					}):Play()
				end
			end
		}

		Network.Channel("SPECIAL_EFFECTS"):On("Effect", function(p, ...)
			local v3 = v2[p]

			if v3 then
				v3(...)
			end
		end)

		Network.Channel("SPECIAL_EFFECTS"):On("Cash", function(items, p)
			for _, item in pairs(items) do
				local humanoidRootPart = item.Character:FindFirstChild("HumanoidRootPart")

				if not humanoidRootPart then
					continue
				end

				local v3 = humanoidRootPart.CFrame * CFrame.new(
					humanoidRootPart.Size.X / 2 * Random.new():NextNumber(-1, 1),
					humanoidRootPart.Size.Y / 2 * Random.new():NextNumber(-1, 1),
					humanoidRootPart.Size.Z / 2 * Random.new():NextNumber(-1, 1)
				)

				EffectsController.Cash(p, v3.p)
			end
		end)

		local function clickedClonedTower()
			if not Charm.untracked(ClientAtoms.cloneTowerAtom).selected then
				return
			end

			ClientAtoms.cloneTowerAtom(function(p)
				local clone = tbl.clone(p)
				clone.isCloning = true
				return clone
			end)
		end

		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude

		local function castRay(flag: boolean?, p: number?, p2)
			local v3 = raycastParams
			v3.FilterDescendantsInstances = p2 and { p2 } or {}
			local v4

			if p2 then
				local currentCamera = workspace.CurrentCamera
				local viewportSize = currentCamera.ViewportSize
				v4 = currentCamera:ViewportPointToRay(viewportSize.X / 2, viewportSize.Y / 2)
			else
				v4 = LocalPlayer:GetMouse().UnitRay
			end

			while true do
				local v5 = nil
				local raycastResult = workspace:Raycast(v4.Origin, v4.Direction * 500, v3)

				if raycastResult then
					local instance = raycastResult.Instance
					local v6 = instance.Name == "Hitbox"

					if instance.Transparency == 1 and not (v6 or instance:HasTag("CanHitRay")) then
						v3:AddToFilter(raycastResult.Instance)
					else
						local v7 = not (flag or p2 or ClientAtoms.cloneTowerAtom().enabled)
							and TooltipStore.getModelTooltip(instance)

						if v7 then
							return raycastResult, "Custom", v7
						end

						for k, ancestor in v do
							if
								(not flag or k == "Towers")
								and (not p2 or k == "Enemies")
								and raycastResult.Instance:IsDescendantOf(ancestor)
							then
								v5 = k
								break
							end
						end

						if v5 and (v5 ~= "Enemies" or not v6 or instance:HasTag("CanHitRay")) then
							return raycastResult, v5
						end

						v3:AddToFilter(raycastResult.Instance)
					end
				end

				if not raycastResult then
					return raycastResult, v5
				end
			end
		end

		local function getModelRootFromInstance(model)
			if model:IsA("Model") then
				return model
			end

			while true do
				model = model.Parent

				if
					model
					and model:IsA("Model")
					and (model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("RootPart"))
					and not model:GetAttribute("Ignore")
				then
					return model
				end

				if not model then
					return nil
				end
			end
		end

		local v3 = false
		local v4 = nil

		local function updateStore(tooltipType: string, state)
			local state2 = TooltipStore.getState()
			local position = TooltipStore.getPosition()
			local v5

			if state.tooltipPosition == nil then
				v5 = false
			else
				v5 = state.tooltipPosition ~= position
			end

			if
				state2.tooltipType ~= tooltipType
				or v5
				or state.tooltipValue
				and state2.tooltipValue
				and not tbl.deepCompare(state.tooltipValue, state2.tooltipValue)
			then
				state.tooltipType = tooltipType
				TooltipStore.update(state)
			end

			v3 = true
		end

		local v5 = {
			Units = function(p)
				local model = p.Model

				local v5 = model:FindFirstChild("RootPointer")
					and UnitReplicator.GetNPCFromFolder(model:FindFirstChild("RootPointer").Value)

				if not v5 then
					return
				end

				if not v5.Health then
					v5.Replicator:RefreshValueObjects(v5)
				end

				local defense = v5.Defense or 0

				if defense ~= 0 then
					defense ..= "%"
				end

				local name = v5.Name
				local ownerName = v5.OwnerName
				name = ownerName and ownerName ~= "" and ownerName .. "'s " .. name or name

				local v6 = { tooltipPosition = p.Position, tooltipValue = 0 }
				local tooltipValue = {
					Name = name,
					Health = v5.Health,
					MaxHealth = v5.MaxHealth,
					TimeLeft = 0,
					MaxTimeLeft = 0,
					Shield = 0,
					Model = 0,
					IsEnemy = false,
					NoHealth = 0,
					Detections = 0,
					Stats = 0
				}
				local timeLeft

				if v5.Lifespan and v5.MaxLifespan then
					timeLeft = v5.MaxLifespan - (ServerTicks.getTime() - v5.Lifespan)
				end

				tooltipValue.TimeLeft = timeLeft

				tooltipValue.MaxTimeLeft = v5.MaxLifespan
				tooltipValue.Shield = v5.Shield or 0
				tooltipValue.Model = model

				tooltipValue.NoHealth = v5.NoHealth
				local hidden

				if v5.StatusEffectRenderer then
					hidden = v5.StatusEffectRenderer:has(Enum2.StatusEffect.HiddenDetection) or false
				else
					hidden = false
				end

				local lead

				if v5.StatusEffectRenderer then
					lead = v5.StatusEffectRenderer:has(Enum2.StatusEffect.LeadDetection) or false
				else
					lead = false
				end

				local flying

				if v5.StatusEffectRenderer then
					flying = v5.StatusEffectRenderer:has(Enum2.StatusEffect.FlyingDetection) or false
				else
					flying = false
				end

				local freezeImmune

				if v5.StatusEffectRenderer then
					freezeImmune = v5.StatusEffectRenderer:has(Enum2.StatusEffect.FreezeImmune) or false
				else
					freezeImmune = false
				end

				tooltipValue.Detections = {
					Hidden = hidden,
					Lead = lead,
					Flying = flying,
					FreezeImmune = freezeImmune
				}

				tooltipValue.Stats = {
					Damage = v5.Damage,
					ExplosionDamage = v5.ExplosionDamage,
					Cooldown = v5.Cooldown,
					Range = v5.Range,
					Defense = defense
				}
				v6.tooltipValue = tooltipValue
				updateStore("Health", v6)
			end,
			Enemies = function(p)
				local model = p.Model

				local npc = NPCReplicator.GetNPCFromFolder(model:WaitForChild("RootPointer").Value)

				if not npc then
					return
				end

				if not npc.Health then
					npc.Replicator:RefreshValueObjects(npc)
				end

				local name = npc.Name
				local ownerName = npc.OwnerName
				name = ownerName and ownerName ~= "" and ownerName .. "'s " .. name or name

				local defense = npc.Defense or 0

				if defense ~= 0 then
					defense ..= "%"
				end

				local v5 = npc.StatusEffectRenderer:get(Enum2.StatusEffect.Bleed)
				local v6 = npc.StatusEffectRenderer:get(Enum2.StatusEffect.Bees)

				local v7 = npc.StatusEffectRenderer:get(Enum2.StatusEffect.Weakness)
				local value = v7 and v7.value or 0

				local v8 = npc.StatusEffectRenderer:get(Enum2.StatusEffect.MechWeakness)
				local value2 = v8 and v8.value or 0

				local v9 = { tooltipPosition = p.Position, tooltipValue = 0 }
				local tooltipValue = {
					Name = name,
					Health = npc.Health,
					MaxHealth = npc.MaxHealth,
					Shield = npc.Shield or 0,
					Model = model,
					IsEnemy = true,
					Detections = {
						Hidden = npc.StatusEffectRenderer:has(Enum2.StatusEffect.Hidden),
						Lead = npc.StatusEffectRenderer:has(Enum2.StatusEffect.Lead),
						Flying = npc.StatusEffectRenderer:has(Enum2.StatusEffect.Flying),
						Boss = npc.StatusEffectRenderer:has(Enum2.StatusEffect.Boss),
						Ghost = npc.StatusEffectRenderer:has(Enum2.StatusEffect.Ghost),
						Slowed = npc.StatusEffectRenderer:has(Enum2.StatusEffect.Slimed) or npc.StatusEffectRenderer:has(Enum2.StatusEffect.Slow),
						EnergyImmune = npc.StatusEffectRenderer:has(Enum2.StatusEffect.EnergyImmune),
						FireImmune = npc.StatusEffectRenderer:has(Enum2.StatusEffect.FireImmune),
						FreezeImmune = npc.StatusEffectRenderer:has(Enum2.StatusEffect.FreezeImmune),
						StunImmune = npc.StatusEffectRenderer:has(Enum2.StatusEffect.StunImmune),
						HealthRegen = npc.StatusEffectRenderer:has(Enum2.StatusEffect.HealthRegen),
						Slime = npc.StatusEffectRenderer:has(Enum2.StatusEffect.Slime),
						Nimble = npc.StatusEffectRenderer:has(Enum2.StatusEffect.Nimble),
						Bloated = npc.StatusEffectRenderer:has(Enum2.StatusEffect.Bloated),
						Tank = npc.StatusEffectRenderer:has(Enum2.StatusEffect.Tank),
						Aggro = npc.StatusEffectRenderer:has(Enum2.StatusEffect.Aggro),
						MoltenCorpse = npc.StatusEffectRenderer:has(Enum2.StatusEffect.MoltenCorpse),
						Ignore = npc.StatusEffectRenderer:has(Enum2.StatusEffect.Ignore),
						Blessed = npc.StatusEffectRenderer:has(Enum2.StatusEffect.Blessed),
						HiddenExposed = npc.StatusEffectRenderer:has(Enum2.StatusEffect.HiddenExposed),
						Neuralyzed = npc.StatusEffectRenderer:has(Enum2.StatusEffect.Neuralyzed)
					},
					Stats = 0
				}
				local weakness

				if value > 0 then
					weakness = `{-value}%`
				end

				local mechWeakness

				if value2 > 0 then
					mechWeakness = `{-value2}%`
				end

				tooltipValue.Stats = {
					Defense = defense,
					Weakness = weakness,
					MechWeakness = mechWeakness,
					Bleed = v5 and `x {v5.stacks}` or nil,
					Bee = v6 and `x {v6.stacks}` or nil
				}
				v9.tooltipValue = tooltipValue
				updateStore("Health", v9)

				if v4 ~= model then
					LegacyMiddleware:RunFunction(Enum2.HookType.OnEnemyHovered, nil, function()
						return npc
					end)

					v4 = model
				end
			end,
			Towers = function(p)
				local model = p.Model

				local towerByModel = TowerReplicator.getTowerByModel(model)

				if not towerByModel then
					return
				end

				local resolved = TowerDisplayName.resolve(towerByModel.Name, towerByModel, model)

				local ownerId = towerByModel.OwnerId
				local owner

				if ownerId ~= LocalPlayer.UserId then
					owner = towerByModel.OwnerName or UsernameFromId(ownerId)
				end

				updateStore("Tower", {
					tooltipPosition = p.Position,
					tooltipValue = {
						Name = resolved,
						Level = towerByModel.Upgrade,
						Owner = owner,
						Model = model,
						Ammo = towerByModel.Ammo,
						MaxAmmo = towerByModel.MaxAmmo
					}
				})
			end
		}

		local function cleanTowerCloneState()
			local towerAtom = ClientAtoms.cloneTowerAtom()

			if towerAtom.enabled and towerAtom.selected then
				ClientAtoms.cloneTowerAtom(function(p)
					local clone = tbl.clone(p)

					clone.selected = nil
					UserInputService.MouseIcon = ""

					return clone
				end)
			end
		end

		Scheduler.add("UserInput", RunService.Heartbeat, function()
			debug.profilebegin("MouseHoverGui")
			v3 = false

			if ClientAtoms.towerSelectorAtom().enabled then
				updateStore("None", {})
				return
			end

			if EnemySelectionCursorController.isActive() then
				updateStore("None", {})
				return
			end

			local state = CrosshairStore.getState()
			local forcedModel = state.enabled and state.forcedModel or nil

			local v6, v7, v8 = castRay(nil, nil, forcedModel)

			local instance = v6 and v6.Instance
			local position = v6 and v6.Position

			if v8 then
				updateStore(v8.tooltipType, {
					tooltipPosition = UDim2.fromOffset(mouse.X + 10, mouse.Y),
					tooltipValue = v8.tooltipValue
				})
			elseif instance and position and v7 then
				if v5[v7] then
					if instance:IsA("BasePart") and instance.Name == "GridPart" then
						updateStore("None", {})

						debug.profileend()

						return
					else
						local v9 = v5[v7]
						local state2 = TooltipStore.getState()

						local towerAtom = ClientAtoms.cloneTowerAtom()

						if v9 then
							local modelRootFromInstance = getModelRootFromInstance(instance)

							if modelRootFromInstance then
								if towerAtom.enabled then
									if v9 == v5.Towers then
										ClientAtoms.cloneTowerAtom(function(data)
											local clone = tbl.clone(data)
											local towerByModel = TowerReplicator.getTowerByModel(modelRootFromInstance)
											local allowHolograms = data.allowHolograms == true

											local v10 = (towerByModel and (towerByModel.OwnerId or towerByModel.Replicator:Get("OwnerId"))) == LocalPlayer.UserId
											local v11 = data.ownedTowersOnly ~= true or v10

											local v12 = false

											if towerByModel and type(data.dontSelectList) == "table" then
												local name = towerByModel.State and towerByModel.State.Name
													or towerByModel.Name

												if type(name) == "string" then
													for k, dontSelect in data.dontSelectList do
														if
															type(k) == "number" and dontSelect == name
															or type(k) == "string" and k == name and dontSelect == true
														then
															v12 = true
															break
														end
													end
												end
											end

											if
												towerByModel
												and towerByModel.Model ~= data.dontSelectModel
												and towerByModel.Name ~= data.dontSelect
												and not v12
												and v11
												and (allowHolograms or not towerByModel.Replicator:Get(Enum2.StatusEffect.Hologram))
											then
												clone.selected = towerByModel
											else
												clone.selected = nil
											end

											UserInputService.MouseIcon = clone.selected
												and "rbxasset://textures/Cursors/KeyboardMouse/ArrowCursor.png"
												or ""

											return clone
										end)
									end

									return
								end

								coroutine.wrap(v9)({
									Model = modelRootFromInstance,
									Position = UDim2.fromOffset(mouse.X + (forcedModel and 60 or 10), mouse.Y)
								})
							end
						elseif state2.tooltipType ~= "None" then
							updateStore("None", {})
						end
					end
				end
			else
				local towerAtom = ClientAtoms.cloneTowerAtom()

				if towerAtom.enabled and towerAtom.selected then
					ClientAtoms.cloneTowerAtom(function(p)
						local clone = tbl.clone(p)

						clone.selected = nil
						UserInputService.MouseIcon = ""

						return clone
					end)
				end
			end

			if not v3 then
				updateStore("None", {})
			end

			debug.profileend()
		end)

		local lastTime = tick()

		UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if
				gameProcessed
				or (TowerSelectionCursorController.isActive() or EnemySelectionCursorController.isActive())
			then
				return
			end

			local v6

			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				v6 = true
			elseif input.KeyCode == Enum.KeyCode.ButtonR2 then
				v6 = not VRService.VREnabled
			else
				v6 = false
			end

			if not v6 then
				return
			end

			if ClientAtoms.cloneTowerAtom().enabled == true then
				if not Charm.untracked(ClientAtoms.cloneTowerAtom).selected then
					return
				end

				ClientAtoms.cloneTowerAtom(function(p)
					local clone = tbl.clone(p)
					clone.isCloning = true
					return clone
				end)
			else
				local place

				if NewPlacementController.Active then
					place = NewPlacementController.Place
				elseif PathPlacementCursorController.active then
					place = PathPlacementCursorController.Place
				end

				if place then
					return place:Fire()
				end

				local v7, v8 = castRay(true)

				if v8 == "Towers" then
					local instance = v7 and v7.Instance
					local v9 = instance and getModelRootFromInstance(instance)

					if ClientAtoms.towerSelectorAtom().enabled then
						return
					end

					if v9 and upgradeHandler:getTroopModel() ~= v9 then
						return upgradeHandler:selectTroop(v9, "ScreenGui")
					end
				end

				return upgradeHandler:clearTroop()
			end
		end)

		UserInputService.TouchTapInWorld:Connect(function(_, flag: boolean)
			if flag then
				return
			end

			local v6 = tick() - lastTime < 0.4

			if not v6 then
				lastTime = tick()
			end

			if TowerSelectionCursorController.isActive() or EnemySelectionCursorController.isActive() then
				return
			end

			local place

			if NewPlacementController.Active then
				place = NewPlacementController.Place
			elseif PathPlacementCursorController.active then
				place = PathPlacementCursorController.Place
			end

			if v6 and ClientAtoms.cloneTowerAtom().enabled == true then
				if not Charm.untracked(ClientAtoms.cloneTowerAtom).selected then
					return
				end

				ClientAtoms.cloneTowerAtom(function(p)
					local clone = tbl.clone(p)
					clone.isCloning = true
					return clone
				end)
			else
				if v6 and place then
					return place:Fire()
				end

				local v7, v8 = castRay(true)

				if v8 == "Towers" then
					local instance = v7 and v7.Instance
					local v9 = instance and getModelRootFromInstance(instance)

					if v9 and upgradeHandler:getTroopModel() ~= v9 then
						if ClientAtoms.towerSelectorAtom().enabled then
							return
						end

						return upgradeHandler:selectTroop(v9, "ScreenGui")
					end
				end

				return upgradeHandler:clearTroop()
			end
		end)
	end
}

task.spawn(GameInputController.init)

return GameInputController