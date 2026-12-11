local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local CutsceneCameraState = require(script.Parent.CutsceneCameraState)

local count = 0
local v = nil

local Read = CutsceneCameraState.Read
local Restore = CutsceneCameraState.Restore

local function applyDeadzone(vector2: Vector2) -- 2 equivalent calls inferred from this helper
	local magnitude = vector2.Magnitude

	if magnitude <= 0.15 then
		return Vector2.zero
	end

	return vector2.Unit * math.clamp((magnitude - 0.15) / 0.85, 0, 1)
end

return {
	new = function()
		count += 1
		local formatted = `CutsceneDemoFreecamInput{count}`
		local formatted2 = `CutsceneDemoFreecamRestore{count}`
		local formatted3 = `CutsceneDemoFreecamRender{count}`
		local v2 = {}
		local flag = false
		local flag2 = false
		local v3 = nil
		local v4 = nil
		local v5 = nil
		local connections = {}
		local v6 = {}
		local v7 = Vector2.zero
		local v8 = Vector2.zero
		local v9 = 0
		local v10 = 0
		local v11 = false
		local mouseBehavior = Enum.MouseBehavior.Default
		local mouseIconEnabled = true
		local v12 = Vector3.new(0, 0, 0)
		local v13 = Vector3.new(0, 0, 0)
		local v14 = 0
		local v15 = 0
		local v16 = 1

		local function setLooking(flag3: boolean) -- 3 equivalent calls inferred from this helper
			if v11 == flag3 then
				return
			end

			v11 = flag3

			if flag3 then
				mouseBehavior = UserInputService.MouseBehavior
				mouseIconEnabled = UserInputService.MouseIconEnabled
				UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
				UserInputService.MouseIconEnabled = false
			else
				UserInputService.MouseBehavior = mouseBehavior
				UserInputService.MouseIconEnabled = mouseIconEnabled
			end
		end

		local function resetInput() -- 2 equivalent calls inferred from this helper
			table.clear(v6)
			v7 = Vector2.zero
			v8 = Vector2.zero
			v9 = 0
			v10 = 0
			v13 = Vector3.new(0, 0, 0)
			setLooking(false) -- inferred equivalent call
		end

		local function restoreOwnedCamera() -- 2 equivalent calls inferred from this helper
			if v3 and v4 and v5 then
				CutsceneCameraState.RestoreOwned(v3, v4, v5)
			end
		end

		function v2:Disable()
			if not flag then
				return
			end

			flag = false
			RunService:UnbindFromRenderStep(formatted2)
			RunService:UnbindFromRenderStep(formatted3)
			ContextActionService:UnbindAction(formatted)

			for _, connection in connections do
				connection:Disconnect()
			end

			table.clear(connections)
			resetInput() -- inferred equivalent call

			if v3 and workspace.CurrentCamera == v3 and v3 and v4 and v5 then
				CutsceneCameraState.RestoreOwned(v3, v4, v5)
			end

			v3 = nil
			v4 = nil
			v5 = nil

			if v == self then
				v = nil
			end
		end

		function v2.IsEnabled(_)
			return flag
		end

		function v2.GetViewpoint(_)
			if flag then
				return CFrame.new(v12) * CFrame.fromOrientation(v14, v15, 0)
			end

			return nil
		end

		function v2.GetShot(_)
			if flag and v4 then
				return v4.CFrame, v4.FieldOfView
			end

			return nil, nil
		end

		function v2:SetViewpoint(cframe: CFrame): boolean
			if not self:Enable() then
				return false
			end

			v12 = cframe.Position
			v14, v15 = cframe:ToOrientation()
			v13 = Vector3.new(0, 0, 0)

			if v3 then
				CutsceneCameraState.ApplyObserver(v3, cframe)
				v5 = Read(v3)
			end

			return true
		end

		function v2.WithAuthoredCamera(_, callback)
			if not (flag and v3) then
				callback()
				return
			end

			restoreOwnedCamera() -- inferred equivalent call
			local success, result = pcall(callback)

			if flag and v3 then
				v4 = Read(v3)

				if v5 then
					Restore(v3, v5)
				end
			end

			if not success then
				error(result, 0)
			end
		end

		function v2:Enable(): boolean
			if flag2 then
				return false
			end

			if flag then
				return true
			end

			local currentCamera = workspace.CurrentCamera

			if not currentCamera then
				return false
			end

			if v then
				v:Disable()
			end

			v = self
			v3 = currentCamera
			v4 = Read(currentCamera)
			v12 = currentCamera.CFrame.Position
			v14, v15 = currentCamera.CFrame:ToOrientation()
			v16 = 1
			flag = true
			CutsceneCameraState.ApplyObserver(currentCamera, CFrame.new(v12) * CFrame.fromOrientation(v14, v15, 0))

			v5 = Read(currentCamera)

			ContextActionService:BindActionAtPriority(formatted, function(_, p, p2)
				local v17 = p == Enum.UserInputState.End or p == Enum.UserInputState.Cancel
				local keyCode = p2.KeyCode

				if keyCode == Enum.KeyCode.ButtonA and GuiService.SelectedObject then
					return Enum.ContextActionResult.Pass
				end

				if UserInputService:GetFocusedTextBox() then
					resetInput() -- inferred equivalent call
				elseif keyCode == Enum.KeyCode.Thumbstick1 then
					local v18

					if v17 then
						v18 = Vector2.zero
					else
						v18 = applyDeadzone(Vector2.new(p2.Position.X, p2.Position.Y)) -- inferred equivalent call
					end

					v7 = v18
				elseif keyCode == Enum.KeyCode.Thumbstick2 then
					local v18

					if v17 then
						v18 = Vector2.zero
					else
						v18 = applyDeadzone(Vector2.new(p2.Position.X, p2.Position.Y)) -- inferred equivalent call
					end

					v8 = v18
				elseif keyCode == Enum.KeyCode.ButtonR2 then
					v9 = v17 and 0 or p2.Position.Z
				elseif keyCode == Enum.KeyCode.ButtonL2 then
					v10 = v17 and 0 or p2.Position.Z
				else
					v6[keyCode] = not v17
				end

				return Enum.ContextActionResult.Sink
			end, false, Enum.ContextActionPriority.High.Value + 1, Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D, Enum.KeyCode.Q, Enum.KeyCode.E, Enum.KeyCode.Up, Enum.KeyCode.Down, Enum.KeyCode.Left, Enum.KeyCode.Right, Enum.KeyCode.Space, Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift, Enum.KeyCode.Thumbstick1, Enum.KeyCode.Thumbstick2, Enum.KeyCode.ButtonL2, Enum.KeyCode.ButtonR2, Enum.KeyCode.ButtonL3, Enum.KeyCode.ButtonA)

			table.insert(connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
				if
					not gameProcessed
					and not UserInputService:GetFocusedTextBox()
					and input.UserInputType == Enum.UserInputType.MouseButton2
				then
					setLooking(true) -- inferred equivalent call
				end
			end))

			table.insert(connections, UserInputService.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton2 then
					setLooking(false) -- inferred equivalent call
				end
			end))

			table.insert(connections, UserInputService.InputChanged:Connect(function(input, gameProcessed)
				if not gameProcessed and input.UserInputType == Enum.UserInputType.MouseWheel then
					v16 = math.clamp(v16 * 1.25 ^ input.Position.Z, 0.125, 8)
				end
			end))

			table.insert(connections, UserInputService.WindowFocusReleased:Connect(resetInput))
			table.insert(connections, UserInputService.TextBoxFocused:Connect(resetInput))
			table.insert(connections, UserInputService.GamepadDisconnected:Connect(resetInput))
			table.insert(connections, workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
				if workspace.CurrentCamera ~= v3 then
					self:Disable()
				end
			end))

			RunService:BindToRenderStep(formatted2, Enum.RenderPriority.Camera.Value, function()
				restoreOwnedCamera() -- inferred equivalent call
				local localPlayer = Players.LocalPlayer

				if localPlayer then
					localPlayer:Move(Vector3.new(0, 0, 0), false)
				end
			end)
			RunService:BindToRenderStep(formatted3, 1001, function(p: number)
				local v17 = v3

				if not v17 or workspace.CurrentCamera ~= v17 then
					self:Disable()
					return
				end

				v4 = Read(v17)
				local v18 = math.min(p, 0.1)
				local v19

				if v11 then
					v19 = UserInputService:GetMouseDelta()
				else
					v19 = Vector2.zero
				end

				v15 -= v19.X * 0.003 + v8.X * 2.2 * v18
				v14 = math.clamp(v14 - v19.Y * 0.003 + v8.Y * 2.2 * v18, -1.5533430342749532, 1.5533430342749532)

				local cframe = CFrame.fromOrientation(v14, v15, 0)
				local v20 = ((v6[Enum.KeyCode.D] or v6[Enum.KeyCode.Right]) and 1 or 0) - ((v6[Enum.KeyCode.A] or v6[Enum.KeyCode.Left]) and 1 or 0) + v7.X
				local v21 = (v6[Enum.KeyCode.E] and 1 or 0) - (v6[Enum.KeyCode.Q] and 1 or 0) + v9 - v10
				local v22 = cframe:VectorToWorldSpace((Vector3.new(
					v20,
					0,
					((v6[Enum.KeyCode.S] or v6[Enum.KeyCode.Down]) and 1 or 0) - ((v6[Enum.KeyCode.W] or v6[Enum.KeyCode.Up]) and 1 or 0) - v7.Y
				))) + Vector3.new(0, 1, 0) * v21

				if v22.Magnitude > 1 then
					v22 = v22.Unit
				end

				local v23 = v6[Enum.KeyCode.LeftShift] or v6[Enum.KeyCode.RightShift] or v6[Enum.KeyCode.ButtonL3]
				local v24 = v22 * 32 * v16 * (v23 and 3 or 1)
				v13 = v13:Lerp(v24, 1 - math.exp(v18 * -12))
				v12 += v13 * v18
				CutsceneCameraState.ApplyObserver(v17, CFrame.new(v12) * cframe)
				v5 = Read(v17)
			end)
			return true
		end

		function v2:Destroy()
			self:Disable()
			flag2 = true
		end

		return v2
	end
}