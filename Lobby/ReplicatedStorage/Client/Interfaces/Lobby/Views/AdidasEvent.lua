local BadgeService = game:GetService("BadgeService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AdidasEventConfig = require(ReplicatedStorage.Client.Interfaces.Lobby.AdidasEventConfig)

local EventSplashScreen = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.EventSplashScreen)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local React = require(ReplicatedStorage.Shared.UI.React)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)
local useViewEnabled = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewEnabled)

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local useCache = require(Hooks.useCache)
local useFFlag = require(Hooks.useFFlag)
local useScale = require(Hooks.useScale)

local createElement = React.createElement
local useCallback = React.useCallback
local useEffect = React.useEffect
local useState = React.useState

local LocalPlayer = Players.LocalPlayer
local channel = Network.Channel("Flags")
local spawnEvent = nil

task.spawn(function()
	spawnEvent = workspace.Spawns:WaitForChild("SpawnEvent")
end)

return function()
	local visible, v = useViewEnabled("EventPrompt")
	local v2 = useFFlag("adidas.event", true)
	local v3, v4 = useCache("Flags", nil)
	local state, setState = useState(false)
	local state2, setState2 = useState(nil)
	local scale = useScale(1.25)

	local completed = AdidasEventConfig.hasCompleted(state2)

	local v5 = state or v3 and v3[AdidasEventConfig.PromptSeenFlag] == true

	local v6 = useCallback(function()
		if v5 then
			return
		end

		setState(true)

		local v6 = not v3 and {} or table.clone(v3)
		v6[AdidasEventConfig.PromptSeenFlag] = true
		v4(v6)

		task.spawn(function()
			local success, result = pcall(function()
				return channel:InvokeServer("Update", AdidasEventConfig.PromptSeenFlag, true)
			end)

			if not success then
				warn("Failed to update Adidas event prompt flag", result)
			end
		end)
	end, { v3, v5 })

	useEffect(function()
		local flag = false

		task.spawn(function()
			local success, result = pcall(function()
				return BadgeService:CheckUserBadgesAsync(LocalPlayer.UserId, AdidasEventConfig.CompletionBadgeIds)
			end)

			if flag then
				return
			end

			if not success then
				warn("Failed to get Adidas event badges", result)
				return
			end

			local set = {}

			for _, v7 in result do
				set[v7] = true
			end

			setState2(set)
		end)

		return function()
			flag = true
		end
	end, {})

	useEffect(function()
		if visible and (not v2 or completed) then
			v("Hotbar")
		end
	end, { visible, v2, completed })

	useEffect(function()
		if v2 and v3 and state2 and not (v5 or completed) then
			v6()
			ViewController:queueView("EventPrompt")
		end
	end, { v2, v3, state2, v5, completed, v6 })

	if v2 and not completed then
		return createElement(EventSplashScreen, {
			Size = UDim2.fromOffset(900, 550),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Title = "Backyard Legends",
			EventThumbnail = 95972374540687,
			EventThumbnailPosition = UDim2.fromScale(0.5, 0.5),
			Visible = visible,
			Scale = scale,
			Objectives = {
				{
					Icon = "rbxassetid://80940287317147",
					Text = "<font size=\"11\">Rise to Stardom</font><font size=\"3\"><br /><br /></font><font size=\"8\" weight=\"800\">Complete the Backyard Legends story line across 3 missions.</font><font size=\"3\"><br /></font>"
				},
				{
					Icon = "rbxassetid://80940287317147",
					Text = "<font size=\"11\">Dream Team</font><font size=\"3\"><br /><br /></font><font size=\"8\" weight=\"800\">Complete quests to earn up to 5 exclusive Adidas skins!</font><font size=\"3\"><br /></font>"
				}
			},
			Buttons = {
				{
					AnchorPoint = Vector2.new(0.5, 0.5),
					Text = "Play Event!",
					Size = UDim2.new(0, 200, 1, 0),
					Position = UDim2.fromScale(0.5, 1.25),
					Color = Color3.fromRGB(10, 220, 80),
					Clicked = function()
						v6()

						if not spawnEvent then
							return
						end

						v("Loading")
						LocalPlayer:RequestStreamAroundAsync(spawnEvent.Position, 3)
						LocalPlayer.Character:PivotTo(spawnEvent.CFrame + Vector3.new(0, 5, 0))
						v("Hotbar")
					end
				},
				{
					AnchorPoint = Vector2.new(0.5, 0.5),
					Text = "Skip",
					Size = UDim2.new(0, 200, 1, 0),
					Position = UDim2.fromScale(0.5, 1.25),
					Color = Color3.fromRGB(229, 40, 40),
					Clicked = function()
						v6()
						v("Hotbar")
					end
				}
			}
		})
	end

	return nil
end