local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Interfaces = ReplicatedStorage.Client.Interfaces
local Components = Interfaces.Universal.Components

local useCharmBinding = require(Interfaces.Hooks.useCharmBinding)
local useCharmSelector = require(Interfaces.Hooks.useCharmSelector)
local useDispatchTracker = require(ReplicatedStorage.Client.Interfaces.Hooks.useDispatchTracker)
local useEvent = require(Interfaces.Hooks.useEvent)
local useMediaQuery = require(Interfaces.Hooks.useMediaQuery)
local useReactBindings = require(Interfaces.Hooks.useReactBindings)
local useView = require(ReplicatedStorage.Client.Interfaces.Hooks.useView)

local PlayerList = require(Components.PlayerList)
local PlayerListStore = require(Interfaces.Stores.Shared.PlayerListStore)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement
local joinBindings = React.joinBindings
local useCallback = React.useCallback
local useBinding = React.useBinding

local v = {
	Inventory = true,
	Shop = true,
	Quests = true,
	ChallengeMaps = true,
	PromptMatchmaking = true
}

return function()
	local v2 = useView(true)

	local v3 = useMediaQuery("xlarge", true)
	local v4 = useCharmBinding(PlayerListStore.getState)
	local players = useCharmSelector(PlayerListStore.getState, function(p)
		return p.players
	end, {})

	local v5, setContentSize = useBinding(Vector2.zero)
	local v6, setAbsolutePosition = useBinding(Vector2.zero)
	local v7, setAbsoluteSize = useBinding(Vector2.zero)

	local mapped = v4:map(function(p): boolean
		return p.visible == true
	end)

	local mapped2 = joinBindings({
		v3,
		mapped,
		v2:map(function(p): boolean
			return v[p] == nil
		end)
	}):map(function(list)
		return list[1] and list[2] and list[3]
	end)

	useEvent(UserInputService.InputBegan, function(p)
		if
			p.UserInputType ~= Enum.UserInputType.Keyboard and p.UserInputType ~= Enum.UserInputType.Gamepad1
			or p.KeyCode ~= Enum.KeyCode.Tab and p.KeyCode ~= Enum.KeyCode.DPadRight
		then
			return
		end

		PlayerListStore.setPlayerlistVisible(not mapped:getValue())
	end, {})

	useReactBindings(function(data, p, p2, p3)
		if data.contentSize ~= p + Vector2.yAxis * 44 then
			PlayerListStore.setPlayerListContentSize(p + Vector2.yAxis * 44)
		end

		if data.absolutePosition ~= p2 then
			PlayerListStore.setPlayerListAbsolutePosition(p2)
		end

		if data.absoluteSize ~= p3 then
			PlayerListStore.setPlayerListAbsoluteSize(p3)
		end
	end, { v4, v5, v6, v7 }, {})

	useDispatchTracker(false)

	return createElement(PlayerList, {
		Players = players,
		Visible = mapped2,
		SetContentSize = setContentSize,
		SetAbsolutePosition = setAbsolutePosition,
		SetAbsoluteSize = setAbsoluteSize,
		ShowProfile = v4:map(function(p)
			return p.showProfile
		end),
		SelectedPlayerId = v4:map(function(p)
			return p.selected
		end),
		SetSelectedPlayerId = useCallback(function(p: number)
			if p == Players.LocalPlayer.UserId then
				PlayerListStore.selectProfile(p)
			else
				PlayerListStore.selectUser(p)
			end
		end, {}),
		SetShowProfile = useCallback(function(flag: boolean)
			PlayerListStore.showProfile(flag)
		end, {})
	})
end