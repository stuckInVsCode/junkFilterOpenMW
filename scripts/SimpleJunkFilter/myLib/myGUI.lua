local util         = require('openmw.util')
local I            = require('openmw.interfaces')
local auxUi        = require('openmw_aux.ui')
local ui           = require('openmw.ui')
local textures     = require('scripts.SimpleJunkFilter.myLib.myConstants').textures

local gui          = {}

gui.GUI_MODE       = nil

local titleFlex    = auxUi.deepLayoutCopy(I.MWUI.templates.padding)
titleFlex.type     = ui.TYPE.Flex
titleFlex.external = { grow = 1, stretch = 1 }
table.insert(titleFlex.content, 1, {
        type = ui.TYPE.Image,
        props = {
                resource = textures.black,
                relativeSize = util.vector2(1, 1),
                relativePosition = util.vector2(0.5, 0.5),
                anchor = util.vector2(0.5, 0.5),
        },
})
gui.titleFlex = titleFlex

gui.centerText = function(text)
        return {
                type = ui.TYPE.Flex,
                -- template = I.MWUI.templates.borders, --- ############
                external = { grow = 1, stretch = 1 },
                props = {
                        relativeSize = util.vector2(1, 1),
                        align = ui.ALIGNMENT.Center,
                        arrange = ui.ALIGNMENT.Center,
                },
                content = ui.content {
                        {
                                template = I.MWUI.templates.textHeader,
                                props = {
                                        text = text,
                                        textSize = 14
                                }
                        },
                }
        }
end


---@param text string
---@return ui.Layout
gui.text = function(text)
        return {
                template = I.MWUI.templates.textHeader,
                props = {
                        text = text,
                        textSize = 14
                }
        }
end

gui.flexBg = {
        -- type = ui.TYPE.Image,
        content = ui.content {
                {
                        props = {
                                align = ui.ALIGNMENT.Center,
                                arrange = ui.ALIGNMENT.Center,
                        },

                        content = ui.content {
                                {
                                        external = { slot = true }
                                }
                        }
                }
        }

}


---@return ui.Layout
function gui.makeInt(w, h, grow, strech)
        return {
                template = I.MWUI.templates.interval,
                props = { size = util.vector2(w, h) },
                external = { grow = grow or 0, stretch = strech or 0 }
        }
end

return gui
