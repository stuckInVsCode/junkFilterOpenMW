local nearby = require('openmw.nearby')
local types = require('openmw.types')
local I = require('openmw.interfaces')
local ui = require('openmw.ui')
local input = require('openmw.input')
local core = require('openmw.core')
local self = require('openmw.self')

local hasEquipped = types.Actor.hasEquipped
local playerInventory = types.Actor.inventory(self)
local itemsHidden = false
local savedItems = {}
local GOLD_ID = {
        gold_001 = true,
}

local function saveCurrentItems(oldItems)
        if itemsHidden then return end
        savedItems = {}

        if oldItems then
                savedItems = oldItems
        else
                local items = playerInventory:getAll()
                if not items then return end
                for _, item in pairs(items) do
                        if not hasEquipped(self, item) and not GOLD_ID[item.recordId] then
                                table.insert(savedItems, item)
                        end
                end
                ui.showMessage('Current items saved')
        end
end

local function hideItems()
        if I.UI.getMode() ~= I.UI.MODE.Barter or itemsHidden then return end --- ################
        itemsHidden = true

        for i = #savedItems, 1, -1 do
                local item = savedItems[i]
                if item.parentContainer ~= self.object then
                        print('Saved item not in inventory:', item)
                        table.remove(savedItems, i)
                end
        end

        core.sendGlobalEvent('JUNKFILTER_HIDE_SAVED', savedItems)
end

local function showItems()
        if not itemsHidden then return end
        itemsHidden = false
        core.sendGlobalEvent('JUNKFILTER_SHOW_SAVED', savedItems)
end

return {
        engineHandlers = {
                onKeyPress = function(e)
                        if e.code == input.KEY.Z then
                                saveCurrentItems()
                        end

                        if e.code == input.KEY.V then
                                hideItems()
                        end

                        if e.code == input.KEY.B then
                                showItems()
                        end
                end,
                onLoad = function(data)
                        if data then
                                if data.savedItems then
                                        savedItems = data.savedItems
                                end
                        end
                end,
                onSave = function()
                        return {
                                savedItems = savedItems
                        }
                end,
        },

        eventHandlers = {
                UiModeChanged = function(data)
                        if not data.newMode and itemsHidden then
                                showItems()
                        end
                end,
        }

}
