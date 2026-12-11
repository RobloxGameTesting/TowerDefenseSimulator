local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)

local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local RuntimeLib = require(ReplicatedStorage2:WaitForChild("rbxts"):WaitForChild("RuntimeLib"))
local import = RuntimeLib.import
local script2 = script
local ReplicatedStorage3 = game:GetService("ReplicatedStorage")
local v = import(script2, ReplicatedStorage3, "Client", "Interfaces", "Components", "Button")

local import2 = RuntimeLib.import
local script3 = script
local ReplicatedStorage4 = game:GetService("ReplicatedStorage")
local v2 = import2(script3, ReplicatedStorage4, "Client", "Interfaces", "Universal", "Components", "Header")

local import3 = RuntimeLib.import
local script4 = script
local ReplicatedStorage5 = game:GetService("ReplicatedStorage")
local v3 = import3(script4, ReplicatedStorage5, "Client", "Interfaces", "Universal", "Components", "TopBanner")

local import4 = RuntimeLib.import
local script5 = script
local ReplicatedStorage6 = game:GetService("ReplicatedStorage")
local thumbnail = import4(
	script5,
	ReplicatedStorage6,
	"Client",
	"Interfaces",
	"Lobby",
	"Components",
	"Tutorial",
	"Thumbnail"
).Thumbnail
local import5 = RuntimeLib.import
local script = script
local ReplicatedStorage7 = game:GetService("ReplicatedStorage")
local tutorialRewards = import5(
	script,
	ReplicatedStorage7,
	"Client",
	"Interfaces",
	"Lobby",
	"Components",
	"Tutorial",
	"TutorialRewards"
).TutorialRewards
return {
	TutorialWindow = function(props)
		local v4 = {
			Visible = props.Visible,
			AnchorPoint = props.AnchorPoint,
			Size = props.Size,
			Position = props.Position,
			BackgroundTransparency = 0.3,
			BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		}

		local children = { React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }) }

		local count = #children

		local scale = props.Scale
		local v5 = {
			Scale = scale == nil and 1 or scale
		}

		children[count + 1] = React.createElement("UIScale", v5)
		children[count + 2] = React.createElement(v3, {
			key = "top-banner",
			Size = UDim2.new(1, 0, 0, 100),
			Title = "Tutorial",
			SmallTitle = "New Objective",
			RemoveGradient = true,
			BackgroundTransparency = 1
		}, { React.createElement("ImageLabel", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Image = "rbxassetid://16452280680",
				ScaleType = Enum.ScaleType.Crop,
				ZIndex = 0
			}, { React.createElement("UIGradient", {
					Color = ColorSequence.new(Color3.fromRGB(255, 255, 255)),
					Rotation = -90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0.719),
						NumberSequenceKeypoint.new(0.279, 0.781),
						NumberSequenceKeypoint.new(1, 1)
					})
				}) }) })

		children[count + 3] = React.createElement(
			"Frame",
			{
				AnchorPoint = Vector2.new(1, 0),
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 550, 1, -100),
				Position = UDim2.new(1, 0, 0, 100)
			},
			{
				React.createElement(v2, {
					key = "objective-header",
					Position = UDim2.fromOffset(48, 20),
					Size = UDim2.new(0.5, 0, 0, 32),
					Title = "Objective",
					TitleIcon = "rbxassetid://16380994239",
					TextSize = 22
				}),
				React.createElement("TextLabel", {
					AnchorPoint = Vector2.new(0.5, 0),
					Position = UDim2.new(0.5, 0, 0, 70),
					Size = UDim2.new(1, -64, 0, 64),
					BackgroundTransparency = 1,
					Text = "Welcome Recruit! We would like to invite you to start out playing the tutorial!",
					TextScaled = true,
					TextColor3 = Color3.fromRGB(213, 213, 213),
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Bold,
						Enum.FontStyle.Normal
					),
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top
				}, { React.createElement("UITextSizeConstraint", { MaxTextSize = 20 }) }),
				React.createElement(v2, {
					key = "reward-header",
					Position = UDim2.fromOffset(48, 130),
					Size = UDim2.new(0.5, 0, 0, 32),
					Title = "Rewards",
					TitleIcon = "rbxassetid://16381447184",
					TextSize = 24
				}),
				React.createElement(tutorialRewards, {
					Size = UDim2.fromOffset(128, 80),
					Position = UDim2.new(0.5, 0, 0, 225),
					AnchorPoint = Vector2.new(0.5, 0)
				}),
				React.createElement(v, {
					key = "start-button",
					Text = "Start",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Size = UDim2.fromOffset(160, 46),
					Position = UDim2.new(0.5, -100, 1, -48),
					Color = Color3.fromRGB(10, 220, 80),
					TextFontSize = 32,
					TextScaled = true,
					TextStrokeTransparency = 0,
					Clicked = props.OnStartClicked
				}),
				React.createElement(v, {
					key = "skip-button",
					Text = "Skip",
					AnchorPoint = Vector2.new(0.5, 0.5),
					Size = UDim2.fromOffset(160, 46),
					Position = UDim2.new(0.5, 100, 1, -48),
					Color = Color3.fromRGB(229, 40, 40),
					TextFontSize = 32,
					TextScaled = true,
					TextStrokeTransparency = 0,
					Clicked = props.OnSkipClicked
				})
			}
		)

		children[count + 4] = React.createElement(thumbnail, {
			Size = UDim2.fromOffset(300, 400),
			Position = UDim2.new(0, 175, 0.5, 50),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Image = "rbxassetid://16478571403",
			Description = "Learn the basics of TDS!"
		})

		return React.createElement("Frame", v4, children)
	end
}