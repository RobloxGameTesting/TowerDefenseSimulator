local SoundService = game:GetService("SoundService")

local CutsceneAudioAnalysis = {}
CutsceneAudioAnalysis.__index = CutsceneAudioAnalysis

local v = {}
local v2 = {}

function CutsceneAudioAnalysis.new()
	return (setmetatable({
		generation = 0,
		folder = nil,
		player = nil,
		analyzer = nil,
		original = nil,
		spectrumEnabled = false,
		settleUntil = 0,
		state = {
			state = "none",
			message = "No soundtrack",
			duration = 0,
			waveform = {},
			spectrum = {},
			columns = 192,
			bands = 16
		}
	}, CutsceneAudioAnalysis))
end

function CutsceneAudioAnalysis:Stop()
	self.generation += 1

	if self.folder then
		self.folder:Destroy()
	end

	self.folder = nil
	self.player = nil
	self.analyzer = nil
	self.original = nil
	self.lastTime = nil

	if self.state.state == "loading" then
		self.state = table.clone(self.state)
		self.state.state = "unavailable"
		self.state.message = "Audio analysis stopped. Replay to retry."
	end
end

function CutsceneAudioAnalysis:Reset()
	self:Stop()
	self.state = {
		state = "none",
		message = "No soundtrack",
		duration = 0,
		waveform = {},
		spectrum = {},
		columns = 192,
		bands = 16
	}
end

function CutsceneAudioAnalysis.GetSnapshot(p)
	return p.state
end

function CutsceneAudioAnalysis:SetSpectrumEnabled(spectrumEnabled: boolean)
	self.spectrumEnabled = spectrumEnabled

	if self.analyzer then
		self.analyzer.SpectrumEnabled = spectrumEnabled
	end

	if not spectrumEnabled and self.player and self.player.IsPlaying then
		self.player:Stop()
	end

	self.settleUntil = os.clock() + 0.15
end

function CutsceneAudioAnalysis:Load(asset: string?, original, duration: number)
	self:Reset()

	if not asset then
		return
	end

	local generation = self.generation
	self.original = original
	self.state = {
		state = "loading",
		message = "Loading soundtrack waveform...",
		assetId = asset,
		duration = duration,
		waveform = {},
		spectrum = {},
		columns = 192,
		bands = 16
	}

	task.spawn(function()
		if self.generation ~= generation then
			return
		end

		local success, result = pcall(function()
			local cutsceneAudioAnalysis = Instance.new("Folder")
			cutsceneAudioAnalysis.Name = "CutsceneAudioAnalysis"
			self.folder = cutsceneAudioAnalysis
			cutsceneAudioAnalysis.Parent = SoundService
			local audioPlayer = Instance.new("AudioPlayer")
			self.player = audioPlayer
			audioPlayer.AutoLoad = true
			audioPlayer.Volume = 1
			audioPlayer.Asset = asset
			audioPlayer.Parent = cutsceneAudioAnalysis

			local audioAnalyzer = Instance.new("AudioAnalyzer")
			self.analyzer = audioAnalyzer
			audioAnalyzer.SpectrumEnabled = self.spectrumEnabled
			audioAnalyzer.Parent = cutsceneAudioAnalysis
			local wire = Instance.new("Wire")
			wire.SourceInstance = audioPlayer
			wire.TargetInstance = audioAnalyzer
			wire.Parent = cutsceneAudioAnalysis
			local v3 = os.clock() + 15

			while not audioPlayer.IsReady and self.generation == generation and os.clock() < v3 do
				task.wait(0.1)
			end

			if self.generation ~= generation then
				return
			end

			assert(audioPlayer.IsReady and audioPlayer.TimeLength > 0, "Audio did not become ready")
			local duration2 = math.min(duration, audioPlayer.TimeLength)
			local cacheKey = asset .. ":" .. tostring(duration2)
			local v4 = v[cacheKey]
			local waveform

			if v4 then
				waveform = v4.waveform
			end

			if not waveform or #waveform == 0 then
				local success, result = pcall(function()
					return audioPlayer:GetWaveformAsync(NumberRange.new(0, duration2), 384)
				end)

				waveform = (not success or type(result) ~= "table") and {} or result

				if self.generation ~= generation then
					return
				end
			end

			if v4 then
				v4.waveform = waveform
			else
				v4 = { waveform = waveform, spectrum = {} }
				v[cacheKey] = v4
				table.insert(v2, cacheKey)

				if #v2 > 8 then
					v[table.remove(v2, 1)] = nil
				end
			end

			self.cacheKey = cacheKey
			self.state = {
				state = "ready",
				message = #waveform > 0 and "Waveform" or "Waveform unavailable; spectrum can record during playback",
				assetId = asset,
				duration = duration2,
				waveform = waveform,
				spectrum = v4.spectrum,
				columns = 192,
				bands = 16
			}
		end)

		if not success and self.generation == generation then
			self:Stop()
			self.state = {
				state = "unavailable",
				message = "Audio analysis unavailable: " .. tostring(result),
				assetId = asset,
				duration = duration,
				waveform = {},
				spectrum = {},
				columns = 192,
				bands = 16
			}
		end
	end)
