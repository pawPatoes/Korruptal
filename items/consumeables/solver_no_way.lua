G.FUNCS.krp_solver_correct = function(e) -- EEEEEEEEEEEEE
    G.FUNCS.exit_overlay_menu()
    G.E_MANAGER:add_event(Event({
        func = function()
            play_sound("krp_congrogatulations")
            if Krp.check_room("joker") then
                local has_all_rares = true
                for _, v in ipairs(G.P_JOKER_RARITY_POOLS[3]) do
                    if v.unlocked and (not next(SMODS.find_card(v.key, true)) or SMODS.showman(v.key)) then
                        has_all_rares = false
                        break
                    end
                end
                if has_all_rares == false then
                    attention_text({
                        scale = 1.2,
                        text = "CORRECT!!11!!",
                        hold = 1.5,
                        align = "cm",
                        offset = { x = 0.5, y = -2.5 },
                        major = G.ROOM_ATTACH,
                        colour = G.C.GREEN,
                    })
                    SMODS.add_card({ set = "Joker", rarity = "Rare" })
                else
                    SMODS.add_card({
                        set = "Spectral",
                        key = "c_krp_solver"
                    })
                    attention_text({
                        scale = 1.2,
                        text = "Already have all rares!",
                        hold = 3.5 * G.SETTINGS.GAMESPEED,
                        align = "cm",
                        offset = { x = 0.5, y = -2.5 },
                        major = G.ROOM_ATTACH,
                        colour = G.C.RED,
                    })
                end
            else
                sendErrorMessage("Bro HOW did u use this consumeable without having joker slots")
            end
            G.SETTINGS.SOUND.music_volume = G.GAME.Krp.old_volume
            G:save_settings()
            return true
        end
    }))
end
G.FUNCS.krp_solver_wrong = function(e) -- EEEEEEEEEEEEE
    G.FUNCS.exit_overlay_menu()
    G.E_MANAGER:add_event(Event({
        func = function()
            play_sound("krp_jump")
            attention_text({
                scale = 1.2,
                text = "STUPID!!11!!",
                hold = 1.5,
                align = "cm",
                offset = { x = 0.5, y = -2.5 },
                major = G.ROOM_ATTACH,
                colour = G.C.RED,
            })
            G.SETTINGS.SOUND.music_volume = G.GAME.Krp.old_volume
            G:save_settings()
            return true
        end
    }))
end
SMODS.Consumable{
    set = "Spectral",
    key = "solver",
    atlas = "krp_consumeables",
    pos = {x=2,y=0},
    soul_pos = {x=3,y=0},
    cost = 4,
    config = {},
    unlocked = true,
    discovered = false,
    loc_txt = {
        name = "\"Absolute\" Solver",
        text = {
        {
            "Solve an {C:attention}Absolute Value Equation{}", -- how tf did i do this
            "Solving correctly will grant a {C:red}Rare {C:attention}Joker{}",
            "{C:inactive}(Must have room)"
        },
        {
            "{C:inactive}(Math is so fun! - Mathisfun_ probably)"
        },
    },
    },
    can_use = function(self, card)
        if Krp.check_room("joker") then
            return true
        else
            return false -- ooo very scary
        end
    end,
    use = function(self, card, area, copier)
        local override = false
        local question, answer, answers
        if SMODS.pseudorandom_probability(card, "solver_secret", 1, pseudorandom("solver_secrect_denum", 25, 100), "solver_secret", true) then
            override = true
            question = "|x| = -1"
            answer = "∅"
            answers = {
                "0",
                "∅",
                "NULL (ts lua tho)"
            }
            pseudoshuffle(answers, pseudoseed("solver_shuffle"))
            play_sound("krp_laugh")
        else
            local x, y = pseudorandom("solver", -25, 25), pseudorandom("solver", -25, 25)
            local op = pseudorandom_element({"+", "-"}, pseudoseed("solver"))
            question = "|" .. x .. " " .. op .. " " .. y .. "| = ?"
            answer = op == "+" and math.abs(x + y) or math.abs(x - y)
            answers = {tostring(answer)}
            local seen = { [answer] = true }
            while #answers < 4 do
                local canidate = answer + pseudorandom("solver_shuffle", -5, 5)
                if canidate >= 0 and not seen[canidate] then
                    seen[canidate] = true
                    answers[#answers + 1] = tostring(canidate)
                end
            end
            pseudoshuffle(answers, pseudoseed("solver_shuffle"))
        end
        local buttons = {}
        for _, v in ipairs(answers) do
            local btn = UIBox_button({
                col = true,
                minw = override and 2.6 or 1.4,
                label = { tostring(v) },
                button = (v == tostring(answer)) and "krp_solver_correct" or "krp_solver_wrong",
            })
            if v == "∅" then
                btn.nodes[1].nodes[1].nodes[1].config.font = SMODS.Fonts.krp_math
                -- i love manual override frfr
            end
            buttons[#buttons + 1] = btn
        end
        play_sound("krp_pop1", 1, 5)
        play_sound("krp_pop2", 1, 5)
        G.GAME.Krp.old_volume = G.SETTINGS.SOUND.music_volume
        G.SETTINGS.SOUND.music_volume = 0
        G.FUNCS.overlay_menu({
            definition = create_UIBox_generic_options({ -- eaiser than I thought
                no_back = true,
                contents = {
                    {
                        n = G.UIT.C, -- alternative definiton: n = dumbass
                        config = { align = "cm", padding = 0.15 },
                        nodes = {
                            {
                                n = G.UIT.R,
                                config = { align = "cm", padding = 0.1 },
                                nodes = {
                                    {
                                        n = G.UIT.T,
                                        config = {
                                            text = question,
                                            scale = 0.7,
                                            colour = override and G.C.RED or G.C.UI.TEXT_LIGHT,
                                            shadow = true,
                                        }
                                    }
                                }
                            },
                            {
                                n = G.UIT.R,
                                config = { align = "cm", padding = 0.1 },
                                nodes = buttons
                            },
                        }
                    }
                }
            })
        })
    end,
}