local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local IconButton = require(ReplicatedStorage.Client.Interfaces.Components.IconButton)
local React = require(ReplicatedStorage.Shared.UI.React)
local RewardList = require(script.Parent.RewardList)

local createElement = React.createElement
local Change = React.Change
local memo = React.memo

local LocalPlayer = Players.LocalPlayer

local function getShownRewardKeys()
	local dailySpinShownRewardKeys = LocalPlayer:GetAttribute("DailySpinShownRewardKeys")

	if typeof(dailySpinShownRewardKeys) ~= "string" then
		return nil
	end

	local success, result = pcall(function()
		return HttpService:JSONDecode(dailySpinShownRewardKeys)
	end)

	return if success and typeof(result) == "table" then result else nil
end

local function ShopPanel(p)
	local state, setState = React.useState(getShownRewardKeys)
	local state2, setState2 = React.useState(1)

	React.useEffect(function()
		local dailySpinShownRewardKeysChangedConnection = LocalPlayer:GetAttributeChangedSignal("DailySpinShownRewardKeys"):Connect(function()
			setState(getShownRewardKeys())
		end)

		setState(getShownRewardKeys())

		return function()
			dailySpinShownRewardKeysChangedConnection:Disconnect()
		end
	end, {})

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.new(),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(2, 0.86),
		ZIndex = 100,
		[Change.AbsoluteSize] = function(p2)
			if p2.AbsoluteSize.Y > 0 then
				setState2(p2.AbsoluteSize.Y / 800)
			end
		end
	}, {
		uIAspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 2.83 }),
		shopPanel = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.new(),
			BackgroundTransparency = 0.15,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(560, 933),
			ZIndex = 101
		}, {
			corner = createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
			stroke = createElement("UIStroke", {
				Color = Color3.fromRGB(244, 244, 244),
				Thickness = 3.5,
				Transparency = 0.05
			}),
			title = createElement("TextLabel", {
				BackgroundTransparency = 1,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				Size = UDim2.new(1, -118, 0, 34),
				Text = "Spin Wheel Odds",
				TextColor3 = Color3.new(1, 1, 1),
				TextSize = 28,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 102
			}),
			close = createElement(IconButton, {
				AnchorPoint = Vector2.new(1, 0),
				Color = Color3.fromRGB(255, 60, 60),
				Clicked = p.OnClose,
				Position = UDim2.fromScale(0.985, 0.025),
				Size = UDim2.fromOffset(44, 44),
				ZIndex = 103
			}),
			padding = createElement("UIPadding", {
				PaddingBottom = UDim.new(0, 18),
				PaddingLeft = UDim.new(0, 18),
				PaddingRight = UDim.new(0, 18),
				PaddingTop = UDim.new(0, 18)
			}),
			uIAspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 0.7 }),
			uIScale = createElement("UIScale", { Scale = state2 }),
			subtitle = createElement("TextLabel", {
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamMedium,
				Position = UDim2.new(0, 0, 0, 42),
				Size = UDim2.new(1, 0, 0, 28),
				Text = "Darkened items are not on the wheel. They change every spin.",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 15,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 102
			}),
			list = createElement("ScrollingFrame", {
				Active = true,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				CanvasSize = UDim2.fromScale(0, 0),
				ClipsDescendants = true,
				ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
				Position = UDim2.new(0, 0, 0, 82),
				ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
				ScrollBarImageTransparency = 0.2,
				ScrollBarThickness = 5,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				Selectable = true,
				SelectionGroup = true,
				Size = UDim2.new(1, 0, 1, -82),
				ZIndex = 102
			}, {
				rows = createElement(RewardList, { shownRewardKeys = state })
			})
		})
	})
end

return memo(ShopPanel)