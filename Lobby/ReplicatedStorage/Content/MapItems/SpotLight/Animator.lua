local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local PathPlacementCursorController = require(ReplicatedStorage.Client.Controllers.Game.PathPlacementCursorController)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local color = Color3.fromRGB(251, 212, 151)
local color2 = Color3.fromRGB(60, 60, 60)

local LocalPlayer = Players.LocalPlayer
local mouse = LocalPlayer:GetMouse()

local function getEnemyInstance(target: string) -- 1 equivalent call inferred from this helper
	return workspace.NPCs:FindFirstChild(`{target}Enemy`)
end

local function SpotLight(folder, stats, replicator)
	local v = {}
	v.Stats = stats
	v.turnOnMaid = Maid.new()
	v.maid = Maid.new()
	v.Prompt = nil
	v.Replicator = replicator
	v.Owner = replicator:Get("Owner")
	v.Interactable = replicator:Get("Interactable")
	v.Target = replicator:Get("Target")
	v.LastTarget = nil
	v.Position = Vector3.new(0, 0, 0)
	v.vfxObjects = {}
	v.pivot = folder:WaitForChild("Pivot")
	v.main = folder:WaitForChild("Main")
	v.frame = folder:WaitForChild("Frame")
	v.light = folder:WaitForChild("Light")
	v.spotLight = v.light:WaitForChild("SurfaceLight")
	v.startAttachment = v.light:WaitForChild("StartAttachment")
	v.endAttachment = v.light:WaitForChild("EndAttachment")
	v.raycastAttachment = v.main:WaitForChild("RaycastAttachment")
	v.promptAttachment = Create("Attachment", {
		Name = "PromptAttachment",
		Position = Vector3.new(0, -10, 0),
		Parent = v.frame
	})

	v.highlight = Create("Highlight", {
		Parent = folder,
		Adornee = folder,
		OutlineColor = Color3.new(1, 0.701961, 0),
		FillTransparency = 1,
		OutlineTransparency = 0.4,
		Enabled = false
	})

	v.deltaTime = 0
	v.pivotMotor = v.main:WaitForChild("Pivot")
	v.frameMotor = v.pivot:WaitForChild("Frame")
	v.brightness = Create("NumberValue", { Value = 0 })

	v.maid:Mark(v.brightness)
	local v2 = { d = 1, s = 2 }

	for _, descendant in folder:GetDescendants() do
		if not (descendant:IsA("Beam") or descendant:IsA("ParticleEmitter") or descendant:IsA("PointLight")) then
			continue
		end

		if descendant:IsA("PointLight") and not descendant:GetAttribute("OriginalBrightness") then
			descendant:SetAttribute("OriginalBrightness", descendant.Brightness)
		end

		table.insert(v.vfxObjects, descendant)
	end

	local function flickerEffect() -- 1 equivalent call inferred from this helper
		local thread = nil
		thread = task.spawn(function()
			v.brightness.Value = 0

			for i = 1, 2 do
				if not v.Interactable then
					return
				end

				TweenService:Create(v.brightness, TweenInfo.new(0.01, Enum.EasingStyle.Exponential), {
					Value = i * 0.2 + 0.3
				}):Play()

				task.wait(0.03 + math.random() * 0.04)

				v.brightness.Value = 0
				task.wait(0.02)
			end

			if not v.Interactable then
				return
			end

			TweenService:Create(v.brightness, TweenInfo.new(0.9, Enum.EasingStyle.Exponential), {
				Value = 1
			}):Play()

			thread = nil
		end)

		return function()
			if thread then
				task.cancel(thread)
			end
		end
	end

	function v:Destroy()
		self.maid:Sweep()
	end

	function v:Initialize()
		self:UpdateState(false)
		self.Replicator:Hook(self)

		local prompt = Create("ProximityPrompt", {
			Name = "SpotLightPrompt",
			Parent = self.promptAttachment,
			ObjectText = "Target SpotLight",
			MaxActivationDistance = 25,
			RequiresLineOfSight = false,
			Exclusivity = Enum.ProximityPromptExclusivity.OneGlobally,
			Enabled = not replicator:Get("Owner") and replicator:Get("Interactable"),
			Style = Enum.ProximityPromptStyle.Custom
		})

		self.Prompt = prompt

		self.maid:Mark(replicator:GetStateChangedSignal("Owner"):Connect(function(p)
			if p == LocalPlayer.UserId then
				PathPlacementCursorController:Start({
					constrainToPath = false,
					constrainToGround = false,
					uiEnabled = true,
					placementRadius = stats.Radius
				})

				PathPlacementCursorController.Place:Connect(function()
					self.HasCursor = nil
					self:ReplicateAction("ReleaseOwner")
				end)

				self.HasCursor = true
			elseif self.HasCursor then
				PathPlacementCursorController:Stop()
				self.HasCursor = nil
			end
		end))
		self.maid:Mark(replicator:GetStateChangedSignal("Interactable"):Connect(function(p)
			local v3 = p == true
			v2 = v3 and { d = 1, s = 2 } or { d = 2, s = 0.5 }

			self:UpdateState(v3)
		end))

		self.maid:Mark(replicator.Changed:Connect(function(_)
			prompt.Enabled = not replicator:Get("Owner") and replicator:Get("Interactable")

			if not replicator:Get("Interactable") and self.HasCursor then
				PathPlacementCursorController:Stop()
				self.HasCursor = nil
			end
		end))

		self.maid:Mark(prompt.Triggered:Connect(function(player)
			if player ~= LocalPlayer then
				return
			end

			self:Interact()
		end))

		self.maid:Mark(function()
			prompt:Destroy()
		end)

		self.Executables = {
			UpdateTarget = function(target: Vector3)
				self.Target = target
			end
		}

		task.delay(2, function()
			repeat
				task.wait()
			until not (LocalPlayer:GetAttribute("Loading") or LocalPlayer:GetAttribute("Teleporting"))

			task.wait(2)
			self:UpdateState(replicator:Get("Interactable") == true)
		end)
	end

	function v:IsOwner(): boolean
		return self.Owner == LocalPlayer.UserId
	end

	function v:GetHitParams()
		local map = workspace:WaitForChild("Map")
		local filterDescendantsInstances = {
			workspace:WaitForChild("Ground"),
			map:WaitForChild("Ground"),
			map:WaitForChild("Environment")
		}

		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Include
		raycastParams.FilterDescendantsInstances = filterDescendantsInstances

		return raycastParams
	end

	function v:GetTargetPosition()
		local hitParams = self:GetHitParams()
		local position = self.main.Position
		local v3 = self.raycastAttachment.WorldCFrame.LookVector * v.Stats.MaxLength

		local raycastResult = workspace:Raycast(position, v3, hitParams)

		if raycastResult then
			return raycastResult.Position
		end

		return position + v3
	end

	function v:GetSnappedDirection()
		local enemyInstance = getEnemyInstance(stats.Target) -- inferred equivalent call

		if not enemyInstance then
			return nil
		end

		local worldPosition = enemyInstance.PrimaryPart
			and enemyInstance.PrimaryPart:FindFirstChild("Node")
			and enemyInstance.PrimaryPart.Node.WorldPosition

		if not worldPosition then
			return nil
		end

		local origin = mouse.UnitRay.Origin

		if (mouse.Hit.Position - worldPosition).Magnitude > stats.SnapRange then
			return nil
		end

		return (worldPosition - origin).Unit
	end

	function v:GetDirectionToCursor()
		local snappedDirection = self:GetSnappedDirection()
		local hitParams = self:GetHitParams()

		local unitRay = mouse.UnitRay
		local origin = unitRay.Origin
		local v3 = (snappedDirection or unitRay.Direction) * v.Stats.MaxLength

		local raycastResult = workspace:Raycast(origin, v3, hitParams)

		if raycastResult then
			return CFrame.lookAt(self.main.Position, raycastResult.Position).LookVector
		end

		return CFrame.lookAt(self.main.Position, v3).LookVector
	end

	function v:UpdateState(enabled: boolean)
		self.turnOnMaid:Sweep()
		self.highlight.Enabled = enabled

		if enabled then
			self.turnOnMaid:Mark(flickerEffect()) -- inferred equivalent call
		else
			self.brightness.Value = 0
		end

		for _, vfxObject in self.vfxObjects do
			vfxObject.Enabled = true
		end
	end

	function v:UpdateDirection(vector3: Vector3)
		local cframe = self.frame.CFrame

		local lookVector = cframe.LookVector
		local upVector = cframe.UpVector

		local cframe2 = CFrame.lookAt(Vector3.new(0, 0, 0), vector3, upVector)
		local lookVector2 = CFrame.lookAt(Vector3.new(0, 0, 0), lookVector, upVector):ToObjectSpace(cframe2).LookVector

		local v3 = math.atan2(-lookVector2.X, -lookVector2.Z)
		local v4 = math.asin(lookVector2.Y)

		spr.target(self.frameMotor, v2.d, v2.s, { Transform = CFrame.Angles(0, v3, 0) })

		spr.target(self.pivotMotor, v2.d, v2.s, { Transform = CFrame.Angles(v4, 0, 0) })
	end

	function v:Interact()
		if self.Owner or not self.Interactable then
			return
		end

		self:ReplicateAction("RequestOwner")
	end

	function v:Step(p)
		local v3 = math.abs(math.noise(v.deltaTime * 4) * 0.3)
		local v4 = math.clamp(self.brightness.Value - v3, 0, 1)

		v.light.Color = color2:Lerp(color, v4)
		v.spotLight.Brightness = v4 * 3.54

		for _, light in self.vfxObjects do
			if not light.Enabled then
				continue
			end

			if light:IsA("PointLight") then
				light.Brightness = light:GetAttribute("OriginalBrightness") * v4
			else
				light.LocalTransparencyModifier = 1 - v4
			end
		end

		if self.Target.Magnitude ~= 0 and v.LastTarget ~= self.Target then
			self:UpdateDirection(self.Target)
			v.LastTarget = self.Target
		end

		self.Position = self:GetTargetPosition()
		self.endAttachment.WorldPosition = self.Position

		if self:IsOwner() then
			self.Target = self:GetDirectionToCursor()
			self:ReplicateUnreliableAction("Replicate", self.Target, self.Position)
		end

		v.deltaTime += p
	end

	return v
end

return { new = SpotLight }