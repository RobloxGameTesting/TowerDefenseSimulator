local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local LocalPlayer = Players.LocalPlayer
local random = Random.new()
local cframe = CFrame.Angles(0, 0, 1.5707963267948966)

local function spin(p: number) -- 4 equivalent calls inferred from this helper
	return CFrame.Angles(-math.rad(p * 30), math.rad(p * 90), (math.rad(p * 40)))
end

local function randomRotation() -- 6 equivalent calls inferred from this helper
	return CFrame.Angles(
		random:NextNumber(-3.141592653589793, 3.141592653589793),
		random:NextNumber(-3.141592653589793, 3.141592653589793),
		random:NextNumber(-3.141592653589793, 3.141592653589793)
	)
end

local function enableEmitters(folder)
	for _, effect in folder:GetDescendants() do
		if effect:IsA("ParticleEmitter") or effect:IsA("Trail") then
			effect.Enabled = true
		end
	end
end

local v = {
	onCash = function(object, p)
		if not p then
			return
		end

		for _ = 1, 4 do
			TimescaleUtilities.Wait(0.1)

			local clone = object.Model.WalmartCube:Clone()
			clone.Parent = workspace
			enableEmitters(clone)
			clone.Transparency = 0
			local v = randomRotation() -- inferred equivalent call
			local v2 = randomRotation() -- inferred equivalent call
			object:_flyToOwner(clone, object.Model.HumanoidRootPart.Position, p, {
				Move = function(position, p2)
					clone.CFrame = CFrame.new(position) * v:Lerp(v2, p2)
					clone.Color = Color3.fromRGB(16, 42, 220):Lerp(Color3.fromRGB(76, 255, 166), p2)
				end,
				OnArrive = function(position)
					local clone2 = object.Model.CollectVFX:Clone()
					clone2.Parent = workspace.Trash
					clone2.Position = position
					EmitterManager.manualEmit(clone2)
					Debris:AddItem(clone2, 3)
				end
			})
		end
	end
}

