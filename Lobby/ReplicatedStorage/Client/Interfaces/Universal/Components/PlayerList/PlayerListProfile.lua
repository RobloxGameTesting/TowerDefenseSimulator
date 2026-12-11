local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GlowButton = require(ReplicatedStorage.Client.Interfaces.Components.GlowButton)
local PVPConstants = require(ReplicatedStorage.Shared.Modules.PVPConstants)
local PVPProfileCard = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.PVPProfileCard)
local React = require(ReplicatedStorage.Shared.UI.React)

local ItemController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ItemController)

local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local ReactUtils = require(ReplicatedStorage.Shared.UI.ReactUtils)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local memo = React.memo
local useState = React.useState
local useBinding = React.useBinding
local createElement = React.createElement
local joinBindings = React.joinBindings

local v = memo(function(props)
	local towers = props.Towers
	local transparency = props.Transparency

	local v = useGameStateValue("Difficulty")
	local elements = {}

	for i = 1, not props.IsPVP and 5 or PVPConstants.getLoadoutSize(v) do
		local tower = towers[i]
		local icon

		if tower then
			local image = ItemController:skin(tower, "Default").info.Icon

			local v2 = {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1.1, 1.1),
				BackgroundTransparency = 1,
				Image = 0,
				ImageTransparency = 0
			}

			image = type(image) == "number" and `rbxassetid://{image}` or image
			v2.Image = image
			v2.ImageTransparency = transparency
			icon = createElement("ImageLabel", v2)
		end

		local element = createElement("Frame", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = transparency:map(function(p)
				return p + 0.8
			end),
			Size = UDim2.fromOffset(64, 64),
			LayoutOrder = i
		}, {
			uICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
			icon = icon,
			uIStroke3 = createElement("UIStroke", {
				Color = Color3.fromRGB(162, 162, 162),
				Thickness = 2,
				Transparency = transparency
			})
		})

		elements[`slot{i}`] = element
	end

	return createElement(React.Fragment, {}, elements)
end)

