module Main where

import AlienSticks 
import qualified AlienSticksBitmask as BM 
import Solver 
import System.Environment (getArgs) 
import System.Console.GetOpt
import AlienSticksBitmask

writeGame :: Game -> FilePath -> IO () 
writeGame game path = writeFile path (BM.showGame game) 

loadGame :: FilePath -> IO Game 
loadGame path = do 
    contents <- readFile path 
    return (BM.readGame contents) 
    
putBestMove :: Game -> IO () 
putBestMove game = do 
    let move = bestMove game 
        outcome = whoWillWin game 
    putStrLn ("Best move: " ++ show move) 
    putStrLn ("Forced outcome: " ++ show outcome)

getDepth :: [Flag] -> Int 
getDepth [] = defaultDepth 
getDepth (Depth d : _) = d 
getDepth (_ : rest) = getDepth rest

hasDepthFlag :: [Flag] -> Bool 
hasDepthFlag [] = False 
hasDepthFlag (Depth _ : _) = True 
hasDepthFlag (_ : rest) = hasDepthFlag rest

getMoveFlag :: [Flag] -> Maybe String 
getMoveFlag [] = Nothing 
getMoveFlag (MakeMove m : _) = Just m 
getMoveFlag (_ : rest) = getMoveFlag rest

splitCommas :: String -> [String] 
splitCommas "" = [] 
splitCommas s = 
    let (first, rest) = break (== ',') s 
    in case rest of 
        []     -> [first] 
        (_:xs) -> first : splitCommas xs

parseMove :: String -> Maybe Move 
parseMove str = 
    case splitCommas str of 
        ["h", a, b] -> Just (Hit (HandIndex (read a - 1)) (HandIndex (read b - 1))) 
        ["s", a, b] -> Just (Split (HandIndex (read a - 1)) (HandIndex (read b - 1))) 
        _           -> Nothing

main :: IO ()
main = do
    args <- getArgs
    let (flags, files, errs) = getOpt Permute options args
    if Help `elem` flags
        then putStrLn (usageInfo header options)
        else if not (null errs)
            then putStrLn (concat errs ++ usageInfo header options)
            else case files of
                [path] -> do
                    game <- loadGame path
                    case getMoveFlag flags of
                        Just moveStr ->
                            case parseMove moveStr of
                                Nothing -> putStrLn "Invalid move format. Use h,1,2 or s,1,2 (1-indexed)."
                                Just mv ->
                                    case makeMove game mv of
                                        Left err      -> putStrLn ("Error: " ++ err)
                                        Right newGame -> putStrLn (BM.showGame newGame)
                        Nothing ->
                            if WinnerFlag `elem` flags
                                then do
                                    if hasDepthFlag flags
                                        then putStrLn "Warning: --depth has no effect when --winner is used."
                                        else return ()
                                    let move = bestMove game
                                        outcome = whoWillWin game
                                    putStrLn (show move)
                                    if Verbose `elem` flags
                                        then putStrLn (describeWinner game outcome)
                                        else return ()
                                else do
                                    let depth = getDepth flags
                                        (rating, move) = goodMove game depth
                                    putStrLn (show move)
                                    if Verbose `elem` flags
                                        then putStrLn (describeRating game rating)
                                        else return ()
                _ -> putStrLn ("Error: please provide exactly one game file.\n" ++ usageInfo header options)
data Flag 
    = Depth Int 
    | Help 
    | MakeMove String 
    | WinnerFlag
    | Verbose
    deriving (Show, Eq) 
    
defaultDepth :: Int 
defaultDepth = 5 

options :: [OptDescr Flag]
options =
    [ Option ['d'] ["depth"] (ReqArg (Depth . read) "NUM")
        "Set the cutoff depth for minimax (default: 5)"
    , Option ['h'] ["help"] (NoArg Help)
        "Show this help message and quit"
    , Option ['m'] ["move"] (ReqArg MakeMove "MOVE")
        "Apply a 1-indexed move (e.g. h,1,2 or s,1,2) and print the new board"
    , Option ['w'] ["winner"] (NoArg WinnerFlag)
        "Use exhaustive search (no cutoff depth) to find the best move"
    , Option ['v'] ["verbose"] (NoArg Verbose)
        "Display the move and its evaluation"
    ]
    
header :: String 
header = "Usage: aliensticks [OPTIONS] <file>"
