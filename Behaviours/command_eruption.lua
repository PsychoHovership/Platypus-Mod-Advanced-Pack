local dangerRocks
local coins

function OnInitialise()
	PlaySound("s_eruption")

	local d = self.commandArgs.GetFieldIntArray("dangerRocks", {1, 1, 2, 2, 2})
	dangerRocks = NewDiffDictInt(d[1], d[2], d[3], d[4], d[5]).Get()
	if dangerRocks > 0 then
		for _ = 1, dangerRocks do
			local dangerArgs = NewJSONObject()
			dangerArgs.AddFieldFloat("mx", (-10 + RandRangeF(0, 2)) / 8)
			dangerArgs.AddFieldFloat("my", 8 + RandRangeF(0, 2))
			SpawnEntityWorld("dangerRock", { x = math.random(200, 950), y = math.random(2000, 2800) }, dangerArgs)
		end
	end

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
			SpawnEntityWorld("bonus", { x = math.random(250, 900), y = math.random(1600, 2200) }, bonusArgs)
		end
	end

    for i = 3, 7 do
        for _ = 1, 10 do
            if Globals.difficulty > GameDifficulty.Easy or not (math.random() > 0.5) then
				local rockArgs = NewJSONObject()
                rockArgs.AddFieldFloat("mx", -(2 + (7 - i) * 1.2 + RandRangeF(0, 2)) / 8)
                rockArgs.AddFieldFloat("my", 2 + (7 - i) * 1.2 + RandRangeF(0, 2))
                rockArgs.AddFieldInt("layer", i)
                SpawnEntityWorld("rock", { x = math.random(200, 950), y = math.random(300, 800) + (7 - i) * 300 }, rockArgs)
            end
        end
    end

	self.Deactivate()
end
