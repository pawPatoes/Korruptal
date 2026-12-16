G.FUNCS.krp_enable_gangam = function(e)
    G.FUNCS.exit_overlay_menu()
    G.E_MANAGER:add_event(Event({
        func = function()
            SMODS.Mods["korruptal"].config.play_gangnam_style = true
            SMODS.save_mod_config(SMODS.Mods["korruptal"])
            return true
        end
    }))
end
G.FUNCS.krp_disable_gangam = function(e)
    G.FUNCS.exit_overlay_menu()
    G.E_MANAGER:add_event(Event({
        func = function()
            SMODS.Mods["korruptal"].config.play_gangnam_style = false
            SMODS.save_mod_config(SMODS.Mods["korruptal"])
            return true
        end
    }))
end
SMODS.Joker{
    key = "king",
    atlas = "krp_jokers",
    pos = { x = 6, y = 1 },
    soul_pos = {
        x = 0,
        y = 0,
        draw = function(card, scale_mod, rotate_mod)
            if card.children.floating_sprite then
                card.children.floating_sprite:draw_shader('dissolve', 0, nil, nil, card.children.center, scale_mod, rotate_mod, nil, -0.30 + 0.1 + 0.03 * math.sin(1.8 * G.TIMERS.REAL), nil, 0.6)
                card.children.floating_sprite:draw_shader('dissolve', nil, nil, nil, card.children.center, scale_mod, rotate_mod, nil, -0.30)
            end
        end,
    },
    soul_atlas = "krp_dancing",
    rarity = 4,
    cost = 20,
    unlocked = true,
    discovered = false,
    blueprint_compat = true,
    eternal_compat = false,
    perishable_compat = false,
    loc_txt = {
        name = "King",
        text = {
            {
                "At end of {C:attention}Ante{}:",
                "{C:green}1 in 2{} chance to give",
                "a {C:green,E:1}Random{C:dark_edition} Edition{} to",
                "a {C:green,E:1}Random {C:attention}Joker{}"
            },
            {
                "Before {C:blue}Hand{} is played:",
                "{C:green}1 in 10{} chance to give",
                "a {C:green,E:1}Random{} enhancement,",
                "seal, or {C:dark_edition}Edition{} to",
                "a {C:green,E:1}Random{C:attention} Scored{} card"
            },
            {
                "{C:inactive,s:0.8}(Values hardcoded. Stone enhancement blacklisted)",
                "{C:inactive,s:0.8}(Cannot hit self for edition)"
            },
        },
    },
    add_to_deck = function(self, card, from_debuff)
        if from_debuff then return end
        for _, v in ipairs(SMODS.find_card(self.key, true)) do
            if v ~= card then return end
        end
        SMODS.Mods["korruptal"].config.play_gangnam_style = false
        local btn1 = UIBox_button({
                col = true,
                minw = 3,
                label = { "Enable gangnam style"},
                button = "krp_enable_gangam",
        })
        local btn2 = UIBox_button({
                col = true,
                minw = 3,
                label = { "Disable gangnam style"},
                button = "krp_disable_gangam",
        })
        G.E_MANAGER:add_event(Event({
            trigger = "immediate",
            blockable = false,
            blocking = false,
            func = function()
                if G.OVERLAY_MENU then return false end
                G.FUNCS.overlay_menu({
                    config = { no_esc = true },
                    definition = create_UIBox_generic_options({ -- copied from solver
                        no_back = true,
                        contents = {
                            {
                                n = G.UIT.C,
                                config = { align = "cm", padding = 0.15 },
                                nodes = {
                                    {
                                        n = G.UIT.R,
                                        config = { align = "cm", padding = 0.1 },
                                        nodes = {
                                            {
                                                n = G.UIT.T,
                                                config = {
                                                    text = "This joker plays gangnam style (copyrighted)",
                                                    scale = 0.5,
                                                    colour = G.C.UI.TEXT_LIGHT,
                                                    shadow = true,
                                                }
                                            }
                                        }
                                    },
                                    {
                                        n = G.UIT.R,
                                        config = { align = "cm", padding = 0.1 },
                                        nodes = {btn1, btn2}
                                    },
                                    {
                                        n = G.UIT.R,
                                        config = { align = "cm", padding = 0.1 },
                                        nodes = {
                                            {
                                                n = G.UIT.T,
                                                config = {
                                                    text = "(This can be changed in mod config)",
                                                    scale = 0.5,
                                                    colour = G.C.UI.TEXT_LIGHT,
                                                    shadow = true,
                                                }
                                            }
                                        }
                                    },
                                }
                            }
                        }
                    })
                })
                return true
            end
        }))
    end,
    calculate = function(self, card, context)
        if context.ante_change and context.ante_end then
            if SMODS.pseudorandom_probability(card, "king_joker", 1, 2, "king_joker", true) then
                local pool = {}
                for _, v in ipairs(G.jokers.cards) do
                    if not v.edition and card ~= v then
                        pool[#pool+1] = v
                    end
                end
                if #pool == 0 then return end
                for i, v in ipairs(pool) do
                    if type(v) ~= "table" then
                        table.remove(pool, i)
                    end
                end
                local chosen = pseudorandom_element(pool, pseudoseed("king_joker_choose"))
                local edition = SMODS.poll_edition{
                    key = "king_joker_edition",
                    guaranteed = true,
                    no_negative = false
                }
                G.E_MANAGER:add_event(Event({
                    func = function()
                        SMODS.calculate_effect({
                            message = "Modded!",
                            colour = G.C.FILTER,
                            juice_card = card,
                            func = function()
                                chosen:set_edition(edition, false)
                            end,
                        }, chosen)
                        return true
                    end
                }))
            end
        end
        if context.before then
            for _, chosen in ipairs(context.scoring_hand) do
                local available = {}
                if not next(SMODS.get_enhancements(chosen)) then
                    available[#available + 1] = "enhancement"
                end
                if not chosen.seal then
                    available[#available + 1] = "seal"
                end
                if not chosen.edition then
                    available[#available + 1] = "edition"
                end
                if #available > 0 and SMODS.pseudorandom_probability(card, "king_playing", 1, 10, "king_playing", true) then
                    local choice = pseudorandom_element(available, pseudoseed("king_playing_type"))
                    if choice == "enhancement" then
                        local enhancement = SMODS.poll_enhancement{
                            key = "king_playing_enhancement",
                            guaranteed = true,
                        }
                        local tries = 0
                        while enhancement == 'm_stone' and tries < 20 do
                            enhancement = SMODS.poll_enhancement{
                                key = "king_playing_enhancement",
                                guaranteed = true,
                            }
                            tries = Krp.local_add(tries, 1, "+")
                        end
                        ---@diagnostic disable-next-line: need-check-nil
                        chosen:set_ability(enhancement, nil, false)
                    elseif choice == "seal" then
                        local seal = SMODS.poll_seal{
                            key = "king_playing_seal",
                            guaranteed = true,
                        }
                        chosen:set_seal(seal)
                    else
                        local edition = SMODS.poll_edition{
                            key = "king_playing_edition",
                            guaranteed = true,
                        }
                        chosen:set_edition(edition, false)
                    end
                    SMODS.calculate_effect({
                        message = "Modded!",
                        colour = G.C.FILTER,
                        juice_card = card
                    }, chosen)
                end
            end
        end
    end,
}