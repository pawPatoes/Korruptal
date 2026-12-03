SMODS.Back{
    key = "prime",
    atlas = "krp_backs",
    pos = {x=2,y=0},
    config = {
        extra = {
            shop_streak = 0,
            old = 0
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
                back.effect.config.extra.old = G.GAME.discount_percent or 0
                G.GAME.discount_percent = 100
                for _, v in pairs(G.I.CARD) do
                    if v.set_cost then v:set_cost() end
                end
                return true
                end
            }))
        elseif back.effect.config.extra.shop_streak >= 5 then
            G.E_MANAGER:add_event(Event({
                func = function()
                    G.GAME.discount_percent = math.max(back.effect.config.extra.old or 0, G.GAME.used_vouchers.v_liquidation and 50 or G.GAME.used_vouchers.v_clearance_sale and 25 or 0)
                    back.effect.config.extra.shop_streak = 0
                    return true
                end
            }))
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