SMODS.Voucher{
    key = "goober_business",
    atlas = "krp_vouchers",
    pos = { x = 1, y = 0 },
    cost = 10,
    unlocked = false,
    discovered = false,
    requires = { "v_krp_goober_sup" },
    config = {
        extra = 1
    },
    loc_txt = {
        name = "Goober Business",
        text = {
            "{C:krp_purple}Goobers{} give {C:money}$#1#{} when triggered"
        },
        unlock = {
            "With {C:krp_purple}Rich Goober{},",
            "reach the interest cap"
        },
    },
    check_for_unlock = function(self, args)
    if G.STAGE ~= G.STAGES.RUN or not G.jokers then return false end
        if args.type == 'interest_streak' and G.GAME.dollars >= G.GAME.interest_cap and next(SMODS.find_card("j_krp_gbr_rich", true)) then
            return true
        end
    end,
    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                card.ability.extra
            }
        }
    end,
    calculate = function (self, card, context)
        if context.post_trigger and select(2, Krp.recursive(context, {"other_card", "is_rarity"})) == true and context.other_card:is_rarity("krp_goober") then
            SMODS.calculate_effect({
                dollars = card.ability.extra
            }, context.other_card)
        end
    end,
}