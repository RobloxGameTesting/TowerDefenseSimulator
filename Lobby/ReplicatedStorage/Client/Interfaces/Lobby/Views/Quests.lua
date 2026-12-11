local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local QuestWindow = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.QuestWindow)
local React = require(ReplicatedStorage.Shared.UI.React)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)
local useFFlag = require(ReplicatedStorage.Client.Interfaces.Hooks.useFFlag)
local useQuestState = require(ReplicatedStorage.Client.Interfaces.Hooks.useQuestState)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
local useView = require(ReplicatedStorage.Client.Interfaces.Hooks.useView)
local useViewportSize = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewportSize)

local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState

local udim = UDim2.new(0.665, 0, 0.65, 0)
local udim2 = UDim2.fromScale(0.7, 0.7)

return function()
	local state, setState = useState(false)
	local v = useFFlag("quests.active", true, { enabled = state })
	local v2 = useScale(1.2)
	local v3 = useViewportSize()
	local isMobile

	if v3.X > 0 then
		isMobile = v3.X <= 1200 or v3.Y <= 720
	else
		isMobile = false
	end

	local size = if isMobile then udim2 else udim
	local state2, setState2 = useState("Quests")
	local _, v4 = useView(true)
	local v5, actions = useQuestState(v, state)

	useEffect(function()
		return ViewController:onViewChange(function(p)
			setState(p == "Quests")
		end)
	end, {})

	if state and not v then
		task.defer(v4, "Hotbar")
	end

	return createElement(QuestWindow, {
		Actions = actions,
		Error = v5.Error,
		IsMobile = isMobile,
		Loaded = v5.Loaded,
		PendingAction = v5.PendingAction,
		Position = UDim2.fromScale(0.5, 0.5),
		Scale = isMobile and 1 or v2,
		SetTab = setState2,
		Size = size,
		State = v5.State,
		Tab = state2,
		Visible = v and state,
		OnClose = function()
			v4("Hotbar")
		end,
		OnPurchaseMission = function(p: string, p2: string, p3: number)
			ViewController:prompt({
				Override = true,
				Subject = "Purchase Mission",
				Description = `Would you like to start "{p2}" for {p3} coins?`,
				Icon = "rbxassetid://13691899952",
				Buttons = {
					{
						Text = "Confirm",
						Color = Color3.fromRGB(10, 220, 80),
						Clicked = function()
							ViewController:closePrompt()
							actions.PurchaseMission(p)
						end
					},
					{
						Text = "Cancel",
						Color = Color3.fromRGB(39, 39, 39),
						Clicked = function()
							ViewController:closePrompt()
						end
					}
				}
			})
		end,
		OnSkipMission = function(_: string, p: number, _: string)
			NewNetwork.Channel("Monetization"):fireServer("PromptPurchase", p)
		end
	})
end