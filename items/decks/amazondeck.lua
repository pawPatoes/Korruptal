SMODS.Back{
    key = "prime",
    atlas = "krp_backs",
    pos = {x=2,y=0},
    config = {
        extra = {
            shop_streak = 0,
        },
    },
    check_for_unlock = function (self, args)
        if args.type == "buy" and (Krp.recursive(args, {"card", "cost"}) or -6767 ) == 1 then
            return true
        else
            return false
        end
    end,
    unlocked = false,
    discovered = false,
    immutable = true,
    loc_txt = {
        name = "Prime Deck",
        text = {
            "Every {C:attention}Fifth{} shop item",
            "is {C:money}$1{}"
        },
        unlock = {
            "{C:attention}Buy{} a {C:attention}Card",
            "for {C:money}$1"
        }
    },
    calculate = function (self, back, context)
       local cfg = back.effect and back.effect.config or back.config
       if (context.buying_card or context.open_booster) and (Krp.recursive(context, {"card", "cost"}) or -6767) > 0 then
            Krp.add(cfg.extra, "shop_streak", 1, "+")
            if cfg.extra.shop_streak == 4 then
                G.E_MANAGER:add_event(Event({
                func = function()
                play_sound('gong', 0.94, 0.3)
                play_sound('gong', 0.94*1.5, 0.2)
                play_sound('tarot1', 1.5)
                attention_text({
                    scale = 1.3,
                    colour = G.C.GOLD,
                    text = "Next item is $1!",
                    hold = 1.5,
                    align = 'cm',
                    offset = {x = 0, y = -4},
                    major = G.play
                })
                return true
                end
            }))
            G.E_MANAGER:add_event(Event({
                blocking = false,
                blockable = false,
                func = function()
                    if cfg.extra.shop_streak ~= 4 then return true end
                    for _, area in ipairs({ G.shop_jokers, G.shop_vouchers, G.shop_booster }) do
                        if area and area.cards then
                            for _, v in ipairs(area.cards) do
                                v.cost = 1
                            end
                        end
                    end
                    return false
                end
            }))
        elseif cfg.extra.shop_streak >= 5 then
            cfg.extra.shop_streak = 0
            G.E_MANAGER:add_event(Event({
                blocking = false,
                blockable = false,
                func = function()
                    for _, area in ipairs({ G.shop_jokers, G.shop_vouchers, G.shop_booster }) do
                        if area and area.cards then
                            for _, v in ipairs(area.cards) do
                                if v.cost and v.set_cost then
                                    v:set_cost()
                                end
                            end
                        end
                    end
                    return true
                end
            }))
            end
        end
    end,
}