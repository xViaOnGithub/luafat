local pulse = require("lib.luafat.src.utils.pulse")

local T = {
    rotatePulse = false,
    rotateReversePulse = false,
    rotateFlipPulse = false,
}
T.__index = T


----------------
--  INTERNAL  --
----------------

-- Returns success
-- Set shapeOffset to "flip" to change to the shape halfway across the shapes array (works with odd shape totals)
function T:rotate(shapeOffset, config)
    local piece = self.piece
    local lock = self.lock
    local shapesCount = #piece.type.shapes

    if shapeOffset == "flip" then
        local half = shapesCount / 2
        if shapesCount % 2 == 0 then
            shapeOffset = shapesCount / 2
        elseif self.shape > half then
            shapeOffset = math.ceil(half)
        else
            shapeOffset = math.floor(half)
        end
    end

    -- Wrap around the shapes array if the new shape is below 1 or higher than the total amount of shapes
    local newShape = (piece.shape + shapeOffset) % shapesCount
    if newShape == 0 then
        newShape = shapesCount
    end

    -- Try kick tables, return true if any kick works
    for _, offset in pairs(piece.type:getKicks(piece.shape, newShape)) do
        local upwardKick = offset.row < 0
        if ( (not upwardKick) or (piece.upwardKicks < config.maxUpwardKicks) ) and -- TODO: Pass config into this file instead of parsing the GameState
            piece:_move(false, offset.column, offset.row, nil, nil, newShape) then
            piece.upwardKicks = piece.upwardKicks + (upwardKick and 1 or 0) -- Track upward kicks
            if piece:_onGround() then lock:action() end
            return true
        end
    end

    -- No kicks or every kick failed
    return false
end


-- Stores the current position and shape of the piece
function T:savePieceState()
    local piece = self.piece
    local state = self.saveState

    state.column = piece.column
    state.row = piece.row
    state.shape = piece.shape
    state.upwardKicks = piece.upwardKicks
end


-- Safely restores the saved piece state from T:savePieceState using the move function 
function T:loadPieceState()
    local piece = self.piece

    piece:_move(false, nil, nil, self.flipRollbackColumn, self.flipRollbackRow, self.flipRollbackShape)
    piece.upwardKicks = self.flipRollbackUpwardKicks
end


-- Returns whether to flip the piece from pressing the regular and reverse rotate buttons at the same time
-- There is a time window tis can be done within, and the piece will teleport back to where it was before the combo started upon success
-- TODO: Doesn't roll back the lock yet
function T:flipCombo(inputs, config, dt)
    local piece = self.piece

    -- TODO: Does this happen at times it shouldn't?
    if not (inputs.rotate or inputs.rotateReverse) then
        self:savePieceState()
    end

    if inputs.rotate and inputs.rotateReverse and   -- Both rotate keys are down
        -- Both keys down before piece spawned 
        inputs.rotate        <= piece.spawnAge and  -- Rotate pressed after piece spawned
        inputs.rotateReverse <= piece.spawnAge and  -- Rotate reverse pressed after piece spawned
        -- Both keys down within the flip combo's time window
        inputs.rotate        <= config.rotateFlipComboWindowSeconds and
        inputs.rotateReverse <= config.rotateFlipComboWindowSeconds then

        if not self.flipComboDebounce then
            self.flipComboDebounce = true
            self:loadPieceState()
            return true -- Piece can now be flipped
        end
    else
        self.flipComboDebounce = false
    end
end



function T.initialize(piece)
    local self = setmetatable({
            piece = piece,
            config = piece.config,
            lock = piece.lock,
            saveState = {}, -- for piece state rollback on flip combo
    }, T)

    self:savePieceState()

    return self
end

------------------------
--  FOR USE IN Piece  --
------------------------

function T:step(inputs, dt)
    local piece = self.piece
    local config = self.config

    --#region Get debounced rotate key inputs; Ignore key presses from before the piece spawned
        local rotatePress, rotateReversePress, rotateFlipPress

        -- Rotate
        self.rotatePulse, rotatePress = pulse(
            self.rotatePulse,
            inputs.rotate and inputs.rotate <= piece.spawnAge
        )

        -- Reverse Rotate
        self.rotateReversePulse, rotateReversePress = pulse(
            self.rotateReversePulse,
            inputs.rotateReverse and inputs.rotateReverse <= piece.spawnAge
        )

        -- Flip Rotate
        self.rotateFlipPulse, rotateFlipPress = pulse(
            self.rotateFlipPulse,
            inputs.rotateFlip and inputs.rotateFlip <= piece.spawnAge
        )
    --#endregion

    if self:flipCombo(inputs, config, dt, piece.spawnAge) then -- This is first because it needs to run every step to work properly; TODO: Separate this?
        self:rotate("flip", config)
    elseif rotateFlipPress then
        self:rotate("flip", config)
    elseif rotatePress then
        self:rotate(1, config) -- Usually clockwise
    elseif rotateReversePress then
        self:rotate(-1, config) -- Usually counter-clockwise
    end
end

return T