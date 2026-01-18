local input = require('openmw.input')
local MOD_NAME = 'Simple Junk Filter'
local MOD_ID = 'SimpleJunkFilter'
local l10n = require('openmw.core').l10n(MOD_ID)
local prefix = 'SettingsPlayer'
local sectionKey = prefix .. MOD_ID
local dataSectionKey = prefix .. MOD_ID .. '_DATA_'


local renderers = {
        checkbox = 'checkbox',
        number = 'number',
        select = 'select',
        color = 'color',
        inputBinding = 'inputBinding',
        textLine = 'textLine',
        inputRenderer = 'inputRenderer'
}

local o = {

        showWindowWhenBartering = {
                key = 'showWindowWhenBartering',
                name = l10n('showWindowWhenBartering_name'),
                default = false,
                value = false,
                renderer = renderers.checkbox,
        },


        saveItems = {
                key = 'saveItems',
                name = l10n('saveItems_name'),
                description = '',
                default = MOD_ID .. '1',
                value = MOD_ID .. '1',
                renderer = renderers.inputBinding,
                argument = {
                        key = 'saveItems_ARG',
                        type = 'trigger'
                },
                resetBind = {
                        button = input.KEY.Z,
                        device = 'keyboard',
                        key = 'saveItems_ARG',
                        type = 'trigger',
                }
        },

        hideItems = {
                key = 'hideItems',
                name = l10n('hideItems_name'),
                description = '',
                default = MOD_ID .. '2',
                value = MOD_ID .. '2',
                renderer = renderers.inputBinding,
                argument = {
                        key = 'hideItems_ARG',
                        type = 'trigger'
                },
                resetBind = {
                        button = input.KEY.B,
                        device = 'keyboard',
                        key = 'hideItems_ARG',
                        type = 'trigger',
                }
        },

        showItems = {
                key = 'showItems',
                name = l10n('showItems_name'),
                description = '',
                default = MOD_ID .. '3',
                value = MOD_ID .. '3',
                renderer = renderers.inputBinding,
                argument = {
                        key = 'showItems_ARG',
                        type = 'trigger'
                },
                resetBind = {
                        button = input.KEY.V,
                        device = 'keyboard',
                        key = 'showItems_ARG',
                        type = 'trigger',
                }
        },
}





return {
        o = o,
        sectionKey = sectionKey,
        MOD_NAME = MOD_NAME,
        MOD_ID = MOD_ID,
        dataSectionKey = dataSectionKey,
}
