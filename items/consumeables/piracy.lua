SMODS.Consumable{
    set = "Tarot",
    key = "piracy",
    atlas = "krp_consumeables",
    pos = { x = 4, y = 0 },
    cost = 3,
    unlocked = true,
    discovered = false,
    config = {
        extra = {}
    },
    hidden = true,
    soul_set = "Spectral",
    soul_rate = 0.05,
    loc_txt = {
        name = "Piracy",
        text = {
            {
                "Create a {C:attention}PIrated{}",
                "{C:legendary}Legendary{C:attention} Joker{}"
            },
            {
                "{C:inactive}#1# would be proud!{}"
            },
        },
    },
    loc_vars = function(self, info_queue, card)
        local prob = pseudorandom("luffy", 1, 3)
        local luffy = (prob == 1 and "luffy") or (prob == 2 and "luufy") or "loofy"
        info_queue[#info_queue + 1] = {
            key = "krp_pirated",
            set = "Other",
            vars = {
                SMODS.Stickers.krp_pirated.config.extra.triggers,
                "s"
            }
        }
        return {
            vars = {
                luffy
            },
        }
    end,
    can_use = function(self, card)
        return select(1, Krp.check_room("joker"))
    end,
    use = function(self, card, area, copier)
        local used_tarot = copier or card
        G.E_MANAGER:add_event(Event({
            trigger = 'after',
            delay = 0.4,
            func = function()
                play_sound('timpani')
                SMODS.add_card{
                    set = "Joker",
                    rarity = 4,
                    legendary = true,
                    area = G.jokers,
                    stickers = {"krp_pirated"},
                    force_stickers = true
                }
                used_tarot:juice_up(0.3, 0.5)
                return true
            end
        }))
        delay(0.6)
    end,
}
SMODS.Sticker{
    key = "pirated",
    atlas = "krp_stickers",
    pos = { x = 0, y = 0 },
    badge_colour = HEX("b28428"),
    should_apply = function(self, card, center, area, bypass_roll)
        return false
    end,
    config = {
        extra = {
            triggers = 10
        },
    },
    apply = function(self, card, val)
        card.ability[self.key] = val and { triggers = self.config.extra.triggers } or nil
    end,
    loc_vars = function(self, info_queue, card)
        local t = card.ability[self.key]
        local triggers = (type(t) == "table" and t.triggers) or self.config.extra.triggers
        return {
            vars = {
                triggers,
                triggers ~= 1 and "s" or ""
            }
        }
    end,
    loc_txt = {
        name = "PIrated",
        label = "PIrated",
        text = {
            "After {C:attention}#1#{} trigger#2#,",
            "{C:attention}DMCA{} this {C:attention}Joker{}",
            "{C:inactive,s:0.8}(Triggers go down by {C:attention,s:0.8}1{C:inactive,s:0.8} every round)"
        }
    },
    calculate = function(self, card, context)
        local st = card.ability[self.key]
        if type(st) == "table" and not st.dmca then
            if (context.post_trigger and context.other_card == card) or (context.end_of_round and context.main_eval) then
                Krp.add(st, "triggers", -1, "+")
                if st.triggers <= 0 then
                    st.dmca = true
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            SMODS.debuff_card(card, true, "krp_pirated")
                            SMODS.calculate_effect({
                                message = "DMCA!",
                                colour = G.C.RED,
                                sound = "krp_explode",
                                message_card = card,
                                juice_card = card,
                            }, card)
                            card:juice_up(2.5, 2.5)
                            return true
                        end
                    }))
                end
                return {
                    message_card = card,
                    juice_card = card,
                    message = "-1 Trigger!",
                    colour = G.C.RED
                }
            end
        end
    end,
}