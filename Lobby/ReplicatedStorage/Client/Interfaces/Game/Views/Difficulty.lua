local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DifficultyVote = ReplicatedStorage.Client.Interfaces.Game.Components.DifficultyVote
local Button = require(DifficultyVote.Button)
local Ready = require(DifficultyVote.Ready)
local Title = require(DifficultyVote.Title)
local VipAd = require(DifficultyVote.VipAd)

local DifficultyReplicator = require(ReplicatedStorage.Client.Modules.Replicators.DifficultyReplicator)
local DifficultyStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.DifficultyStore)
local useBadges = require(ReplicatedStorage.Client.Interfaces.Hooks.useBadges)
local useCache = require(ReplicatedStorage.Client.Interfaces.Hooks.useCache)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)

local React = require(ReplicatedStorage.Shared.UI.React)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)
local useTween = require(ReplicatedStorage.Client.Interfaces.Hooks.useTween)
local createElement = React.createElement
local useEffect = React.useEffect
local useCallback = React.useCallback
local memo = React.memo

local Network = require(ReplicatedStorage.Shared.Modules.Network)
local channel = Network.Channel("Difficulty")
local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)

local v = {
	Frost = { Color3.fromRGB(0, 195, 255), Color3.fromRGB(0, 106, 255) },
	Fallen = { Color3.fromRGB(0, 225, 255), Color3.fromRGB(0, 89, 255) },
	["Awakened Fallen King"] = { Color3.fromRGB(255, 0, 212), Color3.fromRGB(183, 0, 255) },
	Casual = { Color3.fromRGB(0, 255, 115), Color3.fromRGB(18, 95, 7) },
	Intermediate = { Color3.fromRGB(255, 78, 131), Color3.fromRGB(216, 45, 48) },
	Easy = { Color3.fromRGB(29, 177, 95), Color3.fromRGB(18, 95, 7) },
	Molten = { Color3.fromRGB(255, 187, 1), Color3.fromRGB(255, 102, 0) },
	PVP_lowRanks = { Color3.fromRGB(255, 187, 1), Color3.fromRGB(255, 102, 0) },
	PVP_midRanks = { Color3.fromRGB(255, 187, 1), Color3.fromRGB(255, 102, 0) }
}

local v2 = {
	Easy = { image = "rbxassetid://112696659470062", level = 0 },
	Casual = { image = "rbxassetid://138730920504021", level = 0 },
	Intermediate = { image = "rbxassetid://128301720523651", level = 5 },
	Molten = { image = "rbxassetid://102198937125369", level = 15, hideOnPrevious = true },
	Hard = {
		image = "http://www.roblox.com/asset/?id=5352009868",
		level = 10,
		hideOnPrevious = true
	},
	Fallen = {
		image = "rbxassetid://18535640309",
		image2 = "http://www.roblox.com/asset/?id=18757025100",
		level = 30,
		hideOnPrevious = true
	},
	Frost = { image = "rbxassetid://89107535866598", level = 60, hideOnPrevious = true },
	PVP_lowRanks = { image = "rbxassetid://112696659470062", level = 0 },
	PVP_midRanks = { image = "rbxassetid://102198937125369", level = 10 },
	PVP_highRanks = { image = "rbxassetid://18757025100", level = 15 }
}

local function sendReady() -- 1 equivalent call inferred from this helper
	channel:InvokeServer("Ready")
end

local function sendVote(p: string) -- 9 equivalent calls inferred from this helper
	channel:InvokeServer("Vote", p)

	DifficultyStore.setVoted(true)
	DifficultyStore.setSelected(p)
end

