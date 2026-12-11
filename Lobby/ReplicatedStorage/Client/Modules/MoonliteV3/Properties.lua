require(script.Parent.Types)

local Properties = {}

local function scoped(state)
	local v = false
	local v2 = false
	local capture = state.Capture
	local restore = state.Restore
	local release = state.Release
	function state.Capture()
		if v and not v2 then
			return
		end

		if capture then
			capture()
		end

		v = true
		v2 = false
	end
	function state.Restore()
		if not v then
			return
		end

		if restore then
			restore()
		end

		v = false
	end
	function state.Release()
		if not v or v2 then
			return
		end

		if release then
			release()
		end

		v2 = true
	end
	return state
end

local function direct(instance, p: string)
	local v = nil
	return {
		Get = function()
			return instance[p]
		end,
		Set = function(p2)
			instance[p] = p2
		end,
		Capture = function()
			v = instance[p]
		end,
		Restore = function()
			instance[p] = v
		end
	}
end

local function scaledTranslation(cframe: CFrame, value: number) -- 4 equivalent calls inferred from this helper
	return CFrame.new(cframe.Position * value) * (cframe - cframe.Position)
end

local function moonScale(folder)
	local v = 1
	local v2 = 1
	local v3 = nil
	local v4 = {}
	local v5 = nil
	return {
		Get = function()
			return v
		end,
		Capture = function()
			v3 = 1
			v5 = assert(folder.PrimaryPart, "Moon model Scale requires a PrimaryPart")
			local cframe = v5.CFrame
			v2 = v
			table.clear(v4)

			for _, descendant in folder:GetDescendants() do
				if descendant:IsA("BasePart") then
					table.insert(v4, {
						Object = descendant,
						Kind = "Part",
						Size = descendant.Size,
						Pose = descendant.CFrame,
						LocalPose = cframe:ToObjectSpace(descendant.CFrame)
					})
				elseif descendant:IsA("FileMesh") then
					table.insert(v4, {
						Object = descendant,
						Kind = "Mesh",
						Scale = descendant.Scale,
						Offset = descendant.Offset
					})
				elseif descendant:IsA("JointInstance") then
					table.insert(v4, {
						Object = descendant,
						Kind = "Joint",
						C0 = descendant.C0,
						C1 = descendant.C1
					})
				elseif descendant:IsA("Bone") then
					table.insert(v4, {
						Object = descendant,
						Kind = "Bone",
						Pose = descendant.CFrame
					})
				end
			end
		end,
		Set = function(value: number)
			local v6 = type(value) == "number" and value == value and math.abs(value) < 1e999 and value > 0
			assert(v6, "Model Scale must be positive and finite")

			if v3 == value then
				v = value
				return
			end

			local cframe = assert(v5, "Capture Model Scale before applying it").CFrame

			for _, v7 in v4 do
				local object = v7.Object

				if v7.Kind == "Part" then
					object.Size = v7.Size * value
					object.CFrame = cframe:ToWorldSpace(scaledTranslation(v7.LocalPose, value)) -- inferred equivalent call
				elseif v7.Kind == "Mesh" then
					object.Scale = v7.Scale * value
					object.Offset = v7.Offset * value
				elseif v7.Kind == "Joint" then
					object.C0 = scaledTranslation(v7.C0, value) -- inferred equivalent call
					object.C1 = scaledTranslation(v7.C1, value) -- inferred equivalent call
				else
					object.CFrame = scaledTranslation(v7.Pose, value) -- inferred equivalent call
				end
			end

			v = value
			v3 = value
		end,
		Restore = function()
			for _, v6 in v4 do
				local object = v6.Object

				if v6.Kind == "Part" then
					local size = v6.Size
					local pose = v6.Pose
					object.Size = size
					object.CFrame = pose
				elseif v6.Kind == "Mesh" then
					local scale = v6.Scale
					local offset = v6.Offset
					object.Scale = scale
					object.Offset = offset
				elseif v6.Kind == "Joint" then
					local c0 = v6.C0
					local c1 = v6.C1
					object.C0 = c0
					object.C1 = c1
				else
					object.CFrame = v6.Pose
				end
			end

			v = v2
			v3 = nil
		end,
		Release = function()
			v3 = nil
		end
	}
