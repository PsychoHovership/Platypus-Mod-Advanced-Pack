local tanks = {}
local building
local item

function OnInitialise()
    if self.commandArgs.HasField("tanks") then
        local t = self.commandArgs.GetFieldStringArray("tanks")
        for i = 1, #t do tanks[i] = t[i] end
    else tanks = {} end
	building = self.commandArgs.GetFieldString("building")
	if self.commandArgs.HasField("item") then item = self.commandArgs.GetFieldInt("item") end

	for j = 1, #tanks do SpawnEntityLocal(tanks[j], { x = AdjustXToWideScreen(912 + j * 170), y = -462 }) end
	if IsOriginalVersion() then
		for k = 1, #tanks do SpawnEntityLocal(""..tanks[k].."block", { x = AdjustXToWideScreen(900 + k * 170), y = -547 }) end
	end
	if building ~= nil then
		local args = NewJSONObject()
		if item ~= nil then args.AddFieldInt("fruit_set", item) end
		SpawnEntityLocal(building, { x = AdjustXToWideScreen(908 + #tanks * 170 + 255), y = -460 }, args)
		SpawnEntityLocal(""..building.."block", { x = AdjustXToWideScreen(900 + #tanks * 170 + 255), y = -538 })
	end

	self.Deactivate()
end
