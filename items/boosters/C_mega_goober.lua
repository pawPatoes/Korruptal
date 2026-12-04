SMODS.Booster{
    key = "mega_goober",
    atlas = "krp_boosters",
    pos = { x = 2, y = 0 },
    kind = "Joker",
    cost = 8,
    weight = 0.15,
    discovered = false,
    unlocked = true,
    draw_hand = false,
    select_card = "jokers",
    group_key = "k_booster_group_goober",
    config = { extra = 4, choose = 2 },
    loc_txt = {
        name = "Goober Pack",
        text = {
            "Choose {C:attention}#1#{} of up to",
            "{C:attention}#2#{} {C:krp_purple}Goobers{}."
        },
    },
    loc_vars = function(self, info_queue, card)
        local cfg = (card and card.ability) or self.config
        local mod = G.GAME and G.GAME.modifiers or {}
        ---@diagnostic disable: need-check-nil
        local size = math.max(1, cfg.extra + (mod.booster_size_mod or 0))
        local choose = math.min(cfg.choose + (mod.booster_choice_mod or 0), size)
        ---@diagnostic enable
        return { vars = { choose, size } }
    end,
    ease_background_colour = function(self)
        ease_background_colour{ new_colour = G.C.krp_purple, special_colour = G.C.krp_alt_purple, contrast = 2 }
    end,
    create_card = function(self, card, i)
        return { set = "Joker", rarity = "krp_goober",area = G.pack_cards, skip_materialize = true }
    end,
}