end

local function modelProperty(folder, p, p2, p3: string?)
	local property = p.Property

	if property == "CFrame" then
		local cframe2 = CFrame.identity
		local v

		if p2 == "Moon34000" and p3 == "Rig" then
			v = folder.PrimaryPart ~= nil
		else
			v = false
		end

		return {
			Get = function()
				if p2 == "Moon34000" and folder.PrimaryPart then
					return folder.PrimaryPart.CFrame
				end

				return (folder:GetPivot())
			end,
			Set = function(cframe: CFrame)
				if v then
					folder.PrimaryPart.CFrame = cframe
				else
					folder:PivotTo(cframe)
				end
			end,
			Capture = function()
				local v2

				if v then
					v2 = folder.PrimaryPart.CFrame
				else
					v2 = folder:GetPivot()
				end

				cframe2 = v2
			end,
			Restore = function()
				if v then
					folder.PrimaryPart.CFrame = cframe2
				else
					folder:PivotTo(cframe2)
				end
			end
		}
	elseif property == "Scale" then
		if p2 == "Moon34000" then
			return moonScale(folder)
		end

		local v = 1
		return {
			Get = function()
				return folder:GetScale()
			end,
			Set = function(p4: number)
				folder:ScaleTo(p4)
			end,
			Capture = function()
				v = folder:GetScale()
			end,
			Restore = function()
				folder:ScaleTo(v)
			end
		}
	else
		if property ~= "Color" and property ~= "Reflectance" and property ~= "Transparency" then
			return nil
		end

		local descendants = {}

		for _, descendant in folder:GetDescendants() do
			if not (descendant:IsA("BasePart") or p2 == "Moon34000" and property == "Transparency" and descendant:IsA("Decal")) then
				continue
			end

			table.insert(descendants, descendant)
		end

		local v = {}
		local attributes = {}
		local v2 = {}
		local v3 = "__moonlite_" .. property
		local attribute = nil
		local v4

		if property == "Color" then
			if p2 == "Moon34000" and descendants[1] then
				v4 = descendants[1].Color
			else
				v4 = folder:GetAttribute(v3) or Color3.new(1, 1, 1)
			end
		else
			v4 = p2 == "Moonlite2" and folder:GetAttribute(v3) or 0
		end

		local v5 = v4
		local v6 = property ~= "Color" and 0 or Color3.new(1, 1, 1)
		return {
			Get = function()
				return v4
			end,
			Capture = function()
				v5 = v4
				attribute = folder:GetAttribute(v3)

				for k, v7 in descendants do
					local v8

					if property == "Transparency" then
						v8 = v7.LocalTransparencyModifier
					else
						v8 = v7[property]
					end

					v[k] = v8

					attributes[k] = v7:GetAttribute(v3)

					if property ~= "Reflectance" then
						continue
					end

					local v9

					if p2 == "Moonlite2" then
						v9 = v7:GetAttribute("__moonlite_BaseReflectance") or v[k]
					else
						v9 = v[k]
					end

					v2[k] = v9
				end
			end,
			Set = function(p4)
				if p2 == "Moonlite2" and property ~= "Color" and v4 == p4 then
					return
				end

				v4 = p4

				for k, v7 in descendants do
					if property == "Transparency" then
						v7.LocalTransparencyModifier = p4
					elseif property == "Reflectance" then
						local v8 = v2[k] or v7.Reflectance
						v7.Reflectance = v8 + (1 - v8) * p4
					elseif p2 == "Moonlite2" then
						if (v7:GetAttribute(v3) or v7.Color) ~= p4 then
							v7:SetAttribute(v3, p4)
							v7.Color = p4
						end
					else
						v7.Color = p4
					end
				end

				if p2 == "Moonlite2" then
					if p4 == v6 then
						p4 = nil
					end

					folder:SetAttribute(v3, p4)
				end
			end,
			Restore = function()
				for k, v7 in descendants do
					if property == "Transparency" then
						v7.LocalTransparencyModifier = v[k]
					else
						v7[property] = v[k]
					end

					if p2 == "Moonlite2" then
						v7:SetAttribute(v3, attributes[k])
					end
				end

				if p2 == "Moonlite2" then
					folder:SetAttribute(v3, attribute)
				end

				v4 = v5
			end
		}
	end
