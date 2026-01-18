local MOD_NAME       = require('scripts.SimpleJunkFilter.settingsData').MOD_NAME
local MOD_ID         = require('scripts.SimpleJunkFilter.settingsData').MOD_ID
local o              = require('scripts.SimpleJunkFilter.settingsData').o
local sectionKey     = require('scripts.SimpleJunkFilter.settingsData').sectionKey
local I              = require('openmw.interfaces')
local input          = require('openmw.input')
local ui             = require('openmw.ui')
local util           = require('openmw.util')
local storage        = require('openmw.storage')
local async          = require('openmw.async')
local myConstants    = require('scripts.SimpleJunkFilter.myLib.myConstants')
local myGUI          = require('scripts.SimpleJunkFilter.myLib.myGUI')
local mySection      = storage.playerSection(sectionKey)
local bindingSection = storage.playerSection('OMWInputBindings')
local l10n           = require('openmw.core').l10n(MOD_ID)


local customRenderer = {
        resetButton = 'resetButton' .. MOD_ID,
        separator = 'separator' .. MOD_ID
}

I.Settings.registerRenderer(customRenderer.separator, function(value, set, arg)
        return {
                type = ui.TYPE.Flex,
                external = { grow = 1, stretch = 1 },
                props = {
                        size = util.vector2(400, 100),
                        arrange = ui.ALIGNMENT.Center,
                        align = ui.ALIGNMENT.End,
                },
                content = ui.content {
                        myGUI.makeInt(0, 20),
                        {
                                template = I.MWUI.templates.textHeader,
                                props = {
                                        text = arg.text,
                                        textSize = myConstants.sizes.H1,
                                }
                        },
                        myGUI.makeInt(0, 20),
                        {
                                template = I.MWUI.templates.textNormal,
                                props = {
                                        text = arg.extra,
                                        textSize = myConstants.sizes.H5,
                                }
                        }

                }

        }
end)

I.Settings.registerRenderer(customRenderer.resetButton, function(value, set, arg)
        local el
        el = ui.create {
                type = ui.TYPE.Flex,
                props = {
                        horizontal = true,
                },
                content = ui.content {
                        {
                                template = I.MWUI.templates.textNormal,
                                props = {
                                        text = l10n('remove'),
                                        textColor = myConstants.colors.normal,
                                },
                                events = {
                                        mouseClick = async:callback(function()
                                                for _, key in pairs(arg.all) do
                                                        local settingsObj = o[key]
                                                        local myDefault = mySection:get(settingsObj.key)
                                                        if settingsObj.renderer == 'inputBinding' then
                                                                bindingSection:set(myDefault, nil)
                                                                mySection:set(settingsObj.key, myDefault)
                                                        end
                                                end
                                        end),
                                        focusGain = async:callback(function(_, l)
                                                l.props.textColor = myConstants.colors.hover
                                                el:update()
                                        end),
                                        focusLoss = async:callback(function(_, l)
                                                l.props.textColor = myConstants.colors.normal
                                                el:update()
                                        end),
                                }
                        },
                        myGUI.makeInt(50, 0),
                        {
                                template = I.MWUI.templates.textNormal,
                                props = {
                                        text = l10n('reset'),
                                        textColor = myConstants.colors.normal,
                                },
                                events = {
                                        mouseClick = async:callback(function()
                                                for _, key in pairs(arg.all) do
                                                        local settingsObj = o[key]
                                                        local myDefault = mySection:get(settingsObj.key)
                                                        if settingsObj.renderer == 'inputBinding' then
                                                                bindingSection:set(myDefault, settingsObj.resetBind)
                                                                mySection:set(settingsObj.key, myDefault)
                                                        end
                                                end
                                        end),
                                        focusGain = async:callback(function(_, l)
                                                l.props.textColor = myConstants.colors.hover
                                                el:update()
                                        end),
                                        focusLoss = async:callback(function(_, l)
                                                l.props.textColor = myConstants.colors.normal
                                                el:update()
                                        end),
                                }
                        }
                }



        }
        return el
end)


I.Settings.registerPage {
        key = MOD_ID,
        l10n = MOD_ID,
        name = MOD_NAME,
        description = ''
}

input.registerTrigger {
        key = o.saveItems.argument.key,
        l10n = MOD_ID,
}
input.registerTrigger {
        key = o.showItems.argument.key,
        l10n = MOD_ID,
}
input.registerTrigger {
        key = o.hideItems.argument.key,
        l10n = MOD_ID,
}

local function getSettingsFor(obj)
        return {
                key = obj.key,
                name = obj.name,
                default = obj.default,
                value = obj.value,
                description = obj.description,
                renderer = obj.renderer,
                argument = obj.argument,
        }
end

local sepKey = 0

---@param text string
---@return table
local function makeSeparator(text, extra)
        sepKey = sepKey + 1
        local sepKeyStr = string.format('%s_sep-%s', MOD_ID, sepKey)
        return {
                key = sepKeyStr,
                name = '',
                default = sepKeyStr,
                renderer = customRenderer.separator,
                argument = {
                        text = text,
                        extra = extra
                }
        }
end

---@param keys string[]
---@return table
local function makeReset(keys)
        sepKey = sepKey + 1
        local sepKeyStr = string.format('%s_reset-%s', MOD_ID, sepKey)

        return {
                key = sepKeyStr,
                name = l10n('Keybinds'),
                default = sepKeyStr,
                renderer = customRenderer.resetButton,
                argument = {
                        all = keys,
                }
        }
end

I.Settings.registerGroup {
        key = sectionKey,
        l10n = MOD_ID,
        name = MOD_NAME,
        page = MOD_ID,
        permanentStorage = true,
        settings = {
                getSettingsFor(o.showWindowWhenBartering),
                makeReset({
                        o.saveItems.key,
                        o.showItems.key,
                        o.hideItems.key,
                }),
                getSettingsFor(o.saveItems),
                getSettingsFor(o.showItems),
                getSettingsFor(o.hideItems),
        }

}
