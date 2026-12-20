SMODS.Joker{
    key = "gbr_happy",
    atlas = "krp_jokers",
    pos = {x=1,y=0},
    soul_pos = {x=5,y=0},
    rarity = "krp_goober",
    cost = 5,
    loc_txt = {
        name = "Smiling {C:krp_purple}Goober",
        text = {
            {
                "{C:krp_purple}Goober{} Gains {X:mult,C:white}X#1#{} Mult when a {C:green,E:1}probability{} succeeds.",
                "Successive {C:green,E:1}probabilities{} increase gain amount by {X:mult,C:white}X#2#{}.",
                "Failing a {C:green,E:1}probability{} {C:mult}Divides{} {X:mult,C:white}XMult{} by #4#.",
                "{C:inactive}(Currently {X:mult,C:white}X#3#{C:inactive} Mult and {X:mult,C:white}X#1#{C:inactive} gain)"
            },
            {
                "{C:inactive}(First probability roll will increase",
                "{C:inactive}as the streak gets upgraded first)"
            },
        },
    },
    perishable_compat = false,
    config = {
        immutable = {
            i_xmult = 1,
            i_divide = 2,
            i_streak = 0,
        },
        extra = {
            gain = 0,
            gain_gain = 0.05,
        },
    },
    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                card.ability.extra.gain,
                card.ability.extra.gain_gain,
                card.ability.immutable.i_xmult,
                card.ability.immutable.i_divide,
            }
        }
    end,
    score = function(self, card, context)
        if card.ability.immutable.i_xmult ~= 1 then
            return {
                xmult = card.ability.immutable.i_xmult
            }
        end
    end,
    calculate = function(self, card, context)
        if context.pseudorandom_result and context.result == true and not context.blueprint then
            Krp.add(card.ability.immutable, "i_streak", 1, "+")
            Krp.round(card.ability.extra, "gain", 2)
            Krp.round(card.ability.immutable, "i_xmult", 2)
            SMODS.scale_card(card, {
                ref_table = card.ability.extra,
                ref_value = "gain",
                scalar_value = "gain_gain",
                no_message = Krp.recursive(G, "GAME", "Krp", "goober", "factory") and true or nil,
                scaling_message = {
                    message = "Upgrade, streak = " .. card.ability.immutable.i_streak,
                    delay = 0.7,
                    colour = G.C.GREEN,
                }
            })
            SMODS.scale_card(card, {
                ref_table = card.ability.immutable,
                ref_value = "i_xmult",
                scalar_table = card.ability.extra,
                scalar_value = "gain",
                no_message = true,
                goober_scale = true,
                goober = card
            })
            Krp.round(card.ability.extra, "gain", 2)
            Krp.round(card.ability.immutable, "i_xmult", 2)
        end
        if Krp.recursive(G, "GAME", "Krp", "goober", "factory") and context.goober_scale == true and context.goober ~= card and not context.blueprint then
            Krp.round(card.ability.immutable, "i_xmult", 2)
            SMODS.scale_card(card, {
                ref_table = card.ability.immutable,
                ref_value = "i_xmult",
                scalar_table = card.ability.extra,
                scalar_value = "gain",
                no_message = true,
                goober_scale = false,
                goober = card
            })
            Krp.round(card.ability.immutable, "i_xmult", 2)
        end
        if context.pseudorandom_result and context.result == false and not context.blueprint then
            Krp.round(card.ability.immutable, "i_xmult", 2)
            Krp.add(card.ability.immutable, "i_streak", 0, "*")
            if card.ability.extra.gain ~= 0 then
                SMODS.reset_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "gain",
                    reset_value = 0,
                    reset_message = {
                        message = "Bust!",
                        colour = G.C.RED,
                    }
                })
            end
            Krp.round(card.ability.immutable, "i_xmult", 2)
            SMODS.scale_card(card, {
                ref_table = card.ability.immutable,
                ref_value = "i_xmult",
                scalar_value = "i_divide",
                no_message = true,
                operation = function (ref_table, ref_value, value, change)
                    ref_table[ref_value] = math.max(1, value / change)
                end
            })
            Krp.round(card.ability.immutable, "i_xmult", 2)
        end
    end,
}