end

function Properties:Bind(p, p2, p3: string?)
	if self:IsA("Model") then
		local v = modelProperty(self, p, p2, p3)

		if v then
			return scoped(v)
		end
	elseif self:IsA("Terrain") and p.Property:sub(1, 3) == "MC_" then
		local v = Enum.Material[p.Property:sub(4)]
		assert(v, `Unknown terrain material {p.Property}`)
		local materialColor = self:GetMaterialColor(v)
		return scoped({
			Get = function()
				return self:GetMaterialColor(v)
			end,
			Set = function(color: Color3)
				self:SetMaterialColor(v, color)
			end,
			Capture = function()
				materialColor = self:GetMaterialColor(v)
			end,
			Restore = function()
				self:SetMaterialColor(v, materialColor)
			end
		})
	elseif self:IsA("BasePart") and p.Property == "ApplyTexture" then
		if self:IsA("MeshPart") then
			return scoped(direct(self, "TextureID"))
		end

		return scoped({
			Get = function(): string
				return ""
			end,
			Set = function() end
		})
	else
		if self:IsA("Lighting") and p.Property == "ClockTime" and p2 == "Moon34000" then
			local clockTime = self.ClockTime
			return scoped({
				Get = function()
					return self.ClockTime
				end,
				Capture = function()
					clockTime = self.ClockTime
				end,
				Set = function(p4: number)
					local v = math.modf(p4)
					local v2 = math.modf((p4 - v) * 60)
					local v3 = math.modf(((p4 - v) * 60 - v2) * 60)
					self.TimeOfDay = tostring(v) .. ":" .. tostring(v2) .. ":" .. tostring(v3)
				end,
				Restore = function()
					self.ClockTime = clockTime
				end
			})
		end

		if self:IsA("Humanoid") and p.Property == "Jump" and p2 == "Moonlite2" then
			local jump = false
			return scoped({
				Get = function(): boolean
					return false
				end,
				Set = function(flag: boolean)
					if flag then
						self.Jump = true
					end
				end,
				Capture = function()
					jump = self.Jump
				end,
				Restore = function()
					self.Jump = jump
				end
			})
		end

		if self:IsA("VideoFrame") and p.Property == "Playing" then
			local v = false
			return scoped({
				Get = function()
					return self.Playing
				end,
				Set = function(flag: boolean)
					if flag then
						self:Play()
					else
						self:Pause()
					end
				end,
				Capture = function()
					v = self.Playing
				end,
				Restore = function()
					if v then
						self:Play()
					else
						self:Pause()
					end
				end,
				Release = function()
					self:Pause()
				end
			})
		end
	end

	return scoped(direct(self, p.Property))
end

