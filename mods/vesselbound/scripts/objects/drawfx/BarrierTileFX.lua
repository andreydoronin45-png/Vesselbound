local BarrierTileFX, super = Class(FXBase)

function BarrierTileFX:init(priority)
    super.init(self, priority or 100)

    self.shader = love.graphics.newShader([[
        extern vec2 camera_offset;
        extern vec2 barrier_area_size;
        extern number base_wave_phase;
        extern number is_rainbow_mode;
        extern number shadow_ambient;
        extern number wave_brightness;

        vec3 hsv_to_rgb(vec3 hsv) {
            vec4 coeffs = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
            vec3 p = abs(fract(hsv.xxx + coeffs.xyz) * 6.0 - coeffs.www);
            return hsv.z * mix(coeffs.xxx, clamp(p - coeffs.xxx, 0.0, 1.0), hsv.y);
        }

        vec3 sampleBarrierWave(vec2 world_pos) {
            float center_dist_x = abs(world_pos.x - barrier_area_size.x * 0.5);
            float max_possible_layer = (center_dist_x > 0.001) ? (barrier_area_size.x / center_dist_x) : 100.0;

            float matched_layer = 1.0;
            for (int step = 1; step <= 100; step += 2) {
                float layer_idx = float(step);
                if (layer_idx > max_possible_layer) break;

                float left_x   = (layer_idx == 1.0) ? 0.0 : (barrier_area_size.x * 0.5) - (barrier_area_size.x / layer_idx);
                float top_y    = ((layer_idx == 1.0) ? 0.0 : (barrier_area_size.y * 0.5) - (barrier_area_size.y / layer_idx)) - (2000.0 / layer_idx);
                float right_x  = (barrier_area_size.x * 0.5) + (barrier_area_size.x / layer_idx);
                float bottom_y = (barrier_area_size.y * 0.5) + (barrier_area_size.y / layer_idx);

                if (world_pos.x >= left_x && world_pos.x <= right_x &&
                    world_pos.y >= top_y  && world_pos.y <= bottom_y) {
                    matched_layer = layer_idx;
                }
            }

            float phase = -(matched_layer * 0.65) + base_wave_phase;

            if (is_rainbow_mode > 0.5) {
                float hue = fract((phase * 4.0) / 255.0);
                return hsv_to_rgb(vec3(hue, 1.0, 1.0));
            } else {
                float luminance = (sin(phase * 0.08) + 1.0) * 0.5;
                return vec3(luminance);
            }
        }

        vec4 effect(vec4 color, Image tex, vec2 tex_coord, vec2 screen_coord) {
            vec4 pixel = Texel(tex, tex_coord) * color;
            if (pixel.a <= 0.0) {
                return pixel;
            }

            bool is_red = pixel.r > 0.90 && pixel.g < 0.15 && pixel.b < 0.15;
            if (is_red) {
                return pixel;
            }

            vec2 world_pos = screen_coord + camera_offset;
            vec3 wave_light = sampleBarrierWave(world_pos);
            float intensity = (wave_light.r + wave_light.g + wave_light.b) / 3.0;

            float luminance = dot(pixel.rgb, vec3(0.299, 0.587, 0.114));
            vec3 grayscale_rgb = vec3(luminance);

            float color_factor = smoothstep(0.15, 0.85, intensity);
            vec3 tinted_base = mix(grayscale_rgb, pixel.rgb, color_factor);

            float fade_amount = 1.0 - color_factor;

            vec3 normal_lit = (tinted_base * shadow_ambient) + (tinted_base * wave_light * wave_brightness) + (wave_light * 0.14);
            vec3 lit_rgb = mix(normal_lit, vec3(1.0), fade_amount);

            return vec4(lit_rgb, pixel.a);
        }
    ]])
end

function BarrierTileFX:draw(texture)
    local barrier = Game.world and Game.world.map and (Game.world.map:getEvent("utbarrier") or Game.world.map:getEvent("utbarrier3d"))
    if not barrier then
        Draw.draw(texture)
        return
    end

    local cam_x, cam_y = 0, 0
    if Game.world and Game.world.camera then
        cam_x, cam_y = Game.world.camera:getRect()
    end

    local current_phase = (#barrier.wave_layers > 0) and (barrier.wave_layers[1].wave_phase + 0.65) or 0

    local prev_shader = love.graphics.getShader()
    love.graphics.setShader(self.shader)

    self.shader:send("camera_offset", { cam_x, cam_y })
    self.shader:send("barrier_area_size", { barrier.area_width or SCREEN_WIDTH, barrier.area_height or SCREEN_HEIGHT })
    self.shader:send("base_wave_phase", current_phase)
    self.shader:send("is_rainbow_mode", barrier.is_rainbow_mode and 1.0 or 0.0)
    self.shader:send("shadow_ambient", 0.45)
    self.shader:send("wave_brightness", 0.85)

    Draw.draw(texture)
    love.graphics.setShader(prev_shader)
end

return BarrierTileFX