local v2 = memo(function(props)
	local state, setState = useState(0)

	local v2 = {
		Size = UDim2.fromScale(1, 0),
		AnchorPoint = Vector2.new(0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Position = props.percentVisible:map(function(_)
			return UDim2.new(0, 0, 0, -10)
		end)
	}

	local v3 = {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 0),
		[React.Change.AbsoluteSize] = function(p)
			setState(p.AbsoluteSize.Y)
		end
	}
	local children = {
		uIPadding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 8),
			PaddingTop = UDim.new(0, 8)
		}),
		medals = createElement(
			"Frame",
			{
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, 80)
			},
			{
				content1 = createElement(
					"Frame",
					{
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						Position = UDim2.fromOffset(0, 18),
						Size = UDim2.new(1, 0, 1, -20)
					},
					{
						uIListLayout = createElement("UIListLayout", {
							Padding = UDim.new(0, 24),
							FillDirection = Enum.FillDirection.Horizontal,
							HorizontalAlignment = Enum.HorizontalAlignment.Center,
							SortOrder = Enum.SortOrder.LayoutOrder,
							VerticalAlignment = Enum.VerticalAlignment.Center
						}),
						easy = createElement("ImageLabel", {
							Image = "rbxassetid://5326870527",
							ImageTransparency = props.transparency,
							ImageColor3 = props.selectedPlayer:map(function(p)
								return p and p.Medals.Easy == 0 and Color3.new() or Color3.new(1, 1, 1)
							end),
							BackgroundColor3 = Color3.fromRGB(255, 255, 255),
							BackgroundTransparency = 1,
							Size = UDim2.fromOffset(48, 48)
						}, {
							value = createElement("TextLabel", {
								FontFace = Font.new(
									"rbxasset://fonts/families/GothamSSm.json",
									Enum.FontWeight.Heavy,
									Enum.FontStyle.Normal
								),
								Text = props.selectedPlayer:map(function(p)
									return p and p.Medals.Easy or 0
								end),
								TextColor3 = Color3.fromRGB(7, 1, 1),
								TextSize = 14,
								AnchorPoint = Vector2.new(0.5, 0.5),
								TextTransparency = props.transparency,
								BackgroundColor3 = Color3.fromRGB(255, 255, 255),
								BackgroundTransparency = 1,
								Position = UDim2.fromScale(0.85, 0.85),
								Size = UDim2.fromOffset(20, 20)
							}, {
								uIStroke = createElement("UIStroke", {
									Thickness = 2,
									Transparency = props.percentAlpha:map(function(p)
										return 1 - p * 0.5
									end)
								})
							})
						}),
						normal = createElement("ImageLabel", {
							Image = "rbxassetid://5326870790",
							ImageTransparency = props.transparency:map(function(p)
								return p + 0.4
							end),
							ImageColor3 = props.selectedPlayer:map(function(p)
								return p and p.Medals.Normal == 0 and Color3.new() or Color3.new(1, 1, 1)
							end),
							BackgroundColor3 = Color3.fromRGB(255, 255, 255),
							BackgroundTransparency = 1,
							LayoutOrder = 1,
							Size = UDim2.fromOffset(48, 48)
						}, {
							value1 = createElement("TextLabel", {
								FontFace = Font.new(
									"rbxasset://fonts/families/GothamSSm.json",
									Enum.FontWeight.Heavy,
									Enum.FontStyle.Normal
								),
								Text = props.selectedPlayer:map(function(p)
									return p and p.Medals.Normal or 0
								end),
								TextColor3 = Color3.fromRGB(255, 255, 255),
								TextSize = 14,
								TextTransparency = props.transparency,
								AnchorPoint = Vector2.new(0.5, 0.5),
								BackgroundColor3 = Color3.fromRGB(255, 255, 255),
								BackgroundTransparency = 1,
								Position = UDim2.fromScale(0.85, 0.85),
								Size = UDim2.fromOffset(20, 20)
							}, {
								uIStroke1 = createElement("UIStroke", {
									Thickness = 2,
									Transparency = props.percentAlpha:map(function(p)
										return 1 - p * 0.5
									end)
								})
							})
						}),
						insane = createElement("ImageLabel", {
							Image = "rbxassetid://5326871573",
							ImageColor3 = props.selectedPlayer:map(function(p)
								return p and p.Medals.Insane == 0 and Color3.new() or Color3.new(1, 1, 1)
							end),
							ImageTransparency = props.transparency:map(function(p)
								return p + 0.4
							end),
							BackgroundColor3 = Color3.fromRGB(255, 255, 255),
							BackgroundTransparency = 1,
							LayoutOrder = 2,
							Size = UDim2.fromOffset(48, 48)
						}, {
							value2 = createElement("TextLabel", {
								FontFace = Font.new(
									"rbxasset://fonts/families/GothamSSm.json",
									Enum.FontWeight.Heavy,
									Enum.FontStyle.Normal
								),
								Text = props.selectedPlayer:map(function(p)
									return p and p.Medals.Insane or 0
								end),
								TextColor3 = Color3.fromRGB(255, 255, 255),
								TextSize = 14,
								AnchorPoint = Vector2.new(0.5, 0.5),
								TextTransparency = props.transparency,
								BackgroundColor3 = Color3.fromRGB(255, 255, 255),
								BackgroundTransparency = 1,
								Position = UDim2.fromScale(0.85, 0.85),
								Size = UDim2.fromOffset(20, 20)
							}, {
								uIStroke2 = createElement("UIStroke", {
									Thickness = 2,
									Transparency = props.percentAlpha:map(function(p)
										return 1 - p * 0.5
									end)
								})
							})
						})
					}
				),
				divider = createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 1),
					BackgroundColor3 = Color3.fromRGB(168, 168, 168),
					BorderSizePixel = 0,
					BackgroundTransparency = props.transparency,
					Position = UDim2.fromScale(0.5, 1),
					Size = UDim2.new(1, -20, 0, 1)
				}),
				textLabel = createElement("TextLabel", {
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Bold,
						Enum.FontStyle.Normal
					),
					Text = "Medals Earned",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 16,
					AnchorPoint = Vector2.new(0.5, 0),
					TextTransparency = props.transparency,
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					Position = UDim2.new(0.5, 0, 0, 2),
					Size = UDim2.new(1, 0, 0, 16)
				})
			}
		),
		stats = createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			Size = UDim2.fromScale(1, 0)
		}, {
			uIListLayout1 = createElement("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),
			winRatio = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				Text = props.winRatio:map(function(p)
					return "Win Ratio: " .. (p and `{string.format("%.2f", p)}` or 0)
				end),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 14,
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				TextTransparency = props.transparency,
				BackgroundTransparency = 1,
				LayoutOrder = 1,
				Size = UDim2.fromOffset(0, 24)
			}, {
				uIPadding2 = createElement("UIPadding", { PaddingLeft = UDim.new(0, 12) })
			}),
			mapsCleared = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				Text = props.selectedPlayer:map(function(p)
					return "Maps Cleared: " .. (p and p.MapsCleared or 0)
				end),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 14,
				TextTransparency = props.transparency,
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				LayoutOrder = 2,
				Size = UDim2.fromOffset(0, 24)
			}, {
				uIPadding3 = createElement("UIPadding", { PaddingLeft = UDim.new(0, 12) })
			})
		}),
		loadout = 0,
		banner = 0,
		uIListLayout2 = 0
	}
	local loadout

	if props.gameMode == "PVP" then
		loadout = false
	else
		loadout = createElement(
			"Frame",
			{
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				LayoutOrder = 2,
				Size = UDim2.new(1, -20, 0, 180)
			},
			{
				uIPadding4 = createElement("UIPadding", { PaddingBottom = UDim.new(0, 8) }),
				divider1 = createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 1),
					BackgroundTransparency = props.transparency,
					BackgroundColor3 = Color3.fromRGB(168, 168, 168),
					BorderSizePixel = 0,
					Position = UDim2.fromScale(0.5, 0),
					Size = UDim2.new(1, 0, 0, 1)
				}),
				textLabel1 = createElement("TextLabel", {
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Bold,
						Enum.FontStyle.Normal
					),
					Text = "Tower Loadout",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 16,
					AnchorPoint = Vector2.new(0.5, 0),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					Position = UDim2.new(0.5, 0, 0, 4),
					Size = UDim2.new(1, 0, 0, 16),
					TextTransparency = props.transparency
				}),
				content2 = createElement("Frame", {
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(0, 28),
					Size = UDim2.fromScale(1, 1),
					Visible = props.towersVisible
				}, {
					uIGridLayout = createElement("UIGridLayout", {
						CellPadding = UDim2.fromOffset(14, 14),
						CellSize = UDim2.fromOffset(64, 64),
						SortOrder = Enum.SortOrder.LayoutOrder
					}),
					frame = createElement(v, {
						IsPVP = props.gameMode == "PVP",
						Towers = props.towers,
						Transparency = props.transparency
					})
				})
			}
		)
	end

	children.loadout = loadout

	children.banner = createElement("ImageLabel", {
		Image = props.mapId:map(function(value)
			return value or "rbxassetid://4019041718"
		end),
		ScaleType = Enum.ScaleType.Crop,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		ImageTransparency = props.transparency,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 8),
		Size = UDim2.new(1, 0, 0, 50)
	}, {
		playerIcon = createElement("ImageLabel", {
			Image = props.selectedPlayer:map(function(p)
				return p and `rbxthumb://type=AvatarHeadShot&id={p.UserId}&w=150&h=150` or ""
			end),
			AnchorPoint = Vector2.new(1, 1),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			ImageTransparency = props.transparency,
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(1, 1),
			Size = UDim2.fromOffset(80, 80)
		}),
		displayName = createElement("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Text = props.selectedPlayer:map(function(p)
				return p and p.DisplayName or ""
			end),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTransparency = props.transparency,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(8, 4),
			Size = UDim2.fromOffset(140, 20)
		}, {
			uIStroke8 = createElement("UIStroke", {
				Thickness = 2,
				Transparency = props.percentAlpha:map(function(p)
					return 1 - p * 0.4
				end)
			})
		}),
		username = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Medium,
				Enum.FontStyle.Normal
			),
			Text = props.selectedPlayer:map(function(p)
				return p and `@{p.Username}` or ""
			end),
			TextColor3 = Color3.fromRGB(220, 220, 220),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			TextTransparency = props.transparency,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(8, 28),
			Size = UDim2.fromOffset(140, 14)
		}, {
			uIStroke9 = createElement("UIStroke", {
				Thickness = 2,
				Transparency = props.percentAlpha:map(function(p)
					return 1 - p * 0.4
				end)
			})
		})
	})

	children.uIListLayout2 = createElement("UIListLayout", {
		Padding = UDim.new(0, 4),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder
	})
	return createElement("Frame", v2, {
		content = createElement("Frame", v3, children),
		background = createElement("Frame", {
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = props.transparency:map(function(p)
				return p + 0.4
			end),
			ZIndex = 0,
			Size = UDim2.new(1, 0, 0, state)
		}, { uICorner5 = createElement("UICorner") }),
		dropShadow = createElement("ImageLabel", {
			Image = "rbxassetid://9239716855",
			ImageTransparency = props.transparency:map(function(p)
				return p + 0.2
			end),
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(14, 14, 64, 24),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 14, 1, 14),
			ZIndex = -1,
			Visible = false
		})
	})
