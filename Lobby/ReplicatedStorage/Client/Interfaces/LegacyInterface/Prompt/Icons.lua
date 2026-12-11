local Icons = {
	Cash = 9245490334,
	Star = 9245488713,
	Stats = 9245486966,
	Crate = 9245485049,
	Shop = 9245481240,
	Check = 9245479057,
	Cancel = 9245480188
}

for k, v in Icons do
	if typeof(v) == "number" then
		Icons[k] = `rbxassetid://{v}`
	end
end

table.freeze(Icons)

return Icons