local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Media = require(script.Parent.MoonliteV3.Media)

local MoonliteVideo = require(ReplicatedStorage.Client.Interfaces.Universal.Components.MoonliteVideo)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
require(script.Parent.MoonliteV3.Types)

local MoonliteV3VideoHost = {}
MoonliteV3VideoHost.__index = MoonliteV3VideoHost

local function finite(p: number): boolean -- 2 equivalent calls inferred from this helper
	return p == p and math.abs(p) < 1e999
end

local function clearVideo(object)
	object:Pause()
	object.Video = ""
end

local function setContainerActive(screenGui, flag: boolean) -- 3 equivalent calls inferred from this helper
	if screenGui:IsA("ScreenGui") then
		screenGui.Enabled = flag
	else
		screenGui.Visible = flag
	end
end

function MoonliteV3VideoHost._Render(props)
	if props.Destroyed then
		return
	end

	local elements = {}

	for k, slot in props.Slots do
		local descriptor = slot.Descriptor
		local element = React.createElement(MoonliteVideo.Component, {
			name = descriptor.Id,
			assetId = descriptor.AssetId,
			overlayText = descriptor.OverlayText,
			volume = descriptor.Volume,
			looped = descriptor.Looped,
			fit = descriptor.Fit or "Contain",
			aspectRatio = props.Options.AspectRatio,
			zIndex = (props.Options.ZIndex or 1) + k * 3,
			ready = slot.Ready,
			onVideoRef = slot.OnVideoRef
		})

		local v = tostring(k)

		if slot.Container then
			element = ReactRoblox.createPortal(element, slot.Container)
		end

		elements[v] = element
	end

	props.Root:render(React.createElement(React.Fragment, nil, elements))
end

function MoonliteV3VideoHost.New(instance, options)
	assert(
		instance:IsA("BasePlayerGui") or instance:IsA("LayerCollector") or instance:IsA("GuiObject"),
		"Video host requires a GUI parent"
	)

	local clone = table.clone(options or {})

	if clone.DisplayOrder ~= nil then
		assert(finite(clone.DisplayOrder), "Video host DisplayOrder must be finite") -- inferred equivalent call
	end

	if clone.ZIndex ~= nil then
		local v = finite(clone.ZIndex) -- inferred equivalent call

		if v then
			if clone.ZIndex >= 0 then
				v = clone.ZIndex % 1 == 0
			else
				v = false
			end
		end

		assert(v, "Video host ZIndex must be a nonnegative integer")
	end

	if clone.AspectRatio ~= nil then
		local v = clone.AspectRatio > 0 and clone.AspectRatio < 1e999
		assert(v, "Video host AspectRatio must be positive and finite")
	end

	local moonliteV3Video

	if instance:IsA("BasePlayerGui") then
		moonliteV3Video = Instance.new("ScreenGui")
		moonliteV3Video.Name = "MoonliteV3Video"
		moonliteV3Video.ResetOnSpawn = false
		moonliteV3Video.IgnoreGuiInset = true
		moonliteV3Video.ScreenInsets = Enum.ScreenInsets.None
		moonliteV3Video.DisplayOrder = clone.DisplayOrder or -1
		moonliteV3Video.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	else
		moonliteV3Video = Instance.new("Frame")
		moonliteV3Video.Name = "MoonliteV3Video"
		moonliteV3Video.Size = UDim2.fromScale(1, 1)
		moonliteV3Video.BackgroundTransparency = 1
		moonliteV3Video.BorderSizePixel = 0
		moonliteV3Video.Active = false
		moonliteV3Video.ZIndex = clone.ZIndex or 1
	end

	moonliteV3Video.Parent = instance
	local success, result = pcall(ReactRoblox.createRoot, moonliteV3Video)

	if not success then
		moonliteV3Video:Destroy()
		error(result, 0)
	end

	local object = setmetatable({
		Root = result,
		Container = moonliteV3Video,
		Options = clone,
		Slots = {},
		Adapters = {},
		Prepared = {},
		NextId = 0,
		Destroyed = false
	}, MoonliteV3VideoHost)

	object.ParentConnection = instance.Destroying:Connect(function()
		object:Destroy()
	end)
	return object
end

