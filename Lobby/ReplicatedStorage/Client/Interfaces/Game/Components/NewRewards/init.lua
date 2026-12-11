local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local AudioPreloader = require(ReplicatedStorage.Shared.Modules.AudioPreloader)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GlowButton = require(ReplicatedStorage.Client.Interfaces.Components.GlowButton)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local RewardAddSelection = require(script.RewardAddSelection)
local RewardGameStat = require(script.RewardGameStat)
local RewardLevelSection = require(script.RewardLevelSection)
local RewardRewardsSection = require(script.RewardRewardsSection)
local RewardStats = require(script.RewardStats)
local RewardTowersBanner = require(script.RewardTowersBanner)
local RewardVictoryBanner = require(script.RewardVictoryBanner)
local TeamPlayersReward = require(script.TeamPlayersReward)
local Themes = require(script.Themes)

local createElement = React.createElement
local memo = React.memo
local useMemo = React.useMemo
local useEffect = React.useEffect

local v = { 6893281917, 6893283194, 6893283959 }

local v2 = {
	"Don't give up!",
	"Mission Failed, we'll get em' next time.",
	"The enemies got to the base!",
	"We'll get them next time!",
	"Oops! Try again!",
	"Strategy is key!",
	"We're overrun chief!",
	"We're toast!",
	"We need back up sergeant!",
	"Not enough numbers!",
	"Mistakes are just part of the journey..",
	"OOF!",
	"We have to fall back soldier!",
	"We just had our grave dug.."
}

