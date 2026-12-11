local HttpService = game:GetService("HttpService")

local CutsceneDiagnostics = {}
CutsceneDiagnostics.__index = CutsceneDiagnostics

local function number(p: number) -- 8 equivalent calls inferred from this helper
	if p == p and math.abs(p) ~= 1e999 then
		return string.format("%.5f", p)
	end

	return "invalid"
end

local function pose(cframe: CFrame?)
	if not cframe then
		return ",,,,,"
	end

	local orientation, v, v2 = cframe:ToOrientation()

	local v3 = number(cframe.X) -- inferred equivalent call
	local v4 = number(cframe.Y) -- inferred equivalent call
	local v5 = number(cframe.Z) -- inferred equivalent call
	local v6 = number(math.deg(orientation)) -- inferred equivalent call
	return table.concat({ v3, v4, v5, v6, number(math.deg(v)), number(math.deg(v2)) }, ",") -- inferred equivalent call
end

function CutsceneDiagnostics.new()
	return (setmetatable({ samples = {}, count = 0, nextIndex = 1 }, CutsceneDiagnostics))
end

function CutsceneDiagnostics:Clear()
	table.clear(self.samples)
	self.count = 0
	self.nextIndex = 1
end

function CutsceneDiagnostics:Record(p)
	self.samples[self.nextIndex] = p
	self.nextIndex = self.nextIndex % 360 + 1
	self.count = math.min(self.count + 1, 360)
end

function CutsceneDiagnostics.Export(data, p)
	local v = data.count ~= 360 and 1 or data.nextIndex
	local samples = {}
	local total = 0
	local maxDt = 0

	for i = 0, data.count - 1 do
		local sample = data.samples[(v + i - 1) % 360 + 1]
		table.insert(samples, sample)
		total += sample.dt
		maxDt = math.max(maxDt, sample.dt)
	end

	local v2 = {
		"CUTSCENE DIAGNOSTICS v1",
		HttpService:JSONEncode(p),
		string.format(
			"frames=%d durationSeconds=%.3f averageFPS=%.1f worstFrameMs=%.3f",
			data.count,
			total,
			not (total > 0) and 0 or data.count / total,
			maxDt * 1000
		),
		"Angles are degrees (XYZ orientation). Empty attachment columns mean no attached part.",
		"time,dtMs,sourceFrame,cameraId,cameraType,paused,freecam,fov,cameraX,cameraY,cameraZ,cameraPitch,cameraYaw,cameraRoll,renderX,renderY,renderZ,renderPitch,renderYaw,renderRoll,attachX,attachY,attachZ,attachPitch,attachYaw,attachRoll"
	}

	for _, v3 in samples do
		local v4 = number(v3.time) -- inferred equivalent call
		local v5 = number(v3.dt * 1000) -- inferred equivalent call
		local frame = tostring(v3.frame)
		local cameraId = tostring(v3.cameraId)
		local cameraType = v3.cameraType
		local paused = tostring(v3.paused)
		local freecam = tostring(v3.freecam)
		local fov = v3.fov
		table.insert(v2, table.concat({
			v4,
			v5,
			frame,
			cameraId,
			cameraType,
			paused,
			freecam,
			number(fov), -- inferred equivalent call
			pose(v3.camera),
			pose(v3.renderCamera),
			pose(v3.attachment)
		}, ","))
	end

	if data.count == 0 then
		table.insert(v2, "No frames captured. Play a scene with the debugger open, then export again.")
	end

	table.insert(v2, "END CUTSCENE DIAGNOSTICS")
	return table.concat(v2, "\n")
end

return CutsceneDiagnostics