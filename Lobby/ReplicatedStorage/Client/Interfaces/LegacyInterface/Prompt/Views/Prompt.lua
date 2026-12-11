local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Client.Interfaces.Stores.Shared
local Controllers = script.Parent.Parent.Parent.Controllers

local Icons = require(script.Parent.Parent.Icons)
local PromptModal = require(ReplicatedStorage.Client.Interfaces.Universal.Components.PromptModal)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local ScreenStore = require(Shared.ScreenStore)
local ViewController = require(Controllers.ViewController)
local ViewStateStore = require(Shared.ViewStateStore)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)

local createElement = React.createElement
local useEffect = React.useEffect

local function asText(value) -- 4 equivalent calls inferred from this helper
	if value == nil then
		return nil
	end

	if type(value) == "string" then
		return value
	end

	return (tostring(value))
end

local function asColor(p) -- 3 equivalent calls inferred from this helper
	return if typeof(p) == "Color3" then p else nil
end

local function asUDim2(p) -- 5 equivalent calls inferred from this helper
	return if typeof(p) == "UDim2" then p else nil
end

local function asVector2(anchorPoint) -- 2 equivalent calls inferred from this helper
	return if typeof(anchorPoint) == "Vector2" then anchorPoint else nil
end

local function resolveIcon(icon) -- 3 equivalent calls inferred from this helper
	if icon == nil then
		return nil
	end

	if type(icon) == "number" then
		return `rbxassetid://{icon}`
	end

	if type(icon) == "string" then
		return Icons[icon] or icon
	end

	return (tostring(icon))
end

local function normalizeActions(buttons)
	local actions = {}

	if type(buttons) ~= "table" then
		return actions
	end

	for i, item in ipairs(buttons) do
		if type(item) ~= "table" then
			continue
		end

		local v = {
			key = `button{i}`,
			text = asText(item.Text), -- inferred equivalent call
			color = asColor(item.Color), -- inferred equivalent call
			textColor = asColor(item.TextColor), -- inferred equivalent call
			textStrokeColor = asColor(item.TextStrokeColor), -- inferred equivalent call
			textStrokeTransparency = 0,
			icon = 0,
			size = 0,
			layoutOrder = 0,
			visible = 0,
			richText = 0,
			onClick = 0
		}
		local textStrokeTransparency

		if type(item.TextStrokeTransparency) == "number" then
			textStrokeTransparency = item.TextStrokeTransparency
		end

		v.textStrokeTransparency = textStrokeTransparency

		v.icon = resolveIcon(item.Icon) -- inferred equivalent call
		v.size = asUDim2(item.Size) -- inferred equivalent call
		local layoutOrder

		if type(item.LayoutOrder) == "number" then
			layoutOrder = item.LayoutOrder
		else
			layoutOrder = i
		end

		v.layoutOrder = layoutOrder

		v.visible = item.Visible ~= false
		v.richText = item.RichText == true
		local onClick

		if type(item.Clicked) == "function" then
			onClick = item.Clicked
		end

		v.onClick = onClick
		actions[i] = v
	end

	return actions
end

local function normalizeStats(stats)
	local stats2 = {}

	if type(stats) ~= "table" then
		return stats2
	end

	for i, item in ipairs(stats) do
		if type(item) ~= "table" then
			continue
		end

		local v = {
			key = `stat{i}`,
			icon = resolveIcon(item.Icon), -- inferred equivalent call
			value = asText(item.Value), -- inferred equivalent call
			size = asUDim2(item.Size), -- inferred equivalent call
			position = asUDim2(item.Position), -- inferred equivalent call
			anchorPoint = asVector2(item.AnchorPoint), -- inferred equivalent call
			layoutOrder = 0
		}
		local layoutOrder

		if type(item.LayoutOrder) == "number" then
			layoutOrder = item.LayoutOrder
		else
			layoutOrder = i
		end

		v.layoutOrder = layoutOrder
		stats2[i] = v
	end

	return stats2
end

local function getPromptScale(deviceType: string?): number -- 1 equivalent call inferred from this helper
	if deviceType == "Phone" then
		return 0.6
	elseif deviceType == "Tablet" then
		return 0.8
	end

	return 1
end

local function syncInputSink(folder, flag: boolean)
	if not folder then
		return
	end

	for _, guiObject in ipairs(folder:GetDescendants()) do
		if not guiObject:IsA("GuiObject") then
			continue
		end

		if flag then
			if guiObject:GetAttribute("InitialActive") == nil then
				guiObject:SetAttribute("InitialActive", guiObject.Active)
			end

			guiObject.Active = false
		elseif guiObject:GetAttribute("InitialActive") ~= nil then
			guiObject.Active = guiObject:GetAttribute("InitialActive")
			guiObject:SetAttribute("InitialActive", nil)
		end
	end
end

local function PromptContainer(p)
	local v = ReactCharm.useSignalState(ScreenStore.getState)
	local v2 = ReactCharm.useSignalState(ViewStateStore.getState)
	local playClick = useSound("Click")

	local prompt = v2.prompts[1]
	local v3 = prompt ~= nil
	useEffect(function()
		syncInputSink(p.inputRoot, v3)

		return function()
			syncInputSink(p.inputRoot, false)
		end
	end, { p.inputRoot, v3 })

	if not prompt then
		return nil
	end

	local v4 = {
		visible = prompt.Visible ~= false,
		noBackground = prompt.NoBackground == true,
		icon = resolveIcon(prompt.Icon), -- inferred equivalent call
		subject = asText(prompt.Subject), -- inferred equivalent call
		description = asText(prompt.Description), -- inferred equivalent call
		actions = normalizeActions(prompt.Buttons),
		stats = normalizeStats(prompt.Stats),
		size = asUDim2(prompt.Size), -- inferred equivalent call
		position = asUDim2(prompt.Position), -- inferred equivalent call
		anchorPoint = asVector2(prompt.AnchorPoint), -- inferred equivalent call
		layoutOrder = 0,
		scale = 0,
		playClick = 0
	}
	local layoutOrder

	if type(prompt.LayoutOrder) == "number" then
		layoutOrder = prompt.LayoutOrder
	end

	v4.layoutOrder = layoutOrder

	v4.scale = getPromptScale(v.deviceType) -- inferred equivalent call
	v4.playClick = playClick
	return createElement(PromptModal, v4)
end

return function(p)
	ViewController:init()

	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromScale(1, 1)

	local root = ReactRoblox.createRoot(frame)
	root:render(createElement(PromptContainer, { inputRoot = p.Root }))

	frame.Destroying:Once(function()
		root:unmount()
	end)

	return frame
end