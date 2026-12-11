local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Interfaces = ReplicatedStorage.Client.Interfaces

local ImageLabel = require(Interfaces.Components.ImageLabel)
local React = require(ReplicatedStorage.Shared.UI.React)

local IconButton = require(Interfaces.Components.IconButton)
local useMediaQuery = require(Interfaces.Hooks.useMediaQuery)

local createElement = React.createElement
local Event = React.Event

local useMemo = React.useMemo

local CutSceneController = require(ReplicatedStorage.Client.Controllers.Shared.CutSceneController)

local cutscenes = ReplicatedStorage:WaitForChild("Content"):WaitForChild("Cutscenes")

return function(p)
	local mapped = useMediaQuery("large", true):map(function(p2)
		return p2 and UDim2.fromScale(0.6, 0.6) or UDim2.fromScale(0.8, 0.8)
	end)

	local v = useMemo(function()
		local lastTime = os.clock()
		local result = {}

		for _, moduleScript in cutscenes:GetChildren() do
			local module = require(moduleScript)

			local name = moduleScript.Name
			result[name] = createElement("ImageButton", {
				Size = UDim2.fromScale(0.32, 0.5),
				Image = "",
				ImageTransparency = 1,
				BackgroundColor3 = Color3.fromRGB(25, 25, 25),
				[Event.MouseButton1Click] = function()
					if os.clock() - lastTime < 2 then
						return
					end

					lastTime = os.clock()

					CutSceneController.PlayLocal(module.Name, moduleScript.Name):andThen(print):catch(warn)
				end
			}, {
				UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
					AspectRatio = 3
				}),
				corner = createElement("UICorner", { CornerRadius = UDim.new(0.075, 0) }),
				UIStroke = createElement("UIStroke", {
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
					Thickness = 0.02,
					Color = Color3.fromRGB(255, 255, 255),
					Transparency = 0.9
				}),
				SceneName = createElement("TextLabel", {
					Text = moduleScript.Name,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					FontFace = Font.new("Montserrat", Enum.FontWeight.Heavy),
					TextScaled = true,
					Size = UDim2.fromScale(0.8, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BorderSizePixel = 0,
					BackgroundTransparency = 1
				})
			})
		end

		return result
	end, {})

	return createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Visible = p.Visible
	}, {
		window = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = mapped,
			Visible = p.Visible
		}, {
			aspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 1.65 }),
			sizeConstraint = createElement("UISizeConstraint", { MaxSize = Vector2.new(900, 1e999) }),
			background = createElement(ImageLabel, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = "rbxassetid://93677620891960",
				Position = UDim2.fromScale(0.5, 0.509),
				Size = UDim2.fromScale(1.13, 1.21),
				disableSpinner = true,
				ZIndex = 1
			}),
			render = createElement(ImageLabel, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = "rbxassetid://123630164799190",
				ImageTransparency = 0.8,
				Position = UDim2.fromScale(0.5, 0.5),
				ScaleType = Enum.ScaleType.Crop,
				Size = UDim2.fromScale(1, 0.996),
				ZIndex = 2
			}, {
				corner = createElement("UICorner", { CornerRadius = UDim.new(0.0217, 0) })
			}),
			title = createElement("TextLabel", {
				BackgroundTransparency = 1,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.ExtraBold,
					Enum.FontStyle.Normal
				),
				Position = UDim2.fromScale(0.035, 0.03),
				Size = UDim2.fromScale(0.622, 0.08),
				Text = "Cutscenes",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 3
			}),
			subTitle = createElement("TextLabel", {
				BackgroundTransparency = 1,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Position = UDim2.fromScale(0.034, 0.12),
				Size = UDim2.fromScale(0.55, 0.05),
				Text = "Browse all cutscenes",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextTransparency = 0.4,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 3
			}),
			close = createElement(IconButton, {
				AnchorPoint = Vector2.new(1, 0),
				Size = UDim2.fromScale(0.044, 0.069),
				Position = UDim2.fromScale(0.982, 0.035),
				Color = Color3.fromRGB(255, 60, 60),
				ZIndex = 4,
				Clicked = function()
					if p.Close then
						p.Close()
					end
				end
			}),
			content = createElement("Frame", {
				BackgroundTransparency = 1,
				ClipsDescendants = true,
				Position = UDim2.fromScale(0.035, 0.18),
				Size = UDim2.fromScale(0.93, 0.76),
				ZIndex = 4
			}, {
				cutsceneList = createElement("ScrollingFrame", {
					Position = UDim2.fromScale(0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0),
					Size = UDim2.fromScale(1, 1),
					BorderSizePixel = 0,
					BackgroundTransparency = 1,
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					ScrollBarThickness = 8,
					ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0)
				}, {
					UIPadding = createElement("UIPadding", {
						PaddingTop = UDim.new(0, 8),
						PaddingBottom = UDim.new(0, 8),
						PaddingLeft = UDim.new(0, 16),
						PaddingRight = UDim.new(0, 8)
					}),
					UIListLayout = createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Wraps = true,
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
						VerticalAlignment = Enum.VerticalAlignment.Top,
						Padding = UDim.new(0.01, 0)
					}),
					items = createElement(React.Fragment, {}, v)
				})
			})
		})
	})
end