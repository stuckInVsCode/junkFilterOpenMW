local types = require('openmw.types')
local I = require('openmw.interfaces')
local ui = require('openmw.ui')
local core = require('openmw.core')
local yourSelf = require('openmw.self')
local MOD_ID = require('scripts.SimpleJunkFilter.settingsData').MOD_ID
local l10n = core.l10n(MOD_ID)

local hasEquipped = types.Actor.hasEquipped
local playerInventory = types.Actor.inventory(yourSelf)
local GOLD_ID = {
        gold_001 = true,
}

local junkFilter = {}
junkFilter.savedItems = {}
junkFilter.itemsAreHidden = false

function junkFilter:saveCurrentItems(oldItems)
        if self.itemsAreHidden then return end
        self.savedItems = {}

        if oldItems then
                self.savedItems = oldItems
        else
                local items = playerInventory:getAll()
                if not items then return end
                for _, item in pairs(items) do
                        if not hasEquipped(yourSelf, item) and not GOLD_ID[item.recordId] then
                                table.insert(self.savedItems, item)
                        end
                end
                ui.showMessage(l10n('CurrentItemsSaved'))
        end
end

function junkFilter:hideItems()
        if I.UI.getMode() ~= I.UI.MODE.Barter or self.itemsAreHidden then return end --- ################
        self.itemsAreHidden = true

        for i = #self.savedItems, 1, -1 do
                local item = self.savedItems[i]
                if item.parentContainer ~= yourSelf.object then
                        print('Saved item not in inventory:', item)
                        table.remove(self.savedItems, i)
                end
        end

        core.sendGlobalEvent('JUNKFILTER_HIDE_SAVED', self.savedItems)
end

function junkFilter:showItems()
        if not self.itemsAreHidden then return end
        self.itemsAreHidden = false
        core.sendGlobalEvent('JUNKFILTER_SHOW_SAVED', self.savedItems)
end

return junkFilter