end)

local v3 = memo(function(props)
	local selectedPlayer = props.selectedPlayer

	local mapped = ReactUtils.map(selectedPlayer, function(p)
		return p and p.Rank or -1
	end)

	local mapped2 = ReactUtils.map(mapped, function(p)
		return PVPConstants.RANK_DATA[tostring(p)]
	end)

	return createElement(PVPProfileCard, {
		anchorPoint = Vector2.new(1, 0),
		size = UDim2.fromScale(1, 1),
		sizeConstraint = Enum.SizeConstraint.RelativeXX,
		transparency = props.transparency,
		position = props.percentVisible:map(function(_)
			return UDim2.new(1, 0, 0, -10)
		end),
		userId = ReactUtils.map(selectedPlayer, function(p)
			return p and p.UserId or 1
		end),
		userName = ReactUtils.map(selectedPlayer, function(p)
			return p and p.Username or "N/A"
		end),
		displayName = ReactUtils.map(selectedPlayer, function(data)
			local displayName = data and (data.DisplayName or data.Username or "N/A") or "N/A"

			if data and data.Verified then
				displayName = `{utf8.char(57344)} {displayName}`
			end

			return displayName
		end),
		rankName = ReactUtils.map(mapped2, function(p)
			return p.Name
		end),
		wins = ReactUtils.map(selectedPlayer, function(options)
			return Comma((options or {}).PVPWins or 0)
		end),
		losses = ReactUtils.map(selectedPlayer, function(options)
			return Comma((options or {}).PVPLosses or 0)
		end),
		enemiesSent = ReactUtils.map(selectedPlayer, function(options)
			return Comma((options or {}).EnemiesSent or 0)
		end),
		enemiesKilled = ReactUtils.map(selectedPlayer, function(options)
			return Comma((options or {}).EnemiesKilled or 0)
		end)
	})
end)