local v2 = {
	onCash = function(object, p)
		if not p then
			return
		end

		local moneyEffect = object.Model:FindFirstChild("MoneyEffect")

		if moneyEffect then
			EmitterManager.manualEmit(moneyEffect)
		end

		for _ = 1, 4 do
			TimescaleUtilities.Wait(0.1)

			local clone = object.Model.WalmartCube:Clone()
			clone.Parent = workspace
			enableEmitters(clone)
			clone.Transparency = clone:GetAttribute("Transparency") or 0
			local v2 = randomRotation() -- inferred equivalent call
			local v3 = randomRotation() -- inferred equivalent call
			object:_flyToOwner(clone, object.Model.HumanoidRootPart.Position, p, {
				Move = function(position, p2)
					clone.CFrame = CFrame.new(position) * v2:Lerp(v3, p2)
					clone.Color = Color3.fromRGB(220, 189, 16):Lerp(Color3.fromRGB(1, 173, 15), p2)
				end,
				OnArrive = function(position)
					local collectVFX = object.Model:FindFirstChild("CollectVFX")

					if not collectVFX then
						return
					end

					local clone2 = collectVFX:Clone()
					clone2.Parent = workspace.Trash
					clone2.Position = position
					EmitterManager.manualEmit(clone2)
					Debris:AddItem(clone2, 3)
				end
			})
		end
	end
}
return {
	PNG = {
		onUpgrade = function(p, p2)
			task.defer(function()
				for _, descendant in p.Model.Upgrades[tostring(p2)]:GetDescendants() do
					if descendant:IsA("SurfaceGui") then
						descendant.Enabled = true
					end

					if descendant:IsA("BasePart") then
						descendant.Transparency = 0.999
					end
				end
			end)
		end,
		onCash = function(object, p)
			if not p then
				return
			end

			for _ = 1, 4 do
				TimescaleUtilities.Wait(0.1)

				local clone = object.Model.Coin:Clone()
				clone.Parent = workspace
				EmitterManager.manualEmit(clone)
				enableEmitters(clone)

				object:_flyToOwner(clone, object.Model.HumanoidRootPart.Position, p, {
					Move = function(position, p2)
						clone.CFrame = CFrame.new(position) * spin(p2) * cframe -- inferred equivalent call
					end
				})
			end
		end
	},
	["Lemonade Stand"] = {
		onUpgrade = function(p, p2)
			if p2 == 5 then
				p.Model.Upgrades["5"].Stand_Lvl5.Parent = p.Model
			end
		end,
		onCash = function(object, p)
			if not p then
				return
			end

			for _ = 1, 4 do
				TimescaleUtilities.Wait(0.1)

				local clone = object.Model.LemonadeCoin:Clone()
				clone.Parent = workspace
				enableEmitters(clone)
				clone.Cylinder.Transparency = 0

				object:_flyToOwner(clone, object.Model.HumanoidRootPart.Position, p, {
					Move = function(position, p2)
						clone.Cylinder.CFrame = CFrame.new(position) * spin(p2) * cframe -- inferred equivalent call
						clone.EffectPart.Position = clone.Cylinder.Position
					end,
					OnArrive = function(position)
						local clone2 = object.Model.CoinReceive:Clone()
						clone2.Anchored = true
						clone2.Parent = workspace.Trash
						clone2.CFrame = CFrame.new(position)
						EmitterManager.manualEmit(clone2)
						Debris:AddItem(clone2, 3)
					end
				})
			end
		end
	},
	Booth = {
		replacesDefaultCash = true,
		onInitialize = function(object)
			object:_spawn(function()
				local playerByUserId = Players:GetPlayerByUserId(object.Replicator:Get("OwnerId"))

				if not playerByUserId then
					return
				end

				local count = object.Replicator:Get("Count")
				local seed = object.Replicator:Get("Seed")

				while not (count and seed) do
					count = object.Replicator:Get("Count")
					seed = object.Replicator:Get("Seed")
					task.wait(1)
				end

				local success, friendsOnline = pcall(LocalPlayer.GetFriendsOnline, LocalPlayer, 50)
				local v3 = count > 1 and success and seed % (#friendsOnline + 1) or 0
				local visitorId = v3 > 1 and friendsOnline[v3].VisitorId or playerByUserId.UserId
				local function getModel(result)
					local success2, result2 = pcall(function()
						return Players:CreateHumanoidModelFromDescription(result, Enum.HumanoidRigType.R6)
					end)

					if success2 then
						return result2
					end

					task.wait(1)
					return getModel(result)
				end

				local success2, result = pcall(function()
					return Players:GetHumanoidDescriptionFromUserId(visitorId)
				end)

				if not (result and success2) then
					result = Instance.new("HumanoidDescription")
				end

				local success3, result2 = pcall(function()
					return Players:CreateHumanoidModelFromDescription(result, Enum.HumanoidRigType.R6)
				end)

				if not success3 then
					task.wait(1)
					result2 = getModel(result)
				end

				result2.Parent = workspace
				result2:ScaleTo(0.272)
				result2:PivotTo(object.Model.fakeCharacter:GetPivot())
				result2.Name = "Character"
				result2.Parent = object.Model

				for _, descendant in result2:GetDescendants() do
					if descendant:IsA("BasePart") then
						descendant.CanCollide = false
					end

					if descendant:IsA("Motor6D") then
						descendant:Destroy()
					end
				end

				for _, child in object.Model.fakeCharacter:GetChildren() do
					child.Transparency = 1

					if not result2:FindFirstChild(child.Name) then
						continue
					end

					local motor6D = Instance.new("Motor6D")
					motor6D.Part0 = child
					motor6D.Part1 = result2[child.Name]
					motor6D.Parent = result2[child.Name]
				end
			end)
		end,
		onCash = function(object, p)
			if not p then
				return
			end

			for _ = 1, 4 do
				TimescaleUtilities.Wait(0.1)

				local clone = ReplicatedStorage.Assets.Effects.Mob.PlsDonate.Coin:Clone()
				clone.Size *= 0.5
				clone.Parent = workspace

				object:_flyToOwner(clone, object.Model.HumanoidRootPart.Position, p, {
					Move = function(position, p2)
						clone.CFrame = CFrame.new(position) * spin(p2) -- inferred equivalent call
					end,
					OnArrive = function(position)
						local collectSound = object.Model:FindFirstChild("CollectSound")

						if not (collectSound and object.Model:FindFirstChild("Coin")) then
							return
						end

						local clone2 = object.Model.Coin:Clone()
						clone2.Parent = workspace.Trash
						clone2.CFrame = CFrame.new(position)
						EmitterManager.manualEmit(clone2)

						if collectSound:IsA("Sound") then
							EasySound.Play({
								id = collectSound.SoundId,
								parent = clone2,
								audioGroup = "Towers",
								playbackSpeed = random:NextNumber(0.9, 1.1),
								destroyOnEnd = true
							})
						end

						Debris:AddItem(clone2, 3)
					end
				})
			end
		end
	},
	Discovered = v,
	Cinema = v,
	["Pot Of Gold"] = v2,
	Bunny = v2,
	["Null Soul"] = {
		onInitialize = function(p)
			if not p.FBXModel then
				return
			end

			local animator = p.Model:FindFirstChildWhichIsA("Animator", true)
			local idle = p.Model.Animations:FindFirstChild("Idle")

			if animator and idle then
				Animation.new({
					Track = idle,
					Target = animator,
					IgnorePriority = true,
					IsPersistent = true,
					Preload = true,
					Properties = { Looped = true }
				}):Play()
			end
		end,
		onUpgrade = function(p, p2)
			local root = p.Model.PrimaryPart:WaitForChild("Root")
			local ambient = p.Model.PrimaryPart:WaitForChild("Ambient")
			EmitterManager.toggle(root, true)

			if p2 == 0 then
				EasySound.Play({
					id = ambient.SoundId,
					parent = root,
					looped = true,
					volume = 0.25,
					soundGroupName = "Towers",
					timeScaled = true
				})
			end
		end,
		onCash = function(object, p)
			if not p then
				return
			end

			for _ = 1, 4 do
				TimescaleUtilities.Wait(0.1)
				local clone

				if object:GetLevel() == 5 then
					clone = object.Model.Soul_Lvl5:Clone()
				else
					clone = object.Model.Soul:Clone()
				end

				clone.Parent = workspace

				for _, descendant in clone:GetDescendants() do
					if descendant:IsA("ParticleEmitter") or descendant:IsA("Trail") then
						descendant.Enabled = true
					end

					if descendant:IsA("BasePart") then
						TweenService:Create(descendant, TweenInfo.new(0.5), {
							Transparency = descendant:GetAttribute("Transparency") or 0
						}):Play()
					end
				end

				local v3 = randomRotation() -- inferred equivalent call
				local v4 = randomRotation() -- inferred equivalent call
				object:_flyToOwner(clone, object.Model.PrimaryPart.Position, p, {
					Move = function(position, p2)
						clone:PivotTo(CFrame.new(position) * v3:Lerp(v4, p2))
					end,
					OnArrive = function(position)
						local clone2

						if object:GetLevel() == 5 then
							clone2 = object.Model.CollectVFX_Lvl5:Clone()
						else
							clone2 = object.Model.CollectVFX:Clone()
						end

						clone2.Parent = workspace.Trash
						clone2.Position = position
						EmitterManager.manualEmit(clone2)
						Debris:AddItem(clone2, 3)
					end
				})
			end
		end
	},
	Crab = {
		replacesDefaultCash = true,
		onCash = function(object, p)
			local v3 = object.Upgrade >= 5 and "MaxCrabFarmMoney" or "CrabFarmMoney"
			EmitterManager.manualEmit(object.Model[v3])

			if not p then
				return
			end

			local rootPart = object.Model:FindFirstChild("RootPart") or object.Model.HumanoidRootPart
			local clone = ReplicatedStorage.Assets.Effects.Mob.PlsDonate.Coin:Clone()
			clone.Size *= 0.25
			clone.Parent = workspace

			object:_flyToOwner(clone, rootPart.Position, p, {
				Move = function(position, p2)
					clone.CFrame = CFrame.new(position) * spin(p2) -- inferred equivalent call
				end,
				OnArrive = function(position)
					local collectSound = rootPart:FindFirstChild("CollectSound")

					if not collectSound then
						return
					end

					local crabSoundAttachment = Instance.new("Attachment")
					crabSoundAttachment.Name = "CrabSoundAttachment"
					crabSoundAttachment.WorldCFrame = CFrame.new(position)
					crabSoundAttachment.Parent = workspace.Terrain

					EmitterManager.Emit("CrabFarmCollect", crabSoundAttachment.WorldCFrame, 1.5)

					if collectSound:IsA("Sound") then
						EasySound.Play({
							id = collectSound.SoundId,
							parent = crabSoundAttachment,
							audioGroup = "Towers",
							playbackSpeed = random:NextNumber(0.9, 1.1),
							destroyOnEnd = true
						})
					end

					Debris:AddItem(crabSoundAttachment, 3)
				end
			})
		end
	}
}