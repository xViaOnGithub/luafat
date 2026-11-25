Represents a single game instance, and everything in it.

# Constructors
|                |                                 |
| -------------- | ------------------------------- |
| LuaFat.newGame | Creates a new GameState object. |

# Functions
|                          |                                                                                                                                                     |
| ------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------- |
| GameState:step           | Updates the GameState based on provided inputs.                                                                                                     |
| GameState:queueGarbage   | Increases the amount of [[garbage]] queued up in a column by 1.                                                                                     |
| GameState:getGarbage     | Returns an array of how much [[garbage]] is queued for each column of the [[Objects/Playfield\|Playfield]].                                         |
| GameState:getActivePiece | Returns select data of the [[Objects/ActivePiece\|ActivePiece]] for rendering.                                                                      |
| GameState:getCombo       | Gets the length of the current [[combo]], and how many [[ActivePiece\|pieces]] can be placed without incrementing the [[combo]] before it is reset. |

## Iterators
|                             |                                                                                        |
| --------------------------- | -------------------------------------------------------------------------------------- |
| GameState:eachBagItem       | Gets each [[Objects/PieceType\|PieceType]] queued in the [[bag]].                      |
| GameState:eachPlayfieldCell | Gets data of each [[Objects/CellGroup\|cell]] in the [[Objects/Playfield\|Playfield]]. |

## Callbacks
|                    |                                                                            |
| ------------------ | -------------------------------------------------------------------------- |
| GameState:onPlace  | Called when a [[Objects/ActivePiece\|piece]] is placed.                    |
| GameState:onTopOut | Called when a [[Objects/ActivePiece\|piece]] is blocked from [[spawning]]. |