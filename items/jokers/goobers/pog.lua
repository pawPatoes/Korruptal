SMODS.Joker{
    key = "gbr_pog",
    atlas = "krp_jokers",
    pos = {x=4,y=1},
    soul_pos = {x=3,y=1},
    rarity = 4,
    cost = 20,
    loc_txt = {
        name = "Pog {C:krp_purple}Goober{}",
        text = {
            {
                "Sets {C:chips}Chips{} and {C:mult}Mult{} to a {C:krp_alt_purple}summation{},",
                "Scoring operator is set to {C:chips}+{} instead of {C:mult}X{},",
                "{C:krp_purple}Goober{} gains {C:krp_alt_purple}+#2#{} multiplier when a hand",
                "scores {X:mult,C:white}X2{} the {C:attention}Blind{}'s required chips",
            },
            {
                "{C:inactive}Bro what the hell is \"{f:krp_math}∑{C:inactive}\" - Roffle Probably",
                "{C:attention}If you are playing on plasma deck this joker cannot appear. (Bugs)"
            },
            {
                "{C:inactive,s:0.8}(Does not count as a {C:krp_purple,0.8}Goober{C:inactive,s:0.8})"
            },
        },
        unlock = {
            "On {C:attention}Plasma Deck{}, have",
            "{C:chips}Chips{} and {C:mult}Mult{} {C:purple}Balanced{} before",
            "the balancing effects occurs."
        },
    },
    in_pool = function (self, args)
        local ok, is_not_plasma = pcall(function()
            if G.GAME.selected_back.effect.center.key == "b_plasma" then
                return false
            else
                return true
            end
        end)
        if self.unlocked == false then
            return false
        else
            return args and args.source == "sou" and is_not_plasma and ok
        end
    end,
    check_for_unlock = function (self, args)
        if G.STAGE ~= G.STAGES.RUN then return false end
        if args.type == "pre_plasma" then
            if to_big(args.chips) == to_big(args.mult) then
                return true
            end
        end
    end,
    config = {
        extra = {
            mult = 1,
            gain = 0.2,
            old_op = "multiply"
        },
    },
    unlocked = false,
    discovered = false,
    blueprint_compat = false,
    perishable_compat = false,
    unlock_condition = {type = ""}, -- make it actually be unlocked without the soul default
    add_to_deck = function (self, card, from_debuff)
        local cur = G.GAME.current_scoring_calculation and G.GAME.current_scoring_calculation.key or "multiply"
        if cur ~= "add" then
            card.ability.extra.old_op = cur
        end
        SMODS.set_scoring_calculation("add")
    end,
    remove_from_deck = function (self, card, from_debuff)
        if #SMODS.find_card(self.key) <= 1 then
            SMODS.set_scoring_calculation(card.ability.extra.old_op or "multiply")
        end
    end,
    loc_vars = function(self, info_queue, card)
        local extra = card.ability.extra
        local sum_colour = SMODS.Gradients.krp_alt_purple
        return {
            vars = {
                extra.mult,
                extra.gain,
            },
            main_end = {
                {
                    n = G.UIT.C,
                    config = { align = "cm", padding = 0.02 },
                    nodes = {
                        { -- this is sooo annoyiiiiing bro u cant blame me for using ai to help cmon
                            n = G.UIT.R,
                            config = { align = "cm" },
                            nodes = {
                                { n = G.UIT.T, config = { text = "(Currently ", colour = G.C.UI.TEXT_INACTIVE, scale = 0.32 } },
                                {
                                    n = G.UIT.C,
                                    config = { align = "cm", padding = 0.01 },
                                    nodes = {
                                        {
                                            n = G.UIT.R,
                                            config = { align = "cm" },
                                            nodes = {
                                                { n = G.UIT.T, config = { text = "Chips", colour = G.C.CHIPS, scale = 0.2 } },
                                                { n = G.UIT.T, config = { text = "/10", colour = G.C.MULT, scale = 0.2 } },
                                            }
                                        },
                                        {
                                            n = G.UIT.R,
                                            config = { align = "cm" },
                                            nodes = {
                                                { n = G.UIT.T, config = { text = "∑", font = SMODS.Fonts.krp_math, colour = sum_colour, scale = 0.4 } },
                                            }
                                        },
                                        {
                                            n = G.UIT.R,
                                            config = { align = "cm" },
                                            nodes = {
                                                { n = G.UIT.T, config = { text = "i = 1", colour = sum_colour, scale = 0.2 } },
                                            }
                                        },
                                    }
                                },
                                { n = G.UIT.T, config = { text = " Mult x i x " .. tostring(extra.mult), colour = sum_colour, scale = 0.3 } },
                                { n = G.UIT.T, config = { text = ")", colour = G.C.UI.TEXT_INACTIVE, scale = 0.32 } },
                            }
                        },
                    }
                }
            }
        }
    end,
    calculate = function (self, card, context)
        if G.GAME.current_scoring_calculation and G.GAME.current_scoring_calculation.key ~= "add" then
            card.ability.extra.old_op = G.GAME.current_scoring_calculation.key
            SMODS.set_scoring_calculation("add")
        end
        if context.after then
            Krp.round(card.ability.extra, "mult", 1)
            if to_big(SMODS.calculate_round_score()) >= to_big(G.GAME.blind.chips) * 2 then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "mult",
                    scalar_value = "gain",
                    message_delay = Krp.recursive(G, {"GAME", "Krp", "goober", "factory"}) == true and 0.2 or nil,
                    goober_scale = true,
                    goober = card
                })
            end
            Krp.round(card.ability.extra, "mult", 1)
        end
        if Krp.recursive(G, {"GAME", "Krp", "goober", "factory"}) == true and context.goober_scale == true and context.goober ~= card and not context.blueprint then
            Krp.round(card.ability.extra, "mult", 1)
            SMODS.scale_card(card, {
                ref_table = card.ability.extra,
                ref_value = "mult",
                scalar_value = "gain",
                message_delay = 0.2,
                goober_scale = false,
                goober = card
            })
            Krp.round(card.ability.extra, "mult", 1)
        end
        if context.final_scoring_step then
            local chips = SMODS.Scoring_Parameters.chips.current
            local mult = SMODS.Scoring_Parameters.mult.current
            local n = (to_big(chips) / to_big(10)):floor()
            if n < to_big(1) then 
                ---@diagnostic disable-next-line: cast-local-type
                n = to_big(1) 
            end
            local sum = (n * (n + to_big(1)) / to_big(2)) * to_big(mult) * to_big(card.ability.extra.mult)
            return {
                func = function()
                    SMODS.Scoring_Parameters.chips:modify(sum - SMODS.Scoring_Parameters.chips.current)
                    SMODS.Scoring_Parameters.mult:modify(sum - SMODS.Scoring_Parameters.mult.current)
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            play_sound('gong', 0.9 + math.random() * 0.5, 0.8 + math.random() * 0.3)
                            ease_colour(G.C.UI_CHIPS, SMODS.Gradients.krp_alt_purple)
                            ease_colour(G.C.UI_MULT, SMODS.Gradients.krp_alt_purple)
                            attention_text({
                                scale = 1.4,
                                text = "RANDOM BULLSHIT GO!",
                                hold = 2,
                                align = 'cm',
                                offset = { x = 0, y = -2.7 },
                                major = G.play,
                                backdrop_colour = SMODS.Gradients.krp_alt_purple,
                            })
                            card:juice_up(0.8, 0.5)
                            G.E_MANAGER:add_event(Event({
                                trigger = "after",
                                blocking = false,
                                blockable = false,
                                delay = 4.3,
                                func = function()
                                    ease_colour(G.C.UI_CHIPS, G.C.BLUE, 2)
                                    ease_colour(G.C.UI_MULT, G.C.RED, 2)
                                    return true
                                end
                            }))
                            return true
                        end
                    }))
                end,
            }
        end
    end,
}