local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local Cache = require(ReplicatedStorage.Shared.UI.Cache)
local Keybind = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Keybind)
local PromptModal = require(ReplicatedStorage.Client.Interfaces.Universal.Components.PromptModal)
local Reward = require(ReplicatedStorage.Client.Interfaces.Game.Components.Reward)

local Button = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Inventory.Button)
local Spotlight = require(ReplicatedStorage.Client.Interfaces.Game.Components.Spotlight)
local upgradeHandler = require(ReplicatedStorage.Client.Controllers.Game.LegacyGameInterfaceController.Upgrade.upgradeHandler)

local useCache = require(ReplicatedStorage.Client.Interfaces.Hooks.useCache)
local useConfetti = require(ReplicatedStorage.Client.Interfaces.Hooks.useConfetti)
local useDelayedCallback = require(ReplicatedStorage.Client.Interfaces.Hooks.useDelayedCallback)
local useEvent = require(ReplicatedStorage.Client.Interfaces.Hooks.useEvent)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)
local useNetworkEvent = require(ReplicatedStorage.Client.Interfaces.Hooks.useNetworkEvent)
local useOneShot = require(ReplicatedStorage.Client.Interfaces.Hooks.useOneShot)
local usePreferredInput = require(ReplicatedStorage.Client.Interfaces.Hooks.usePreferredInput)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local DialogStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.DialogStore)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local TutorialStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.TutorialStore)
local UpgradesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.UpgradesStore)
local useEffect = React.useEffect
local useMemo = React.useMemo
local useCallback = React.useCallback
local useBinding = React.useBinding
local createElement = React.createElement

local color = Color3.fromRGB(83, 255, 83)
local udim = UDim2.new(1, -15, 1, -50)

local channel = Network.Channel("TutorialFlow")

