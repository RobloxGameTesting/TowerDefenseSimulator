return {
	InterpolateMotorC1 = function(cframe: CFrame, cframe2: CFrame, p: number, cframe3: CFrame)
		return (cframe:ToObjectSpace(cframe3):Lerp(cframe2:ToObjectSpace(cframe3), p) * cframe3:Inverse()):Inverse()
	end
}