return {
	name = "Commander",
	strings = {
		"You completed every operation in Chapter 1.",
		"Take a moment to prepare. The next chapter will be tougher."
	},
	actions = {},
	predicates = {},
	nodes = {
		{
			t = "root",
			out = { 2 }
		},
		{
			t = "prompt",
			texts = { 1, 2 },
			out = {}
		}
	}
}