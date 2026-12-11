local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local Promise = require(ReplicatedStorage.Shared.Modules.Promise)

local UGCAnimated = {}
UGCAnimated.__index = UGCAnimated

local v = {}

local function getProductInfo(p: number)
	for _ = 1, 3 do
		local v2, productInfo = Promise.new(function(callback)
			callback((MarketplaceService:GetProductInfo(p, Enum.InfoType.Asset)))
		end):await()

		if v2 and productInfo then
			return productInfo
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

function UGCAnimated.new(instance)
	local item = instance:FindFirstChild("Item")
	local object = setmetatable({
		Model = instance,
		Item = item,
		_originalCFrame = item:GetPivot(),
		_timePassed = math.random(-3, 6) * math.random()
	}, UGCAnimated)

	v[object] = instance

	local productId = instance:GetAttribute("ProductId")

	if productId and productId > 0 then
		object:_setupPrompt(productId)
	end

	instance:GetAttributeChangedSignal("ProductId"):Connect(function()
		local productId2 = instance:GetAttribute("ProductId")

		if productId2 and productId2 > 0 then
			object:_setupPrompt(productId2)
		elseif object._prompt then
			object._prompt.Enabled = false
		end
	end)
end

function UGCAnimated:_setupPrompt(p: number)
	local item = self.Item or self.Model

	if not self._prompt then
		local proximityPrompt = Instance.new("ProximityPrompt")
		proximityPrompt.Parent = item
		proximityPrompt.Enabled = false
		self._prompt = proximityPrompt

		local function fn(p2)
			if p2 ~= LocalPlayer then
				return
			end

			local productId = self.Model:GetAttribute("ProductId")

			if not productId or productId < 1 then
				return
			end

			MarketplaceService:PromptPurchase(LocalPlayer, productId)
		end

		proximityPrompt.Triggered:Connect(debounce(fn)) -- inferred equivalent call
	end

	task.spawn(function()
		local productInfo = getProductInfo(p)

		if not productInfo then
			return
		end

		local prompt = self._prompt
		prompt.Enabled = true
		prompt.ObjectText = string.format("Buy %s", productInfo.Name)

		local priceInRobux = productInfo.PriceInRobux

		if priceInRobux and priceInRobux > 0 then
			prompt.ActionText = string.format("%d R$", priceInRobux)
		else
			prompt.ActionText = "Off-sale"
		end
	end)
end

function UGCAnimated:Destroy()
	v[self] = nil

	if self._prompt then
		self._prompt:Destroy()
		self._prompt = nil
	end
end

RunService.RenderStepped:Connect(function(dt)
	for k in v do
		local item = k.Item

		k._timePassed += dt
		item:PivotTo(k._originalCFrame * CFrame.new(0, math.sin(k._timePassed) * 0.2, 0) * CFrame.Angles(0, k._timePassed * 0.5 % 6.283185307179586, 0))
	end
end)

return UGCAnimated