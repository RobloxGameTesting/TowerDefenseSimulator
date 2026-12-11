local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local legacyInterface = ReplicatedStorage:WaitForChild("Client").Interfaces.LegacyInterface

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ViewController = require(legacyInterface.Controllers.ViewController)

local v = workspace:WaitForChild("Type").Value == "Lobby" and {
		"Hotbar",
		"Matchmaking",
		"Portal",
		"Prompt"
	}
	or { "Matchmaking", "Prompt" }

local LegacyInterface = { Views = {} }

function LegacyInterface:createPrompts()
	local function createPrompt(view: string, part, promptAttachment)
		local proximityPrompt = Instance.new("ProximityPrompt")
		proximityPrompt.RequiresLineOfSight = false
		proximityPrompt.MaxActivationDistance = 10
		proximityPrompt.HoldDuration = 0.1
		proximityPrompt.ObjectText = "Open " .. view
		proximityPrompt.Style = Enum.ProximityPromptStyle.Custom

		local triggeredConnection = proximityPrompt.Triggered:Connect(function(player)
			if player ~= LocalPlayer then
				return
			end

			ViewController:setView(view)
		end)

		proximityPrompt.Destroying:Connect(function()
			triggeredConnection:Disconnect()
		end)

		proximityPrompt.Parent = promptAttachment or part

		return proximityPrompt
	end

	local function attachToView(part)
		local view = part:GetAttribute("View")
		local offset = part:GetAttribute("Offset")

		if not (view and part:IsA("BasePart")) then
			return
		end

		local promptAttachment = Instance.new("Attachment")
		promptAttachment.Name = "PromptAttachment"
		promptAttachment.Position = offset or Vector3.new(0, 5, 0)
		promptAttachment.Parent = part

		createPrompt(view, part, promptAttachment)

		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
	end

	CollectionService:GetInstanceAddedSignal("UI_PROMPT"):Connect(attachToView)

	for _, v2 in pairs(CollectionService:GetTagged("UI_PROMPT")) do
		attachToView(v2)
	end
end

function LegacyInterface:init()
	local interface = Instance.new("ScreenGui")
	interface.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	interface.ResetOnSpawn = false
	interface.Name = "Interface"
	interface.DisplayOrder = 2000
	interface.Parent = PlayerGui

	local root = Instance.new("Frame")
	root.BackgroundTransparency = 1
	root.Name = "Root"
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, 0.5)
	root.Size = UDim2.fromScale(1, 1)
	root.Parent = interface

	for _, moduleScript in ipairs(script.Controllers:GetChildren()) do
		if not moduleScript:IsA("ModuleScript") then
			continue
		end

		local module = require(moduleScript)

		if module.init then
			module:init()
		end
	end

	for _, childName in ipairs(v) do
		local child = script:FindFirstChild(childName)
		local views = child and child:FindFirstChild("Views")
		local child2 = views and views:FindFirstChild(childName)

		if not (childName ~= "Hotbar" and (GameState.GameMode ~= "PVP" or childName ~= "Inventory") and child2) then
			continue
		end

		local success, result = pcall(function()
			return assert(require(child2))({ Root = root })
		end)

		if success then
			local parent

			if childName == "Prompt" then
				parent = interface
			else
				parent = root
			end

			result.Parent = parent
			result.Name = childName

			self.Views[childName] = { Component = result, View = child2 }
		else
			warn(string.format("Error occured while loading view %q: %s", child2:GetFullName(), result))
		end
	end

	if table.find(v, "Hotbar") then
		local currency = script.Hotbar.Views.Currency
		local success, result = pcall(function()
			return assert(require(currency))({})
		end)

		if success then
			result.Parent = root
		else
			warn(string.format("Error occured while loading view %q: %s", currency:GetFullName(), result))
		end
	end

	self:createPrompts()
end

return LegacyInterface