if SMODS.Mods["Cryptid"].can_load == true then return end
local old_set_sprites = Card.set_sprites -- def not inspired by cryptid
function Card:set_sprites(_center, _front)
    old_set_sprites(self, _center, _front)
    if self.children.krp_floating_sprite2 then
        self.children.krp_floating_sprite2:remove()
        self.children.krp_floating_sprite2 = nil
    end
    if _center and _center.soul_pos and _center.soul_pos.extra then
        local atlas_key = _center.soul_atlas or _center.atlas or _center.set
        self.children.krp_floating_sprite2 = SMODS.create_sprite(
            self.T.x, self.T.y, self.T.w, self.T.h,
            atlas_key, _center.soul_pos.extra
        )
        self.children.krp_floating_sprite2.role.draw_major = self
        self.children.krp_floating_sprite2.states.hover.can = false
        self.children.krp_floating_sprite2.states.click.can = false
    end
end

SMODS.draw_ignore_keys.krp_floating_sprite2 = true

SMODS.DrawStep {
    key = "krp_floating_sprite2",
    order = 59, -- smods floating sprite is 60 so we do right before :fire:
    func = function(self)
        if self.children.krp_floating_sprite2 and self.config.center.soul_pos and self.config.center.soul_pos.extra
            and (self.config.center.discovered or self.bypass_discovery_center) then
            local scale_mod = 0.07
            local rotate_mod = 0
            self.children.krp_floating_sprite2:draw_shader('dissolve', 0, nil, nil, self.children.center, scale_mod, rotate_mod, nil, 0.1, nil, 0.6)
            self.children.krp_floating_sprite2:draw_shader('dissolve', nil, nil, nil, self.children.center, scale_mod, rotate_mod)
        end
    end,
}