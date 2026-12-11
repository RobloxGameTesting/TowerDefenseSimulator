return function()
	local TimerClass = require(script.Parent.TimerClass)

	it("Should return a Timer object", function()
		local v = TimerClass.new(5)

		expect(v).to.be.ok()
	end)

	it("Should clean up the Timer object", function()
		local v = TimerClass.new(5)

		v:Destroy()

		expect(v.Maid).never.to.be.ok()
	end)
end