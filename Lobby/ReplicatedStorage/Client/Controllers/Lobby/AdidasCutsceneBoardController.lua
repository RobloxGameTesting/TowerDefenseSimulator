local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CutSceneController = require(ReplicatedStorage.Client.Controllers.Shared.CutSceneController)
local Nights = require(ReplicatedStorage.Shared.Data.Nights)
local Sift = require(ReplicatedStorage.Packages.Sift)

local LocalPlayer = Players.LocalPlayer
local nights = LocalPlayer:WaitForChild("Nights")

local color = Color3.new(0, 0, 0)
local color2 = Color3.new(1, 1, 1)

local v = {
	{ name = "ADIDAS_C1", rawId = "AdidasCutscene1" },
	{ name = "ADIDAS_C2", rawId = "AdidasCutscene2" },
	{ name = "ADIDAS_C3", rawId = "AdidasCutscene3" }
}

local v2 = {}

local function getTaggedChild(instance, childName: string, p: string) -- 2 equivalent calls inferred from this helper
	local child = instance:FindFirstChild(childName, true)
	return if child and child.ClassName == p then child else nil
end

local function isNightUnlocked(adidasEvent: string, i: number) -- 1 equivalent call inferred from this helper
	local night = Nights.Nights[adidasEvent]

	if not night then
		return false
	end

	local attribute = nights:GetAttribute(adidasEvent)
	return i < (type(attribute) ~= "number" and 0 or attribute) and Nights.isNightIndexActive(night, i)
end

local function getStringAttribute(instance, attributeName: string) -- 4 equivalent calls inferred from this helper
	local attribute = instance:GetAttribute(attributeName)
	return if type(attribute) == "string" then attribute else nil
end

local function getNumberAttribute(instance, attributeName: string) -- 2 equivalent calls inferred from this helper
	local attribute = instance:GetAttribute(attributeName)
	return if type(attribute) == "number" then attribute else nil
end

local function getPromptText(instance, taggedChild, i: number) -- 1 equivalent call inferred from this helper
	local promptText = getStringAttribute(taggedChild, "DisplayText") -- inferred equivalent call

	if promptText then
		return promptText
	end

	promptText = instance:GetAttribute(`DisplayText{i}`)

	if type(promptText) ~= "string" then
		promptText = nil
	end

	if not promptText then
		promptText = getStringAttribute(instance, "DisplayText") or `Watch Cutscene {i}` -- inferred equivalent call
	end

	return promptText
end

local function getPromptRange(instance, taggedChild) -- 1 equivalent call inferred from this helper
	local promptRange = getNumberAttribute(taggedChild, "Range") or getNumberAttribute(instance, "Range") or 10 -- inferred equivalent call
	return promptRange
end

local function getCutscene(instance, p: number)
	local v3 = v[p]

	if not v3 then
		return nil
	end

	return {
		name = getStringAttribute(instance, "CutsceneName") or v3.name, -- inferred equivalent call
		rawId = getStringAttribute(instance, "CutsceneRawId") or v3.rawId -- inferred equivalent call
	}
end

local function getArticlePrompt(instance)
	local interaction = instance:FindFirstChild("Interaction")

	if interaction and interaction:IsA("ProximityPrompt") then
		return interaction
	end

	return instance:FindFirstChildWhichIsA("ProximityPrompt", true)
end

local function connectPrompt(proximityPrompt, taggedChild, i: number, state)
	if state.prompts[i] == proximityPrompt then
		return
	end

	state.prompts = Sift.Dictionary.merge(state.prompts, { [i] = proximityPrompt })

	local triggeredConnection = proximityPrompt.Triggered:Connect(function(player)
		if player ~= LocalPlayer or not proximityPrompt.Enabled or state.playing then
			return
		end

		local cutscene = getCutscene(taggedChild, i)

		if not cutscene then
			return
		end

		state.playing = true
		CutSceneController.PlayLocal(cutscene.name, cutscene.rawId):catch(warn):finally(function()
			state.playing = false
		end)
	end)

	state.connections = Sift.Array.append(state.connections, triggeredConnection)
end

local function updateBoard(model, p)
	local adidasEvent = model:GetAttribute("AdidasEvent") or "Adidas2026"
	local v3 = false

	for i = 1, model:GetAttribute("ArticleCount") or 3 do
		local nightUnlocked = isNightUnlocked(adidasEvent, i) -- inferred equivalent call
		local taggedChild = getTaggedChild(model, `Article{i}`, "Part") -- inferred equivalent call
		local decal = taggedChild and taggedChild:FindFirstChildOfClass("Decal")
		local taggedChild2 = getTaggedChild(model, `Beam{i}`, "Beam") -- inferred equivalent call
		local proximityPrompt

		if taggedChild then
			proximityPrompt = taggedChild:FindFirstChild("Interaction")

			if not (proximityPrompt and proximityPrompt:IsA("ProximityPrompt")) then
				proximityPrompt = taggedChild:FindFirstChildWhichIsA("ProximityPrompt", true)
			end
		else
			proximityPrompt = taggedChild
		end

		if decal then
			local color3 = if nightUnlocked then color2 else color
			decal.Color3 = color3
		end

		if taggedChild2 then
			local defaultBrightness = taggedChild2:GetAttribute("DefaultBrightness")
			taggedChild2.Brightness = nightUnlocked and (defaultBrightness or 5) or 0
			taggedChild2.Enabled = nightUnlocked
		end

		if proximityPrompt then
			if p then
				connectPrompt(proximityPrompt, taggedChild, i, p)
			end

			proximityPrompt.ObjectText = getPromptText(model, taggedChild, i) -- inferred equivalent call
			proximityPrompt:SetAttribute("BaseText", proximityPrompt.ObjectText)
			proximityPrompt.MaxActivationDistance = getPromptRange(model, taggedChild) -- inferred equivalent call
			proximityPrompt.Enabled = nightUnlocked
		end

		v3 = v3 or nightUnlocked
	end

	local spotLight = model:FindFirstChildWhichIsA("SpotLight", true)

	if spotLight then
		local defaultBrightness = spotLight:GetAttribute("DefaultBrightness")
		spotLight.Brightness = v3 and (defaultBrightness or 6) or 0
	end
end

local function addBoard(model)
	if not model:IsA("Model") or v2[model] then
		return
	end

	local v3 = { connections = {}, prompts = {}, playing = false }

	v2[model] = v3
	table.insert(v3.connections, nights.AttributeChanged:Connect(function(p)
		if p == (model:GetAttribute("AdidasEvent") or "Adidas2026") then
			updateBoard(model, v3)
		end
	end))

	table.insert(v3.connections, model.AttributeChanged:Connect(function()
		updateBoard(model, v3)
	end))

	updateBoard(model, v3)
end

local function removeBoard(p)
	local v3 = v2[p]

	if not v3 then
		return
	end

	for _, connection in v3.connections do
		connection:Disconnect()
	end

	v2[p] = nil
end

CollectionService:GetInstanceAddedSignal("AdidasSign"):Connect(addBoard)
CollectionService:GetInstanceRemovedSignal("AdidasSign"):Connect(removeBoard)

for _, v3 in CollectionService:GetTagged("AdidasSign") do
	task.spawn(addBoard, v3)
end

return true