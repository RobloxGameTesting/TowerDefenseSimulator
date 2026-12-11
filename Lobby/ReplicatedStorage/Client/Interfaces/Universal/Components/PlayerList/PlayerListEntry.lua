local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Abbreviate = require(ReplicatedStorage.Shared.Modules.Abbreviate)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameType = require(ReplicatedStorage.Shared.Modules.GameType)
local Icons = require(script.Parent.Parent.Parent.Parent.Icons)
require(ReplicatedStorage.Shared.Modules.PVPConstants)
local PlayerListStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.PlayerListStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local RichText = require(ReplicatedStorage.Client.Interfaces.Components.RichText)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)

local useOtherPlayerReplicator = require(ReplicatedStorage.Client.Interfaces.Hooks.useOtherPlayerReplicator)
local useReactBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBinding)
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)
local useReplicatedState = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatedState)
local useTween = require(ReplicatedStorage.Client.Interfaces.Hooks.useTween)

local createElement = React.createElement
local useEffect = React.useEffect
local memo = React.memo
local useRef = React.useRef

local Event = React.Event

local function invert(p)
	return 1 - p
end

local function formatNumber(p: number)
	if math.abs(p) == 1e999 then
		return if math.sign(p) == 1 then " ∞" else " -∞"
	elseif p == p then
		return Abbreviate(p)
	else
		return "???"
	end
end

local function getIcon(data)
	local status = data.Status
	local player = data.Player
	local _rank = data.Rank

	if data.Blocked then
		return "rbxassetid://13845031504"
	end

	if data.Friended then
		return "rbxasset://textures/ui/PlayerList/FriendIcon@2x.png"
	end

	if data.Requested then
		return "rbxassetid://textures/ui/PlayerList/AddFriend@2x.png"
	end

	if status == "Owner" or status == "Developer" then
		return "rbxasset://textures/ui/PlayerList/developer@2x.png"
	end

	if status == "Content Creator" then
		return "rbxasset://textures/ui/PlayerList/StarIcon@2x.png"
	elseif status == "Verified" then
		return Icons.Flair.Verified
	elseif status == "VIP+" then
		return "rbxassetid://9666380084"
	end

	if player and player.MembershipType == Enum.MembershipType.Premium then
		return "rbxasset://textures/ui/PlayerList/PremiumIcon@2x.png"
	end

	return nil
end

local v = memo(function(props)
	if props.RichText then
		return createElement(RichText, {
			Animated = false,
			Centered = false,
			Text = props.DisplayName,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextTransparency = props.Transparency,
			FontSize = 16,
			LayoutOrder = 10,
			Size = UDim2.fromScale(1, 1) - UDim2.fromOffset(16, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			ParticleScale = 0.8,
			NoStroke = true
		})
	end

	return createElement("TextLabel", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		Text = props.DisplayName,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextTransparency = props.Transparency,
		AutomaticSize = Enum.AutomaticSize.X,
		TextSize = 16,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		LayoutOrder = 10,
		Size = UDim2.fromScale(0, 1)
	})
end)

local v2 = memo(function(p)
	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = p.Transparency,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(2, 2),
		Size = UDim2.new(1, -4, 0, 28),
		Visible = true,
		ZIndex = 0
	}, {
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 3) }),
		items = React.createElement(React.Fragment, {}, p.children or {})
	})
end)

local v3 = memo(function(props)
	local status = props.Status
	local transparency = props.Transparency

	if props.GameMode == "PVP" then
		if props.Team == Enum2.Team.Red then
			return createElement(v2, { Transparency = transparency }, {
				uIGradient = React.createElement("UIGradient", {
					Color = ColorSequence.new(Color3.fromRGB(255, 71, 71))
				})
			})
		end

		return createElement(v2, { Transparency = transparency }, {
			uIGradient = React.createElement("UIGradient", {
				Color = ColorSequence.new(Color3.fromRGB(0, 170, 255))
			})
		})
	end

	if status == "VIP+" then
		return createElement(v2, { Transparency = transparency }, {
			uIGradient = React.createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 196, 76)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 43, 114))
				})
			})
		})
	end

	if status == "Developer" or status == "Owner" then
		return createElement(v2, { Transparency = transparency }, {
			uIGradient = React.createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(168, 76, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(53, 43, 200))
				})
			})
		})
	end

	return nil