function MoonliteV3VideoHost:BindMedia(data, videoFrame)
	assert(not self.Destroyed, "Video host has been destroyed")

	if data.Kind ~= "Video" then
		return nil
	end

	local v = self.Prepared[data.Id]

	if v and v.AssetId == data.AssetId and videoFrame == nil then
		self.Prepared[data.Id] = nil
		setContainerActive(self.Container, true) -- inferred equivalent call
		return v.Adapter
	else
		local clone = table.clone(self.Prepared)
		table.clear(self.Prepared)

		for _, v2 in clone do
			v2.Adapter.Release(true)
		end

		if next(clone) ~= nil then
			setContainerActive(self.Container, true) -- inferred equivalent call
		end

		local clone2 = table.clone(data)

		if clone2.Fullscreen or clone2.Fit ~= nil then
			local v2

			if clone2.Fullscreen then
				videoFrame = nil
				v2 = nil
			else
				assert(videoFrame and videoFrame:IsA("VideoFrame"), "Embedded video layout requires a VideoFrame")

				if clone2.Volume == nil then
					clone2.Volume = videoFrame.Volume
				end

				v2 = {
					Asset = videoFrame.Video,
					Position = videoFrame.TimePosition,
					Playing = videoFrame.Playing,
					Volume = videoFrame.Volume,
					Looped = videoFrame.Looped
				}

				videoFrame:Pause()

				videoFrame.Video = ""
			end

			self.NextId += 1
			local nextId = self.NextId
			local v3 = nil
			local v4 = nil
			local v5 = 0
			local v6 = false
			local flag = false
			local v7 = nil
			local binding, v8 = React.createBinding(false)
			local v9 = nil
			local function disconnect()
				v8(false)
				local v10 = nil
				local v11 = v4
				local v12 = v3
				v4 = nil
				v3 = nil

				if v11 then
					local success, result = pcall(v11.Release, false)

					if not success then
						v10 = result
					end
				end

				if not v12 then
					return v10
				end

				local success, result = pcall(clearVideo, v12)

				if not success and v10 == nil then
					return result
				end

				return v10
			end

			local function onVideoRef(p)
				if p and p == v3 then
					return
				end

				local v10 = disconnect()

				if v10 ~= nil then
					v7 = tostring(v10)
				end

				if flag or self.Destroyed or not p then
					if p then
						pcall(clearVideo, p)
					end
				else
					v3 = p

					local success, result = pcall(function()
						v4 = Media.BindNative(clone2, p)
						v4.SetPosition(v5)
						v4.SetPlaying(v6 and v4.IsLoaded())
					end)

					if not success then
						v7 = tostring(result)
						disconnect()
					end
				end
			end
			v9 = {
				IsLoaded = function()
					if not flag and v7 then
						error(v7, 0)
					end

					local v10 = not flag

					if v10 then
						if v4 == nil then
							return false
						end

						return (v4.IsLoaded())
					end

					return v10
				end,
				GetPosition = function()
					if v4 then
						return (v4.GetPosition())
					end

					return v5
				end,
				SetPosition = function(p)
					if flag then
						return
					end

					v5 = p

					if v4 then
						v4.SetPosition(p)
						v8(v4.IsLoaded())
					end
				end,
				SetPlaying = function(p)
					if flag then
						return
					end

					v6 = p

					if v4 then
						local isLoaded = v4.IsLoaded()
						v4.SetPlaying(p and isLoaded)

						if isLoaded then
							v8(true)
						end
					end
				end,
				GetDuration = function()
					if v4 and v4.GetDuration then
						return (v4.GetDuration())
					end

					return 0
				end,
				Release = function(p)
					if flag then
						return
					end

					flag = true

					if self.Prepared[clone2.Id] and self.Prepared[clone2.Id].Adapter == v9 then
						self.Prepared[clone2.Id] = nil
					end

					local adapters = self.Adapters
					local v10 = v9
					local slots = self.Slots
					adapters[v10] = nil
					slots[nextId] = nil
					local v11 = v5

					if v4 then
						local success, position = pcall(v4.GetPosition)

						if success then
							v11 = position
						end
					end

					local v12 = disconnect()

					if videoFrame and v2 then
						local success, result = pcall(function()
							videoFrame:Pause()
							local v13 = videoFrame
							local video

							if p then
								video = v2.Asset
							else
								video = clone2.AssetId
							end

							v13.Video = video
							local v14 = videoFrame
							local volume

							if p then
								volume = v2.Volume
							else
								volume = clone2.Volume or v2.Volume
							end

							v14.Volume = volume

							local v15 = videoFrame
							local looped

							if p then
								looped = v2.Looped
							else
								looped = clone2.Looped == true
							end

							v15.Looped = looped
							local v16 = videoFrame
							local timePosition

							if p then
								timePosition = v2.Position
							else
								timePosition = v11
							end

							v16.TimePosition = timePosition

							if p and v2.Playing then
								videoFrame:Play()
							end
						end)

						if not success and v12 == nil then
							v12 = result
						end
					end

					local success, result = pcall(self._Render, self)

					if not success and v12 == nil then
						v12 = result
					end

					if v12 ~= nil then
						error(v12, 0)
					end
				end
			}

			self.Slots[nextId] = {
				Descriptor = clone2,
				Container = videoFrame,
				Ready = binding,
				OnVideoRef = onVideoRef
			}

			self.Adapters[v9] = true
			local success, result = pcall(self._Render, self)

			if not success then
				pcall(v9.Release, true)
				error(result, 0)
			end

			return v9
		else
			local v2 = Media.BindNative(clone2, videoFrame)
			local flag = false
			local clone3 = table.clone(v2)
			function clone3.IsLoaded()
				return not flag and v2.IsLoaded()
			end

			function clone3.Release(flag2: boolean)
				if flag then
					return
				end

				flag = true
				self.Adapters[clone3] = nil
				v2.Release(flag2)
			end
			self.Adapters[clone3] = true
			return clone3
		end
	end
end

function MoonliteV3VideoHost:Prewarm(data)
	assert(not self.Destroyed, "Video host has been destroyed")

	local v = data.Kind == "Video" and data.Fullscreen
	assert(v, "Prewarm requires fullscreen video")

	assert(next(self.Slots) == nil, "Prewarm must happen before video playback")
	setContainerActive(self.Container, false) -- inferred equivalent call
	local adapter = self:BindMedia(data)
	assert(adapter, "Could not prewarm video")
	self.Prepared[data.Id] = { Adapter = adapter, AssetId = data.AssetId }
	return adapter
end

function MoonliteV3VideoHost:Destroy()
	if self.Destroyed then
		return
	end

	self.Destroyed = true

	if self.ParentConnection then
		self.ParentConnection:Disconnect()
		self.ParentConnection = nil
	end

	local v = nil

	for k in table.clone(self.Adapters) do
		local success, result = pcall(k.Release, true)

		if success or v ~= nil then
			continue
		end

		v = result
	end

	local success, result = pcall(self.Root.unmount, self.Root)

	if not success and v == nil then
		v = result
	end

	self.Container:Destroy()

	if v ~= nil then
		error(v, 0)
	end
end

return MoonliteV3VideoHost