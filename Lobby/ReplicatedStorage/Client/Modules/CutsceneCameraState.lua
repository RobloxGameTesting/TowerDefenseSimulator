local CutsceneCameraState = {}
CutsceneCameraState.ObserverFieldOfView = 70

function CutsceneCameraState.Read(data)
	return {
		CFrame = data.CFrame,
		Focus = data.Focus,
		FieldOfView = data.FieldOfView,
		FieldOfViewMode = data.FieldOfViewMode,
		CameraType = data.CameraType,
		CameraSubject = data.CameraSubject
	}
end

function CutsceneCameraState.Restore(p, data)
	p.CFrame = data.CFrame
	p.Focus = data.Focus
	p.FieldOfViewMode = data.FieldOfViewMode
	p.FieldOfView = data.FieldOfView
	p.CameraType = data.CameraType
	p.CameraSubject = data.CameraSubject
end

function CutsceneCameraState.RestoreOwned(data, p, data2): boolean
	if data.CFrame ~= data2.CFrame or data.Focus ~= data2.Focus or data.CameraType ~= data2.CameraType then
		return false
	end

	if data.FieldOfViewMode ~= data2.FieldOfViewMode then
		p.FieldOfViewMode = data.FieldOfViewMode
	end

	if data.FieldOfView ~= data2.FieldOfView then
		p.FieldOfView = data.FieldOfView
	end

	if data.CameraSubject ~= data2.CameraSubject then
		p.CameraSubject = data.CameraSubject
	end

	CutsceneCameraState.Restore(data, p)
	return true
end

function CutsceneCameraState:ApplyObserver(cframe: CFrame)
	self.CameraType = Enum.CameraType.Scriptable
	self.CFrame = cframe
	self.Focus = cframe * CFrame.new(0, 0, -32)
	self.FieldOfViewMode = Enum.FieldOfViewMode.Vertical
	self.FieldOfView = CutsceneCameraState.ObserverFieldOfView
end

return CutsceneCameraState