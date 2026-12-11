local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ClientAtoms = require(ReplicatedStorage.Shared.Modules.ClientAtoms)
local ElevatorController = require(ReplicatedStorage.Client.Controllers.Lobby.ElevatorController)
local PartyStore = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.PartyStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local ViewStateStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.ViewStateStore)

local module = require("../Components/Elevator/interface/CreateElevator")
local module2 = require("../Components/Elevator/interface/ElevatorControls")
local module3 = require("../Utility/ElevatorFlow")
local module4 = require("../Components/NewMatchmaking/StoryModeElevatorWindow")

local useAtom = require(ReplicatedStorage.Client.Interfaces.Hooks.useAtom)
local useAttributes = require(ReplicatedStorage.Client.Interfaces.Hooks.useAttributes)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)

local createElement = React.createElement
local useCallback = React.useCallback
local useState = React.useState
local useEffect = React.useEffect

local function ElevatorView(props)
	local isReady = useAtom(ElevatorController.selectReady)

	local state, setState = useState({ 1 })

	local state2, setState2 = useState(1)
	local state3, setState3 = useState(nil)

	local v = useSound("Click")

	local onReady = useCallback(function(p: number, p2: number, p3: number)
		v()
		ElevatorController.configureStoryMission(p, p2, p3)
	end, { v })

	local onToggleReady = useCallback(function()
		v()
		ElevatorController.toggleReady()
	end, {})

	local v2 = useAttributes(props.elevator)

	local v3 = v2.LeaderUserId == Players.LocalPlayer.UserId

	local initialized = v2.Initialized == true
	local v4 = v2.Type == "story"

	local onCreate = useCallback(function()
		v()

		if v4 then
			setState3(props.elevator)
		else
			ElevatorController.create(state2)
		end
	end, { v4, v, props.elevator, state2 })

	local v5 = useCharmSelector(PartyStore.getState, function(p)
		return p.party
	end)

	local onSetSize = useCallback(function(p: number)
		v()
		setState2(p)
	end, {})

	local v6 = useCallback(function()
		v()
		ElevatorController.leave()
	end, {})

	local setupStep = module3.getSetupStep(v3, initialized, v4, state3 == props.elevator)
	local v7 = setupStep == "story"
	useEffect(function()
		local setDisplayOrder = props.setDisplayOrder
		local setIgnoreGuiInset = props.setIgnoreGuiInset

		if setDisplayOrder then
			setDisplayOrder(v7 and 101 or 0)
		end

		if setIgnoreGuiInset then
			setIgnoreGuiInset(v7)
		end

		ViewStateStore.setBlur(v7 and 20 or 0)

		return function()
			if setDisplayOrder then
				setDisplayOrder(0)
			end

			if setIgnoreGuiInset then
				setIgnoreGuiInset(false)
			end

			ViewStateStore.setBlur(0)
		end
	end, { v7 })

	useEffect(function()
		if initialized or not v3 then
			return
		end

		local sizes = ElevatorController.getSizes()

		setState(sizes)
		setState2((math.max(unpack(sizes))))
	end, { v3, initialized })

	local fragment = React.Fragment
	local create

	if setupStep == "partySize" then
		create = createElement(module, {
			size = state2,
			sizes = state,
			onSetSize = onSetSize,
			onCreate = onCreate,
			onLeave = v6
		}) or nil
	end

	local story

	if v7 then
		story = createElement(
				"Frame",
				{
					BackgroundColor3 = Color3.fromRGB(0, 0, 0),
					BackgroundTransparency = 0.5,
					BorderSizePixel = 0,
					Size = UDim2.fromScale(1, 1)
				},
				{
					window = createElement(module4, {
						Visible = true,
						PartySize = state2,
						StoryMaxChapter = v2.StoryMaxChapter,
						OnReady = onReady,
						Close = v6
					})
				}
			)
			or nil
	end

	return createElement(fragment, {}, {
		create = create,
		story = story,
		controls = setupStep == "controls" and createElement(module2, {
			ready = v2.Ready,
			size = v2.Players or 1,
			isReady = isReady,
			onToggleReady = onToggleReady,
			canLeave = v3 or not v5,
			onLeave = v6
		})
	})
end

return function(p)
	local elevator = useAtom(ClientAtoms.elevatorAtom)

	return elevator and createElement(ElevatorView, {
		elevator = elevator,
		setDisplayOrder = p and p.setDisplayOrder,
		setIgnoreGuiInset = p and p.setIgnoreGuiInset
	})
end