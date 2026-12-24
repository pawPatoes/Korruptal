G.FUNCS.krp_solver_correct = function(e) -- EEEEEEEEEEEEE
    G.FUNCS.exit_overlay_menu()
    G.E_MANAGER:add_event(Event({
        func = function()
            play_sound("krp_congrat.mp3")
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
                sendErrorMessage("[Korruptal]: Bro HOW did u use this consumeable without having joker slots")
            end
            G.E_MANAGER:add_event(Event({
                trigger = "after",
                timer = "REAL",
                delay = 2.97, -- is that a tv reference
                blocking = false,
                blockable = false,
                func = function()
                    G.SETTINGS.SOUND.music_volume = G.GAME.Krp.old_volume
                    G:save_settings()
                    return true
                end
            }))
            return true
        end
    }))
end
G.FUNCS.krp_solver_wrong = function(e) -- EEEEEEEEEEEEE
    G.FUNCS.exit_overlay_menu()
    G.E_MANAGER:add_event(Event({
        func = function()
            play_sound("krp_jump.ogg")
            attention_text({
                scale = 1.2,
                text = "STUPID!!11!!",
                hold = 1.5,
                align = "cm",
                offset = { x = 0.5, y = -2.5 },
                major = G.ROOM_ATTACH,
                colour = G.C.RED,
            })
            G.E_MANAGER:add_event(Event({
                trigger = "after",
                timer = "REAL",
                delay = 1,
                blocking = false,
                blockable = false,
                func = function()
                    G.SETTINGS.SOUND.music_volume = G.GAME.Krp.old_volume
                    G:save_settings()
                    return true
                end
            }))
            return true
        end
    }))
end
SMODS.Consumable{
    set = "Spectral",
    key = "solver",
    atlas = "krp_consumeables",
    pos = {x=2,y=0},
    soul_pos = {x=3,y=0,
    draw = function(card, scale_mod, rotate_mod)
        local t = G.TIMERS.REAL -- goofy ahh draw function
        local jx = (math.random() - 0.5) * 0.04
        local jy = (math.random() - 0.5) * 0.04
        scale_mod = 0.05 + 0.08 * math.sin(t * 31) * math.cos(t * 17)
        rotate_mod = 0.15 * math.sin(t * 23) * math.sin(t * 13)
        if math.random() < 0.08 then
            jx = jx * 4
            scale_mod = scale_mod + 0.15
        end
        card.children.floating_sprite:draw_shader('dissolve', 0, nil, nil, card.children.center, scale_mod, rotate_mod, jx, 0.1 + jy, nil, 0.6)
        card.children.floating_sprite:draw_shader('dissolve', nil, nil, nil, card.children.center, scale_mod, rotate_mod, jx, jy)
    end,
    },
    cost = 4,
    config = {},
    unlocked = true,
    discovered = false,
    soul_set = "Tarot",
    hidden = true,
    soul_rate = 0.05,
    loc_txt = {
        name = "\"Absolute\" Solver",
        text = {
        {
            "Solve an {C:attention}Absolute Value Equation{};", -- how tf did i do this
            "solving correctly will grant a {C:red}Rare {C:attention}Joker{}",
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
        check_for_unlock{
            type = "solver_reference"
        }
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
            play_sound("krp_laugh.wav")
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
        play_sound("krp_popup.ogg", 1, 5)
        play_sound("krp_popup2.wav", 1, 5)
        G.GAME.Krp.old_volume = G.SETTINGS.SOUND.music_volume
        G.SETTINGS.SOUND.music_volume = 0
        G.FUNCS.overlay_menu({
            config = { no_esc = true },
            definition = create_UIBox_generic_options({  -- eaiser than I thought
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