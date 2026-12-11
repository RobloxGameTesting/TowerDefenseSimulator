local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ClientAtoms = require(ReplicatedStorage.Shared.Modules.ClientAtoms)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)

local PathPlacementCursorController = require(ReplicatedStorage.Client.Controllers.Game.PathPlacementCursorController)
local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)

local SharedControllerFunctions = require(ReplicatedStorage.Client.Modules.SharedControllerFunctions)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local AudioUtil = require(ReplicatedStorage.Shared.Modules.AudioUtil)
local CatRom = require(ReplicatedStorage.Shared.Modules.CatRom)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameRules = require(ReplicatedStorage.Shared.Modules.GameRules)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
local SharedGameConstants = require(ReplicatedStorage.Shared.Modules.SharedGameConstants)
local Sift = require(ReplicatedStorage.Packages.Sift)

local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)
local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local HackerAssets = ReplicatedStorage.Assets.HackerAssets

local function watchValue(clickedAtom, fn)
	local v = nil
	local v2 = false
	local flag = false
	local heartbeatConnection = nil

	local function disconnect()
		flag = true

		if heartbeatConnection then
			heartbeatConnection:Disconnect()
		end
	end

	local function update()
		if flag then
			return
		end

		local v3 = clickedAtom()

		if v2 and v3 == v then
			return
		end

		v2 = true
		v = v3
		fn(v3, disconnect)
	end

	task.defer(update)
	heartbeatConnection = RunService.Heartbeat:Connect(update)

	return disconnect
end

local v = {
	Default = 1,
	["Camera Operator"] = 1,
	Fallen = 0.6,
	Triumphant = 0.6,
	["Reindeer Mech"] = 1,
	["Pool Day"] = 1,
	Plushie = 1
}

