module Main where

import AlienSticks
import AlienSticksBitmask

writeGame :: Game -> FilePath -> IO ()
writeGame game path = writeFile path (show game)

loadGame :: FilePath -> IO Game
loadGame path = do
    contents <- readFile path
    return (readGame contents)

putBestMove :: Game -> IO ()
putBestMove game = do
    let (move, outcome) = bestMove game
    putStrLn ("Best move: " ++ show move)
    putStrLn ("Forced outcome: " ++ show outcome)

main :: IO ()
main = do
    putStrLn "Enter the game file path: "
    path <- getLine
    game <- loadGame path
    putBestMove game