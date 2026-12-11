local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local HuntInput = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.HuntComputer.HuntInput)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local useBadges = require(ReplicatedStorage.Client.Interfaces.Hooks.useBadges)
local useFFlag = require(ReplicatedStorage.Client.Interfaces.Hooks.useFFlag)

local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement
local useEffect = React.useEffect
local useMemo = React.useMemo

local channel = NewNetwork.Channel("Hunt")
local CurrentCamera = workspace.CurrentCamera

local function prompt(p)
	return ReactRoblox.createPortal({ createElement("ProximityPrompt", {
			Name = "Interactable",
			ObjectText = "Interact",
			Style = Enum.ProximityPromptStyle.Custom,
			RequiresLineOfSight = false,
			[React.Event.Triggered] = p.onTriggered
		}) }, p.part)
end

local memo = React.memo(function()
	local state, setState = React.useState(false)
	local state2, setState2 = React.useState({})
	local state3, setState3 = React.useState(false)
	local state4, setState4 = React.useState("")

	local v = useFFlag("event.useTestingBadge", true)
	local v2 = useFFlag("event.testBadgeId", 2959399198952876)
	local v3 = useFFlag("event.chainBadgeId", 0)
	local v4 = useFFlag("event.megaBadgeId", 0)
	local v5 = useFFlag("event.objectiveActive", false)

	if not v then
		v2 = v3
	end

	local v6 = useMemo(function()
		return { v4, v2 }
	end, { v2 })

	local v7 = useBadges(v6)
	local v8 = useMemo(function()
		return tbl.reduce(v7, function(p, p2, _)
			if p2 then
				tbl.insert(p, p2)
			end

			return p
		end, {})
	end, { v7 })

	local function createPrompt(instance) -- 2 equivalent calls inferred from this helper
		return createElement(prompt, {
			part = instance,
			onTriggered = function()
				setState(true)

				CurrentCamera.CameraType = Enum.CameraType.Scriptable
				TweenService:Create(CurrentCamera, TweenInfo.new(1), {
					CFrame = CFrame.lookAt(instance.CFrame * CFrame.new(0, 0, -5).Position, instance.Position),
					FieldOfView = 50
				}):Play()

				Lighting.DepthOfField.Enabled = true
				TweenService:Create(Lighting.DepthOfField, TweenInfo.new(1), {
					FarIntensity = 1,
					InFocusRadius = 3,
					NearIntensity = 0.75
				}):Play()

				ViewController:setView("Crate")
			end
		})
	end

	useEffect(function()
		local v9 = {}

		for _, v10 in ipairs(CollectionService:GetTagged("HuntSuperComputer")) do
			local prompt2 = createPrompt(v10) -- inferred equivalent call
			tbl.insert(v9, prompt2)
		end

		setState2(v9)

		local connection = CollectionService:GetInstanceAddedSignal("HuntSuperComputer"):Connect(function(instance)
			local clone = tbl.deepClone(state2)
			local prompt2 = createPrompt(instance) -- inferred equivalent call
			tbl.insert(clone, prompt2)
			setState2(clone)
		end)

		return function()
			connection:Disconnect()
		end
	end, {})

	local element = createElement(HuntInput, {
		uiVisible = state,
		closed = function()
			setState(false)
			Lighting.DepthOfField.Enabled = false
			CurrentCamera.CameraType = Enum.CameraType.Custom
			CurrentCamera.FieldOfView = 70
			ViewController:setView("Hotbar")
		end,
		complete = state3,
		successText = state4,
		entered = function(list: string)
			if #list >= 255 or #list == 0 then
				return false
			end

			local v9, v10 = channel:invokeServer("Submit", list)

			if v9 then
				setState3(true)
				setState4(v10)
			end

			return v9
		end
	})

	if #v8 == 0 or #v8 == #v6 or not (v7[v2] and v5) then
		return nil
	end

	return React.createElement(React.Fragment, nil, {
		Input = element,
		Prompts = createElement(React.Fragment, nil, state2)
	})
end)

return function()
	if workspace.Type.Value == "Lobby" then
		return React.createElement(memo)
	end

	return nil
end