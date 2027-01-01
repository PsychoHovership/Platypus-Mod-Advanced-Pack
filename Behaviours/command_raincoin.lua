local coins

function OnInitialise()
	coins = self.commandArgs.GetFieldInt("coins", 6)
	if coins > 0 then
		for _ = 1, coins do
			local bonusArgs = NewJSONObject()
			bonusArgs.AddFieldFloat("mx", (-10 + RandRangeF(0, 2)) / 8)
			bonusArgs.AddFieldFloat("my", 7 + RandRangeF(0, 2))
			bonusArgs.AddFieldInt("bonusType", 9)
			bonusArgs.AddFieldInt("invultime", 30)
			bonusArgs.AddFieldInt("waittime", math.random(2, 10))
			bonusArgs.AddFieldInt("fall", 1);
			SpawnEntityWorld("bonus", { x = math.random(150, 700), y = math.random(200, 800) }, bonusArgs)
		end
	end
end