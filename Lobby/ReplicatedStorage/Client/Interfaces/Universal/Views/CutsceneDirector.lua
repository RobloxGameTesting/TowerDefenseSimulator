local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local CutsceneDiagnosticReport = require(script.Parent.Parent.Components.CutsceneDiagnosticReport)
local CutsceneDiagnostics = require(ReplicatedStorage.Client.Modules.CutsceneDiagnostics)
local CutsceneDirector = require(script.Parent.Parent.Components.CutsceneDirector)
local React = require(ReplicatedStorage.Shared.UI.React)
local CutsceneDemoSession = require(ReplicatedStorage.Client.Modules.CutsceneDemoSession)
local CutsceneSubtitleContent = require(script.Parent.Parent.Components.CutsceneSubtitleContent)
local SubtitleStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.SubtitleStore)
local CutsceneTitleCardContent = require(script.Parent.Parent.Components.CutsceneTitleCardContent)

local createElement = React.createElement

local function DirectorSession(p)
	local ref = React.useRef(nil)
	local state, setState = React.useState(nil)
	local state2, setState2 = React.useState(false)
	local state3, setState3 = React.useState(nil)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef({})
	local ref4 = React.useRef(false)
	local v, v2 = React.useBinding(0)
	local onClose = p.onClose
	local v3

	if state == nil then
		v3 = false
	else
		v3 = state.playing and not state2
	end

	React.useEffect(function()
		SubtitleStore.setDirectorPreviewEnabled(v3)
		return function()
			SubtitleStore.setDirectorPreviewEnabled(false)
		end
	end, { v3 })

	React.useEffect(function()
		local current = CutsceneDemoSession.new(v2)
		local current2 = CutsceneDiagnostics.new()
		ref2.current = current2
		ref.current = current
		setState(current:GetSnapshot())
		local v4 = nil
		local v5 = nil
		local count = 0

		RunService:BindToRenderStep("CutsceneDirectorDiagnostics", Enum.RenderPriority.Last.Value + 1, function(dt)
			local player = current:GetPlayer()
			local currentCamera = workspace.CurrentCamera

			if not (player and currentCamera) then
				return
			end

			if player ~= v5 then
				current2:Clear()
				v5 = player
				ref3.current = {
					scene = current.selected and current.selected.id,
					catalogId = current.selected and current.selected.rawId,
					sourceFPS = player.FrameRate
				}
			end

			if currentCamera ~= v4 then
				count += 1
				v4 = currentCamera
			end

			local inspectPlayback = CutsceneDemoSession.InspectPlayback(player)
			current2:Record({
				time = player.TimePosition,
				dt = dt,
				frame = inspectPlayback.Frame,
				camera = currentCamera.CFrame,
				renderCamera = currentCamera:GetRenderCFrame(),
				attachment = inspectPlayback.Attachment,
				fov = currentCamera.FieldOfView,
				cameraId = count,
				cameraType = currentCamera.CameraType.Name,
				paused = player:IsPaused(),
				freecam = current.freecam:IsEnabled()
			})
		end)
		local total = 0
		local heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
			current.transition:Step(dt)
			total += dt

			if total < 0.1 then
				return
			end

			total = 0

			if not CutsceneDemoSession.CanUse() then
				onClose()
				return
			end

			current:Update()
			setState(current:GetSnapshot())
		end)
		local inputBeganConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
			local v6

			if input.KeyCode == Enum.KeyCode.Space then
				v6 = current.freecam:IsEnabled()
			else
				v6 = false
			end

			if ref4.current or gameProcessed and not v6 or UserInputService:GetFocusedTextBox() then
				return
			end

			if input.KeyCode == Enum.KeyCode.Space then
				current:TogglePause()
			elseif input.KeyCode == Enum.KeyCode.C then
				current:ToggleFreecam()
			elseif input.KeyCode == Enum.KeyCode.Comma then
				current:Step(-1)
			elseif input.KeyCode == Enum.KeyCode.Period then
				current:Step(1)
			elseif input.KeyCode == Enum.KeyCode.B then
				current:Bookmark()
			elseif input.KeyCode == Enum.KeyCode.H then
				setState2(function(p2): boolean
					return not p2
				end)
			end
		end)
		return function()
			RunService:UnbindFromRenderStep("CutsceneDirectorDiagnostics")
			ref2.current = nil
			heartbeatConnection:Disconnect()
			inputBeganConnection:Disconnect()
			ref.current = nil
			current:Destroy()
		end
	end, { onClose, v2 })

	if not state then
		return nil
	end

	local function action(p2: string, ...)
		local current = ref.current

		if current then
			current[p2](current, ...)
			setState(current:GetSnapshot())
		end
	end

	local clone = table.clone(state)
	local subtitle

	if v3 then
		subtitle = createElement(React.Fragment, nil, {
			subtitle = createElement(CutsceneSubtitleContent, {
				size = UDim2.new(0.94, 0, 1, -12),
				position = UDim2.new(0.5, 0, 1, -12),
				anchorPoint = Vector2.new(0.5, 1)
			}),
			titleCard = createElement(CutsceneTitleCardContent)
		})
	end

	clone.subtitle = subtitle

	function clone.onSelect(p2)
		action("Select", p2)
	end
	function clone.onPlay()
		action("Play")
	end
	function clone.onEngine(p2)
		action("SetEngine", p2)
	end
	function clone.onQueueAdd()
		action("AddToQueue")
	end
	function clone.onQueueRemove(p2)
		action("RemoveFromQueue", p2)
	end
	function clone.onQueuePlay()
		action("PlayQueue")
	end
	function clone.onStop()
		action("Stop")
	end
	function clone.onTogglePause()
		action("TogglePause")
	end
	function clone.onSeek(p2)
		action("Seek", p2)
	end
	function clone.onStep(p2)
		action("Step", p2)
	end
	function clone.onToggleFreecam()
		action("ToggleFreecam")
	end
	function clone.onToggleLoop()
		action("ToggleLoop")
	end
	function clone.onAudioMode(p2)
		action("SetAudioMode", p2)
	end
	function clone.onBookmark()
		action("Bookmark")
	end
	function clone.onRecallCue(p2)
		action("RecallCue", p2)
	end
	function clone.onRemoveCue(p2)
		action("RemoveCue", p2)
	end
	function clone.onToggleShotGuide()
		action("ToggleShotGuide")
	end
	function clone.onToggleGizmos()
		action("ToggleGizmos")
	end
	function clone.onTitleCardChange(p2, p3)
		action("SetTitleCard", p2, p3)
	end
	function clone.onAddTitleCard()
		action("AddTitleCard")
	end
	function clone.onRemoveTitleCard(p2)
		action("RemoveTitleCard", p2)
	end
	function clone.onCopyTitleCards()
		action("CopyTitleCards")
	end
	function clone.onTogglePresentation()
		setState2(true)
	end
	clone.onClose = onClose
	function clone.onExportDiagnostics()
		local current = ref2.current
		local current2 = ref.current

		if not (current and current2) then
			return
		end

		local currentCamera = workspace.CurrentCamera
		local current3 = ref3.current
		local player = current2:GetPlayer()
		local v4

		if player then
			v4 = CutsceneDemoSession.InspectPlayback(player, true)
		end

		ref4.current = true
		setState3(current:Export({
			scene = current3.scene,
			catalogId = current3.catalogId,
			placeId = game.PlaceId,
			placeVersion = game.PlaceVersion,
			studio = RunService:IsStudio(),
			vr = UserInputService.VREnabled,
			viewport = currentCamera and { currentCamera.ViewportSize.X, currentCamera.ViewportSize.Y } or nil,
			sourceFPS = current3.sourceFPS,
			exportedAt = os.date("!%Y-%m-%dT%H:%M:%SZ"),
			status = current2.status,
			engine = current2.engine,
			playbackStats = v4 and v4.Stats,
			rigPoses = v4 and v4.Rigs,
			cameraPoses = v4 and v4.Cameras,
			mediaPlayback = v4 and v4.Media
		}))
	end
	local fragment = React.Fragment
	local v4 = {
		transition = createElement("Frame", {
			Name = "QueueTransition",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(),
			BackgroundTransparency = v:map(function(p2)
				return 1 - p2
			end),
			BorderSizePixel = 0,
			ZIndex = 0
		}),
		desk = createElement("Frame", {
			ZIndex = 1,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Visible = not state2
		}, {
			director = createElement(CutsceneDirector, clone)
		}),
		restore = 0,
		report = 0
	}
	local restore

	if state2 then
		restore = createElement("TextButton", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -24, 0, 60),
			Size = UDim2.fromOffset(188, 32),
			BackgroundColor3 = Color3.fromRGB(25, 26, 29),
			BackgroundTransparency = 0.25,
			TextColor3 = Color3.fromRGB(239, 181, 88),
			BorderSizePixel = 0,
			Text = "SHOW DEBUGGER   [H]",
			Font = Enum.Font.GothamMedium,
			TextSize = 12,
			Selectable = true,
			[React.Event.Activated] = function()
				setState2(false)
			end
		}, {
			corner = createElement("UICorner", { CornerRadius = UDim.new(0, 3) })
		})
	end

	v4.restore = restore
	local report

	if state3 then
		report = createElement(CutsceneDiagnosticReport, {
			report = state3,
			onClose = function()
				ref4.current = false
				setState3(nil)
			end
		})
	end

	v4.report = report
	return createElement(fragment, nil, v4)
