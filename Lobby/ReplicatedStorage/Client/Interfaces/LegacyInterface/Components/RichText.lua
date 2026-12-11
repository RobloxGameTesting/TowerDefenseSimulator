local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")

local RichText = require(Shared.UI.Components.RichText)
local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)

local v = {}

Scheduler.add("AnimatedRichText", RunService.Heartbeat, function(p)
	for k in v do
		k:Step(p)
	end
end)

local function readText(text) -- 1 equivalent call inferred from this helper
	return if typeof(text) == "string" then text else "RichText"
end

local function setIfPresent(richTextContainer, p: string, p2) -- 4 equivalent calls inferred from this helper
	if p2 ~= nil then
		richTextContainer[p] = p2
	end
end

return function(data)
	local animated = data.Animated ~= false

	local absoluteSizeChangedConnection = nil

	local richTextContainer = Instance.new("Frame")
	richTextContainer.BackgroundTransparency = 1
	richTextContainer.Name = "RichTextContainer"

	setIfPresent(richTextContainer, "Size", data.Size) -- inferred equivalent call
	setIfPresent(richTextContainer, "AnchorPoint", data.AnchorPoint) -- inferred equivalent call
	setIfPresent(richTextContainer, "Position", data.Position) -- inferred equivalent call
	setIfPresent(richTextContainer, "ZIndex", data.ZIndex) -- inferred equivalent call

	local richText = RichText({
		textScale = 1,
		textSettings = {
			Font = data.Font or "GothamBold"
		},
		animate = animated,
		text = readText(data.Text), -- inferred equivalent call
		Parent = richTextContainer
	})

	if animated then
		v[richText] = true
	else
		absoluteSizeChangedConnection = richTextContainer:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if richText then
				richText:Step(0)
			end
		end)
	end

	richTextContainer.Destroying:Once(function()
		if richText then
			v[richText] = nil
			richText:Destroy()
			richText = nil
		end

		if absoluteSizeChangedConnection then
			absoluteSizeChangedConnection:Disconnect()
			absoluteSizeChangedConnection = nil
		end
	end)

	return richTextContainer
end