end)

local v4 = memo(function(props)
	local size = props.Size or 46

	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(0, size, 1, 0),
		Name = props.Name or ""
	}, {
		value1 = createElement("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Text = props.Value or "",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 16,
			TextWrapped = true,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(4, 0, 0, 24)
		}, {
			uITextSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 14 })
		})
	})
end)

local v5 = memo(function(props)
	local activated = props.Activated
	local backgroundColor = props.BackgroundColor

	local backgroundColor2, v5 = useTween(
		backgroundColor,
		TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
		true,
		true
	)

	useEffect(function()
		v5(backgroundColor)
	end, { backgroundColor })

	return createElement("TextButton", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		BackgroundTransparency = props.Transparency,
		TextTransparency = props.Transparency,
		Text = props.Icon and "" or props.Text,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 16,
		AutomaticSize = props.Icon and Enum.AutomaticSize.None or Enum.AutomaticSize.X,
		BackgroundColor3 = backgroundColor2,
		BorderSizePixel = 0,
		Size = props.Size or UDim2.new(0, 0, 0, 32),
		LayoutOrder = props.LayoutOrder,
		Visible = props.Visible,
		[Event.Activated] = function()
			local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)

			Sound("Click"):Play(false)

			if activated then
				activated()
			end
		end
	}, {
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
		uIPadding = createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8)
		}),
		uIStroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(255, 255, 255),
			Transparency = props.Transparency
		}),
		ImageLabel = createElement("ImageLabel", {
			BackgroundTransparency = 1,
			Image = props.Icon,
			Size = UDim2.fromScale(1, 1),
			Visible = props.Icon and true or false
		}, { createElement("UIAspectRatioConstraint", { AspectRatio = 1 }) })
	})
end)

