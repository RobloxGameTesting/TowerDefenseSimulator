local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local PartyController = require(ReplicatedStorage.Client.Controllers.Lobby.PartyController)
local PlayerListEntry = require(script.PlayerListEntry)
local PlayerListProfile = require(script.PlayerListProfile)
local PlayerListStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.PlayerListStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)
local useTween = require(ReplicatedStorage.Client.Interfaces.Hooks.useTween)

local joinBindings = React.joinBindings
local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect
local useCallback = React.useCallback
local useRef = React.useRef
local useState = React.useState
local memo = React.memo

local LocalPlayer = Players.LocalPlayer
local v = workspace:WaitForChild("Type").Value == "Game"
local statSize = v and 80 or 46
local v2 = v and {
	{ Name = "Cash", Icon = 11857757188 }
} or {
	{ Name = "Triumphs", Icon = 9666284160 },
	{ Name = "Deaths", Icon = 9666309147 },
	{ Name = "Level", Text = "Lvl" }
}

local mapped = tbl.map(v2, function(p)
	return p.Name
end)

local v3 = memo(function(props)
	local selectedPlayer = props.SelectedPlayer
	local setSelectedPlayer = props.SetSelectedPlayer
	local toggleProfile = props.ToggleProfile
	local userId = props.UserId
	local playerByUserId = Players:GetPlayerByUserId(userId or 0)

	local state, setState = useState(tick())

	return createElement(PlayerListEntry, {
		PercentVisible = props.PercentVisible,
		LayoutOrder = props.LayoutOrder,
		UserId = userId,
		Stats = mapped,
		StatSize = statSize,
		IsSelected = selectedPlayer:map(function(p)
			return p and p.UserId == userId and userId ~= Players.LocalPlayer.UserId and true or false
		end),
		OnActivated = useCallback(function()
			if setSelectedPlayer then
				setSelectedPlayer({ UserId = userId })
			end
		end, { setSelectedPlayer, userId }),
		InvitePlayer = useCallback(function()
			if tick() - state < 0.5 then
				return
			end

			setState(tick())

			if PartyController:getParty(playerByUserId) then
				return
			end

			if PartyController:getParty(LocalPlayer) then
				PartyController:invitePlayer(playerByUserId)
			else
				PartyController:createParty(playerByUserId)
			end
		end, {}),
		ViewProfile = useCallback(function()
			toggleProfile()
		end, { toggleProfile }),
		UpdateFriend = useCallback(function(flag: boolean)
			if not playerByUserId then
				return
			end

			StarterGui:SetCore(flag and "PromptUnfriend" or "PromptSendFriendRequest", playerByUserId)
		end, {}),
		BlockPlayer = useCallback(function(flag: boolean)
			if not playerByUserId then
				return
			end

			StarterGui:SetCore(flag and "PromptUnblockPlayer" or "PromptBlockPlayer", playerByUserId)
		end, {})
	})
end, function(p, p2)
	return tbl.deepCompare(p.Data or {}, p2.Data or {}) and p.LayoutOrder == p2.LayoutOrder
end)

local v4 = memo(function(props)
	local percentVisible = props.PercentVisible
	local selectedPlayer = props.SelectedPlayer
	local setSelectedPlayer = props.SetSelectedPlayer
	local toggleProfile = props.ToggleProfile

	local children = {}

	for k, v4 in props.Players or {} do
		local userId = v4.UserId
		children[userId] = createElement(v3, {
			PercentVisible = percentVisible,
			SelectedPlayer = selectedPlayer,
			SetSelectedPlayer = setSelectedPlayer,
			ToggleProfile = toggleProfile,
			UserId = userId,
			LayoutOrder = k
		})
	end

	return React.createElement(React.Fragment, {}, children)
end)

local v5 = memo(function(props)
	local v5 = {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, statSize, 1, 0),
		LayoutOrder = props.LayoutOrder
	}
	local content

	if props.Text then
		content = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Text = props.Text,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 16,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(24, 24)
		})
	else
		content = createElement("ImageLabel", {
			Image = `rbxassetid://{props.Icon or 0}`,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(24, 24),
			ImageTransparency = props.Transparency
		})
	end

	return createElement("Frame", v5, {
		content = content,
		divider = createElement("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(171, 171, 171),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.new(0, 1, 1, -8)
		})
	})
end)

local v6 = memo(function(p)
	local elementsByName = {}

	for i, v6 in ipairs(v2) do
		local element = createElement(v5, {
			Name = v6.Name,
			Icon = v6.Icon,
			Text = v6.Text,
			LayoutOrder = i + 1,
			Transparency = p.Transparency,
			ZIndex = i
		})

		elementsByName[v6.Name] = element
	end

	return React.createElement(React.Fragment, {}, elementsByName)
end)

