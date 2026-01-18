local ui         = require('openmw.ui')
local I          = require('openmw.interfaces')
local async      = require('openmw.async')
local util       = require('openmw.util')
local myGUI      = require('scripts.SimpleJunkFilter.myLib.myGUI')
local junkFilter = require('scripts.SimpleJunkFilter.junkFilter')
local MOD_ID     = require('scripts.SimpleJunkFilter.settingsData').MOD_ID
local l10n       = require('openmw.core').l10n(MOD_ID)

local function snapFloor(value, to)
        return math.floor(value / to) * to
end

local function snapCeil(value, to)
        return math.ceil(value / to) * to
end

local TEXTSIZE       = 14
local WIDTH          = 200
local HEIGHT         = TEXTSIZE + 30

---@class Window
local o              = {}
local Window         = o
o.__index            = o
o.isDraggingTitleBar = false
o.pos                = nil
o.anchor             = nil
o.element            = nil

local anchorSet      = false
local anchY
local anchX
local res
function o:setWindowPosition(e)
        if not anchorSet then
                anchorSet = true
                anchY = e.offset.y / HEIGHT
                anchX = e.offset.x / WIDTH
                self.element.layout.props.anchor = util.vector2(anchX, anchY)
                ---@diagnostic disable-next-line: undefined-field
                res = ui.layers[ui.layers.indexOf('Windows')].size
        end

        local leftEdge = math.max(e.position.x, anchX * WIDTH)
        local rightEdge = res.x - WIDTH + anchX * WIDTH
        local newX = math.min(leftEdge, rightEdge)

        local topEdge = math.max(e.position.y, anchY * HEIGHT)
        local bottomEdge = res.y - HEIGHT + anchY * HEIGHT
        local newY = math.min(topEdge, bottomEdge)

        -- local snappedX = snapFloor(newX, 16)
        -- local snappedY = snapFloor(newY, 16)
        -- self.element.layout.props.position = util.vector2(snappedX, snappedY)
        self.element.layout.props.position = util.vector2(newX, newY)
        o.pos = self.element.layout.props.position
        o.anchor = self.element.layout.props.anchor
        self.element:update()
end

---@param text string
---@param action fun()
---@return ui.Layout
local function makeButton(text, action)
        return {
                type = ui.TYPE.Flex,
                template = I.MWUI.templates.borders,
                props = {
                        size = util.vector2(60, TEXTSIZE + 8),
                        align = ui.ALIGNMENT.Center,
                        arrange = ui.ALIGNMENT.Center,
                        propagateEvents = false,
                },
                content = ui.content {
                        {
                                template = I.MWUI.templates.textNormal,
                                props = {
                                        text = text
                                }
                        }
                },
                events = {
                        mouseRelease = async:callback(function(e)
                                if e.button ~= 1 then return end
                                action()
                        end)
                }
        }
end

function o:new()
        local inst = setmetatable({}, self)

        inst.element = ui.create {
                layer = "ExtraWindow",
                type = ui.TYPE.Flex,
                template = I.MWUI.templates.borders,
                props = {
                        size = util.vector2(WIDTH, HEIGHT),
                        position = o.pos or inst.pos,
                        anchor = o.anchor or inst.anchor,
                        align = ui.ALIGNMENT.Center,
                        arrange = ui.ALIGNMENT.Center,
                },
                content = ui.content {
                        myGUI.text(l10n('junkFilter')),
                        myGUI.makeInt(0, 4),
                        {
                                template = I.MWUI.templates.horizontalLine,
                                external = { stretch = 0, grow = 0 },
                                props = {
                                        relativeSize = util.vector2(0.7, 0),
                                }

                        },
                        myGUI.makeInt(0, 4),
                        {
                                type = ui.TYPE.Flex,
                                props = {
                                        horizontal = true
                                },
                                content = ui.content {
                                        myGUI.makeInt(4, 0),
                                        makeButton(l10n('save'), function()
                                                junkFilter:saveCurrentItems()
                                        end),
                                        myGUI.makeInt(4, 0),
                                        makeButton(l10n('show'), function()
                                                junkFilter:showItems()
                                        end),
                                        myGUI.makeInt(4, 0),
                                        makeButton(l10n('hide'), function()
                                                junkFilter:hideItems()
                                        end),
                                        myGUI.makeInt(8, 0),
                                }
                        },
                        myGUI.makeInt(0, 8),

                },
                events = {
                        mouseMove = async:callback(function(e)
                                if e.button ~= 1 then
                                        anchorSet = false
                                        return
                                end
                                inst:setWindowPosition(e)
                                return true
                        end),
                }
        }

        return inst
end

return Window
