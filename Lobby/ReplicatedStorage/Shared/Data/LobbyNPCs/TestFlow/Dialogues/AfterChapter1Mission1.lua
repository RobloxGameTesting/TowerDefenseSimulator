return {
	name = "Commander",
	strings = { "Good work on the first operation.", "Stay sharp. The chapter is not over yet." },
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