return function(props)
	local visible = props.Visible
	local selectedPlayerId = props.SelectedPlayerId
	local setSelectedPlayerId = props.SetSelectedPlayerId
	local setShowProfile = props.SetShowProfile
	local showProfile = props.ShowProfile

	local selectedPlayer, v7 = useBinding()
	local v8, v9 = useBinding(#Players:GetPlayers())
	local ref = useRef()

	local v10, v11 = useTween(visible:getValue() and 1 or 0, TweenInfo.new(0.15, Enum.EasingStyle.Sine), true, true)

	local players = useCharmSelector(PlayerListStore.getState, function(p)
		return p.players
	end, {})

	useReactBindings(function(p)
		if not p then
			v7(nil)
			return
		end

		local v12 = nil

		for _, v13 in players do
			if v13.UserId == p then
				v12 = v13
				break
			end
		end

		v7(v12)
	end, { selectedPlayerId }, { players })

	useReactBindings(function(p)
		v11(p and 1 or 0)

		if not p then
			setShowProfile(false)
			setSelectedPlayerId(nil)
		end
	end, { visible })

	useEffect(function()
		local v12 = Maid.new()

		local function updatePlayerCount() -- 1 equivalent call inferred from this helper
			v9(#Players:GetPlayers())
		end

		v12:Mark(Players.PlayerAdded:Connect(updatePlayerCount))
		v12:Mark(Players.PlayerRemoving:Connect(function(player)
			local value = selectedPlayer:getValue()

			if value and value.UserId == player.UserId then
				v7(nil)
			end

			updatePlayerCount() -- inferred equivalent call
		end))

		return function()
			v12:Sweep()
		end
	end, {})

	return createElement("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -10, 0, 10),
		Size = UDim2.new(0, 356, 0.5, 0),
		[React.Change.AbsolutePosition] = function(p)
			if not props.SetAbsolutePosition then
				return
			end

			local absolutePosition = p.AbsolutePosition
			props.SetAbsolutePosition(absolutePosition)
		end,
		[React.Change.AbsoluteSize] = function(p)
			if not props.SetAbsoluteSize then
				return
			end

			local absoluteSize = p.AbsoluteSize
			props.SetAbsoluteSize(absoluteSize)
		end
	}, {
		header = createElement(
			"Frame",
			{
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 40)
			},
			{
				wrapper = createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					LayoutOrder = 1,
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 0.6,
					Position = v10:map(function(p)
						return UDim2.new(1 - p + 0.5, 20 * (1 - p), 0.5, 0)
					end)
				}, {
					value = createElement("TextLabel", {
						FontFace = Font.new(
							"rbxasset://fonts/families/GothamSSm.json",
							Enum.FontWeight.Heavy,
							Enum.FontStyle.Normal
						),
						Text = v8:map(function(p)
							return `PLAYERS ({p}/{Players.MaxPlayers})`
						end),
						TextColor3 = Color3.fromRGB(255, 255, 255),
						TextSize = 16,
						AutomaticSize = Enum.AutomaticSize.X,
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						LayoutOrder = 10,
						Position = UDim2.fromOffset(8, 0),
						Size = UDim2.fromScale(0, 1),
						TextTransparency = 0
					}),
					stats = createElement("Frame", {
						AnchorPoint = Vector2.new(1, 0),
						AutomaticSize = Enum.AutomaticSize.X,
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						Position = UDim2.fromScale(1, 0),
						Size = UDim2.fromScale(0, 1)
					}, {
						uIListLayout = createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Horizontal,
							HorizontalAlignment = Enum.HorizontalAlignment.Right,
							SortOrder = Enum.SortOrder.LayoutOrder,
							VerticalAlignment = Enum.VerticalAlignment.Center
						}),
						stats = createElement(v6, { Transparency = 0 })
					}),
					uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) })
				})
			}
		),
		uIScale = createElement("UIScale"),
		content = createElement("ScrollingFrame", {
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(),
			ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0),
			ScrollBarThickness = 0,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, -44),
			ScrollingEnabled = props.Visible,
			ref = ref,
			Position = v10:map(function(p)
				return UDim2.new(1 - p, 20 * (1 - p), 0, 44)
			end),
			Visible = v10:map(function(p): boolean
				return p > 0
			end)
		}, {
			uIListLayout = createElement("UIListLayout", {
				Padding = UDim.new(0, 4),
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				[React.Change.AbsoluteContentSize] = function(p)
					if not props.SetContentSize then
						return
					end

					local parent = p.Parent

					if not parent then
						return
					end

					local v12 = p.AbsoluteContentSize

					if parent.AbsoluteSize.Y < v12.Y then
						v12 = parent.AbsoluteSize
					end

					props.SetContentSize(v12)
				end
			}),
			players = createElement(v4, {
				Players = players,
				SelectedPlayer = selectedPlayer,
				SetSelectedPlayer = useCallback(function(p)
					local value = selectedPlayer:getValue()

					if value and p and value.UserId == p.UserId and p.UserId ~= LocalPlayer.UserId then
						p = nil
					end

					local v12

					if p then
						v12 = p.UserId
					end

					setSelectedPlayerId(v12)
				end, {}),
				ToggleProfile = useCallback(function()
					setShowProfile(not showProfile:getValue())
				end, {})
			})
		}),
		profile = createElement(PlayerListProfile, {
			IsVisible = joinBindings({ visible, showProfile }):map(function(list)
				return list[1] and list[2]
			end),
			SelectedPlayer = selectedPlayer
		})
	})
end