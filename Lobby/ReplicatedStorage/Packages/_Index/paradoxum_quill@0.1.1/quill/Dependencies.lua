local v = {}
local v2 = {}

local function getPackageDependencies() -- 1 equivalent call inferred from this helper
	return script.Parent.Parent
end

local function getBundledDependency(childName: string) -- 1 equivalent call inferred from this helper
	local libraries = script.Parent:FindFirstChild("Libraries")

	if libraries then
		return (libraries:FindFirstChild(childName))
	end

	return nil
end

local function requireDependency(childName: string, moduleScript) -- 2 equivalent calls inferred from this helper
	if typeof(moduleScript) ~= "Instance" then
		return moduleScript
	end

	assert(
		moduleScript:IsA("ModuleScript"),
		`[Quill] Dependency "{childName}" must point to a ModuleScript, got {moduleScript:GetFullName()} ({moduleScript.ClassName})`
	)

	return require(moduleScript)
end

local Dependencies = {}

function Dependencies.init(items)
	if not items then
		return
	end

	for k, item in items do
		assert(
			v2[k] == nil,
			`[Quill] Cannot override dependency "{k}" after it has already been loaded. Call Quill.init() before accessing Quill modules that use it.`
		)

		v[k] = item
	end
end

function Dependencies.get(childName: string)
	local v3 = v2[childName]

	if v3 ~= nil then
		return v3
	end

	local selected = v[childName]

	if selected == nil then
		local packageDependencies = getPackageDependencies() -- inferred equivalent call
		local selected2

		if packageDependencies then
			selected2 = packageDependencies:FindFirstChild(childName)
		end

		if not selected2 then
			selected2 = getBundledDependency(childName) -- inferred equivalent call
		end

		assert(
			selected2,
			`[Quill] Missing dependency "{childName}". Install it through Wally or alongside Quill in the same Packages tree.`
		)
		selected2 = requireDependency(childName, selected2) -- inferred equivalent call
		v2[childName] = selected2
		return selected2
	end

	selected = requireDependency(childName, selected) -- inferred equivalent call
	v2[childName] = selected
	return selected
end

return Dependencies