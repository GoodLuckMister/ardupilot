local PARAM = "SCR_USER3"
local CURRENT_MODE
local GUIDED_MODE = 4

local last_cmd = 0
local chasing = false

local roll_rate = 0
local pitch_rate = 20
local yaw_rate = 30
local throttle = 0.65

local function do_action(cmd)
    if cmd == 1 then
        gcs:send_text(6, "Lua: Action 1 - manual control start")
        CURRENT_MODE = vehicle:get_mode()
        if CURRENT_MODE ~= GUIDED_MODE then
            if vehicle:set_mode(GUIDED_MODE) then
                gcs:send_text(3, "Lua: switched to GUIDED")
            else
                gcs:send_text(3, "Lua: failed to switch to GUIDED")
                return
            end
        end
        chasing = true
    elseif cmd == 2 then
        gcs:send_text(6, "Lua: Action 2 - manual control stop ")
        if CURRENT_MODE ~= nil then
            if vehicle:set_mode(CURRENT_MODE) then
                gcs:send_text(3, "Lua: switched back to previous mode")
            else
                gcs:send_text(3, "Lua: failed to switch back to previous mode")
            end
        end
        chasing = false
    end
end

local function run_manual_control()
    local ok = vehicle:set_target_rate_and_throttle(
        roll_rate,
        pitch_rate,
        yaw_rate,
        throttle
    )

    if not ok then
        gcs:send_text(4, "Lua: control command failed")
    end
end

local function update()
    local cmd = param:get(PARAM)

    if cmd ~= nil and cmd > 0 and cmd ~= last_cmd then
        do_action(math.floor(cmd))
        local p = param:set_and_save(PARAM, 0.0)
        last_cmd = 0
    end

    if chasing then
        run_manual_control()
    end

    return update, 50
end

gcs:send_text(6, "Lua: script started")
return update()
