local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local Client = ReplicatedStorage:WaitForChild("Client")

local Promise = require(ReplicatedStorage.Shared.Modules.Promise)

require(Client.Interfaces.LegacyInterface.Controllers.ViewController)

local Purchase = {}
Purchase.__index = Purchase

local _ = { AlreadyOwned = 1, Success = 2, Failed = 3 }

local v = {
	[8] = "HatAccessory",
	[41] = "HairAccessory",
	[42] = "FaceAccessory",
	[43] = "NeckAccessory",
	[44] = "ShoulderAccessory",
	[45] = "FrontAccessory",
	[46] = "BackAccessory",
	[47] = "WaistAccessory"
}

local function createBlankDescription(character)
	local lowerTorso = character:WaitForChild("LowerTorso")
	local humanoidDescription = Instance.new("HumanoidDescription")

	for _, v2 in ipairs({
		"HeadColor",
		"LeftArmColor",
		"LeftLegColor",
		"RightArmColor",
		"RightLegColor",
		"TorsoColor"
	}) do
		humanoidDescription[v2] = lowerTorso.Color
	end

	return humanoidDescription
end

local function promptPurchase(accessory, accessoryType, character)
	local humanoid = character:FindFirstChild("Humanoid")

	if not humanoid then
		return
	end

	local appliedDescription = humanoid:GetAppliedDescription()
	local parts = appliedDescription[accessoryType]:split(",")
	table.insert(parts, accessory)
	appliedDescription[accessoryType] = table.concat(parts, ",")

	local v2, v3 = Promise.new(function(callback)
		local promptPurchaseFinishedConnection = nil
		promptPurchaseFinishedConnection = MarketplaceService.PromptPurchaseFinished:Connect(function(p, p2, p3)
			if p == LocalPlayer and accessory == p2 then
				promptPurchaseFinishedConnection:Disconnect()
				callback(p3)
			end
		end)

		MarketplaceService:PromptPurchase(LocalPlayer, accessory)
	end):await()
	return if v2 and v3 then 2 else 3
end

local function getAccessoryInfo(accessory: number)
	for _ = 1, 3 do
		local v2, accessoryInfo = Promise.new(function(callback)
			callback((MarketplaceService:GetProductInfo(accessory, Enum.InfoType.Asset)))
		end):await()

		if v2 and accessoryInfo then
			return accessoryInfo
		end

		task.wait(1)
	end
end

local flag = false
local function debounce(fn) -- 1 equivalent call inferred from this helper
	return function(...)
		if flag then
			return
		end

		flag = true
		local success, result = pcall(fn, ...)
		flag = false
		return assert(success, result)
	end
end

function Purchase.new(instance)
	local character = instance:FindFirstChild("Character")

	if not character then
		return nil
	end

	local object = setmetatable(
		{
			_model = instance,
			_character = character,
			_description = createBlankDescription(character),
			_accessory = 0
		},
		Purchase
	)

	local humanoid = object._character:FindFirstChildOfClass("Humanoid")

	if humanoid then
		humanoid:Destroy()
	end

	local proximityPrompt = Instance.new("ProximityPrompt")
	proximityPrompt.Parent = object._character

	local humanoid2 = Instance.new("Humanoid")
	humanoid2.Parent = object._character

	proximityPrompt.Enabled = false
	humanoid2.DisplayDistanceType = "None"
	humanoid2.HealthDisplayDistance = "None"

	object._prompt = proximityPrompt
	object._humanoid = humanoid2
	object._animator = Instance.new("Animator")
	object._animator.Parent = humanoid2
	object._animation = nil

	object:init()

	return object
end

function Purchase:Destroy()
	if self._animation then
		self._animation:Destroy()
		self._animation = nil
	end

	self._animator:Destroy()
	setmetatable(self, nil)
end

function Purchase:init()
	local function applyAccessory() -- 1 equivalent call inferred from this helper
		local accessory = self._model:GetAttribute("Accessory") or 0

		if accessory < 1 then
			return
		end

		self:UpdateAppearance(accessory)
	end

	applyAccessory() -- inferred equivalent call
	self._model:GetAttributeChangedSignal("Accessory"):Connect(applyAccessory)
	local function fn(player)
		if player ~= LocalPlayer or self._accessory < 1 or not self._accessoryType or not player.Character then
			return
		end

		promptPurchase(self._accessory, self._accessoryType, player.Character)
	end

	self._prompt.Triggered:Connect(debounce(fn)) -- inferred equivalent call
end

function Purchase:UpdateAppearance(accessory: number)
	self._accessory = accessory

	if self._thread then
		task.cancel(self._thread)
	end

	self._thread = task.spawn(function()
		local accessoryInfo = getAccessoryInfo(accessory)

		if self._accessory ~= accessory then
			return
		end

		local accessoryType = v[accessoryInfo.AssetTypeId or 0]

		if not accessoryType then
			warn(`Asset {accessory} does not fit accessory types`)
			return
		end

		self._accessoryType = accessoryType

		local description = self._description
		description[accessoryType] = accessory

		self._character.Humanoid:ApplyDescription(description)

		local priceInRobux = accessoryInfo.PriceInRobux
		local prompt = self._prompt
		prompt.Enabled = true
		prompt.ObjectText = string.format("Buy %s", accessoryInfo.Name)

		if priceInRobux and priceInRobux > 0 then
			prompt.ActionText = string.format("%d R$", priceInRobux)
		else
			prompt.ActionText = "Off-sale"
		end

		self._thread = nil
	end)
end

return Purchase