local async = require('openmw.async')
local I = require('openmw.interfaces')
local ui = require('openmw.ui')
local input = require('openmw.input')
local o = require('scripts.SimpleJunkFilter.settingsData').o
local junkFilter = require('scripts.SimpleJunkFilter.junkFilter')
local window = require('scripts.SimpleJunkFilter.window')

---@type Window
local currentWindow

input.registerTriggerHandler(o.saveItems.argument.key, async:callback(function()
        junkFilter:saveCurrentItems()
end))
input.registerTriggerHandler(o.hideItems.argument.key, async:callback(function()
        junkFilter:hideItems()
end))
input.registerTriggerHandler(o.showItems.argument.key, async:callback(function()
        junkFilter:showItems()
end))


local extra = ui.layers.indexOf('ExtraWindow')
if not extra then
        ui.layers.insertAfter('Windows', 'ExtraWindow', { interactive = true })
end

return {
        engineHandlers = {
                onLoad = function(data)
                        if data then
                                if data.savedItems then
                                        junkFilter.savedItems = data.savedItems
                                end
                        end
                end,
                onSave = function()
                        return {
                                savedItems = junkFilter.savedItems
                        }
                end,

        },

        eventHandlers = {
                UiModeChanged = function(data)
                        if currentWindow and currentWindow.element.layout then
                                currentWindow.element:destroy()
                        end

                        if not data.newMode then
                                junkFilter:showItems()
                        end


                        if data.newMode == I.UI.MODE.Barter then
                                if currentWindow and currentWindow.element.layout then
                                        currentWindow.element:destroy()
                                end
                                currentWindow = window:new()
                        end
                end,
        }

}
