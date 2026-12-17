SMODS.Back{
    key = "non_newton",
    atlas = "krp_backs",
    pos = {x=1,y=0},
    unlocked = false,
    config = {
        ante_scaling = 0.5
    },
    loc_txt = {
        name = "Non-Newtonian Deck",
        text = {
            "Score operator is locked to {C:attention}+{},",
            "All {C:chips}Chips{} and {C:mult}Mult{} effects",
            "apply {C:attention}Directly{} to {C:attention}Score{}",
            "and are {C:attention}Tripled.",
            "{C:attention}Blind size starts at half but scales every ante", 
            "{C:attention,s:0.8}Multiplicative{s:0.8,C:inactive} and {C:emult,s:0.8}Exponential{s:0.8,C:inactive} effects are not tripled."
        },
        unlock = {
            "Find {C:attention}Distraught {C:krp_purple}Goober"
        },
    },
    check_for_unlock = function (self, args)
        if args.type == "modify_jokers" then
            local return_ = false
            pcall(function()
                if next(SMODS.find_card("j_krp_gbr_distraught", true)) then
                    return_ = true
                end
            end)
            return return_ or false
        end
    end,
    apply = function (self, back)
        G.E_MANAGER:add_event(Event({
            func = function()
                if G.HUD then
                    SMODS.set_scoring_calculation("add")
                    return true
                else
                    return false
                end
            end
        }))
    end,
    calculate = function(self, card, context)
        if context.ante_change and context.ante_end then
            local mult = 1
            if CardSleeves and G.GAME.selected_sleeve == "sleeve_krp_nonnewton_sleeve" then
                local sleeve = CardSleeves.Sleeve:get_obj(G.GAME.selected_sleeve)
                mult = (sleeve and sleeve.config and sleeve.config.ante_scaling or self.config.ante_scaling) / self.config.ante_scaling
            end
            G.GAME.starting_params.ante_scaling = (G.GAME.round_resets.ante) * 1.2 * mult
            G.E_MANAGER:add_event(Event({
                func = function()
                play_sound("gong", 1/((G.GAME.round_resets.ante / 8)), 1.0)
                play_sound("tarot1", 1.5)
                attention_text({
                    scale = 1.4,
                    text = "Blind score increase",
                    hold = 4 / G.GAME.round_resets.ante,
                    align = "cm",
                    offset = { x = 0, y = -2.7 },
                    major = G.play,
                })
                return true
                end
            }))
        end
        if G.HUD and G.GAME.current_scoring_calculation and G.GAME.current_scoring_calculation.key ~= "add" then
            SMODS.set_scoring_calculation("add")
            G.E_MANAGER:add_event(Event({
                func = function()
                    play_sound("gong", 0.94, 1.0)
                    play_sound("gong", 0.94*1.5, 0.2)
                    play_sound("tarot1", 1.5)
                    attention_text({
                        scale = 1.4,
                        text = "Score operator to Addition",
                        hold = 2,
                        align = "cm",
                        offset = { x = 0, y = -2.7 },
                        major = G.play,
                    })
                return true
                end
            }))
        end
        if context.after and G.GAME.krp_score_queue then
            G.GAME.krp_score_busy = true
            local queue = G.GAME.krp_score_queue
            G.GAME.krp_score_queue = nil
            local op_order = { score = 1, xscore = 2, escore = 3, eescore = 4, eeescore = 5 }
            table.sort(queue, function(a, b)
                local oa, ob = op_order[a.key] or 99, op_order[b.key] or 99
                if oa ~= ob then return oa < ob end
                return a.idx < b.idx
            end)
            local is_alt_sleeve = CardSleeves
                and Krp.recursive(G, "GAME", "selected_back", "effect", "center", "key") == "b_krp_non_newton"
                and G.GAME.selected_sleeve == "sleeve_krp_nonnewton_sleeve"
            if is_alt_sleeve and #queue > 0 then
                local sums, counts = {}, {}
                for _, v in ipairs(queue) do
                    if sums[v.key] == nil then
                        sums[v.key] = v.amount
                        counts[v.key] = 1
                    else
                        sums[v.key] = Krp.local_add(sums[v.key], v.amount, "+")
                        counts[v.key] = Krp.local_add(counts[v.key], 1, "+")
                    end
                end
                for _, v in ipairs(queue) do
                    v.amount = sums[v.key] / counts[v.key]
                end
                local score_ui = G.HUD and G.HUD:get_UIE_by_ID("chip_UI_count")
                G.E_MANAGER:add_event(Event({
                    func = function()
                        play_sound("gong", 0.94, 0.3)
                        play_sound("gong", 0.94 * 1.5, 0.2)
                        play_sound("tarot1", 1.5)
                        attention_text({
                            scale = 1.4,
                            text = localize("k_balanced"),
                            hold = 2,
                            align = "cm",
                            offset = { x = 0, y = -2.7 },
                            major = G.play,
                        })
                        if score_ui then
                            if score_ui.config.colour == G.C.WHITE then
                                score_ui.config.colour = copy_table(G.C.WHITE)
                            end
                            local colour = score_ui.config.colour
                            ease_colour(colour, { 0.64, 0.82, 0.72, 1 })
                            G.E_MANAGER:add_event(Event({
                                trigger = "after",
                                blockable = false,
                                blocking = false,
                                delay = 4.3,
                                func = function()
                                    ease_colour(colour, G.C.WHITE, 2)
                                    return true
                                end
                            }))
                        end
                        return true
                    end
                }))
            end
            if not Krp.config.non_newtonian_queue_messages then
                G.E_MANAGER:add_event(Event({
                    trigger = "immediate",
                    func = function()
                        G.GAME.krp_running_queue = true
                        for _, v in ipairs(queue) do
                            local fx = Krp.recursive(Talisman, "effects", "list", v.key)
                            SMODS.calculate_effect({
                                [(fx and fx.modKey) or v.key] = v.amount,
                                remove_default_message = true,
                            }, v.card)
                        end
                        G.GAME.krp_running_queue = nil
                        G.SCORE_DISPLAY_QUEUE = nil
                        G.GAME.chips_text = number_format(G.GAME.chips)
                        G.GAME.krp_score_busy = nil
                        SMODS.calculate_context({ non_newton = true })
                        G.FUNCS.draw_from_play_to_discard()
                        return true
                    end
                }))
            else
                local function run_next(i)
                    if i > #queue then
                        G.E_MANAGER:add_event(Event({
                            func = function()
                                G.GAME.krp_score_busy = nil
                                SMODS.calculate_context({ non_newton = true })
                                G.FUNCS.draw_from_play_to_discard()
                                return true
                            end
                        }))
                        return
                    end
                    local v = queue[i]
                    G.E_MANAGER:add_event(Event({
                        trigger = "after",
                        delay = 0.1,
                        func = function()
                            G.GAME.krp_running_queue = true
                            SMODS.calculate_effect({
                                [v.key] = v.amount,
                            }, v.card)
                            G.GAME.krp_running_queue = nil
                            run_next(i + 1)
                            return true
                        end
                    }))
                end
                run_next(1)
            end
        end
    end,
}
local additive = {}
for _, base in ipairs({"chip", "mult"}) do
    local plural = base == "chip" and "chips" or "mult"
    for _, v in ipairs({plural, "h_" .. plural, base .. "_mod"}) do
        additive[v] = true
    end