local v3 = memo(function(props)
	local v3, v4 = useTween(
		9,
		TweenInfo.new(1.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out, 0, false),
		false,
		true
	)

	local v5, v6 = useTween(
		1,
		TweenInfo.new(1.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out, 0, false),
		false,
		true
	)

	local v7 = useCharmSelector(DifficultyStore.getState, function(p)
		return p.selected
	end)

	local mapped = v3:map(function(p)
		return math.max(p - 0.1 * props.LayoutOrder, 0) * (0.5 - props.LayoutOrder * 0.25)
	end)

	local mapped2 = v5:map(function(p)
		return p - 0.1 * props.LayoutOrder
	end)

	local function getCardInfo()
		if props.difficultyVoteCompleted then
			return {
				Size = UDim2.fromScale(1, 1),
				Position = mapped2:map(function(p)
					return UDim2.fromScale(0.5, p)
				end)
			}
		end

		return {
			Size = mapped:map(function(p)
				return UDim2.fromScale(1 - p, 1 - p)
			end),
			Position = mapped:map(function(p)
				return UDim2.fromScale(0.5 + p, 0.5)
			end)
		}
	end

	local forceColor = props.ForceColor

	if forceColor and forceColor:getValue() == "none" then
		forceColor = nil
	end

	local color = forceColor and forceColor:getValue()
		or v[props.DifficultyAlias]
		or { Color3.fromRGB(255, 255, 255), Color3.fromRGB(0, 0, 0) }

	local cardInfo = getCardInfo()

	useEffect(function()
		if props.Visible then
			v4(0)
		else
			v4(1)
		end
	end, { props.Visible })

	useEffect(function()
		if props.difficultyVoteCompleted then
			v6(-2)
		else
			v6(0)
		end
	end, { props.difficultyVoteCompleted })

	return createElement(
		"Frame",
		{
			Visible = props.Visible,
			BackgroundTransparency = 1,
			LayoutOrder = props.LayoutOrder,
			Size = UDim2.fromOffset(192, 192)
		},
		{
			button = createElement(Button, {
				DifficultyAlias = props.DifficultyAlias,
				DifficultyText = props.DifficultyText,
				Locked = props.Locked,
				LevelRequired = props.LevelRequired,
				Image = props.Image,
				Votes = props.Votes,
				NewMode = props.NewMode or false,
				Revamped = props.Revamped or false,
				SubTitle = props.SubTitle,
				tooltipData = props.tooltipData,
				OnClick = props.OnClick,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = cardInfo.Size,
				Position = cardInfo.Position,
				color = color
			}),
			glow = createElement("ImageLabel", {
				Image = "rbxassetid://18536357138",
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(43, 43, 43, 43),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, 45, 1, 45),
				ZIndex = -1,
				Visible = v7 == props.DifficultyText
			}, {
				iGradient = createElement("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, color[1]),
						ColorSequenceKeypoint.new(1, color[2])
					}),
					Rotation = 45
				})
			})
		}
	)
end)

DifficultyReplicator.Listen()