local v3 = v[math.random(1, #v)]
local v4 = v2[math.random(1, #v2)]

local function NewRewards(props)
	local udim = UDim2.fromScale(0, 0)

	if props.hasVIP then
		udim = UDim2.fromScale(0, -0.16)
	end

	local players = useMemo(function()
		return Players:GetPlayers()
	end, { props.won })

	local v5, v6 = ReactFlow.useSpring({ target = 0, start = 0, damper = 0.3, speed = 7 })

	local transparency, v7 = ReactFlow.useTween({
		start = 1,
		target = 1,
		info = TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	})

	local v8, v9 = ReactFlow.useSpring({ start = 0, target = 0, damper = 0.6, speed = 30 })

	local position, v10 = ReactFlow.useSpring({
		start = UDim2.fromScale(0.5, 0),
		target = UDim2.fromScale(0.5, 0.2),
		damper = 0.4,
		speed = 20
	})

	local v11, v12 = ReactFlow.useSpring({ start = -0.4, target = -0.4, damper = 0.8, speed = 15 })

	local v13 = useTransparencyModifier(transparency)

	useEffect(function()
		v7({
			target = props.visible and 0 or 1
		})

		v9({
			target = props.visible and 1 or 0
		})
		local target

		if props.visible then
			target = UDim2.fromScale(0.5, 0.54)
		else
			target = UDim2.fromScale(0.5, 0.2)
		end

		v10({ target = target })

		v12({
			target = props.visible and 0 or -0.4
		})
	end, { props.visible })

	useEffect(function()
		local thread = task.spawn(function()
			while true do
				v6({ force = 10 })
				task.wait(2)
			end
		end)
		return function()
			task.cancel(thread)
		end
	end, {})

	local currentTeam = props.currentTeam or Enum2.Team.Player
	local winningTeam = props.winningTeam or Enum2.Team.Player

	local v14 = Themes.get(props.gameMode)
	local background = v14 and v14.background
	local commander = v14 and v14.commander
	local dialogs = v14 and v14.dialogs

	local v15 = props.visible and not props.won

	local v16 = useMemo(function()
		if dialogs and #dialogs > 0 then
			return dialogs[math.random(1, #dialogs)]
		end

		return nil
	end, { dialogs, v15 })

	local text = if v16 then v16.text else v4
	local voice = v16 and v16.voice
	local voiceDelay = v14 and v14.voiceDelay or 0

	useEffect(function()
		if not dialogs then
			return
		end

		local voices = {}

		for _, dialog in dialogs do
			if dialog.voice then
				table.insert(voices, dialog.voice)
			end
		end

		if #voices > 0 then
			AudioPreloader:queue(voices)
		end
	end, { dialogs })

	useEffect(function()
		if not (v15 and voice) then
			return nil
		end

		local rewardDialogVoice = Instance.new("Sound")
		rewardDialogVoice.Name = "RewardDialogVoice"
		rewardDialogVoice.SoundId = voice
		rewardDialogVoice.Volume = 0.9
		rewardDialogVoice:AddTag("Dialog")
		rewardDialogVoice.Parent = SoundService

		local thread = task.delay(voiceDelay, function()
			rewardDialogVoice:Play()
		end)

		return function()
			task.cancel(thread)
			rewardDialogVoice:Destroy()
		end
	end, { v15, voice, voiceDelay })

	local children = {}

	if props.visible then
		for k, gameStat in props.gameStats do
			children[k] = createElement(RewardGameStat, {
				leftText = gameStat.title,
				rightText = gameStat.value,
				visible = props.visible,
				index = k
			})
		end
	end

	local v17 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = position,
		Size = UDim2.fromScale(1.8, 1.05),
		Visible = props.visible
	}

	local commander2 = not props.won

	if commander2 then
		local image

		if commander then
			image = commander.image
		else
			image = "rbxassetid://" .. v3
		end

		local v18 = {
			Image = image,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = 0,
			Size = 0,
			ScaleType = 0
		}
		local position2

		if commander then
			position2 = commander.position
		else
			position2 = UDim2.fromScale(0.4, 0.1)
		end

		v18.Position = position2
		local size

		if commander then
			size = commander.size
		else
			size = UDim2.fromScale(0.43, 0.43)
		end

		v18.Size = size
		v18.ScaleType = Enum.ScaleType.Fit
		commander2 = createElement("ImageLabel", v18)
	end

	local bubble

	if not props.won then
		bubble = createElement("ImageLabel", {
			Image = "rbxassetid://6893248975",
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(10, 10, 118, 118),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = v5:map(function(p)
				return UDim2.new(0.53, 0, -0.1, -p * 20)
			end),
			Size = UDim2.fromScale(0.18, 0.1)
		}, {
			tail = createElement("ImageLabel", {
				Image = "rbxassetid://6893250260",
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 0, 1, -10),
				Size = UDim2.fromOffset(26, 17),
				ZIndex = 0
			}),
			textLabel = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/SourceSansPro.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Text = text,
				TextColor3 = Color3.fromRGB(45, 45, 45),
				TextScaled = true,
				TextSize = 18,
				TextStrokeTransparency = 0.9,
				TextWrapped = true,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, -10, 1, -10)
			}, {
				uITextSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 18 })
			})
		}) or nil
	end

	return createElement("Frame", v17, {
		commander = commander2,
		bubble = bubble,
		Background = background and createElement(background, {
			visible = props.visible,
			transparency = transparency
		}),
		uIScale = createElement("UIScale", {
			Scale = v8:map(function(p)
				return p * 0.6
			end)
		}),
		uIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
			AspectRatio = 1.28,
			AspectType = Enum.AspectType.ScaleWithParentSize,
			DominantAxis = Enum.DominantAxis.Height
		}),
		RewardsScreen = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(18, 18, 18),
			BackgroundTransparency = background and 1 or v13(0.01),
			Position = UDim2.fromScale(0.5, 0.47),
			Size = UDim2.fromScale(0.91102, 0.596859)
		}, {
			uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.0175439, 0) }),
			uIStroke = createElement("UIStroke", {
				Color = Color3.new(1, 1, 1),
				Thickness = 5,
				Transparency = background and 1 or v13(0.86)
			}),
			ButtonFrame = createElement("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 1,
				Position = v11:map(function(p)
					return UDim2.fromScale(p, 1.3) + udim
				end),
				Size = UDim2.fromScale(1, 0.2)
			}, {
				UIListLayout = createElement("UIListLayout", {
					Padding = UDim.new(0.05, 0),
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder
				}),
				ContinueBtn = props.canContinue and createElement(GlowButton, {
					text = "Continue",
					Size = UDim2.fromScale(0.35, 0.75),
					color = Color3.fromRGB(46, 255, 74),
					LayoutOrder = 3,
					clicked = function()
						if props.continueClicked then
							props.continueClicked()
						end
					end,
					transparency = transparency,
					textScale = 1.2,
					stroke = true
				}),
				PlayAgain = props.playAgain and createElement(GlowButton, {
					text = props.playAgainText or "Play Again",
					Size = UDim2.fromScale(0.35, 0.75),
					LayoutOrder = 2,
					color = props.canContinue and Color3.fromRGB(98, 171, 255) or Color3.fromRGB(46, 255, 74),
					clicked = function()
						if props.playAgainClicked then
							props.playAgainClicked()
						end
					end,
					transparency = transparency,
					textScale = 1.2,
					stroke = true
				}),
				ReturnToLobby = createElement(GlowButton, {
					LayoutOrder = 1,
					text = "Return To Lobby",
					Size = UDim2.fromScale(0.35, 0.75),
					color = Color3.fromRGB(160, 160, 160),
					clicked = function()
						if props.returnToLobbyClicked then
							props.returnToLobbyClicked()
						end
					end,
					transparency = transparency,
					textScale = 1.2,
					stroke = true
				})
			}),
			TryAgain = props.tryAgain and createElement(GlowButton, {
				text = props.tryAgainText or "Try again",
				Size = UDim2.fromScale(0.32, 0.135),
				Position = v11:map(function(p)
					return UDim2.fromScale(p + 0.5, 1.491) + udim
				end),
				color = Color3.fromRGB(255, 201, 22),
				clicked = function()
					if props.tryAgainClicked then
						props.tryAgainClicked()
					end
				end,
				transparency = transparency,
				textScale = 1.2,
				stroke = true
			}),
			RewardAd = createElement(RewardAddSelection, {
				hasVIP = props.hasVIP or false,
				vipPrice = props.vipPrice or 100,
				vipClicked = props.vipClicked,
				visible = props.visible,
				transparency = transparency
			}),
			RewardsSection = props.visible and createElement(RewardRewardsSection, {
				rewards = props.rewards,
				visible = props.visible,
				transparency = transparency
			}),
			LevelSection = createElement(RewardLevelSection, {
				previousLevel = props.previousLevel or 1,
				newLevel = props.newLevel or 2,
				currentXP = props.currentXP or 0,
				xpEarned = props.xpEarned or 1000,
				visible = props.visible
			}),
			gameStats = createElement(RewardStats, {
				adVisible = props.adVisible or false,
				adText = props.adText or "Claim 2x Rewards!",
				adClicked = props.adClicked,
				stars = props.stars,
				visible = props.visible
			}, children),
			RewardBanner = createElement(RewardVictoryBanner, {
				won = props.won,
				team = winningTeam,
				currentTeam = currentTeam,
				isPVP = props.isPVP or false,
				visible = props.visible
			}),
			Players = props.isPVP and createElement(TeamPlayersReward, {
				players = players,
				team = winningTeam,
				visible = props.visible
			}),
			RewardTowers = not props.isPVP and props.won and createElement(RewardTowersBanner, {
				towers = props.towers or { Medic = "Mermaid", Assassin = "Default" },
				visible = props.visible
			})
		})
	})
end

return memo(NewRewards)