end
local multiplicative = { Xmult = true, x_mult_mod = true, Xmult_mod = true }
for _, base in ipairs({"chip", "mult"}) do
    local plural = base == "chip" and "chips" or "mult"
    for _, v in ipairs({"x_" .. plural, "x" .. plural, "X" .. base .. "_mod"}) do
        multiplicative[v] = true
    end
end
local exponential = {}
for i = 1, 3 do
    local e, E = string.rep("e", i), string.rep("E", i)
    for _, base in ipairs({"chip", "mult"}) do
        local plural = base == "chip" and "chips" or "mult"
        for _, v in ipairs({e .. "_" .. plural, e .. plural, E .. base .. "_mod"}) do
            exponential[v] = true
        end
    end
end
local native_score = {
    score = "score", h_score = "score",
    xscore = "xscore", h_xscore = "xscore", x_score = "xscore", h_x_score = "xscore",
    escore = "escore", e_score = "escore",
    eescore = "eescore", ee_score = "eescore",
    eeescore = "eeescore", eee_score = "eeescore",
}
local old_calculate = SMODS.calculate_individual_effect
SMODS.calculate_individual_effect = function(effect, scored_card, key, amount, from_edition)
    if (G.GAME.selected_back.effect.center.key == "b_krp_non_newton" or G.GAME.selected_sleeve == "sleeve_krp_nonnewton_sleeve") and not G.GAME.krp_running_queue and not G.GAME.krp_score_busy then
        local new_key, new_amount
        if additive[key] and amount ~= 0 then
            new_key, new_amount = "score", amount * 3
        elseif multiplicative[key] and amount ~= 1 then
            new_key, new_amount = "xscore", amount
        elseif exponential[key] and amount ~= 1 then
            local es = key:match("^[eE]+")
            new_key, new_amount = es:lower() .. "score", amount
        elseif native_score[key] and amount ~= (native_score[key] == "score" and 0 or 1) then
            new_key, new_amount = native_score[key], amount
        end
        if new_key then
            ---@cast new_amount number
            -- I cast, NEW AMOUNT NUMBER!
            local target_card = effect.message_card or effect.juice_card or scored_card or effect.card or G.deck.cards[1]
            if not Krp.config.non_newtonian_queue_messages and target_card then
                local fx = Krp.recursive(Talisman, "effects", "list", new_key)
                local msg
                if new_key == "score" then
                    msg = { message = localize{ type = "variable", key = "a_score", vars = { SMODS.signed(new_amount) } }, colour = G.C.PURPLE, sound_override = "gong", volume = 0.5 }
                elseif new_key == "xscore" then
                    msg = { message = localize{ type = "variable", key = new_amount < 0 and "a_xscore_minus" or "a_xscore", vars = { math.abs(new_amount) } }, colour = G.C.PURPLE, sound_override = "xscore", volume = 0.5 }
                elseif fx then
                    card_eval_status_text(target_card, new_key, new_amount, nil)
                end
                if msg then
                    card_eval_status_text(target_card, "jokers", nil, nil, nil, msg)
                end
            end
            G.GAME.krp_score_queue = G.GAME.krp_score_queue or {}
            table.insert(G.GAME.krp_score_queue, {
                key = new_key,
                amount = new_amount,
                idx = #G.GAME.krp_score_queue + 1,
                card = target_card
            })
            effect.message = nil
            effect.chip_message = nil
            effect.mult_message = nil
            effect.xmult_message = nil
            effect.x_mult_message = nil
            effect.echip_message = nil
            effect.emult_message = nil
            return true
        end
    end
    return old_calculate(effect, scored_card, key, amount, from_edition)
end

local old_draw_discard = G.FUNCS.draw_from_play_to_discard
G.FUNCS.draw_from_play_to_discard = function(e)
    if G.GAME.krp_score_busy then return end
    return old_draw_discard(e)
end

local old_update_hand_played = Game.update_hand_played
function Game:update_hand_played(dt)
    if G.GAME.krp_score_busy then return end
    return old_update_hand_played(self, dt)
end