end

function CutsceneAudioAnalysis:InvalidateBuffer()
	if self.player and self.player.IsPlaying then
		self.player:Stop()
	end

	self.settleUntil = os.clock() + 0.15
	self.lastTime = nil
end

function CutsceneAudioAnalysis:Update(p: number, flag: boolean)
	local player = self.player
	local analyzer = self.analyzer
	local original = self.original

	if self.state.state ~= "ready" or not (self.spectrumEnabled and player and analyzer) then
		return
	end

	if original and original.Parent and original.IsLoaded then
		p = original.TimePosition
	end

	if not flag and (not original or original.IsPlaying) and p < self.state.duration then
		local now = os.clock()
		local v3 = self.lastTime and (p < self.lastTime or p - self.lastTime > 0.35)
		local v4 = math.abs(player.TimePosition - p)

		if not player.IsPlaying or v4 > 0.15 or v3 then
			player.TimePosition = p

			if not player.IsPlaying then
				player:Play()
			end

			self.settleUntil = now + 0.15
		end

		player.PlaybackSpeed = not original and 1 or original.PlaybackSpeed
		self.lastTime = p

		if now < self.settleUntil then
			return
		end

		local spectrum = analyzer:GetSpectrum()

		if #spectrum == 0 then
			return
		end

		local v5 = {}

		for i = 1, 16 do
			local v6 = math.clamp(math.floor(600 ^ ((i - 1) / 16) * 40 / 24000 * (#spectrum - 1)) + 1, 1, #spectrum)
			local maxValue = 0

			for j = v6, math.clamp(math.ceil(600 ^ (i / 16) * 40 / 24000 * (#spectrum - 1)) + 1, v6, #spectrum) do
				maxValue = math.max(maxValue, spectrum[j])
			end

			v5[i] = math.clamp((math.log10((math.max(maxValue, 0.0001))) * 20 + 80) / 80, 0, 1)
		end

		local v6 = math.clamp(math.floor(p / self.state.duration * 192) + 1, 1, 192)

		local clone = table.clone(self.state.spectrum)

		if clone[v6] then
			for i = 1, 16 do
				v5[i] = math.max(v5[i], clone[v6][i])
			end
		end

		clone[v6] = v5

		if self.cacheKey and v[self.cacheKey] then
			v[self.cacheKey].spectrum = clone
		end

		self.state = table.clone(self.state)
		self.state.spectrum = clone
	else
		if player.IsPlaying then
			player:Stop()
		end

		self.lastTime = p
	end
end

function CutsceneAudioAnalysis:Destroy()
	self:Stop()
end

return CutsceneAudioAnalysis