local v2 = {
	Default = function(instance)
		return {
			Beam = {
				["0"] = {
					id = 139641729362294,
					parent = instance.PrimaryPart,
					looped = true,
					volume = 0.3,
					soundGroupName = "Towers"
				}
			},
			Drone = {
				id = 78429066268308,
				looped = true,
				volume = 0.3,
				soundGroupName = "Towers",
				emitter = {
					RollOffMaxDistance = 35,
					RollOffMinDistance = 6,
					RollOffMode = Enum.RollOffMode.InverseTapered
				}
			},
			Static = {
				id = 71067900135403,
				looped = true,
				volume = 0.8,
				soundGroupName = "Towers",
				emitter = {
					RollOffMaxDistance = 25,
					RollOffMinDistance = 6,
					RollOffMode = Enum.RollOffMode.InverseTapered
				}
			},
			Convert = { id = 78215271275872, volume = 0.3, soundGroupName = "Towers" },
			TowerSpawn = { id = 72300358731924, volume = 0.9, soundGroupName = "Towers" },
			Levels = {
				["0"] = {
					phone = {
						id = 79639094922428,
						parent = instance.PrimaryPart,
						looped = true,
						volume = 0.16,
						emitter = {
							RollOffMaxDistance = 18,
							RollOffMinDistance = 6,
							RollOffMode = Enum.RollOffMode.InverseTapered
						},
						soundGroupName = "Towers"
					}
				},
				["5a"] = {
					wrist = {
						id = 83642289299486,
						parent = instance.PrimaryPart,
						looped = true,
						volume = 0.16,
						emitter = {
							RollOffMaxDistance = 18,
							RollOffMinDistance = 6,
							RollOffMode = Enum.RollOffMode.InverseTapered
						},
						soundGroupName = "Towers"
					}
				},
				["5b"] = {
					wrist = {
						id = 103961456640115,
						parent = instance.PrimaryPart,
						looped = true,
						volume = 0.16,
						emitter = {
							RollOffMaxDistance = 18,
							RollOffMinDistance = 6,
							RollOffMode = Enum.RollOffMode.InverseTapered
						},
						soundGroupName = "Towers"
					}
				}
			}
		}
	end,
	Fallen = function(instance)
		return {
			Beam = {
				["0"] = {
					id = 131598497404223,
					parent = instance.PrimaryPart,
					looped = true,
					volume = 0.3,
					soundGroupName = "Towers"
				}
			},
			Drone = {
				id = 78587634279834,
				looped = true,
				volume = 0.3,
				soundGroupName = "Towers",
				emitter = {
					RollOffMaxDistance = 35,
					RollOffMinDistance = 6,
					RollOffMode = Enum.RollOffMode.InverseTapered
				}
			},
			Static = {
				id = 71067900135403,
				looped = true,
				volume = 0.8,
				soundGroupName = "Towers",
				emitter = {
					RollOffMaxDistance = 25,
					RollOffMinDistance = 6,
					RollOffMode = Enum.RollOffMode.InverseTapered
				}
			},
			Convert = { id = 139451716470473, volume = 0.3, soundGroupName = "Towers" },
			TowerSpawn = { id = 88275867898676, volume = 0.9, soundGroupName = "Towers" },
			Levels = {
				["0"] = {
					stars = {
						id = 78587634279834,
						parent = instance.PrimaryPart,
						looped = true,
						volume = 0.16,
						emitter = {
							RollOffMaxDistance = 18,
							RollOffMinDistance = 6,
							RollOffMode = Enum.RollOffMode.InverseTapered
						},
						soundGroupName = "Towers"
					}
				}
			}
		}
	end,
	["Reindeer Mech"] = function(instance)
		return {
			Beam = {
				["0"] = {
					id = 96403774525292,
					parent = instance.PrimaryPart,
					looped = true,
					volume = 0.3,
					soundGroupName = "Towers"
				},
				["3"] = {
					id = 82929186711604,
					parent = instance.PrimaryPart,
					looped = true,
					volume = 0.3,
					soundGroupName = "Towers"
				},
				["5a"] = {
					id = 119241559180360,
					parent = instance.PrimaryPart,
					looped = true,
					volume = 0.3,
					soundGroupName = "Towers"
				},
				["5b"] = {
					id = 116674940092005,
					parent = instance.PrimaryPart,
					looped = true,
					volume = 0.3,
					soundGroupName = "Towers"
				}
			},
			Drone = {
				id = 78429066268308,
				looped = true,
				volume = 0.3,
				soundGroupName = "Towers",
				emitter = {
					RollOffMaxDistance = 35,
					RollOffMinDistance = 6,
					RollOffMode = Enum.RollOffMode.InverseTapered
				}
			},
			Static = {
				id = 71067900135403,
				looped = true,
				volume = 0.8,
				soundGroupName = "Towers",
				emitter = {
					RollOffMaxDistance = 25,
					RollOffMinDistance = 6,
					RollOffMode = Enum.RollOffMode.InverseTapered
				}
			},
			Convert = { id = 136190738422478, volume = 0.3, soundGroupName = "Towers" },
			TowerSpawn = { id = 72300358731924, volume = 0.9, soundGroupName = "Towers" }
		}
	end,
	["Camera Operator"] = function(instance)
		return {
			Beam = {
				["0"] = {
					id = 79826033022326,
					parent = instance.PrimaryPart,
					looped = true,
					volume = 0.3,
					soundGroupName = "Towers"
				}
			},
			Drone = {
				id = 78429066268308,
				looped = true,
				volume = 0.3,
				soundGroupName = "Towers",
				emitter = {
					RollOffMaxDistance = 35,
					RollOffMinDistance = 6,
					RollOffMode = Enum.RollOffMode.InverseTapered
				}
			},
			Static = {
				id = 71067900135403,
				looped = true,
				volume = 0.8,
				soundGroupName = "Towers",
				emitter = {
					RollOffMaxDistance = 25,
					RollOffMinDistance = 6,
					RollOffMode = Enum.RollOffMode.InverseTapered
				}
			},
			Convert = { id = 78215271275872, volume = 0.3, soundGroupName = "Towers" },
			TowerSpawn = { id = 72300358731924, volume = 0.9, soundGroupName = "Towers" },
			Levels = {
				["5b"] = {
					phone = {
						id = 79639094922428,
						parent = instance.PrimaryPart,
						looped = true,
						volume = 0.16,
						emitter = {
							RollOffMaxDistance = 18,
							RollOffMinDistance = 6,
							RollOffMode = Enum.RollOffMode.InverseTapered
						},
						soundGroupName = "Towers"
					}
				}
			}
		}
	end,
	["Pool Day"] = function(instance)
		return {
			Beam = {
				["0"] = {
					id = 133333244329511,
					parent = instance.PrimaryPart,
					looped = true,
					volume = 0.3,
					soundGroupName = "Towers"
				},
				["5a"] = {
					id = 136965139130933,
					parent = instance.PrimaryPart,
					looped = true,
					volume = 0.3,
					soundGroupName = "Towers"
				},
				["5b"] = {
					id = 136965139130933,
					parent = instance.PrimaryPart,
					looped = true,
					volume = 0.3,
					soundGroupName = "Towers"
				}
			},
			Drone = {
				id = 123725627033001,
				looped = true,
				volume = 0.3,
				soundGroupName = "Towers",
				emitter = {
					RollOffMaxDistance = 35,
					RollOffMinDistance = 6,
					RollOffMode = Enum.RollOffMode.InverseTapered
				}
			},
			Static = {
				id = 138796654663847,
				looped = true,
				volume = 0.8,
				soundGroupName = "Towers",
				emitter = {
					RollOffMaxDistance = 25,
					RollOffMinDistance = 6,
					RollOffMode = Enum.RollOffMode.InverseTapered
				}
			},
			Convert = { id = 78767752008021, volume = 0.3, soundGroupName = "Towers" },
			TowerSpawn = { id = 135102143458405, volume = 0.9, soundGroupName = "Towers" },
			Levels = {
				["0"] = {
					phone = {
						id = 92303747784433,
						parent = instance.PrimaryPart,
						looped = true,
						volume = 0.16,
						emitter = {
							RollOffMaxDistance = 18,
							RollOffMinDistance = 6,
							RollOffMode = Enum.RollOffMode.InverseTapered
						},
						soundGroupName = "Towers"
					}
				}
			}
		}
	end
}