return (memo(function(props)
	local userId = props.UserId
	local playerByUserId = userId and Players:GetPlayerByUserId(userId or 0)

	local v6 = useRef()
	local v7 = useCharmSelector(PlayerListStore.getState, function(p)
		local current = nil

		for _, player in p.players do
			if player.UserId == userId then
				current = player
				break
			end
		end

		if current then
			if v6.current and tbl.deepCompare(v6.current, current) then
				return v6.current
			end

			v6.current = current
		end

		return current
	end, { userId })

	local friended = v7 and v7.Friended == true
	local blocked = v7 and v7.Blocked == true
	local request = v7 and v7.Requested == true
	local rank = v7 and v7.Rank or 0

	local displayName = v7 and v7.DisplayName or playerByUserId and playerByUserId.DisplayName or "Unknown"

	local status = nil

	if v7 then
		if v7.Status then
			status = v7.Status
		else
			status = v7.VIP and "VIP+" or status
		end
	end

	local v8, v9 = useTween(
		props.IsSelected:getValue() and 1 or 0,
		TweenInfo.new(0.2, Enum.EasingStyle.Sine),
		true,
		true
	)

	local v10 = useReactBinding(0)
	local mapped = v8:map(invert)

	local v11 = GameType:Get() ~= "Game"

	local gameMode = useGameStateValue("GameMode", "N/A")
	local team = useReplicatedState(useOtherPlayerReplicator(playerByUserId), "Team", Enum2.Team.Player)

	local icon = getIcon({
		Rank = rank,
		Status = status,
		Blocked = blocked,
		Request = request,
		Friended = friended,
		Player = playerByUserId
	})
	local children = {}

	for _, stat in props.Stats do
		local v12 = v7 and v7.Stats[stat] or 0

		if stat == "Cash" then
			local v13

			if math.abs(v12) == 1e999 then
				v13 = math.sign(v12) == 1 and " ∞" or " -∞"
			else
				v13 = v12 ~= v12 and "???" or Abbreviate(v12)
			end

			v12 = `${v13}`
		end

		children[stat] = createElement(v4, { Name = stat, Value = v12, Size = props.StatSize })
	end

	useReactBindings(function(p)
		v9(p and 1 or 0)
	end, { props.IsSelected })

	return createElement("Frame", {
		Active = true,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder,
		Size = v8:map(function(p)
			return UDim2.new(1, 0, 0, 32 + p * 37)
		end)
	}, {
		wrapper = createElement("Frame", {
			ClipsDescendants = true,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5)
		}, {
			frame = createElement("TextButton", {
				Text = "",
				Active = true,
				LayoutOrder = 1,
				Selectable = false,
				Size = UDim2.new(1, 0, 0, 32),
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = v10:map(function(p)
					return p + 0.6
				end),
				[Event.Activated] = props.OnActivated
			}, {
				username = createElement("Frame", {
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(8, 0),
					Size = UDim2.fromScale(0, 1)
				}, {
					uIListLayout = createElement("UIListLayout", {
						Padding = UDim.new(0, 8),
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center
					}),
					title = createElement(v, {
						Transparency = v10,
						RichText = false,
						DisplayName = (v7 and v7.Verified and " " or "") .. displayName
					}),
					icon = createElement("ImageLabel", {
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						Image = icon,
						Visible = icon ~= nil,
						ImageTransparency = v10,
						ScaleType = Enum.ScaleType.Fit,
						Size = UDim2.fromOffset(16, 16)
					})
				}),
				stats = createElement("Frame", {
					AnchorPoint = Vector2.new(1, 0),
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(1, 0),
					Size = UDim2.fromScale(0, 1)
				}, {
					uIListLayout1 = createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Right,
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center
					}),
					entries = React.createElement(React.Fragment, {}, children)
				}),
				uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) })
			}),
			buttons = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				ClipsDescendants = true,
				Position = UDim2.new(0.5, 0, 0, 34),
				Size = v8:map(function(p)
					return UDim2.new(1, 0, 0, p * 35)
				end)
			}, {
				uIListLayout = createElement("UIListLayout", {
					Padding = UDim.new(0, 6),
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Bottom,
					HorizontalAlignment = Enum.HorizontalAlignment.Right
				}),
				uIPadding = createElement("UIPadding", {
					PaddingLeft = UDim.new(0, 1),
					PaddingRight = UDim.new(0, 2),
					PaddingBottom = UDim.new(0, 1),
					PaddingTop = UDim.new(0, 1)
				}),
				invite = createElement(v5, {
					LayoutOrder = 1,
					Text = "Invite to Party",
					BackgroundColor = v11 and Color3.fromRGB(0, 170, 255) or Color3.fromRGB(121, 121, 121),
					Transparency = mapped,
					Key = "Invite",
					Activated = v11 and props.InvitePlayer or function() end
				}),
				profile = createElement(v5, {
					LayoutOrder = 2,
					Text = "View Profile",
					BackgroundColor = Color3.fromRGB(255, 170, 0),
					Transparency = mapped,
					Key = "Profile",
					Activated = props.ViewProfile
				}),
				friend = createElement(v5, {
					LayoutOrder = 3,
					Text = friended and "Remove Friend" or "Add Friend",
					Icon = friended and "rbxasset://textures/ui/PlayerList/UnFriend@2x.png" or "rbxassetid://6034287514",
					BackgroundColor = friended and Color3.fromRGB(121, 121, 121) or Color3.fromRGB(0, 170, 127),
					Size = UDim2.fromOffset(49, 32),
					Transparency = mapped,
					Key = "Add",
					Activated = function()
						props.UpdateFriend(friended)
					end
				}),
				block = createElement(v5, {
					LayoutOrder = 4,
					Text = blocked and "Unblock" or "Block",
					Icon = "rbxassetid://6035047387",
					BackgroundColor = blocked and Color3.fromRGB(121, 121, 121) or Color3.fromRGB(200, 55, 57),
					Size = UDim2.fromOffset(49, 32),
					Transparency = mapped,
					Key = "Block",
					Activated = function()
						props.BlockPlayer(blocked)
					end
				})
			}),
			background = createElement(v3, {
				Status = v7 and v7.Status,
				Transparency = v10,
				GameMode = gameMode,
				Team = team
			})
		})
	})
end, function(data, data2): boolean
	return data.UserId == data2.UserId and data.LayoutOrder == data2.LayoutOrder and data.IsSelected == data2.IsSelected
end))