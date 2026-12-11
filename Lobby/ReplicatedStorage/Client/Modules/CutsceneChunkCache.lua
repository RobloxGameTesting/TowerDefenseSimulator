local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MoonliteV3 = require(ReplicatedStorage.Client.Modules.MoonliteV3)
local Stream = require(ReplicatedStorage.Client.Modules.MoonliteV3.Stream)

local CutsceneChunkCache = {}
CutsceneChunkCache.__index = CutsceneChunkCache

local function retain(data)
	for k in data.Windows do
		if (k < data.ActiveIndex - 1 or data.ActiveIndex + 2 < k) and k ~= data.SampleIndex then
			data.Windows[k] = nil
		end
	end
end

function CutsceneChunkCache.new(channel, instance, manifest)
	local layout, count = Stream.Layout(manifest)
	assert(layout and count, "Cutscene has no valid stream layout")
	local moonliteStreamId = instance:GetAttribute("MoonliteStreamId")
	assert(type(moonliteStreamId) == "string", "Cutscene stream ID is missing")
	assert(instance:GetAttribute("MoonliteStreamWindowCount") == count, "Stream count changed")
	return (setmetatable({
		Channel = channel,
		Package = instance,
		Manifest = manifest,
		StreamId = moonliteStreamId,
		WindowFrames = layout,
		Count = count,
		Windows = {},
		OnWindow = nil,
		PreloadAsset = nil,
		Loading = {},
		Errors = {},
		RetryAfter = {},
		ActiveIndex = 1,
		SampleIndex = nil,
		Destroyed = false
	}, CutsceneChunkCache))
end

function CutsceneChunkCache:Request(p: number, flag: boolean?)
	if
		self.Destroyed
		or p < 1
		or self.Count < p
		or self.Windows[p]
		or self.Loading[p]
		or not flag and os.clock() < (self.RetryAfter[p] or 0)
	then
		return
	end

	self.Errors[p] = nil
	self.RetryAfter[p] = nil
	self.Loading[p] = true
	task.spawn(function()
		local v = nil

		for i = 1, 3 do
			if self.Destroyed then
				break
			end

			local success, result = pcall(function()
				local v2, v3 = self.Channel:invokeServer("RequestCutsceneChunk", self.Package.Name, self.StreamId, p)

				assert(v2, (tostring(v3)))
				assert(v3.Index == p, "Stream window index changed")
				local sceneFromPacket = Stream.SceneFromPacket(v3)
				local success, result = pcall(MoonliteV3.Import, sceneFromPacket)
				sceneFromPacket:Destroy()
				assert(success, (tostring(result)))
				Stream.AssertWindow(self.Manifest, result)
				return result
			end)

			if success then
				if
					not self.Destroyed
					and self.Package.Parent
					and self.Package:GetAttribute("MoonliteStreamId") == self.StreamId
				then
					self.Windows[p] = result
					retain(self)

					if self.Windows[p] and self.OnWindow then
						task.spawn(self.OnWindow, p, result)
					end
				end

				v = nil
				break
			end

			v = tostring(result)

			if i < 3 then
				task.wait(i)
			end
		end

		if not self.Destroyed and v then
			self.Errors[p] = v
			self.RetryAfter[p] = os.clock() + 5
			warn(`[CutsceneChunkCache] {self.Package.Name} window {p}: {v}`)
		end

		self.Loading[p] = nil
	end)
end

function CutsceneChunkCache:Await(p: number, p2: number)
	self:Request(p, true)
	local v = os.clock() + p2

	while not self.Destroyed and not self.Windows[p] and not self.Errors[p] and os.clock() < v do
		task.wait(0.05)
	end

	assert(self.Windows[p], self.Errors[p] or `Cutscene window {p} timed out`)
	return self.Windows[p]
end

function CutsceneChunkCache:Resolve(p: number)
	if self.Destroyed then
		return nil
	end

	local index = Stream.Index(p, self.WindowFrames, self.Count)
	self.ActiveIndex = index
	retain(self)
	self:Request(index)
	self:Request(index + 1)
	self:Request(index + 2)
	return self.Windows[index]
end

function CutsceneChunkCache:Peek(p: number)
	if self.Destroyed then
		return nil
	end

	local index = Stream.Index(p, self.WindowFrames, self.Count)
	local window = self.Windows[index]

	if window then
		self.SampleIndex = index
		retain(self)
	end

	return window
end

function CutsceneChunkCache:Destroy()
	self.Destroyed = true
	table.clear(self.Windows)
	table.clear(self.Loading)
	table.clear(self.Errors)
	table.clear(self.RetryAfter)
	self.Channel = nil
	self.Package = nil
	self.Manifest = nil
	self.OnWindow = nil
	self.PreloadAsset = nil
end

return CutsceneChunkCache