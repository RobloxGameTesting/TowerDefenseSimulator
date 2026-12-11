return function()
	local removeKeys = require(script.Parent.removeKeys)

	it("should return a new dictionary with the given keys removed", function()
		local v = removeKeys({ hello = "world", cat = "meow", dog = "woof", unicorn = "rainbow" }, "cat", "dog")

		expect(v).to.be.a("table")

		expect(v.hello).to.equal("world")
		expect(v.cat).to.equal(nil)
		expect(v.dog).to.equal(nil)
		expect(v.unicorn).to.equal("rainbow")
	end)

	it("should not modify the original dictionary", function()
		local v = { hello = "world", cat = "meow", dog = "woof", unicorn = "rainbow" }

		removeKeys(v, "cat", "dog")

		expect(v).to.be.a("table")

		expect(v.hello).to.equal("world")
		expect(v.cat).to.equal("meow")
		expect(v.dog).to.equal("woof")
		expect(v.unicorn).to.equal("rainbow")
	end)
end