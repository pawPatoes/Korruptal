SMODS.Back{
    key = "prime",
    atlas = "krp_backs",
    pos = {x=2,y=0},
    config = {
        extra = {
            shop_streak = 0,
        },
    },
    immutable = true,
    loc_txt = {
        name = "Prime Deck",
        text = {
            "Every {C:attention}Fifth{} shop item",
            "is {C:money}$1{}"
        },
    },
    calculate = function (self, back, context)
        if context.buying_card or context.open_booster then
            Krp.add(back.effect.config.extra, "shop_streak", 1, "+")
            if back.effect.config.extra.shop_streak == 4 then
                G.E_MANAGER:add_event(Event({
                func = function()
                play_sound('gong', 0.94*1.5, 0.2)
                play_sound('tarot1', 1.5)
                attention_text({
                    scale = 1.4,
                    text = "Next item is $1!",
                    hold = 2,
                    align = 'cm',
                    offset = { x = 0, y = 0 },
                    major = G.ROOM_ATTACH,
                })
                return true
                end
            }))
            G.E_MANAGER:add_event(Event({
                blocking = false,
                blockable = false,
                func = function()
                    if back.effect.config.extra.shop_streak ~= 4 then return true end
                    for _, v in pairs(G.I.CARD) do
                        if v.cost then v.cost = 1 end
                    end
                    return false
                end
            }))
        elseif back.effect.config.extra.shop_streak >= 5 then
            back.effect.config.extra.shop_streak = 0
            G.E_MANAGER:add_event(Event({
                blocking = false,
                blockable = false,
                func = function()
                    if G.STATE ~= G.STATES.SHOP then return false end
                        for _, v in pairs(G.I.CARD) do
                            if v.set_cost then v:set_cost() end
                        end
                    return true
                end
            }))
            end
        end
    end,
}