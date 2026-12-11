local UserInputService = game:GetService("UserInputService")

local KeyMappings = require(script.Parent.KeyMappings)

return function(p, p2)
	if p == Enum.ProximityPromptInputType.Gamepad then
		return KeyMappings.GamepadButtons[p2.GamepadKeyCode]
	end

	if p == Enum.ProximityPromptInputType.Touch then
		return KeyMappings.TouchTapIcon
	end

	local stringForKeyCode = UserInputService:GetStringForKeyCode(p2.KeyboardKeyCode)
	local keyboardButton = KeyMappings.KeyboardButtons[p2.KeyboardKeyCode]
	local keyCode = KeyMappings.KeyCodes[p2.KeyboardKeyCode]

	if keyboardButton then
		return keyboardButton
	end

	return nil, keyCode or stringForKeyCode
end