v2.Triumphant = v2.Fallen
v2.Plushie = v2.Default

local v3 = {
	Default = function(instance, instance2)
		instance2.Value = 0
		TimescaleUtilities.Delay(0.2, function()
			TweenService:Create(instance2, TweenInfo.new(4, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {
				Value = 1
			}):Play()

			for _, instance3 in instance:GetChildren() do
				if not string.find(instance3.Name, "Prop") then
					continue
				end

				TweenService:Create(instance3, TweenInfo.new(8, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {
					Transparency = 0.3
				}):Play()

				for _, decal in instance3.TailTexture:GetChildren() do
					if decal:IsA("Decal") then
						TweenService:Create(
							decal,
							TweenInfo.new(8, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut),
							{ Transparency = 0.6 }
						):Play()
					end
				end
			end
		end)
	end,
	["Camera Operator"] = function(instance, instance2)
		instance2.Value = 0
		TimescaleUtilities.Delay(0.2, function()
			TweenService:Create(instance2, TweenInfo.new(4, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {
				Value = 1
			}):Play()

			for _, instance3 in instance:GetChildren() do
				if not string.find(instance3.Name, "Prop") then
					continue
				end

				TweenService:Create(instance3, TweenInfo.new(8, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {
					Transparency = 0.3
				}):Play()

				for _, decal in instance3.TailTexture:GetChildren() do
					if decal:IsA("Decal") then
						TweenService:Create(
							decal,
							TweenInfo.new(8, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut),
							{ Transparency = 0.6 }
						):Play()
					end
				end
			end
		end)
	end,
	Fallen = function(_, instance)
		instance.Value = 0
		TweenService:Create(instance, TweenInfo.new(4, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {
			Value = 1
		}):Play()
	end,
	Trumphant = function(_, instance)
		instance.Value = 0
		TweenService:Create(instance, TweenInfo.new(4, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {
			Value = 1
		}):Play()
	end
}

local Animator = {}
Animator.__index = Animator

local function changeTowerCloneAtom(items) -- 5 equivalent calls inferred from this helper
	ClientAtoms.cloneTowerAtom(function(p)
		local clone = tbl.clone(p)

		for k, item in pairs(items) do
			clone[k] = item
		end

		return clone
	end)
end

local function clickedAtom()
	return ClientAtoms.cloneTowerAtom().isCloning
end

function Animator:Initialize()
	local child = HackerAssets:WaitForChild(self.Model.Name)

	self._sounds = {}
	self._levelSounds = {}
	self._activeLevelPlayers = {}

	for k, levelSounds in v2[self.Model.Name](self.Model) do
		if k == "Levels" then
			self._levelSounds = levelSounds
		else
			self._sounds[k] = levelSounds
		end
	end

	self._raycastParams = RaycastParams.new()
	self._raycastParams.FilterType = Enum.RaycastFilterType.Include
	self._raycastParams.FilterDescendantsInstances = {
		workspace:WaitForChild("Ground"),
		workspace:WaitForChild("Cliff"),
		workspace:WaitForChild("Map"),
		workspace.Terrain
	}

	self._cloningMaid = Maid.new()
	self.Executables = {
		ErrorMessage = function(p, text)
			if p ~= game.Players.LocalPlayer then
				return
			end

			Sound("Error"):Play(true)

			Notification.Create({ Text = text, Color = Color3.fromRGB(236, 0, 0) })
		end,
		Drone = function(...)
			self:_playAnimation("Ability")
			self:_drone(...)
		end,
		WireFraud = function(instance)
			if instance and instance.Parent then
				local pivot = instance:GetPivot()
				TimescaleUtilities.Delay(0.15, function()
					local clone = self._assets.CashReward.Part:Clone()
					clone.Parent = workspace.Trash
					clone.CFrame = pivot
					EmitterManager.manualEmit(clone)
					TimescaleUtilities.CleanUp(clone, 3)
				end)
			end
		end,
		Corrupt = function(folder)
			if not (folder and folder.Parent) then
				return
			end

			local merged = Sift.Dictionary.merge(self._sounds.Convert, {
				position = folder:GetPivot().Position
			})

			EasySound.Play(merged)

			for _, child2 in self._assets.Corrupt:GetChildren() do
				local clone = child2:Clone()

				local weldTo = clone:GetAttribute("WeldTo")
				local bone

				if weldTo and folder:FindFirstChild(weldTo) then
					bone = folder[weldTo]
				else
					bone = folder.PrimaryPart
				end

				local feet = clone:FindFirstChild("Feet", true)

				if feet then
					feet.CFrame = folder.PrimaryPart.Node.CFrame
				end

				for _, descendant in folder:GetDescendants() do
					if descendant:IsA("BasePart") then
						descendant.Material = Enum.Material.ForceField
						descendant.Color = self._assets.Beams.Beam:GetAttribute("Color") or Color3.new(1, 1, 1)
						descendant.LocalTransparencyModifier = -2
					elseif descendant:IsA("SurfaceAppearance") then
						descendant:Destroy()
					end
				end

				if not bone then
					continue
				end

				if bone:IsA("Bone") then
					clone.CFrame = bone.WorldCFrame
					local rigidConstraint = Instance.new("RigidConstraint")
					rigidConstraint.Parent = clone
					rigidConstraint.Attachment0 = clone:FindFirstChild("Attachment")
					rigidConstraint.Attachment1 = bone
				else
					clone.CFrame = bone.CFrame
					clone.Parent = bone

					local weldConstraint = Instance.new("WeldConstraint")
					weldConstraint.Part0 = clone
					weldConstraint.Part1 = bone
					weldConstraint.Parent = clone
				end
			end
		end,
		TowerCloneEffect = function(instance)
			local extentsSize = instance:GetExtentsSize()
			local clone = self._assets.TowerClone.Part:Clone()
			clone.Anchored = true
			clone.CanCollide = false
			clone.Parent = workspace.Trash

			clone.Size = extentsSize
			clone.CFrame = instance.PrimaryPart.CFrame
			EmitterManager.manualEmit(clone)

			local merged = Sift.Dictionary.merge(self._sounds.Convert, {
				parent = instance.PrimaryPart
			})

			local v4 = EasySound.Play(merged)

			local merged2 = Sift.Dictionary.merge(self._sounds.Static, {
				parent = instance.PrimaryPart
			})

			local v5 = EasySound.Play(merged2)

			instance.Destroying:Once(function()
				EasySound.Destroy(v4)
				EasySound.Destroy(v5)
			end)
			TimescaleUtilities.CleanUp(clone, 3)
		end
	}

	self.AbilityCallbacks = {
		["Hologram Tower"] = function()
			self:_cancelCloning()

			local towerToClone, towerPosition = self:_getTowerToClone()

			if towerToClone and towerPosition then
				Sound("Place"):Play(true)
				return { towerToClone = towerToClone.Model, towerPosition = towerPosition }
			end

			return nil
		end
	}

	self._beamTargets = {}
	self._beams = {}
	self._assets = {}

	self.Maid:Mark(function()
		for _, beam in self._beams do
			beam:Destroy()
		end
	end)

	local function getAssetsByPathAndLevel(p, p2)
		local assets = {}

		for _, child2 in child:GetChildren() do
			local v4 = nil
			local v5

			if p2 and p2 > 0 then
				v5 = string.char(96 + p2)
			end

			for i = 0, p do
				if v5 and child2:FindFirstChild(`{i}{v5}`) then
					v4 = child2[`{i}{v5}`]
				elseif child2:FindFirstChild((tostring(i))) then
					v4 = child2[tostring(i)]
				end
			end

			if v4 then
				assets[child2.Name] = v4
			end
		end

		return assets
	end

	local function updateModelAssets() -- 2 equivalent calls inferred from this helper
		self._assets = getAssetsByPathAndLevel(self.Upgrade, self.Path)
	end

	local function updateSounds()
		local v4

		if self.Path and self.Path > 0 then
			v4 = string.char(96 + self.Path)
		end

		local upgrade = self.Upgrade

		local previousLevel = `{upgrade}{v4}`

		if v4 == nil then
			previousLevel = tostring(upgrade)
		end

		local currentBeamLevel = self._sounds.Beam[previousLevel] and previousLevel or self._currentBeamLevel or "0"
		local v5 = self._sounds.Beam[currentBeamLevel]

		if
			not self._beamSound
			or self._beamSound and v5 and "rbxassetid://" .. v5.id ~= self._beamSound.AudioContent
		then
			if self._beamSound then
				EasySound.Destroy(self._beamSound)
				self._beamSound = nil
			end

			self._beamSound = EasySound.Create(v5)
			self._currentBeamLevel = currentBeamLevel
		end

		if self._levelSounds[previousLevel] then
			if self._previousLevel then
				for _, activeLevelPlayer in self._activeLevelPlayers do
					activeLevelPlayer:Stop()
					EasySound.Destroy(activeLevelPlayer)
				end
			end

			tbl.clear(self._activeLevelPlayers)

			for _, v6 in self._levelSounds[previousLevel] do
				local v7 = EasySound.Create(v6)
				tbl.insert(self._activeLevelPlayers, v7)

				AudioUtil.playSound(v7)
			end

			self._previousLevel = previousLevel
		end
	end

	updateModelAssets() -- inferred equivalent call
	updateSounds()

	self.Maid:Mark(function()
		EasySound.Destroy(self._beamSound)
		self._beamSound = nil
	end)

	self.OnUpgrade:Connect(function()
		updateModelAssets() -- inferred equivalent call
		updateSounds()

		for _, beam in self._beams do
			beam:Destroy()
		end

		self._beams = {}
		self._beamTargets = {}
	end)

	local folderSet = {}

	local function updateClonedTowers(clonedTowers)
		for _, folder in clonedTowers do
			if folderSet[folder] then
				continue
			end

			folderSet[folder] = true

			local replicatorEntityFromFolder = TagReplicator.getReplicatorEntityFromFolder(folder:WaitForChild("TowerReplicator"))

			if not replicatorEntityFromFolder then
				continue
			end

			local color = getAssetsByPathAndLevel(
					replicatorEntityFromFolder:WaitForState("LevelUsed"),
					replicatorEntityFromFolder:WaitForState("PathUsed")
				).DroneBeams.Model:GetAttribute("Color")
				or Color3.new(1, 1, 1)

			for _, descendant in folder:GetDescendants() do
				if descendant:IsA("BasePart") then
					descendant.Color = color
					descendant.Material = Enum.Material.ForceField
				elseif descendant:IsA("SurfaceAppearance") then
					descendant:Destroy()
				end
			end
		end
	end

	self.Replicator:GetStateChangedSignal("ClonedTowers"):Connect(updateClonedTowers)
	updateClonedTowers(self.Replicator:Get("ClonedTowers") or {})

	self._playingBeam = false

	self:Thread(function()
		local v4 = self:ScanReplace(self.Replicator:Get("MultipleTargets") or {})

		local position = nil

		if #v4 > 0 then
			local model = v4[1]

			if model and model:IsA("Model") and model.PrimaryPart then
				position = model.PrimaryPart.Position
			end
		end

		if position and position ~= Vector3.new(0, 0, 0) then
			local face = self:Face(position, nil, false)
			self.Model.PrimaryPart.CFrame = face
		end

		if #v4 > 0 and not self._playingBeam then
			self._playingBeam = true
			TweenService:Create(
				self._beamSound,
				TweenInfo.new(0.1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				{ Volume = 0.87, PlaybackSpeed = 1 }
			):Play()

			AudioUtil.playSound(self._beamSound)
		elseif #v4 == 0 and self._playingBeam then
			TweenService:Create(
				self._beamSound,
				TweenInfo.new(1.25, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				{ Volume = 0, PlaybackSpeed = 0.1 }
			):Play()
			self._playingBeam = false
		end

		for k in self._beamTargets do
			if tbl.find(v4, k) then
				continue
			end

			self._beamTargets[k] = nil

			if not self._beams[k] then
				continue
			end

			self._beams[k]:Destroy()
			self._beams[k] = nil
		end

		for _, v5 in v4 do
			self._beamTargets[v5] = v5
		end

		self:_updateBeams()
	end)
end

function Animator:_updateBeams()
	for k in self._beamTargets do
		if self._beams[k] then
			continue
		end

		local clone = self._assets.Beams.Beam:Clone()
		clone.Parent = workspace.Trash
		self._beams[k] = clone
	end

	for k, beam in self._beams do
		if not (k.PrimaryPart and k.Parent and beam.Parent and beam.From.Parent) then
			continue
		end

		if not self.UpgradeFolder.BeamStart.Value then
			continue
		end

		beam.From.CFrame = self.UpgradeFolder.BeamStart.Value.WorldCFrame
		beam.To.CFrame = k.PrimaryPart.CFrame
	end
end

function Animator:_playAnimation(p: string, value)
	return self:Animate(p, nil, { value or 0.1 })
end

function Animator:_cancelCloning()
	self._cloningMaid:Sweep()
	self._isCloning = false

	changeTowerCloneAtom({ -- inferred equivalent call
		enabled = false,
		selected = nil,
		dontSelect = nil,
		dontSelectList = {},
		dontSelectModel = nil,
		ownedTowersOnly = false,
		blockOtherAbilities = false,
		allowHolograms = false,
		isCloning = false,
		costPercent = 0
	})

	ClientAtoms.cloneTowerRangeRing({
		position = Vector3.new(0, 0, 0),
		enabled = true,
		range = 0,
		color = Color3.fromRGB(255, 255, 255)
	})

	self:ToggleReposition({ enabled = false, towerData = nil })
end

function Animator:_drone(instance, p)
	local v4 = Maid.new()

	instance.Destroying:Connect(function()
		v4:Sweep()
		v4 = nil
	end)
	local v5 = 0

	local v6 = math.rad((math.random(-360, 360)))
	local v7 = instance.PrimaryPart.CFrame * CFrame.Angles(0, v6, 0)

	local raycastResult = workspace:Raycast(
		self.Model.PrimaryPart.Position + Vector3.new(math.random(-4, 4), 20, math.random(-4, 4)),
		-Vector3.new(0, 100, 0),
		self._raycastParams
	)

	if not raycastResult then
		return
	end

	local clone = self._assets.DroneModel.Model:Clone()

	for _, part in clone:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end

		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
	end

	local extentsSize = clone:GetExtentsSize()
	clone.Parent = workspace.Trash
	clone.PrimaryPart.CFrame = CFrame.new(raycastResult.Position) * CFrame.new(0, extentsSize.Y / 2, 0)

	v4:Mark(clone)

	local v8 = v7:Lerp(clone.PrimaryPart.CFrame * CFrame.new(0, 20, 0), 0.5) + Vector3.new(math.random(-8, 8), 0, math.random(-8, 8))

	local v9 = {
		clone.PrimaryPart.CFrame + Vector3.new(0, 1, 0) * extentsSize.Y / 2,
		clone.PrimaryPart.CFrame + Vector3.new(0, 5, 0),
		v8,
		v7 * CFrame.new(0, 8, 3),
		v7 * CFrame.new(0, instance:GetExtentsSize().Y, 2)
	}

	local v10 = CatRom.new(v9, 0.5, 0)
	local v11 = v10:SolveUniformLength() / p
	local total = 0
	local total2 = 0

	local cframeValue = Instance.new("CFrameValue")
	cframeValue.Value = clone.PrimaryPart.CFrame
	local numberValue = Instance.new("NumberValue")
	numberValue.Value = 1

	if v3[self.Model.Name] then
		v3[self.Model.Name](clone, numberValue)
	end

	local flag = false

	local function droneBeam()
		if flag then
			return
		end

		flag = true

		local clone2 = self._assets.DroneBeams.Model:Clone()
		clone2.Parent = workspace.Trash

		clone2.From.Transparency = 1
		clone2.To.Transparency = 1

		local beamValue = clone.PrimaryPart:FindFirstChild("BeamValue")

		if beamValue and beamValue:IsA("ObjectValue") and beamValue.Value and beamValue.Value:IsA("Attachment") then
			clone2.From.CFrame = beamValue.Value.WorldCFrame
			local rigidConstraint = Instance.new("RigidConstraint")
			rigidConstraint.Parent = clone2.From
			rigidConstraint.Attachment0 = clone2.From:FindFirstChildWhichIsA("Attachment")
			rigidConstraint.Attachment1 = beamValue.Value
			v4:Mark(rigidConstraint)
		else
			clone2.From.CFrame = clone.PrimaryPart.Beam.WorldCFrame
			local weldConstraint = Instance.new("WeldConstraint")
			weldConstraint.Part0 = clone2.From
			weldConstraint.Part1 = clone.PrimaryPart
			weldConstraint.Parent = clone2.From
			v4:Mark(weldConstraint)
		end

		local primaryPart = instance.PrimaryPart
		clone2.To.CFrame = primaryPart.CFrame
		local weldConstraint = Instance.new("WeldConstraint")
		weldConstraint.Part0 = clone2.To
		weldConstraint.Part1 = primaryPart
		weldConstraint.Parent = clone2.To

		v4:Mark(clone2)
		v4:Mark(weldConstraint)
	end

	local v12 = v7 * CFrame.new(0, instance:GetExtentsSize().Y, 2)

	local merged = Sift.Dictionary.merge(self._sounds.Drone, { parent = clone.PrimaryPart })

	local v13 = EasySound.Create(merged)
	v4:Mark(function()
		EasySound.Destroy(v13)
		v13 = nil
	end)

	AudioUtil.playSound(v13)

	local animation = clone:FindFirstChild("Animation")
	local animationController = clone:FindFirstChild("AnimationController")

	if animationController and animation then
		Animation.new({ Track = animation, Target = animationController }):Play()
	end

	local position = clone.PrimaryPart.Position
	local heartbeat = RunService.Heartbeat
	v4:Mark(heartbeat:Connect(function(p2)
		local v14 = p2 * GameState.TimeScale

		total2 += v14 * numberValue.Value
		total += v14 / v11 * numberValue.Value

		if total >= 1 then
			total = 1
			droneBeam()

			v12 = v12:Lerp(
				CFrame.new(
					(instance.PrimaryPart.CFrame * CFrame.new(0, instance:GetExtentsSize().Y, 2) * CFrame.Angles(0, v6, 0)).Position,
					instance.PrimaryPart.CFrame.Position + Vector3.new(0, 2.9, 0)
				),
				v14
			)
		end

		if clone and clone.PrimaryPart and clone.PrimaryPart:FindFirstChild("Props") then
			for _, child in clone.PrimaryPart.Props:GetChildren() do
				child.C0 *= CFrame.Angles(0, math.rad(total2 * 5), 0)
			end
		end

		local v15 = math.noise(total2 * 1, 0, 0) * 0.4
		local v16 = math.noise(0, total2 * 1, 0) * 0.5
		local v17 = math.noise(0, 0, total2 * 1.25) * 0.48

		local v18 = CFrame.new(v15, v16, v17) * CFrame.Angles(-v17 * 0.5, 0, v15 * 0.5)

		local v19 = v10:SolveRotCFrame(total)

		if total >= 1 then
			v19 = v12
		end

		local v20 = position - v19.Position

		local v21 = v19 * CFrame.Angles(-v20.Z * 5, 0, v20.X * 5)

		spr.target(cframeValue, 0.478, 1.25, { Value = v21 })

		position = v19.Position

		if not (clone and clone.PrimaryPart) then
			return
		end

		v5 = ((clone.PrimaryPart.Position - position) / v14).Magnitude * v[self.Model.Name] or 1

		v13.Volume = math.lerp(v13.Volume, math.clamp(v5 / 45, 0, 1), v14 * 2)
		v13.PlaybackSpeed = math.clamp(math.lerp(v13.PlaybackSpeed, v5 / 120 + 0.25, v14 / 1.25), 0, 1.6)

		clone.PrimaryPart.CFrame = cframeValue.Value * v18
	end))

	v4:Mark(cframeValue)
	v4:Mark(numberValue)
end

function Animator:_doPlacement(data)
	local placement = SharedControllerFunctions.getPlacement()

	self._cloningMaid:Mark(function()
		placement:cancel()
	end)

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = { workspace:WaitForChild("Ground"), workspace:WaitForChild("Cliff") }

	local clone = HackerAssets.TowerCloningPlacement:Clone()
	clone.Parent = workspace.Terrain
	self._cloningMaid:Mark(clone)

	local currentPosition = nil
	local total = 0

	local asset = Asset("Troops", data.Name)

	local v4 = data.Model:GetExtentsSize() / 2
	local towerBoundary

	if asset then
		towerBoundary = asset.Properties.BoundarySize or SharedGameConstants.DEFAULT_BOUNDARY_SIZE
	else
		towerBoundary = math.max(v4.X, v4.Z) + 0.2
	end

	clone.CFrame = CFrame.new(PathPlacementCursorController.CurrentPosition)
	self._cloningMaid:Mark(RunService.RenderStepped:Connect(function(dt)
		local v5 = dt * GameState.TimeScale

		total += 90 * v5
		currentPosition = PathPlacementCursorController.CurrentPosition

		clone.CFrame = CFrame.new(currentPosition, (Vector3.new(currentPosition.X, 0, currentPosition.Z))) * CFrame.Angles(1.5707963267948966, math.rad(total), 0) * CFrame.new(0, math.sin((tick())) + 3.5, 0)

		ClientAtoms.cloneTowerRangeRing({
			position = currentPosition,
			enabled = true,
			range = data.Range,
			towerBoundary = towerBoundary,
			color = PathPlacementCursorController.CantPlace and Color3.fromRGB(255, 0, 0) or Color3.fromRGB(255, 255, 255)
		})
	end))

	local v5 = placement:await()
	self:_cancelCloning()

	if v5 then
		return data, currentPosition
	end

	return nil
end

function Animator:_getTowerToClone()
	self._isCloning = true

	ContextActionService:BindAction("CancelCloning" .. self.UID, function()
		self:_cancelCloning()
	end, false, Enum.KeyCode.Q, Enum.KeyCode.ButtonB)

	self._cloningMaid:Mark(function()
		ContextActionService:UnbindAction("CancelCloning" .. self.UID)
	end)

	self:DeselectTowers()

	changeTowerCloneAtom({ -- inferred equivalent call
		enabled = true,
		selected = nil,
		dontSelect = self.Name,
		dontSelectList = { "Star Cannon", "Time Dilator" },
		dontSelectModel = self.Model,
		ownedTowersOnly = false,
		blockOtherAbilities = false,
		allowHolograms = false,
		isCloning = false,
		costPercent = self.Stats.Attributes.CostClone
	})

	local flag = false
	local selected = nil

	local disconnect = watchValue(clickedAtom, function(flag2: boolean, callback)
		if flag2 then
			local towerAtom = ClientAtoms.cloneTowerAtom()
			selected = towerAtom.selected

			if selected == "none" then
				changeTowerCloneAtom({ isCloning = false }) -- inferred equivalent call
			else
				if selected then
					local cash = PlayerReplicator.GetLocalPlayerRaw().Cash
					local v4 = selected.TotalSpent * (towerAtom.costPercent or 100) / 100
					local infiniteCash = GameRules.Get("InfiniteCash")

					if cash < v4 and not infiniteCash then
						Sound("Error"):Play(true)

						Notification.Create({
							Text = "You don't have enough cash to clone this tower!",
							Color = Color3.fromRGB(236, 0, 0)
						})

						changeTowerCloneAtom({ isCloning = false }) -- inferred equivalent call

						flag = true
						callback()
						selected = nil

						return
					end
				end

				flag = true
				callback()
			end
		end
	end)
	self._cloningMaid:Mark(disconnect)

	local v4 = TypedPromise.new(function(callback, _, callback2)
		local renderSteppedConnection = nil

		callback2(function()
			if renderSteppedConnection then
				renderSteppedConnection:Disconnect()
			end
		end)

		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			if flag then
				renderSteppedConnection:Disconnect()
				callback()
			end
		end)
	end)

	self._cloningMaid:Mark(function()
		if v4 then
			v4:cancel()
		end
	end)

	v4:await()

	if flag and selected then
		ContextActionService:UnbindAction("CancelCloning" .. self.UID)

		changeTowerCloneAtom({ enabled = false }) -- inferred equivalent call

		self:ToggleReposition({ enabled = true, towerData = selected })

		return self:_doPlacement(selected)
	end

	if not selected then
		self:_cancelCloning()
	end

	return nil
end

return Animator