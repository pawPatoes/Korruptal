SMODS.Joker{
    key = "gbr_heart",
    atlas = "krp_jokers",
    pos = {x=1,y=0},
    soul_pos = {x=3,y=0},
    rarity = "krp_goober",
    cost = 4,
    config = {
        immutable = {
            i_denum = 4
        },
    },
    loc_txt = {
        name = "Heart {C:krp_purple}Goober",
        text = {
            {
                "When a {C:attention}Consumable{} is used,",
                "{C:green}#1# in #2#{} chance for {C:krp_purple}Goober{} to create",
                "another with the same type.",
                "{C:inactive}(Must have room)"
            },
            {
                "{C:inactive,s:0.8}Aww he's so cute :D{}"
            },
        },
    },
    loc_vars = function(self, info_queue,card)
        local num, denom = SMODS.get_probability_vars(card, 1, card.ability.immutable.i_denum or 4, "gbr_heart", false, false)
        return {
            vars = {
               num,
               denom
            },
        }
    end,
    calculate = function(self, card, context)
        if context.using_consumeable then
            if SMODS.pseudorandom_probability(card, "gbr_heart", 1, card.ability.immutable.i_denum) then
                local is_room = false
                local type = context.consumeable.config.center.set
                G.E_MANAGER:add_event(Event({
                func = function()
                    is_room = Krp.check_room("consumeable")
                    return true
                end
                }))
                if is_room == false then
                    alert_no_space(card, G.jokers)
                    return {
                        message = "No Space!",
                        colour = G.C.FILTER
                    }
                end
                Krp.add(G.GAME, "consumeable_buffer", 1, "+")
                G.E_MANAGER:add_event(Event{
                    func = function()
                    Krp.add(G.GAME, "consumeable_buffer", -1, "+")
                    SMODS.add_card{
                        set = type,
                        area = G.consumeables,
                        no_edition = true,
                    }
                    return true
                    end
                })
                return {
                    message = "+1 " .. tostring(type),
                    colour = G.C.SECONDARY_SET[type] or G.C.SECONDARY_SET.Tarot
                }
            else
                return {
                    message = localize("k_nope_ex"),
                    colour = G.C.SECONDARY_SET.Tarot
                }
            end
        end
    end,
}