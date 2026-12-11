local RunService = game:GetService("RunService")

local count = 0
return {
	new = function(callback)
		count += 1
		local formatted = `CutsceneShotGuide{count}`
		local cutsceneShotGuide = nil
		local v = {}
		local v2 = false
		local function setVisible(visible: boolean) -- 1 equivalent call inferred from this helper
			for _, v3 in v do
				v3.Visible = visible
			end
		end
		local function destroy() -- 1 equivalent call inferred from this helper
			RunService:UnbindFromRenderStep(formatted)

			if cutsceneShotGuide then
				cutsceneShotGuide:Destroy()
				cutsceneShotGuide = nil
			end

			table.clear(v)
			v2 = false
		end
		local function setEnabled(flag: boolean)
			if flag == v2 then
				return
			end

			if flag then
				v2 = true
				cutsceneShotGuide = Instance.new("Folder")
				cutsceneShotGuide.Name = "CutsceneShotGuide"
				cutsceneShotGuide.Parent = workspace

				for _ = 1, 11 do
					local frustumEdge = Instance.new("LineHandleAdornment")
					frustumEdge.Name = "FrustumEdge"
					frustumEdge.Adornee = workspace.Terrain
					frustumEdge.Color3 = Color3.fromRGB(239, 181, 88)
					frustumEdge.Thickness = 2
					frustumEdge.Transparency = 0.15
					frustumEdge.AlwaysOnTop = true
					frustumEdge.ZIndex = 1
					frustumEdge.Visible = false
					frustumEdge.Parent = cutsceneShotGuide
					table.insert(v, frustumEdge)
				end

				RunService:BindToRenderStep(formatted, 1002, function()
					local cframe, v3 = callback()
					local currentCamera = workspace.CurrentCamera

					if cframe and v3 and currentCamera and not (currentCamera.ViewportSize.Y <= 0) then
						local v4 = math.tan(math.rad(v3) / 2) * 8
						local v5 = v4 * currentCamera.ViewportSize.X / currentCamera.ViewportSize.Y
						local v6 = {
							Vector3.new(-v5, v4, -8),
							Vector3.new(v5, v4, -8),
							Vector3.new(v5, -v4, -8),
							(Vector3.new(-v5, -v4, -8))
						}

						local v7 = {}

						for k, v8 in v6 do
							table.insert(v7, { Vector3.new(0, 0, 0), v8 })
							table.insert(v7, { v8, v6[k % 4 + 1] })
						end

						table.insert(v7, { Vector3.new(-0.7, 0.6, 0), Vector3.new(0, 1.4, 0) })
						table.insert(v7, { Vector3.new(0, 1.4, 0), Vector3.new(0.7, 0.6, 0) })
						table.insert(v7, { Vector3.new(0.7, 0.6, 0), Vector3.new(-0.7, 0.6, 0) })

						for k, v8 in v7 do
							local pointToWorldSpace = cframe:PointToWorldSpace(v8[1])
							local pointToWorldSpace2 = cframe:PointToWorldSpace(v8[2])
							v[k].CFrame = CFrame.lookAt(pointToWorldSpace, pointToWorldSpace2)
							v[k].Length = (pointToWorldSpace2 - pointToWorldSpace).Magnitude
							v[k].Visible = true
						end
					else
						setVisible(false) -- inferred equivalent call
					end
				end)
			else
				destroy() -- inferred equivalent call
			end
		end
		return { SetEnabled = setEnabled, Destroy = destroy }
	end
}