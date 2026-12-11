local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local ShrineBillboard = require(ReplicatedStorage.Client.Interfaces.Game.Components.ShrineBillboard)

local v = {
	"Active",
	"Activated",
	"Completed",
	"DurationWaves",
	"RemainingWaves",
	"RewardAmount",
	"RewardCurrencyType",
	"RewardLabel",
	"ShrineName"
}

local function getNumberAttribute(instance, attributeName: string, p: number) -- 3 equivalent calls inferred from this helper
	local attribute = instance:GetAttribute(attributeName)

	return if typeof(attribute) == "number" then attribute else p
end

local function getStringAttribute(instance, attributeName: string, name: string) -- 3 equivalent calls inferred from this helper
	local attribute = instance:GetAttribute(attributeName)

	if typeof(attribute) == "string" and attribute ~= "" then
		return attribute
	end

	return name
end

local function getPrimaryPart(instance) -- 2 equivalent calls inferred from this helper
	if instance.PrimaryPart then
		return instance.PrimaryPart
	end

	return instance:FindFirstChildWhichIsA("BasePart", true)
end

local function waitForShrinePrompt(instance, fn)
	local v2 = os.clock() + 5
	local shrinePrompt = instance:FindFirstChild("ShrinePrompt", true)

	while
		not (shrinePrompt and shrinePrompt:IsA("ProximityPrompt"))
		and instance.Parent
		and os.clock() < v2
		and not fn()
	do
		task.wait()
		shrinePrompt = instance:FindFirstChild("ShrinePrompt", true)
	end

	if fn() then
		return nil
	end

	if shrinePrompt and shrinePrompt:IsA("ProximityPrompt") then
		return shrinePrompt
	end

	return nil
end

local function getUiContainer(instance, p)
	if p.Parent and p.Parent:IsA("Attachment") then
		return p.Parent
	end

	local primaryPart = getPrimaryPart(instance) -- inferred equivalent call
	local promptAtt = primaryPart and primaryPart:FindFirstChild("PromptAtt")

	if promptAtt and promptAtt:IsA("Attachment") then
		return promptAtt
	end

	return primaryPart
end

local function createShrineBillboardGui(attachment) -- 1 equivalent call inferred from this helper
	local progressUI = Instance.new("BillboardGui")
	progressUI.Name = "ProgressUI"
	progressUI.AlwaysOnTop = false
	progressUI.ClipsDescendants = true
	progressUI.Enabled = true
	progressUI.LightInfluence = 0
	progressUI.MaxDistance = 1e999
	progressUI.Size = UDim2.fromScale(3, 3)
	progressUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	progressUI.Parent = attachment
	progressUI.StudsOffsetWorldSpace = Vector3.new(0, 3.5, 0)

	return progressUI
end

local function getShrineUiProps(instance, promptShown: boolean, animationVersion: number)
	local completed = instance:GetAttribute("Completed") == true
	local v2 = instance:GetAttribute("Activated") == true or instance:GetAttribute("Active") == true
	local durationWaves = math.max(math.floor(getNumberAttribute(instance, "DurationWaves", 1)), 1) -- inferred equivalent call
	local numberAttribute = getNumberAttribute(instance, "RemainingWaves", durationWaves) -- inferred equivalent call
	return {
		AnimationKey = animationVersion,
		CompletedWaves = math.clamp(
			durationWaves - math.clamp(math.floor(numberAttribute), 0, durationWaves),
			0,
			durationWaves
		),
		DurationWaves = durationWaves,
		Mode = v2 and "Progress" or "Reward",
		RewardAmount = getNumberAttribute(instance, "RewardAmount", 0), -- inferred equivalent call
		RewardCurrencyType = getStringAttribute(instance, "RewardCurrencyType", "Gems"), -- inferred equivalent call
		RewardLabel = getStringAttribute(instance, "RewardLabel", "Gems"), -- inferred equivalent call
		ShrineName = getStringAttribute(instance, "ShrineName", instance.Name), -- inferred equivalent call
		Visible = not completed and (v2 or promptShown)
	}
end

local function renderShrineUi(instance, state)
	if not instance.Parent then
		return
	end

	local shrineUiProps = getShrineUiProps(instance, state.promptShown, state.animationVersion)

	if shrineUiProps.Visible and (state.lastVisible ~= true or state.lastMode ~= shrineUiProps.Mode) then
		state.animationVersion += 1
		shrineUiProps.AnimationKey = state.animationVersion
	end

	state.lastVisible = shrineUiProps.Visible
	state.lastMode = shrineUiProps.Mode
	state.root:render(React.createElement(ShrineBillboard, shrineUiProps))
end

return {
	mount = function(instance)
		local v2 = Maid.new()
		local v3 = false

		local function onDestroying()
			v3 = true
			v2:Sweep()
		end

		task.spawn(function()
			local v4 = waitForShrinePrompt(instance, function()
				return v3
			end)

			if v3 or not (v4 and instance.Parent) then
				return
			end

			local v5 = instance
			local attachment

			if v4.Parent and v4.Parent:IsA("Attachment") then
				attachment = v4.Parent
			else
				local primaryPart = getPrimaryPart(v5) -- inferred equivalent call
				attachment = primaryPart and primaryPart:FindFirstChild("PromptAtt")

				if attachment then
					if not attachment:IsA("Attachment") then
						attachment = primaryPart
					end
				else
					attachment = primaryPart
				end
			end

			if not attachment then
				return
			end

			local progressUI = attachment:FindFirstChild("ProgressUI")

			if progressUI then
				progressUI:Destroy()
			end

			local shrineBillboardGui = createShrineBillboardGui(attachment) -- inferred equivalent call
			local v6 = {
				animationVersion = 0,
				lastMode = nil,
				lastVisible = nil,
				promptShown = false,
				root = ReactRoblox.createRoot(shrineBillboardGui)
			}

			v2:Mark(function()
				v6.root:unmount()
			end)
			v2:Mark(shrineBillboardGui)

			v2:Mark(v4.PromptShown:Connect(function()
				v6.promptShown = true
				renderShrineUi(instance, v6)
			end))

			v2:Mark(v4.PromptHidden:Connect(function()
				v6.promptShown = false
				renderShrineUi(instance, v6)
			end))

			for _, v7 in v do
				v2:Mark(instance:GetAttributeChangedSignal(v7):Connect(function()
					renderShrineUi(instance, v6)
				end))
			end

			v2:Mark(instance.Destroying:Connect(onDestroying))

			renderShrineUi(instance, v6)
		end)

		return onDestroying
	end
}