local function animationAction(humanoid)
	local v = {}
	local v2 = nil
	local function release()
		for _, v3 in v do
			pcall(function()
				v3.Track:Stop(0)
			end)
			pcall(function()
				v3.Track:Destroy()
			end)

			if v3.Temporary then
				v3.Temporary:Destroy()
			end
		end

		table.clear(v)
		local v3 = v2
		v2 = nil

		if v3 and v3.Parent == humanoid then
			local success, result = pcall(function()
				return v3:GetPlayingAnimationTracks()
			end)

			if success and #result == 0 then
				v3:Destroy()
			end
		end
	end
	return {
		Dispatch = function(instance)
			if instance == nil then
				for _, v3 in v do
					v3.Track:Stop()
				end
			else
				local v3 = typeof(instance) == "Instance"
					and (instance:IsA("Animation") or instance:IsA("KeyframeSequence"))
				assert(v3, "Humanoid.PlayAnimation expects an Animation, KeyframeSequence, or nil")

				local v4 = v[instance]

				if not v4 then
					local v5, temporary

					if instance:IsA("KeyframeSequence") then
						local KeyframeSequenceProvider = game:GetService("KeyframeSequenceProvider")
						local keyframeSequence = KeyframeSequenceProvider:RegisterKeyframeSequence(instance)
						v5 = Instance.new("Animation")
						v5.AnimationId = keyframeSequence
						temporary = v5
					else
						v5 = instance
					end

					local v6 = humanoid:FindFirstChildOfClass("Animator")

					if not v6 then
						v6 = Instance.new("Animator")
						v6.Parent = humanoid
						v2 = v6
					end

					local success, result = pcall(function()
						return v6:LoadAnimation(v5)
					end)

					if not success then
						if temporary then
							temporary:Destroy()
						end

						release()
						error(result, 0)
					end

					v4 = { Track = result, Temporary = temporary }
					v[instance] = v4
				end

				v4.Track:Play()
			end
		end,
		Release = release
	}
end

function Properties.BindAction(humanoid, p: string, p2)
	if humanoid:IsA("Humanoid") and p == "PlayAnimation" then
		return animationAction(humanoid)
	end

	return {
		Dispatch = function(p3)
			Properties.Action(humanoid, p, p3, p2)
		end,
		Release = function() end
	}
end

function Properties:Action(p: string, value, p2)
	if self:IsA("Sound") then
		if p == "SetTime" then
			self.TimePosition = value
		elseif p == "PlayOnce" then
			if value then
				local clone = self:Clone()
				clone.Parent = self.Parent
				clone.PlayOnRemove = true
				clone:Destroy()
			end
		elseif p ~= "Play" and p ~= "Pause" and p ~= "Resume" and p ~= "Stop" then
			error(`Unsupported action {self.ClassName}.{p}`)
		elseif value then
			self[p](self)
		end
	elseif self:IsA("ParticleEmitter") then
		if p == "Clear" then
			if value then
				self:Clear()
			end
		else
			if p ~= "Emit" then
				error(`Unsupported action {self.ClassName}.{p}`)
				return
			end

			local emitCount = self:GetAttribute("EmitCount")
			local v = type(emitCount) ~= "number" and 1 or emitCount

			if type(value) ~= "number" then
				value = (p2 ~= "Moonlite2" or value ~= true) and 0 or v
			end

			if value > 0 then
				self:Emit(value)
			end
		end
	elseif self:IsA("Humanoid") then
		if p == "Jump" then
			if value then
				self.Jump = true
			end
		elseif p == "Sit" then
			self.Sit = value
		elseif p == "PlayAnimation" then
			error("Use Properties.BindAction for Humanoid.PlayAnimation so animation tracks can be released")
		elseif p == "MoveTo" or p == "Move" or p == "ChangeState" or p == "TakeDamage" or p == "PlayEmote" then
			self[p](self, value)
		elseif p == "AddAccessory" or p == "EquipTool" then
			if value then
				self[p](self, value)
			end
		elseif p ~= "RemoveAccessories" and p ~= "UnequipTools" then
			error(`Unsupported action {self.ClassName}.{p}`)
		elseif value then
			self[p](self)
		end
	elseif self:IsA("BasePart") and (p == "ApplyMesh" or p == "ApplyTexture") then
		if not self:IsA("MeshPart") then
			return
		end

		if p == "ApplyMesh" then
			if value then
				self:ApplyMesh(value)
			end
		elseif p == "ApplyTexture" then
			self.TextureID = value
		else
			error(`Unsupported action {self.ClassName}.{p}`)
		end
	else
		error(`Unsupported action {self.ClassName}.{p}`)
	end
end

return Properties