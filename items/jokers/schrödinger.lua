---@param card table
---@param allow_both boolean
---@return nil
local Krp_reload = function(card, allow_both)
    if not Krp.recursive(card, "ability", "extra") then return sendErrorMessage("[Korruptal]: HOW did u call this without a card??") end
    if allow_both and SMODS.pseudorandom_probability(card, "schrodinger_both", 1, 10, "schrodinger_both", true) then
        card.ability.extra.chosen = "both"
    else
        card.ability.extra.chosen = pseudorandom_element({ "mult", "chips" }, pseudoseed("schrodinger"))
    end
end
SMODS.Joker{
    key = "schrodinger",
    atlas = "krp_jokers2",
    pos = { x = 4, y = 0 },
    rarity = 2,
    cost = 6,
    unlocked = true,
    discovered = false,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    config = {
        extra = {
            mult = 100/7.5,
            chips = 100,
            chosen = "mult",
            checked_this_round = false,
        },
        check = {
            max = 45,
            cur = 0,
        }
    },
    loc_txt = {
        name = "Schrödinger's Joker",
        text = {
            {
                "This {C:attention}Joker{} can either give:",
                "{C:chips}+#2#{} Chips, {C:mult}+#1#{} Mult",
                "or {C:attention}both{}, until somebody checks"
            },
            {
                "{C:red}Self Destructs{} if {C:attention}checked{} too many times"
            },
            {
                "{C:inactive}(Currently giving +#3#)"
            },
        },
    },
    update = function(self, card, dt)
        if card.area == G.jokers and G.STAGE == G.STAGES.RUN then
            local hovering = Krp.recursive(card, "states", "hover", "is")
            if hovering and not card.ability.extra.was_hovering then
                if card.ability.extra.chosen == "both" then
                    check_for_unlock{
                        type = "schrodinger"
                    }
                end
                Krp.add(card.ability.check, "cur", 1, "+")
                if card.ability.check.cur >= card.ability.check.max and not card.ability.check.dead then
                    card.ability.check.dead = true
                    SMODS.calculate_effect({
                        message = "Too many checks!",
                        colour = G.C.RED,
                        func = function()
                            SMODS.destroy_cards(card, {bypass_eternal = true})
                        end
                    }, card)
                end
                card.ability.extra.checked_this_round = true
                Krp_reload(card, false)
            end
            card.ability.extra.was_hovering = hovering
        end
    end,
    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                string.format("%.2f", card.ability.extra.mult),
                card.ability.extra.chips,
                card.ability.extra.chosen == "mult" and string.format("%.2f", 100/7.5) .. " Mult" or 100 .. " Chips",
            }
        }
    end,
    score = function(self, card, context)
        local im_delusional_in_this_office = card.ability.extra
        local chosen = im_delusional_in_this_office.chosen
        if not context.blueprint then
            Krp_reload(card, not im_delusional_in_this_office.checked_this_round)
        end
        if chosen == "mult" then
            return { mult = im_delusional_in_this_office.mult }
        elseif chosen == "chips" then
            return { chips = im_delusional_in_this_office.chips }
        elseif chosen == "both" then
            return { mult = im_delusional_in_this_office.mult, chips = im_delusional_in_this_office.chips }
        end
    end,
    calculate = function(self, card, context)
        if context.end_of_round and context.main_eval and not context.blueprint then
            card.ability.extra.checked_this_round = false
        end
    end,
}