local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local function CutsceneDiagnosticReport(p)
	local ref = React.useRef(nil)
	local report = p.report
	local function selectAll()
		local current = ref.current

		if current then
			current.Text = report
			current:CaptureFocus()
			current.CursorPosition = #report + 1
			current.SelectionStart = 1
		end
	end

	return createElement("TextButton", {
		Name = "CutsceneDiagnosticReport",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(),
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Selectable = false,
		Active = true,
		Modal = true,
		ZIndex = 20
	}, {
		panel = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.9, 0.8),
			BackgroundColor3 = Color3.fromRGB(25, 26, 29),
			BorderSizePixel = 0,
			ZIndex = 21
		}, {
			constraint = createElement("UISizeConstraint", { MaxSize = Vector2.new(900, 650) }),
			title = createElement("TextLabel", {
				Position = UDim2.fromOffset(16, 10),
				Size = UDim2.new(1, -100, 0, 26),
				BackgroundTransparency = 1,
				Text = "CAMERA DIAGNOSTICS",
				Font = Enum.Font.GothamMedium,
				TextSize = 14,
				TextColor3 = Color3.fromRGB(239, 181, 88),
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 22
			}),
			close = createElement("TextButton", {
				Position = UDim2.new(1, -80, 0, 10),
				Size = UDim2.fromOffset(64, 28),
				BackgroundColor3 = Color3.fromRGB(36, 38, 42),
				BorderSizePixel = 0,
				Text = "Close",
				Font = Enum.Font.GothamMedium,
				TextSize = 12,
				TextColor3 = Color3.fromRGB(232, 232, 234),
				Selectable = true,
				ZIndex = 22,
				[React.Event.Activated] = p.onClose
			}),
			hint = createElement("TextLabel", {
				Position = UDim2.fromOffset(16, 44),
				Size = UDim2.new(1, -32, 0, 42),
				BackgroundTransparency = 1,
				Text = "Select all, copy (Ctrl+C / Cmd+C), then paste the report into the chat. Playback continues while this snapshot stays fixed.",
				Font = Enum.Font.Gotham,
				TextSize = 12,
				TextColor3 = Color3.fromRGB(190, 193, 200),
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				ZIndex = 22
			}),
			scroll = createElement("ScrollingFrame", {
				Position = UDim2.fromOffset(16, 92),
				Size = UDim2.new(1, -32, 1, -150),
				BackgroundColor3 = Color3.fromRGB(16, 17, 19),
				BorderSizePixel = 0,
				CanvasSize = UDim2.new(),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ScrollBarThickness = 6,
				ZIndex = 22
			}, {
				text = createElement("TextBox", {
					ref = ref,
					Name = "ReportText",
					Size = UDim2.new(1, -12, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					Text = report,
					Font = Enum.Font.Code,
					TextSize = 12,
					TextColor3 = Color3.fromRGB(232, 232, 234),
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					ClearTextOnFocus = false,
					MultiLine = true,
					Selectable = true,
					ZIndex = 23,
					[React.Event.FocusLost] = function(p2)
						p2.Text = report
					end
				})
			}),
			selectAll = createElement("TextButton", {
				Position = UDim2.new(0, 16, 1, -46),
				Size = UDim2.new(1, -32, 0, 30),
				BackgroundColor3 = Color3.fromRGB(239, 181, 88),
				BorderSizePixel = 0,
				Text = "Select all",
				Font = Enum.Font.GothamMedium,
				TextSize = 13,
				TextColor3 = Color3.fromRGB(25, 26, 29),
				Selectable = true,
				ZIndex = 22,
				[React.Event.Activated] = selectAll
			})
		})
	})
end

return CutsceneDiagnosticReport