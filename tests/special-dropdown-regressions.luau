local localPlayer = { Name = "Local" }
local other = { Name = "Other" }
Players.LocalPlayer = localPlayer
Players.list = { localPlayer, other }
local singleConfig = { SpecialType = "Player", ExcludeLocalPlayer = true }
local single = Section:AddDropdown("Players", singleConfig)
local multi = Section:AddMultiDropdown("PlayersMulti", { SpecialType = "Player" })
assert(#single.Widget.options == 1 and single.Widget.options[1] == "Other")
assert(#multi.Widget.options == 2 and multi.Widget.options[1] == "Local")
single:SetValues({ Other = "Temporary label" })
stepTasks()
assert(single.Widget.optionLabels == nil and single.Widget.options[1] == "Other")
single:SetValue("Other")
multi:SetValue({ Other = true })
local singleOptions, multiOptions, revision = single.Widget.options, multi.Widget.options, Window._searchRevision
singleConfig.SpecialType, singleConfig.ExcludeLocalPlayer = "Other", false
Players.list = { other, localPlayer }
stepTasks()
assert(single.Widget.options == singleOptions and multi.Widget.options == multiOptions and Window._searchRevision == revision)
assert(single.Value == "Other" and multi.Value.Other)
Players.list = { localPlayer, { Name = "New" } }
stepTasks()
assert(Window._searchRevision > revision)
assert(single.Widget.options[1] == "New" and single.Value == nil)
assert(#multi.Widget.options == 2 and not multi.Value.Other)
single:Destroy(); multi:Destroy()
stepTasks()
assert(allTasksStopped())

local red = { Name = "Red", IsA = function(_, class) return class == "Team" end }
local blue = { Name = "Blue", IsA = red.IsA }
Teams.list = { red }
local team = Section:AddDropdown("Teams", { SpecialType = "Team" })
assert(team.Widget.options[1] == "Red")
team:SetValue("Red")
Teams.list = { blue }
stepTasks()
assert(team.Widget.options[1] == "Blue" and team.Value == nil)
team:Destroy()
stepTasks()
assert(allTasksStopped())
print("PASS special dropdown polling, selection cleanup and task lifecycle with simulated services")
