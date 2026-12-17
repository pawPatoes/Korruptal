local function krp_format_this_please(n)
    return (string.format("%.7f", tonumber(tostring(n)) or 0):gsub("0+$", ""):gsub("%.$", ""))
end
SMODS.Joker{
    key = "la_peace",
    atlas = "krp_jokers2",
    pos = { x = 3, y = 0 },
    rarity = 2,
    cost = 7,
    unlocked = true,
    discovered = false,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    config = {
        immutable = {
            emult = 1
        },
        extra = {
            gain = to_number(1e-7) -- screw you code dweller
        }
    },
    loc_txt = {
        name = "Thats {C:blue}La Peace{} bro",
        text = {
            {
            "Joker gains {X:emult,C:white}^#1#{} Mult",
            "when an {C:attention}If-Else{} statement",
            "hits an {C:attention}Else{}",
            "{C:inactive}(Currently {X:emult,C:white}^#2#{C:inactive} Mult)"
            },
            {
                "{C:inactive}(No scaling messages for ur sanity)"
            },
        },
    },
    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                krp_format_this_please(card.ability.extra.gain),
                krp_format_this_please(card.ability.immutable.emult)
            }
        }
    end,
    add_to_deck = function(self, card, from_debuff)
        Krp._else_active = true
    end,
    remove_from_deck = function(self, card, from_debuff)
        if #SMODS.find_card(self.key, true) <= 1 then
            Krp._else_active = nil
            Krp._else_hits = 0
        end
    end,
    update = function(self, card, dt)
        if card.area == G.jokers and G.STAGE == G.STAGES.RUN then
            Krp._else_active = true
            local hits = Krp._else_hits or 0
            if hits > 0 then
                Krp._else_hits = 0
                Krp._else_active = nil
                SMODS.scale_card(card, {
                    ref_table = card.ability.immutable,
                    ref_value = "emult",
                    scalar_table = card.ability.extra,
                    scalar_value = "gain",
                    scalar_factor = hits,
                    no_message = true,
                })
                Krp.round(card.ability.immutable, "emult", 7)
                Krp._else_active = true
            end
        end
    end,
    calculate = function(self, card, context)
        if context.joker_main then
            if card.ability.immutable.emult ~= 1 then
                return {
                    emult = card.ability.immutable.emult,
                    remove_default_message = true,
                    message = "^" .. krp_format_this_please(card.ability.immutable.emult) .. " Mult",
                    colour = G.C.emult,
                    sound = "talisman_emult",
                    function ()
                        play_sound("krp_la peace.mp3")
                    end
                }
            end
        end
    end,
}