end

local function StudioCutsceneDirectorView(p)
	local state, setState = React.useState(false)
	local onClose = React.useCallback(function()
		setState(false)
	end, {})
	local setDisplayOrder = p.setDisplayOrder
	local setIgnoreGuiInset = p.setIgnoreGuiInset

	React.useEffect(function()
		setDisplayOrder(20000)
		setIgnoreGuiInset(true)
	end, { setDisplayOrder, setIgnoreGuiInset })

	React.useEffect(function()
		local inputBeganConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if
				not gameProcessed
				and input.KeyCode == Enum.KeyCode.F8
				and not UserInputService:GetFocusedTextBox()
				and CutsceneDemoSession.CanUse()
			then
				setState(function(p2): boolean
					return not p2
				end)
			end
		end)
		return function()
			inputBeganConnection:Disconnect()
		end
	end, {})

	if state then
		return createElement(DirectorSession, { onClose = onClose })
	end

	return createElement("TextButton", {
		Name = "OpenDirector",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -24, 0, 60),
		Size = UDim2.fromOffset(188, 36),
		BackgroundColor3 = Color3.fromRGB(25, 26, 29),
		TextColor3 = Color3.fromRGB(239, 181, 88),
		BorderSizePixel = 0,
		Text = "CUTSCENE DEBUGGER [F8]",
		Font = Enum.Font.GothamMedium,
		TextSize = 11,
		Selectable = true,
		[React.Event.Activated] = function()
			if CutsceneDemoSession.CanUse() then
				setState(true)
			end
		end
	}, {
		Corner = createElement("UICorner", { CornerRadius = UDim.new(0, 3) }),
		Stroke = createElement("UIStroke", { Color = Color3.fromRGB(55, 57, 63) })
	})
end

local function CutsceneDirectorView(p)
	if RunService:IsStudio() then
		return createElement(StudioCutsceneDirectorView, p)
	end

	return nil
end

return CutsceneDirectorView