SMODS.Joker{
    key = "gbr_cringe",
    atlas = "krp_jokers",
    pos = {x=1,y=0},
    soul_pos = {x=2,y=1},
    rarity = "krp_goober",
    discovered = false,
    unlocked = true,
    cost = 10,
    perishable_compat = false,
    get_weight = function (self, weight, args)
        return 0.05
    end,
    loc_txt = {
        name = "Cringing {C:krp_purple}Goober{}",
        text = {
            {
                "{C:krp_purple}Goober{} gains {X:emult,C:white}^#1#{} Mult when",
                "Another {C:krp_purple}Goober{} {C:attention}Scales{}.",
                "{C:inactive,s:0.8}(Decreases gain amount by {X:emult,C:white,s:0.8}^#3#{C:inactive,s:0.8} for each goober owned)",
                "{C:inactive}(Currently {X:emult,C:white}^#2#{C:inactive} Mult)"
            },
            {
                "{C:inactive,s:0.8}\"Those goobers leveling up, its so cringe!\" - {C:krp_purple,s:0.8}Cringing Goober", 
            },
        },
    },
    config = {
        immutable = {
            i_emult = 1,
            i_gain_loss = 0.001,
        },
        extra = {
            gain = 0.011,
            initial_gain = 0.011,
        },
    },
    loc_vars = function (self, info_queue, card)
        local extra = card.ability.extra -- just found out i can do this i will not go back to do it ..
        local immutable = card.ability.immutable
        if Krp.recursive(G, "jokers", "cards") then -- every else cuz too long time
            extra.gain = extra.initial_gain
            for _, v in ipairs(G.jokers.cards) do
                if v:is_rarity("krp_goober") and v.config.center.key ~= self.key then
                    extra.gain = Krp.add(extra, "gain", (immutable.i_gain_loss * -1), "+")
                    extra.gain = math.max(0, extra.gain)
                    Krp.round(extra, "gain", 4)
                end
            end
        end
        return {
            vars = {
                tostring(extra.gain),
                tostring(immutable.i_emult),
                tostring(immutable.i_gain_loss)
            }
        }
    end,
    set_ability = function(self, card, initial, delay_sprites)
        if initial then
            card.ability.extra.gain = card.ability.extra.initial_gain
        end
    end,
    score = function(self, card, context)
        local immutable = card.ability.immutable
        if immutable.i_emult ~= 1 then
            return {
                message = "^" .. immutable.i_emult,
                emult = immutable.i_emult,
                remove_default_message = true,
                colour = G.C.emult,
                sound = "talisman_emult"
            }
        end
    end,
    calculate = function (self, card, context)
        local extra = card.ability.extra
        local immutable = card.ability.immutable
        extra.gain = extra.initial_gain
        for _, v in ipairs(G.jokers.cards) do
            if v:is_rarity("krp_goober") and v.config.center.key ~= self.key then
                extra.gain = Krp.add(extra, "gain", (immutable.i_gain_loss * -1), "+")
                extra.gain = math.max(0, extra.gain)
            end
        end
        if context.goober_scale and context.card.config.center.key ~= self.key and not context.blueprint and extra.gain ~= 0 then
            local delay_time = (Krp.recursive(context, "goober", "config", "center", "key") == "j_krp_gbr_o7" and 0.2) or nil
            return {
            func = function()
                    SMODS.scale_card(card, {
                        ref_table = immutable,
                        ref_value = "i_emult",
                        scalar_table = extra,
                        scalar_value = "gain",
                        no_message = Krp.recursive(G, "GAME", "Krp", "goober", "factory") and true or nil,
                        scaling_message = {
                            message = "^" .. immutable.i_emult + extra.gain,
                            colour = G.C.emult,
                            delay = delay_time
                        },
                        goober_scale = not context.goober_scale,
                        goober = card
                    })
                    Krp.round(immutable, "i_emult", 4)
                    Krp.round(extra, "gain", 4)
                    Krp.round(immutable, "i_gain_loss", 4)
                end
            }
        end
    end,
}