return function(props)
	local selectedPlayer = props.SelectedPlayer
	local isVisible = props.IsVisible

	if RunService:IsRunning() then
		isVisible = joinBindings({ isVisible, selectedPlayer }):map(function(list): boolean
			local v4, v5 = unpack(list)

			if not v4 then
				return false
			end

			if v5 and Players:GetPlayerByUserId(v5.UserId) then
				return true
			end

			return false
		end)
	end

	local gameMode = useGameStateValue("GameMode", "")
	local selectedPlayer2, v4 = useBinding(selectedPlayer:getValue())

	local state, setState = useState({})
	local mapId, v5 = useBinding("")
	local state2, setState2 = useState(false)

	local percentVisible, v6 = useSpring(props.Visibility or 0, 0.7, 30, true)
	local percentAlpha, v7 = useSpring(props.Visibility or 0, 1, 40, true)

	local mapped = percentAlpha:map(function(p)
		return 1 - p
	end)

	local mapped2 = selectedPlayer:map(function(p)
		return p and p.Map or "Grass Isle"
	end)

	local mapped3 = selectedPlayer:map(function(p)
		local stats = p and p.Stats or {}
		return (stats.Triumphs or 0) / math.max(1, stats.Deaths or 0)
	end)

	useReactBindings(function(p)
		v6(p and 1 or 0)
		v7(p and 1 or 0)
	end, { isVisible })

	useReactBindings(function(p)
		if p and p.UserId > 1 then
			v4(p)
		end

		local towers = p and p.Towers or {}
		setState(towers)
	end, { selectedPlayer })

	useReactBindings(function(p)
		local v8 = true
		v5("")

		task.spawn(function()
			local asset = Asset("NewMaps", p, Enum2.Gamemode.Survival)

			if asset and v8 then
				v5(`rbxassetid://{asset.ImageID}`)
			end
		end)

		return function()
			v8 = false
		end
	end, { mapped2 })

	local v8 = {
		AnchorPoint = Vector2.new(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(240, 0),
		Position = percentVisible:map(function(p)
			return UDim2.new((1 - p) * 0.5, -8, 0, 8)
		end)
	}

	local v9 = {
		list = createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 10)
		}),
		pveProfile = 0,
		pvpProfile = 0,
		switchProfile = 0
	}
	local pveProfile

	if not state2 then
		pveProfile = createElement(v2, {
			selectedPlayer = selectedPlayer2,
			isVisible = isVisible,
			transparency = mapped,
			percentVisible = percentVisible,
			percentAlpha = percentAlpha,
			mapId = mapId,
			winRatio = mapped3,
			gameMode = gameMode,
			towers = state
		})
	end

	v9.pveProfile = pveProfile
	local pvpProfile

	if state2 then
		pvpProfile = createElement(v3, {
			selectedPlayer = selectedPlayer2,
			isVisible = isVisible,
			transparency = mapped,
			percentVisible = percentVisible,
			percentAlpha = percentAlpha
		})
	end

	v9.pvpProfile = pvpProfile

	local v10 = {
		LayoutOrder = 10,
		Size = UDim2.fromOffset(150, 35),
		transparency = mapped,
		text = `Switch to {state2 and "PVE" or "PVP"}`,
		color = 0,
		clicked = 0
	}
	local color

	if state2 then
		color = Color3.fromRGB(60, 200, 255)
	else
		color = Color3.fromRGB(255, 60, 60)
	end

	v10.color = color

	function v10.clicked()
		setState2(not state2)
	end

	v9.switchProfile = createElement(GlowButton, v10)
	return createElement("Frame", v8, v9)
end