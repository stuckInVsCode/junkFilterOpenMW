local world = require('openmw.world')
local util = require('openmw.util')
local player = world.players[1]

local house = "balmora, caius cosades' house"

return {
        eventHandlers = {
                JUNKFILTER_SHOW_SAVED = function(items)
                        for _, item in pairs(items) do
                                if item.count > 0 then
                                        item:moveInto(player)
                                end
                        end
                end,

                JUNKFILTER_HIDE_SAVED = function(items)
                        local cell = world.getCellById(house) or ''
                        local position = util.vector3(0, 0, 100)
                        for _, item in pairs(items) do
                                if item.count > 0 then
                                        item:teleport(cell, position)
                                end
                        end
                end
        },
}
