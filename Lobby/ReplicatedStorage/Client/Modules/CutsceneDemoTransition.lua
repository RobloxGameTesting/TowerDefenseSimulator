local CutsceneDemoTransition = {}
CutsceneDemoTransition.__index = CutsceneDemoTransition

function CutsceneDemoTransition.new(onOpacity)
	return (setmetatable({ onOpacity = onOpacity, revision = 0, elapsed = nil }, CutsceneDemoTransition))
end

function CutsceneDemoTransition:Cover()
	self.revision += 1
	self.elapsed = nil
	self.onOpacity(1)
	return self.revision
end

function CutsceneDemoTransition:Reveal(p: number)
	if p == self.revision then
		self.elapsed = 0
	end
end

function CutsceneDemoTransition:Step(p: number)
	if self.elapsed == nil then
		return
	end

	self.elapsed = math.min(0.25, self.elapsed + math.max(0, p))
	local v = self.elapsed / 0.25
	self.onOpacity(1 - v * v * (3 - 2 * v))

	if v == 1 then
		self.elapsed = nil
	end
end

function CutsceneDemoTransition:Clear()
	self.revision += 1
	self.elapsed = nil
	self.onOpacity(0)
end

return CutsceneDemoTransition