local function TutorialApp(_)
	local v = ReactCharm.useSignalState(TutorialStore.getState)

	local v2 = useGameStateValue("UpgradesDisabled")
	local v3 = useGameStateValue("Tutorial")
	local v4 = v.SpotlightId ~= nil

	local v5 = tonumber((useCache("Flags.Tutorial", nil))) == tonumber(Enum2.TutorialStage.Start)
	local ref = React.useRef(false)
	local state, setState = React.useState(false)
	local v6 = useSound("Equip")
	local v7 = useSound("Obtain")
	local v8 = usePreferredInput() == Enum.PreferredInput.Gamepad
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)

	local v9 = useCallback(function()
		if ref.current then
			return
		end

		ref.current = true
		task.spawn(function()
			local success, result = pcall(function()
				return channel:InvokeServer("Skip")
			end)

			if not (success and result) then
				ref.current = false
				warn(`Failed to skip the tutorial: {success and "request rejected" or result}`)
			end
		end)
	end, {})

	local function openSkipPrompt()
		if state or ref.current then
			return
		end

		v6()
		setState(true)
	end

	useEffect(function()
		ref2.current = openSkipPrompt
	end)

	local callBack = useCallback(function(flag: boolean)
		if ref3.current then
			task.cancel(ref3.current)
			ref3.current = nil
		end

		if not flag then
			return
		end

		ref3.current = task.delay(1.25, function()
			ref3.current = nil
			ref2.current()
		end)
	end, {})

	useEffect(function()
		return function()
			if ref3.current then
				task.cancel(ref3.current)
			end
		end
	end, {})

	local v10, v11 = useBinding(v.UnlockedTower)

	local v12, v13 = useSpring(0, 1, 10, true)
	local v14, v15 = useOneShot(
		0,
		1,
		TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, true),
		nil,
		true
	)

	local ref5, v16 = useConfetti({
		{
			Amount = 20,
			Direction = -Vector2.yAxis
		}
	})
	local v17 = useSound("GoldenPerks")
	local ref4 = React.useRef(nil)

	local _, setState2 = React.useState(nil)

	useNetworkEvent("TutorialSpotlight", "setSpotlight", function(p: string)
		TutorialStore.setSpotlightId(p)
	end)

	useEffect(function()
		if not v4 then
			return
		end

		StarterGui:SetCore("ResetButtonCallback", false)

		return function()
			StarterGui:SetCore("ResetButtonCallback", true)
		end
	end, { v4 })

	useEffect(function()
		local fn = nil

		local function checkGameState()
			if GameState.Replicator:Get("TutorialReadyPrompt") then
				local guid = HttpService:GenerateGUID(false)
				fn = function()
					DialogStore.remove(guid)
					fn = nil
				end

				DialogStore.add({
					id = guid,
					OverrideSetting = true,
					dialog = {
						Text = "Welcome recruit! Let's get started on teaching you the basics.",
						Speaker = "Commander",
						Emotion = "Default",
						Voice = "rbxassetid://118443819128305",
						Actions = {
							ok = {
								Text = "Ready!",
								Color = Color3.fromRGB(109, 243, 72),
								Clicked = function()
									Network.Channel("TutorialReady"):FireServer("Ready")
									DialogStore.remove(guid)
									fn = nil
								end
							}
						}
					}
				})
			elseif fn then
				fn()
				fn = nil
			end
		end

		local connection = GameState.Replicator:GetStateChangedSignal("TutorialReadyPrompt"):Connect(checkGameState)
		checkGameState()

		return function()
			connection:Disconnect()

			if fn then
				fn()
			end
		end
	end, {})

	useEffect(function()
		local validInstancesOrRef = v.ValidInstancesOrRefs[v.SpotlightId]

		if typeof(validInstancesOrRef) == "table" then
			ref4.current = validInstancesOrRef.current
			setState2(validInstancesOrRef.current)
		else
			ref4.current = validInstancesOrRef
			setState2(validInstancesOrRef)
		end
	end, { v.ValidInstancesOrRefs, v.SpotlightId })

	useEffect(function()
		if v2 then
			upgradeHandler:clearTroop()
		end

		UpgradesStore.setDisabled(v2)
	end, { v2 })

	local v18 = useMemo(function()
		return Cache("Equipped.Troops")
	end, {})

	useDelayedCallback(5, useCallback(function()
		TutorialStore.setUnlockedTower(nil)
		v13(0)
	end, {}), { v.UnlockedTower ~= nil })
	useEvent(v18.Updated, function(list, list2)
		if not v3 or ref.current then
			return
		end

		local item = list[#list]

		if item == nil or #list <= (list2 and #list2 or 1e999) then
			return
		end

		TutorialStore.setUnlockedTower(item)
		v11(item)

		v13(1)
		v17()
		v16(true)
		v15()
	end)

	local element = createElement(Reward, {
		Tower = v10:getValue(),
		Visible = v.UnlockedTower ~= nil,
		Type = "Tower",
		Size = UDim2.fromScale(0.5, 0.5)
	}, {
		uIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
			AspectRatio = 1,
			DominantAxis = Enum.DominantAxis.Height
		})
	})

	if not v3 then
		return nil
	end

	local v19 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1
	}

	local children = {
		Spotlight = createElement(Spotlight, {
			rootRef = ref4,
			visible = v.SpotlightId ~= nil
		}),
		SkipKeybind = 0,
		SkipButton = 0,
		SkipPrompt = 0,
		TextContainer = 0,
		rewardContainer = 0
	}
	local skipKeybind

	if v5 and v8 and not state then
		skipKeybind = createElement(Keybind, {
			Key = Enum.KeyCode.ButtonX,
			ActionText = "Hold to skip",
			CallBack = callBack,
			AnchorPoint = Vector2.new(1, 1),
			Position = udim
		})
	end

	children.SkipKeybind = skipKeybind
	local skipButton

	if v5 and not v8 then
		skipButton = createElement(Button, {
			anchorPoint = Vector2.new(1, 1),
			automaticSize = Enum.AutomaticSize.None,
			color = color,
			dontScale = true,
			dontUseRatio = true,
			holdTime = 1.25,
			position = udim,
			size = UDim2.fromOffset(200, 48),
			text = "HOLD TO SKIP",
			textSize = 18,
			onClick = openSkipPrompt
		})
	end

	children.SkipButton = skipButton
	local skipPrompt

	if v5 then
		skipPrompt = createElement(PromptModal, {
			actions = {
				{
					key = "skip",
					color = color,
					onClick = function()
						setState(false)
						v7()
						v9()
					end,
					text = "Skip"
				},
				{
					key = "cancel",
					color = Color3.fromRGB(39, 39, 39),
					onClick = function()
						setState(false)
					end,
					text = "Cancel"
				}
			},
			description = "You'll return to the lobby with the tutorial rewards.",
			subject = "Skip Tutorial?",
			visible = state
		})
	end

	children.SkipPrompt = skipPrompt

	children.TextContainer = createElement("TextLabel", {
		FontFace = Font.new(
			"rbxasset://fonts/families/GothamSSm.json",
			Enum.FontWeight.ExtraBold,
			Enum.FontStyle.Normal
		),
		Text = "You've been given a new tower!",
		TextColor3 = v14:map(function(p)
			return Color3.fromRGB(255, 255, 255):Lerp(Color3.fromRGB(240, 229, 82), p)
		end),
		TextSize = 24,
		TextScaled = true,
		TextWrapped = false,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Position = UDim2.fromScale(0.5, 0.4),
		Size = v12:map(function(p)
			return UDim2.fromScale(0.125, 0.05):Lerp(UDim2.fromScale(0.25, 0.1), p)
		end),
		TextTransparency = v12:map(function(p)
			return 1 - p
		end),
		ref = ref5
	}, {
		uIStroke = createElement("UIStroke", {
			LineJoinMode = Enum.LineJoinMode.Miter,
			Thickness = 2,
			Transparency = v12:map(function(p)
				return (math.clamp(1 - p + 0.5, 0, 1))
			end)
		})
	})

	children.rewardContainer = createElement(
		"Frame",
		{
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0.1),
			Size = UDim2.fromScale(1, 0.25),
			BackgroundTransparency = 1
		},
		{
			listLayout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center
			}),
			towerReward = element
		}
	)
	return createElement("Frame", v19, children)
end

return function(p)
	p.setDisplayOrder(9999999)
	p.setIgnoreGuiInset(true)

	return createElement(function()
		if useGameStateValue("Tutorial") then
			return createElement(TutorialApp)
		end

		return nil
	end)
end