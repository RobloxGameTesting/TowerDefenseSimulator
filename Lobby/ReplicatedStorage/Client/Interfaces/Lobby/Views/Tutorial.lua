local ReplicatedStorage = game:GetService("ReplicatedStorage")

local useFFlag = require(ReplicatedStorage.Client.Interfaces.Hooks.useFFlag)
local useViewEnabled = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewEnabled)

local CutSceneController = require(ReplicatedStorage.Client.Controllers.Shared.CutSceneController)

local Network = require(ReplicatedStorage.Shared.Modules.Network)
local channel = Network.Channel("Tutorial")

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)

local React = require(ReplicatedStorage.Shared.UI.React)

local function showTutorialError(p)
	warn(`Failed to start the tutorial: {p}`)
	Notification.Create({
		Text = "Error occurred while trying to start tutorial. Please try again later.",
		Color = Color3.fromRGB(255, 0, 0)
	})
end

local function startTutorialFlow(callback)
	local flag = false
	local v = nil

	local function continueAfterIntro()
		if flag then
			return
		end

		local success, result = pcall(function()
			return channel:InvokeServer("CompleteIntro")
		end)

		if not success then
			showTutorialError(result)
			return
		end

		if result then
			local success2, result2 = pcall(function()
				return channel:InvokeServer("Start")
			end)

			if not (success2 and result2) then
				showTutorialError(success2 and "Tutorial start request was rejected" or result2)
				return
			end
		end

		callback("Hotbar")
	end

	task.spawn(function()
		local success, result = pcall(function()
			return channel:InvokeServer("ShouldPlayIntro")
		end)

		if flag then
			return
		end

		if not success then
			showTutorialError(result)
			return
		end

		if not result then
			continueAfterIntro()
			return
		end

		v = CutSceneController.PlayStoryLocal(0, 1)
		v:andThen(continueAfterIntro):catch(function(p)
			if not flag then
				showTutorialError(p)
			end
		end)
	end)

	return function()
		flag = true

		if v then
			v:cancel()
		end
	end
end

local function updateTutorialFlow(flag: boolean, flag2: boolean, callback)
	if not flag then
		return
	end

	if not flag2 then
		return startTutorialFlow(callback)
	end

	task.defer(callback, "Hotbar")
end

local function TutorialView(): nil
	local enabled, v = useViewEnabled("Tutorial")
	local v2 = useFFlag("tutorial.disabled", false, { enabled = enabled })

	React.useEffect(function()
		return updateTutorialFlow(enabled, v2, v)
	end, { enabled, v2 })

	return nil
end

return TutorialView