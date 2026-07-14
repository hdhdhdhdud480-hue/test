-- Серверный скрипт: delta.lua
-- Добавляет консольную команду !delta для запуска анимации

util.AddNetworkString("DeltaAnim")

hook.Add("PlayerSay", "DeltaCommand", function(ply, text)
    if text == "!delta" then
        -- Запускаем анимацию для этого игрока
        StartDeltaAnim(ply)
        return ""
    end
end)

function StartDeltaAnim(ply)
    if not IsValid(ply) then return end

    -- Переводим в позу лёжа (используем сидячую анимацию с опусканием)
    ply:SetPos(ply:GetPos() + Vector(0,0,2)) -- небольшой подскок для перехода
    ply:SetEyeAngles(Angle(0, ply:GetAngles().y, 0))
    ply:SetMoveType(MOVETYPE_NONE)
    ply:SetAnimation(PLAYER_SIT) -- или PLAYER_GROUND, зависит от модели

    -- Устанавливаем параметры позы для рук
    -- Параметр "move_x" отвечает за движение руки вперёд/назад, "move_y" вверх/вниз
    -- Для левой руки используем "left_arm" или "arm_left" (зависит от модели)
    -- В данном примере используем стандартный параметр "flex" для демонстрации

    local phase = 0
    timer.Create("DeltaAnim_" .. ply:EntIndex(), 0.05, 0, function()
        if not IsValid(ply) then timer.Remove("DeltaAnim_" .. ply:EntIndex()) return end

        -- Движение от -0.5 (ноги) до 0.5 (живот) по синусоиде
        phase = phase + 0.08
        local value = math.sin(phase) * 0.5 -- диапазон [-0.5, 0.5]

        -- Применяем к левой руке (если модель поддерживает)
        ply:SetPoseParameter("left_arm_y", value)  -- для некоторых моделей
        ply:SetPoseParameter("left_arm_x", value*0.3) -- дополнительное движение

        -- Сброс параметров, чтобы анимация применялась
        ply:InvalidateBoneCache()
    end)

    -- Останавливаем через 20 секунд (можно отменить вручную)
    timer.Simple(20, function()
        if IsValid(ply) then
            ply:SetMoveType(MOVETYPE_WALK)
            ply:SetAnimation(PLAYER_IDLE)
            timer.Remove("DeltaAnim_" .. ply:EntIndex())
        end
    end)
end

-- Команда для остановки анимации
hook.Add("PlayerSay", "DeltaStop", function(ply, text)
    if text == "!deltastop" then
        timer.Remove("DeltaAnim_" .. ply:EntIndex())
        ply:SetMoveType(MOVETYPE_WALK)
        ply:SetAnimation(PLAYER_IDLE)
        return ""
    end
end)