return function()
	local v4 = useCharmSelector(DifficultyStore.getState, function(p)
		return p.voted
	end)

	local v5 = useCharmSelector(DifficultyStore.getState, function(p)
		return p.gamemodeData
	end)

	local readyCount = useCharmSelector(DifficultyStore.getState, function(p)
		return p.readyCount
	end)

	local v6 = useCharmSelector(DifficultyStore.getState, function(p)
		return p.readyVisible
	end)

	local v7 = useScale(1)
	local position, v8 = useSpring(UDim2.fromScale(-1, 0.5), 1, 12, true)
	local scale, v9 = useSpring(v7, 0.6, 15, true)
	local v10 = useGameStateValue("GameMode")
	local v11 = useGameStateValue("Intermission")
	local v12 = v10 == "PVP"
	local v13 = useGameStateValue("HasDifficultyVote")
	local votes = useGameStateValue("DifficultyVotes") or {}
	local v14 = useGameStateValue("HasDifficultyVoteCompleted")

	local v15 = useCache("Values.Level", 0)
	local v16 = useBadges({ 1270412135564244 }, true)

	local v17 = useCallback(function()
		local child = ReplicatedStorage.Content.Gamemodes:FindFirstChild(v10)

		if not child then
			return
		end

		local children = child.Difficulties:GetChildren()
		local childrenByName = {}

		for _, child2 in children do
			childrenByName[child2.Name] = child2:GetChildren()
		end

		local v17 = {}

		for k, v18 in childrenByName do
			v17[k] = {}

			for _, v19 in v18 do
				local v20 = v19
				pcall(function()
					local modulesByName = v17[k]
					local name = v20.Name
					local module = require(v20)
					modulesByName[name] = module
				end)
			end
		end

		v5 = v17

		DifficultyStore.setGamemodeData(v17)
	end, { v10 })

	if v10 and next(v5) == nil and not v11 then
		v17()
	end

	useEffect(function()
		if v13 and v4 then
			v8(UDim2.fromScale(0.5, 0.15))
		elseif v13 and not v4 then
			Sound("Woosh"):Play()
			v8(UDim2.fromScale(0.5, 0.5))
		else
			if v4 then
				Sound("Swoosh"):Play()
			end

			if not v14 then
				v8(UDim2.fromScale(-2, 0.5))

				return
			end

			v8(UDim2.fromScale(0.5, 0.15))
			task.delay(1, function()
				DifficultyStore.resetVote()
			end)
		end
	end, { v4, v13 })

	useEffect(function()
		if v4 then
			v9(v7 * 0.75)
		else
			v9(v7)
		end
	end, { v4 })

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = position,
		Size = UDim2.fromOffset(650, 350),
		ZIndex = 3,
		Visible = true
	}, {
		uiScale = createElement("UIScale", { Scale = scale }),
		buttons = createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 3
		}, {
			uiListLayout = createElement("UIListLayout", {
				Padding = UDim.new(0, 32),
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center
			}),
			easyButton = not v12 and createElement(v3, {
				LayoutOrder = 0,
				DifficultyText = "Easy",
				DifficultyAlias = "Easy",
				Locked = v15 < v2.Easy.level,
				LevelRequired = v2.Easy.level,
				Image = v2.Easy.image,
				Votes = votes,
				Visible = votes.Easy ~= nil,
				Revamped = false,
				difficultyVoteCompleted = v14,
				tooltipData = {
					Header = "Easy",
					Subject = "Difficulty Information",
					Content = {
						{
							Text = "For players who are new to the game or want a more relaxed experience."
						},
						{ Text = "Boss: Brute" },
						{ Text = "Total waves: 25" },
						{ Text = "Coins: 250" },
						{ Text = "EXP: 50" }
					}
				},
				OnClick = function()
					sendVote("Easy") -- inferred equivalent call
				end
			}),
			casualButton = not v12 and createElement(v3, {
				LayoutOrder = 1,
				DifficultyText = "Casual",
				DifficultyAlias = "Casual",
				Locked = v15 < v2.Casual.level,
				LevelRequired = v2.Casual.level,
				Image = v2.Casual.image,
				Votes = votes,
				Revamped = false,
				Visible = votes.Casual ~= nil,
				difficultyVoteCompleted = v14,
				tooltipData = {
					Header = "Casual",
					Subject = "Difficulty Information",
					Content = {
						{ Text = "For players who are looking for a casual experience." },
						{ Text = "Boss: Grave Digger" },
						{ Text = "Total waves: 30" },
						{ Text = "Coins: 400" },
						{ Text = "EXP: 90" }
					}
				},
				OnClick = function()
					sendVote("Casual") -- inferred equivalent call
				end
			}),
			intermediateButton = not v12 and createElement(v3, {
				LayoutOrder = 2,
				DifficultyText = "Intermediate",
				DifficultyAlias = "Intermediate",
				Locked = v15 < v2.Intermediate.level,
				LevelRequired = v2.Intermediate.level,
				Image = v2.Intermediate.image,
				Votes = votes,
				NewMode = false,
				Visible = votes.Intermediate ~= nil,
				difficultyVoteCompleted = v14,
				tooltipData = {
					Header = "Intermediate",
					Subject = "Difficulty Information",
					Content = {
						{
							Text = "For players who are familiar with the game and want a balanced experience."
						},
						{ Text = "Boss: Patient Zero" },
						{ Text = "Total waves: 30" },
						{ Text = "Coins: 500" },
						{ Text = "EXP: 120" }
					}
				},
				OnClick = function()
					sendVote("Intermediate") -- inferred equivalent call
				end
			}),
			moltenButton = not v12 and createElement(v3, {
				LayoutOrder = 3,
				DifficultyText = "Molten",
				DifficultyAlias = "Molten",
				Locked = v15 < v2.Molten.level,
				LevelRequired = v2.Molten.level,
				Image = v2.Molten.image,
				Votes = votes,
				Visible = votes.Molten ~= nil,
				difficultyVoteCompleted = v14,
				Revamped = false,
				tooltipData = {
					Header = "Molten",
					Subject = "Difficulty Information",
					Content = {
						{
							Text = "For players who are experienced with the game and want a little challenge."
						},
						{ Text = "Boss: Molten Warlord" },
						{ Text = "Total waves: 35" },
						{ Text = "Coins: 750" },
						{ Text = "EXP: 185" }
					}
				},
				OnClick = function()
					sendVote("Molten") -- inferred equivalent call
				end
			}),
			fallenButton = not v12 and createElement(v3, {
				LayoutOrder = 4,
				DifficultyText = "Fallen",
				DifficultyAlias = "Fallen",
				Locked = v15 < v2.Fallen.level,
				LevelRequired = v2.Fallen.level,
				Image = v16:map(function(list)
					if list[1270412135564244] then
						return v2.Fallen.image2
					end

					return v2.Fallen.image
				end),
				ForceColor = v16:map(function(list)
					if list[1270412135564244] then
						return v["Awakened Fallen King"]
					end

					return "none"
				end),
				Votes = votes,
				Visible = votes.Fallen ~= nil,
				NewMode = false,
				Revamped = false,
				difficultyVoteCompleted = v14,
				tooltipData = {
					Header = "Fallen",
					Subject = "Difficulty Information",
					Content = {
						{
							Text = "For players who are experts at the game and want to test their limits."
						},
						{ Text = "Boss: Fallen King" },
						{ Text = "Total waves: 40" },
						{ Text = "Coins: 1000" },
						{ Text = "EXP: 250" }
					}
				},
				OnClick = function()
					sendVote("Fallen") -- inferred equivalent call
				end
			}),
			frostButton = not v12 and createElement(v3, {
				LayoutOrder = 5,
				DifficultyText = "Frost",
				DifficultyAlias = "Frost",
				Locked = v15 < v2.Frost.level,
				LevelRequired = v2.Frost.level,
				Image = v2.Frost.image,
				Votes = votes,
				Visible = votes.Frost ~= nil,
				difficultyVoteCompleted = v14,
				SubTitle = "[NEW]",
				Revamped = false,
				tooltipData = {
					Header = "Frost",
					Subject = "Difficulty Information",
					Content = {
						{ Text = "For a frosty experience." },
						{ Text = "Boss: Frost Spirit" },
						{ Text = "Total waves: 40" },
						{ Text = "Coins: 1500" },
						{ Text = "Gems: 75" },
						{ Text = "EXP: 300" }
					}
				},
				OnClick = function()
					sendVote("Frost") -- inferred equivalent call
				end
			}),
			PVP_lowRanksButton = v12 and createElement(v3, {
				LayoutOrder = 1,
				DifficultyText = "PVP_lowRanks",
				DifficultyAlias = "Basic Arena",
				Locked = v15 < v2.PVP_lowRanks.level,
				LevelRequired = v2.PVP_lowRanks.level,
				Image = v2.PVP_lowRanks.image,
				Votes = votes,
				Visible = votes.PVP_lowRanks ~= nil,
				Revamped = false,
				difficultyVoteCompleted = v14,
				tooltipData = {
					Header = "PVP Low Ranks",
					Subject = "Difficulty Information",
					Content = {
						{
							Text = "For players who want a more relaxed competitive experience with simple enemies."
						},
						{ Text = "Boss: Champion Templar" },
						{ Text = "Total waves: 30" },
						{ Text = "Coins: 500 (Max)" },
						{ Text = "EXP: 100 (Max)" }
					}
				},
				OnClick = function()
					sendVote("PVP_lowRanks") -- inferred equivalent call
				end
			}),
			PVP_midRanksButton = v12 and createElement(v3, {
				LayoutOrder = 2,
				DifficultyText = "PVP_midRanks",
				DifficultyAlias = "Molten Arena",
				Locked = v15 < v2.PVP_midRanks.level,
				LevelRequired = v2.PVP_midRanks.level,
				Image = v2.PVP_midRanks.image,
				Votes = votes,
				Visible = votes.PVP_midRanks ~= nil,
				Revamped = false,
				difficultyVoteCompleted = v14,
				tooltipData = {
					Header = "PVP Mid Ranks",
					Subject = "Difficulty Information",
					Content = {
						{
							Text = "A difficulty for more experienced PvP players that offers more unique and deadlier enemies."
						},
						{ Text = "Boss: Champion Templar" },
						{ Text = "Total waves: 30" },
						{ Text = "Coins: 500 (Max)" },
						{ Text = "EXP: 100 (Max)" }
					}
				},
				OnClick = function()
					sendVote("PVP_midRanks") -- inferred equivalent call
				end
			}),
			PVP_highRanksButton = v12 and createElement(v3, {
				LayoutOrder = 3,
				DifficultyText = "PVP_highRanks",
				DifficultyAlias = "Fallen Arena",
				Locked = v15 < v2.PVP_highRanks.level,
				LevelRequired = v2.PVP_highRanks.level,
				Image = v2.PVP_highRanks.image,
				Votes = votes,
				Visible = votes.PVP_highRanks ~= nil,
				Revamped = false,
				difficultyVoteCompleted = v14,
				tooltipData = {
					Header = "PVP High Ranks",
					Subject = "Difficulty Information",
					Content = {
						{
							Text = "An intense PvP game mode with deadlier and bulkier enemies. Only for the best of the best."
						},
						{ Text = "Boss: Champion Templar" },
						{ Text = "Total waves: 30" },
						{ Text = "Coins: 500 (Max)" },
						{ Text = "EXP: 100 (Max)" }
					}
				},
				OnClick = function()
					sendVote("PVP_highRanks") -- inferred equivalent call
				end
			})
		}),
		ready = createElement(Ready, {
			readyVisible = v6 and not v14,
			readyCount = readyCount,
			playerCount = #Players:GetPlayers(),
			OnClick = function()
				sendReady() -- inferred equivalent call
				Sound("Click"):Play()
			end
		}),
		vipAd = createElement(VipAd, { voteCompleted = v14 }),
		title = createElement(Title, {
			Visible = not (v4 or v14)
		})
	})
end