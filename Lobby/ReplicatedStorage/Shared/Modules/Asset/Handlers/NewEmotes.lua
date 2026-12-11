local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local SoundService = game:GetService("SoundService")

local isServer = RunService:IsServer()
local isRunning = RunService:IsRunning()

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local content = Content("Emote")

local values = {}

local Assets = ReplicatedStorage:WaitForChild("Assets")
local client = Assets:WaitForChild("Effects"):WaitForChild("Client")
local Emotes = SoundService:WaitForChild("Emotes")

local function resolveSound(p) -- 1 equivalent call inferred from this helper
	local selected = p.SoundId

	if selected == nil then
		selected = p.Sound
	end

	if selected == 0 or selected == "0" or selected == "" or selected == "rbxassetid://0" then
		return nil
	end

	return selected
end

return function(p)
	local name = p == "XmasGift" and "Gift" or p

	local v = values[name]

	if v then
		return v
	end

	local emotes = Assets:WaitForChild("Emotes")

	local animator2 = nil
	local module = nil

	local folder = content:FindFirstChild(name)
	local folder2 = folder and emotes:FindFirstChild(name)

	if not (folder and folder2) then
		return nil
	end

	local children = folder2:FindFirstChild("Accessories") and folder2.Accessories:GetChildren() or {}
	local v2, module2

	if folder:IsA("Folder") then
		v2 = require(folder:WaitForChild("Data"))

		local effects = folder:FindFirstChild("Effects")
		module2 = effects and require(effects)

		if isRunning then
			if isServer then
				local child = ServerStorage:WaitForChild("Animators"):WaitForChild("Emotes"):FindFirstChild(name)

				module = child and require(child)
			else
				local animator = folder:FindFirstChild("Animator")

				if animator then
					local success, result = pcall(require, animator)

					if success then
						animator2 = result
					else
						warn(`Failed to load animator for emote {name}: {result}`)
					end
				end
			end
		end
	else
		local effects = folder2:FindFirstChild("Effects")

		v2 = require(folder)
		module2 = effects and require(effects)
	end

	local track = (v2.Track or v2.AnimationId) and Create("Animation", {
		AnimationId = `rbxassetid://{v2.Track or v2.AnimationId}`
	})

	local interaction = v2.Interaction or Enum2.EmoteInteractType.None

	task.defer(function()
		for _, sound in ipairs(folder2:GetDescendants()) do
			if sound:IsA("Sound") then
				sound.SoundGroup = Emotes
			end
		end

		if name == "Firework" then
			local firework = client:WaitForChild("Firework")

			for _, sound in ipairs(firework:GetDescendants()) do
				if sound:IsA("Sound") then
					sound.SoundGroup = Emotes
				end
			end
		end
	end)
	local sound = resolveSound(v2) -- inferred equivalent call
	local merged = tbl.merge({
		Name = name,
		Track = track,
		Interaction = interaction,
		Accessories = children,
		WalkSpeed = v2.WalkSpeed or 0,
		JumpPower = v2.JumpPower or 0,
		Sound = sound,
		Rarity = v2.Rarity or Enum2.SkinRarity.Common,
		Category = v2.Category or Enum2.TowerCategory.Starter,
		Controller = module,
		Animator = animator2,
		Effects = module2
	}, v2)

	merged.Sound = sound

	values[name] = merged
	return merged
end