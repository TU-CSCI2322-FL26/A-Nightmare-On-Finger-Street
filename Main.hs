module Main where

import AlienSticks 
import qualified AlienSticksBitmask as BM 
import Solver 
import System.Environment (getArgs) 
import System.Console.GetOpt
import AlienSticksBitmask
import Data.Char (isDigit)
import qualified Pretty


writeGame :: Game -> FilePath -> IO () 
writeGame game path = 
    case BM.showGame game of 
        Just str -> writeFile path str 
        Nothing  -> putStrLn "Error: cannot save invalid game."

readInt :: String -> Maybe Int 
readInt s
    | not (null s) && all isDigit s = Just (read s) 
    | otherwise = Nothing

loadGame :: FilePath -> IO (Maybe Game) 
loadGame path = do 
    contents <- readFile path 
    return (BM.readGame contents) 
    
putBestMove :: Game -> IO () 
putBestMove game = 
    case bestMove game of 
        Nothing -> putStrLn "No legal moves available." 
        Just move -> do 
            let outcome = whoWillWin game 
            putStrLn ("Best move: " ++ show move) 
            putStrLn ("Forced outcome: " ++ show outcome)

getDepth :: [Flag] -> Maybe Int 
getDepth [] = Just defaultDepth 
getDepth (Depth s : _) = readInt s 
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
        ["h", a, b] -> 
            case (readInt a, readInt b) of 
                (Just x, Just y) -> Just (Hit (HandIndex (x - 1)) (HandIndex (y - 1))) 
                _                -> Nothing 
        ["s", a, b] -> 
            case (readInt a, readInt b) of 
                (Just x, Just y) -> Just (Split (HandIndex (x - 1)) (HandIndex (y - 1))) 
                _                -> Nothing 
        _ -> Nothing

playInteractive :: Game -> Int -> IO () 
playInteractive game depth = do 
    putStrLn "" 
    putStrLn (Pretty.showGame game) 
    case checkWinner game of 
        Just (Winner PlayerOne) -> putStrLn "You win!" 
        Just (Winner PlayerTwo) -> putStrLn "Computer wins!" 
        Just Draw               -> putStrLn "Game ended in a draw." 
        Nothing -> 
            if currentPlayer game == PlayerOne 
                then do 
                    putStrLn "Enter your move (h,1,2 or s,1,2, or q to quit):" 
                    input <- getLine 
                    if input == "q" 
                        then putStrLn "Exiting game." 
                        else case parseMove input of 
                            Nothing -> do 
                                putStrLn "Invalid move format. Use h,1,2 or s,1,2." 
                                playInteractive game depth 
                            Just mv -> case makeMove game mv of 
                                Left err -> do 
                                    putStrLn ("Illegal move: " ++ err) 
                                    playInteractive game depth 
                                Right nextGame -> playInteractive nextGame depth 
            else case goodMove game depth of 
                Nothing -> putStrLn "Computer has no legal moves." 
                Just (_, mv) -> do 
                    putStrLn ("Computer plays: " ++ show mv) 
                    case makeMove game mv of 
                        Left err -> putStrLn ("Error: " ++ err) 
                        Right nextGame -> playInteractive nextGame depth 

main :: IO ()
main = do 
    args <- getArgs 
    let (flags, files, errs) = getOpt Permute options args 
    if Help `elem` flags 
        then putStrLn (usageInfo header options) 
        else if not (null errs) 
            then putStrLn (concat errs ++ usageInfo header options) 
            else if Interactive `elem` flags 
                then case getDepth flags of 
                    Nothing -> putStrLn "Error: invalid depth value." 
                    Just depth -> 
                        case files of 
                            [] -> 
                                let startGame = BM.makeTestGame PlayerOne 1 1 1 1 
                                in playInteractive startGame depth 
                            (path : _) -> do 
                                mGame <- loadGame path 
                                case mGame of 
                                    Nothing   -> putStrLn "Error: invalid game file." 
                                    Just game -> playInteractive game depth 
                else case files of 
                    (path : _) -> do 
                        mGame <- loadGame path 
                        case mGame of 
                            Nothing -> putStrLn "Error: invalid game file." 
                            Just game -> case getMoveFlag flags of 
                                Just moveStr -> case parseMove moveStr of 
                                    Nothing -> putStrLn "Invalid move format. Use h,1,2 or s,1,2 (1-indexed)." 
                                    Just mv -> case makeMove game mv of 
                                        Left err -> putStrLn ("Error: " ++ err) 
                                        Right newGame -> case BM.showGame newGame of 
                                            Just str -> putStrLn str 
                                            Nothing  -> putStrLn "Error: resulting game is invalid." 
                                Nothing -> if WinnerFlag `elem` flags then do 
                                    if hasDepthFlag flags then putStrLn "Warning: --depth has no effect when --winner is used." else return () 
                                    case bestMove game of 
                                        Nothing -> putStrLn "No legal moves available." 
                                        Just move -> do 
                                            let outcome = whoWillWin game 
                                            putStrLn (show move) 
                                            if Verbose `elem` flags then putStrLn (describeWinner game outcome) else return () 
                                else case getDepth flags of 
                                    Nothing -> putStrLn "Error: invalid depth value." 
                                    Just depth -> case goodMove game depth of 
                                        Nothing -> putStrLn "No legal moves available." 
                                        Just (rating, move) -> do 
                                            putStrLn (show move) 
                                            if Verbose `elem` flags then putStrLn (describeRating game rating) else return () 
                    [] -> putStrLn ("Error: please provide a game file.\n" ++ usageInfo header options)
data Flag 
    = Depth String 
    | Help 
    | MakeMove String 
    | WinnerFlag
    | Verbose
    | Interactive
    deriving (Show, Eq) 
    
defaultDepth :: Int 
defaultDepth = 5 

options :: [OptDescr Flag]
options =
    [ Option ['d'] ["depth"] (ReqArg Depth "NUM")
        "Set the cutoff depth for minimax (default: 5)"
    , Option ['h'] ["help"] (NoArg Help)
        "Show this help message and quit"
    , Option ['m'] ["move"] (ReqArg MakeMove "MOVE")
        "Apply a 1-indexed move (e.g. h,1,2 or s,1,2) and print the new board"
    , Option ['w'] ["winner"] (NoArg WinnerFlag)
        "Use exhaustive search (no cutoff depth) to find the best move"
    , Option ['v'] ["verbose"] (NoArg Verbose)
        "Display the move and its evaluation"
    , Option ['i'] ["interactive"] (NoArg Interactive) 
        "Start an interactive game against the computer"
    ]
    
header :: String 
header = "Usage: aliensticks [OPTIONS] [file]"
