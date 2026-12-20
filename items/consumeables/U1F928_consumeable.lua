SMODS.Consumable{
    set = "Tarot",
    key = "U1F928",
    atlas = "krp_rock",
    pos = { x = 0, y = 0 },
    cost = 3,
    unlocked = true,
    discovered = false,
    config = {
        max_highlighted = 2,
        mod_conv = "m_krp_suspicious" -- would auto happen but i need the sound
    },
    loc_txt = {
        name = "Dwayne \"The Rock\" Johnson",
        text = {
            {
            "Enhances {C:attention}#1#{}",
            "selected cards to",
            "be {C:attention}#2#",
            },
            {
                "Very Suspicious"
            },
        },
    },
    set_ability = function(self, card, initial, delay_sprites)
        if initial and card.children and card.children.center and self.discovered then
            local rng = (pseudorandom("freddy_sus", 50, 70) == 67)
            card.ability.is_freddy = rng
            local key = rng and "krp_rock_rare" or "krp_rock"
            local atlas = G.ANIMATION_ATLAS["krp_" .. key] or G.ANIMATION_ATLAS[key]
            if atlas then
                card.children.center = AnimatedSprite(card.T.x, card.T.y, card.T.w, card.T.h, atlas, self.pos)
                card.children.center:set_role({ major = card, role_type = "Glued", draw_major = card })
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        local mod_conv = card.ability.mod_conv or self.config.mod_conv
        info_queue[#info_queue + 1] = G.P_CENTERS[mod_conv]
        return {
            key = card.ability.is_freddy and (self.key .. "_alt") or self.key,
            vars = {
                card.ability.max_highlighted or self.config.max_highlighted,
                localize{ type = "name_text", set = "Enhanced", key = mod_conv },
            }
        }
    end,
    use = function(self, card, area, copier) -- sadly, have to manually copy the code cuz of the sound i want
        G.E_MANAGER:add_event(Event({
            trigger = "after",
            delay = 0.4,
            func = function()
                play_sound("tarot1")
                card:juice_up(0.3, 0.5)
                return true
            end
        }))
        for i = 1, #G.hand.highlighted do
            local percent = 1.15 - (i - 0.999) / (#G.hand.highlighted - 0.998) * 0.3
            G.E_MANAGER:add_event(Event({
                trigger = "after",
                delay = 0.15,
                func = function()
                    G.hand.highlighted[i]:flip()
                    play_sound("card1", percent)
                    G.hand.highlighted[i]:juice_up(0.3, 0.3)
                    return true
                end
            }))
        end
        delay(0.2)
        for i = 1, #G.hand.highlighted do
            G.E_MANAGER:add_event(Event({
                trigger = "after",
                delay = 0.1,
                func = function()
                    G.hand.highlighted[i]:set_ability(card.ability.mod_conv)
                    return true
                end
            }))
        end
        for i = 1, #G.hand.highlighted do
            local percent = 0.85 + (i - 0.999) / (#G.hand.highlighted - 0.998) * 0.3
            G.E_MANAGER:add_event(Event({
                trigger = "after",
                delay = 0.15,
                func = function()
                    G.hand.highlighted[i]:flip()
                    play_sound("tarot2", percent, 0.6)
                    G.hand.highlighted[i]:juice_up(0.3, 0.3); play_sound("krp_vine_boom.mp3") -- ~demi~semicolon just in case
                    return true
                end
            }))
        end
        G.E_MANAGER:add_event(Event({
            trigger = "after",
            delay = 0.2,
            func = function()
                G.hand:unhighlight_all()
                return true
            end
        }))
        delay(0.5)
    end,
}