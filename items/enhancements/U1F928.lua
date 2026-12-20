SMODS.Enhancement{
    key = "suspicious",
    atlas = "krp_enhancements",
    pos = { x = 0, y = 0 },
    config = {
        bonus = 50,
        extra = false
    },
    loc_txt = {
        name = "Suspicious",
        text = {
            "{C:chips}+#1#{} chips",
            "This card is feeling",
            "rather {C:attention}suspicious{}",
        }
    },
    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                card.ability.bonus
            }
        }
    end,
    update = function(self, card, dt)
        if card.area == G.play and card.facing == "back" then
            card:flip()
        end
        if card.area == G.hand and not card.ability.extra and G.STAGE == G.STAGES.RUN then
            card.Krp_sus_timer = (card.Krp_sus_timer or 0) + dt
            if card.Krp_sus_timer >= 1 then -- every second peak
                card.Krp_sus_timer = 0
                if pseudorandom(self.key, 1, 20) == 1 then
                    card.ability.extra = true
                    G.E_MANAGER:add_event(Event({
                        trigger = "immediate",
                        blockable = false,
                        blocking = false,
                        func = function()
                            card:flip()
                            return true
                        end
                    }))
                    G.E_MANAGER:add_event(Event({
                        blocking = false,
                        blockable = false,
                        trigger = "after",
                        delay = 0.6,
                        timer = "REAL",
                        func = function()
                            card:flip()
                            card.ability.extra = false
                            return true
                        end
                    }))
                end
            end
        end
    end,
}