module Solver where
import AlienSticks
import Data.Either (rights)

liftFst :: (Either String a, b) -> Either String (a, b)
liftFst (Right x, y) = Right (x, y)
liftFst (Left err, _) = Left err


whoWillWin :: Game -> Winner
whoWillWin game = 
    --checks to see if someone has already won
    case checkWinner game of 
        Just w  -> w

        --maxturns should be 9(~35s) to test draws, 
        --for now i'll leave it at 500 until we do story 11
        Nothing ->
            case legalMoves game of 
                Nothing    -> Draw
                Just []    -> Draw
                Just moves -> pickBest outcomes
                    where 
                        --nextGames goes through each move and returns [Game], only keeps valid moves.
                        --outcomes is the recursion 
                        nextGames = [g | mv <- moves, Right g <- [makeMove  game mv]]
                        outcomes = map whoWillWin nextGames
    where 
        currPlayer = Winner (currentPlayer game)
        --picks best move to take for the current player, otherwise is if 
        -- all moves lead to other player winning, so it returns one of the losing outcomes. 
        pickBest outcomes
                | currPlayer `elem` outcomes = currPlayer
                | Draw `elem` outcomes       = Draw
                | null outcomes              = Draw
                | otherwise                  = head outcomes 

bestMove :: Game -> Move
bestMove game =
    case legalMoves game of
        Nothing    -> error "No legal moves available"
        Just []    -> error "No legal moves available"
        Just moves -> pickBestMove outcomes
            where
                nextGames = rights [liftFst (makeMove game m, m) | m <- moves]

                outcomes = [(whoWillWin g, m) | (g, m) <- nextGames]

    where
        bestOutcome = Winner (currentPlayer game)

        pickBestMove outcomes =
            case (lookup bestOutcome outcomes, lookup Draw outcomes) of
                (Just m, _) -> m
                (_, Just m) -> m
                _ -> case outcomes of
                    (_, m):_ -> m
                    [] -> error "No valid moves"


type Rating = Int

winRating :: Rating
winRating = 1000

rateGame :: Game -> Rating
rateGame game =
    case checkWinner game of
        Just (Winner PlayerOne) -> winRating
        Just (Winner PlayerTwo) -> -winRating
        Just Draw               -> 0
        Nothing                 -> fingersFor PlayerTwo - fingersFor PlayerOne
    where
        fingersFor pid =
            sum [fingers h | p <- players game, playerId p == pid, h <- hands p]

whoMightWin :: Game -> Int -> Rating 
whoMightWin game depth 
    | depth <= 0 = rateGame game 
    | checkWinner game /= Nothing = rateGame game 
    | otherwise = 
        case legalMoves game of 
            Nothing    -> rateGame game 
            Just []    -> rateGame game 
            Just moves -> 
                let nextGames = [g | mv <- moves, Right g <- [makeMove game mv]] 
                    ratings = map (\g -> whoMightWin g (depth - 1)) nextGames 
                in if null ratings 
                    then rateGame game 
                    else if currentPlayer game == PlayerOne 
                        then maximum ratings 
                        else minimum ratings

goodMove :: Game -> Int -> (Rating, Move) 
goodMove game depth = 
    case legalMoves game of 
        Nothing    -> error "No legal moves available" 
        Just []    -> error "No legal moves available" 
        Just moves -> 
            let nextGames = rights [liftFst (makeMove game m, m) | m <- moves] 
                ratedMoves = [(whoMightWin g (depth - 1), m) | (g, m) <- nextGames] 
            in pickBestMove ratedMoves 
    where 
        pickBestMove [] = error "No valid moves" 
        pickBestMove ratedMoves 
            | currentPlayer game == PlayerOne = 
                foldr1 (\a b -> if fst a >= fst b then a else b) ratedMoves 
            | otherwise = 
                foldr1 (\a b -> if fst a <= fst b then a else b) ratedMoves

-- Story 26 
describeRating :: Game -> Rating -> String
describeRating game rating
    | rating == winRating =
        if currentPlayer game == PlayerOne
            then "Win"
            else "Lose"
    | rating == -winRating =
        if currentPlayer game == PlayerTwo
            then "Win"
            else "Lose"
    | otherwise = "Rating: " ++ show rating

describeWinner :: Game -> Winner -> String
describeWinner game outcome =
    case outcome of
        Draw -> "Tie"
        Winner pid ->
            if pid == currentPlayer game
                then "Win"
                else "Lose"