local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Interfaces = ReplicatedStorage.Client.Interfaces
local Components = Interfaces.Universal.Components
local value = workspace:WaitForChild("Type").Value

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local DialogStore = require(Interfaces.Stores.Shared.DialogStore)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local Promise = require(ReplicatedStorage.Shared.Modules.Promise)
local SettingsController = require(ReplicatedStorage.Client.Controllers.Shared.SettingsController)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local useCharmSelector = require(Interfaces.Hooks.useCharmSelector)
local useReplicatedState = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatedState)
local useTagReplicators = require(ReplicatedStorage.Client.Interfaces.Hooks.useTagReplicators)

local Dialog = require(Components.Dialog)
local React = require(ReplicatedStorage.Shared.UI.React)
local channel = Network.Channel("TutorialFlow")

local createElement = React.createElement
local useRef = React.useRef
local useState = React.useState
local useEffect = React.useEffect
local NewPlacementController, PathPlacementCursorController

if value == "Game" then
	NewPlacementController = require(ReplicatedStorage.Client.Controllers.Game.NewPlacementController)

	PathPlacementCursorController = require(ReplicatedStorage.Client.Controllers.Game.PathPlacementCursorController)
else
	NewPlacementController = nil
	PathPlacementCursorController = nil
end

local function isPlacementActive() -- 2 equivalent calls inferred from this helper
	return NewPlacementController and NewPlacementController.Active == true and true
		or PathPlacementCursorController and PathPlacementCursorController.active == true and true
		or false
end

local function delayPromise(p: number, flag: boolean) -- 1 equivalent call inferred from this helper
	if flag then
		return TimescaleUtilities.DelayPromise(p)
	end

	return Promise.delay(p)
end

local function getSoundLength(voice: number?, flag: boolean?)
	local v = not voice and "" or tostring(voice)
	local v2 = v:match("^%d+$") or v:match("rbxassetid://(%d+)")

	if not v2 then
		return Promise.resolve(0)
	end

	local v3 = flag ~= false
	local create = Create("Sound", {
		Name = "PreloadSound",
		SoundId = `rbxassetid://{v2}`,
		Parent = workspace.CurrentCamera
	})

	local timeLength = create.TimeLength

	if timeLength > 0 then
		create:Destroy()
		return Promise.resolve(timeLength)
	end

	return Promise.new(function(callback, _, callback2)
		local v4 = false
		callback2(function()
			v4 = true
			create:Destroy()
		end)

		while not (create.TimeLength > 0 or v4) do
			if v3 then
				TimescaleUtilities.Wait(1 / 30)
			else
				task.wait(1 / 30)
			end
		end

		timeLength = create.TimeLength

		if not v4 then
			create:Destroy()
			callback(timeLength)
		end
	end)
end

local function DialogView()
	local v = useReplicatedState(useTagReplicators("CurseReplicator")[1], "VotingActive") or false

	local v2 = useCharmSelector(DialogStore.getState, function(list)
		return list[1]
	end)

	local state, setState = useState(SettingsController.Game:Get("Dialog"))
	local state2, setState2 = useState(isPlacementActive()) -- inferred equivalent call
	local v3 = useRef(state2)

	local dialog = v2 and v2.dialog
	local id = v2 and v2.id or ""
	local voice = dialog and dialog.Voice
	local tutorialPrompt = dialog and dialog.TutorialPrompt
	local state3, setState3 = useState(nil)
	local voiceLength

	if state3 and state3.id == id then
		voiceLength = state3.length
	end

	local v4 = state ~= false or v2 and v2.OverrideSetting == true

	local timeScaled = dialog and dialog.TimeScaled ~= false
	local flipped

	if dialog then
		if dialog.Flipped == nil then
			flipped = dialog.Flip
		else
			flipped = dialog.Flipped
		end
	end

	useEffect(function()
		if v4 and tutorialPrompt then
			channel:FireServer("PromptShown", tutorialPrompt)
		end
	end, { id, tutorialPrompt or false, v4 })

	useEffect(function()
		setState(SettingsController.Game:Get("Dialog"))

		local connection = SettingsController.Game:On("Dialog", function(p)
			setState(p)
		end)

		return function()
			connection:Disconnect()
		end
	end, {})

	useEffect(function()
		local function updatePlacementActive() -- 1 equivalent call inferred from this helper
			local placementActive = isPlacementActive() -- inferred equivalent call

			if v3.current == placementActive then
				return
			end

			v3.current = placementActive
			setState2(placementActive)
		end

		updatePlacementActive() -- inferred equivalent call
		local heartbeatConnection = RunService.Heartbeat:Connect(updatePlacementActive)

		return function()
			heartbeatConnection:Disconnect()
		end
	end, {})

	local v5 = useRef(nil)

	if not v5.current or v5.current.id ~= id then
		local current = v5.current
		v5.current = nil

		if current and current.thread then
			current.thread:cancel()
			current.thread = nil
		end

		if v2 and v2.duration and v2.duration ~= 1e999 then
			local thread

			if voice then
				thread = getSoundLength(voice, timeScaled):timeout(3):andThen(function(length)
					setState3({ id = id, length = length })

					return length
				end):catch(function()
					return v2.duration
				end):andThen(function(p)
					return delayPromise(math.max(p, v2.duration), timeScaled)
				end):andThen(function()
					DialogStore.remove(id)
				end)
			else
				thread = delayPromise(v2.duration, timeScaled):andThen(function() -- inferred equivalent call
					DialogStore.remove(id)
				end)
			end

			v5.current = { id = id, thread = thread }
		end
	end

	local v6 = not v

	if not v6 then
		return v6
	end

	local v7 = {
		Visible = v4 and dialog ~= nil,
		DialogId = id,
		Speaker = dialog and dialog.Speaker or "",
		DisplayName = dialog and dialog.DisplayName,
		Emotion = dialog and dialog.Emotion or "",
		Hidden = dialog and dialog.Hidden,
		Text = dialog and dialog.Text or "",
		Flipped = flipped,
		Blip = dialog and dialog.Blip or "Blip",
		Actions = dialog and dialog.Actions,
		RichText = dialog and dialog.RichText,
		Glitch = 0,
		Voice = 0,
		VoiceLength = 0,
		PageDurations = 0,
		DisableSkip = 0,
		TimeScaled = 0,
		OnSkipDialog = 0
	}
	local glitch

	if dialog then
		glitch = dialog.Glitch or false
	else
		glitch = false
	end

	v7.Glitch = glitch
	v7.Voice = voice

	if not voiceLength then
		if v2 then
			voiceLength = not (v2.duration == 1e999) and v2.duration
		else
			voiceLength = v2
		end
	end

	v7.VoiceLength = voiceLength
	v7.PageDurations = dialog and dialog.PageDurations
	v7.DisableSkip = state2
	v7.TimeScaled = timeScaled
	function v7.OnSkipDialog()
		if not v2 then
			return
		end

		DialogStore.remove(id)
	end

	return (createElement(Dialog, v7))
end

return DialogView