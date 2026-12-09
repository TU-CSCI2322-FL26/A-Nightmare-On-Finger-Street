-- Hello World
-- Dr. Fogarty is awesome and everyone should know.

{- 
There are two components for this sprint. In total, you will add 10 stories (pieces of functionality) to your list of tasks to be finished by the sprint, called the backlog. Many of these stories include specific function names and type signatures: this is usually bad practice, but is useful for this course. Feel free to change the names or type signatures.

Story 7: Before you create any new branches, decompose your project into modules. I suggest one module for core gameplay, one module for pretty printing/input/output, and one module for solving games. A module for test cases is also a good idea.

Estimate: 2

First, you will solve games by determining the optimal move for a player for a game state. We will add the following stories for solving the game to our backlog:

Story 8: If necessary, ensure that your game has bounded depth. For games that can cycle, such as checkers and chess, add a turn counter and tie the game when it hits zero.

Estimate: 2


Story 9: Refactor a Winner or Outcome type that represents a win or tie (but not an ongoing game).

Have your "check who has won" function, from story 2, be of type  Game -> Maybe Winner.

Estimate: 1


Story 10: Write  a function whoWillWin :: Game -> Winner. 

Considers every valid move, the resulting game state, and chooses the best outcome for the current player. This will involve recursively searching through the game states that result from that move.  Think Scavenge!

You must complete this story before starting story 11!

Estimate: 9, requires story 8.


Story 11: Write a function bestMove :: Game -> Move that takes a Game and return the best Move. 

Given a game state, you should  return a move that can force a win for the current player. Failing that, return a move that can force a tie for the current player. 

This is very similar to whoWillWin, but keeps track of what the first move was that could force that outcome. That means you should not use this function to write whoWillWin.

Estimate: 5, requires story 10.


Second, you will implement a simple interface. Your program should read a file name from standard input or an argument, solve the game, and print the winning move. This can be broken down into the following stories, which we will add to our backlog.

Story 12: Design simple text format that is easy for your program to read and write. It should probably be different  your "pretty show" from the first sprint. Then, define at least four files in that format, representing games in various states of play. 

The input format should describe the board game in progress, and can look very similar to your internal representation. 

For instance, each square is a 0 for blank, 1 for player 1, or 2 for player 2. The current turn or other intangible components are given in the first (or last) few lines.

I suggest you use newlines, spaces, or other delimiters that afford the use of lines, words, and splitOn.

You will need games that are only a few moves from the end. I suggest at least one each that is finished, one move, two moves, and four moves from the end. Make sure they can be won or lost based on different choices. 

Caveat: In this context, "from the end" means "worst case number of moves, no matter how either player plays." Even if there is a way to win in one move, you might end up searching every other move first - and taking those all the way to the end of the game.

Estimate: 2


Story 13: Define a function readGame :: String -> Game that takes a string in your text format and returns the corresponding game.

You should design your format in story 11. to make this as easy as possible.

Estimate: 2, requires story 12


Story 14: Define a function showGame :: Game -> String that takes a game and turns it into a string in your text format.

Ensure that readGame (showGame game) works for a variety of inputs!

Do not make a custom instance of the Show typeclass

The opposite of  splitOn is intercalate.

Estimate: 1, requires story 12


Story 15: Define a series of IO actions to wrap around these functions, as well as bestMove, and define a main IO action. You will need to build four I/O actions: one each to read and write game states from a file, one that computes and prints the winning move, and a simple main action. 

At least some of these actions will need to be in a Main module that imports your other module(s).

writeGame :: Game -> FilePath -> IO ()

loadGame :: FilePath -> IO Game 

putBestMove :: Game -> IO () that computes the best move and prints it to standard output. For full credit, also print the outcome that moves forces.

main :: IO (), which reads a file name from standard input or the arguments, loads the game, and prints the best move.

Estimate: 3, requires stories 11, 12, 13, and 14


There are also a couple of stories related to testing and error handling. In proper software development, these would be part of every story. For this course, we have split them into their own. Note story 6 is extended here.

Story 16: Define several test cases for each function: games to compute valid moves, who has won, who will win, and the best move from; games that should result from making moves on those games; and strings to convert to and from games. Some of these may overlap with Story 11.

Estimate: 3, lower priority.


Story 6 (Full Credit): All functions should consider possible errors or edge cases. Return a Maybe Move, Maybe Game,  etc. as appropriate. 

Estimate: 2-5, depending on game, which functions needs to change, and familiarity with Maybe and do blocks. 

First, you will implement a version of your game solver with a cut-off depth.

Story 17: Define an evaluation function, i.e. rateGame :: Game -> Rating, that returns an integer estimate of the game's state. 

Your evaluation function should return a positive value if the game is good for Player One, and a negative value if the game is good for Player Two.

 A game that has been won must get the best possible rating for that player: ensure it is higher (or lower) than any game that is still ongoing.

There is tension between getting a accurate evaluation function and an quick evaluation function. It usually turns out to be better to get a quick rating, even if it is not particularly accurate.

 In specific you should not try to look at possible moves when evaluating a board: it would be better to set your cut-off depth (see below) to a higher value.

Estimate: 3


Story 18: Implement a version of story 10/story 11 (whoWillWin/bestMove) that take a cut-off depth as a parameter. After searching through a "depth" number of consecutive moves, stop searching and evaluate the current game. 

You should return the rating and/or move that forces the game to the best board state within the cut-off depth.

Since this is called the minimax algorithm, you can use maximize/minimize. One player tries to maximize the rating while the other attempts to minimize it.

You can combine them into one function, i.e. whoMightWin :: Game -> Int -> (Rating, Move), or keep them as two different functions, whoMightWin/goodMove.

Estimate: 3, requires story 17


Story 19 (Full Credit): When you searched for the best possible outcome, you were likely able to take advantage of Haskell's laziness to avoid evaluating some recursive calls. Once you find a winning outcome, you did not need to search the rest of the list. However, maximize/minimize will always evaluate the full list. Find a way to stop searching when you find the best state (winning) for the current player.

Estimate: 2, requires story 18, maybe


Story 20 (Full Credit): Create at least four more test input files. These should be games that are further from the end, but at an interesting state. Include games where one player is dominating, games that are evenly matched, and games near the start.

Estimate: 2, requires story 12, important


Second, you will have to implement a command-line interface, supporting the following flags. For full credit you should use the GetOpt library. Be sure to test your interface on the inputs from story 20 above.


Story 21: By default your program should take one argument: the name of a file describing the board in progress. Output a good move, using a reasonable cutoff depth (likely between 3 and 8). By default you should output just the move.

Estimate: 2, requires stories 13 and 18


Story 22: Support the  -w, --winner flag. When passed, the program should print out the best move, using the exhaustive search from the story 10/story 11 in the second sprint with no cut-off depth.

Estimate: 1, requires stories 11 and 21


Story 23: Support the -d <num>, --depth <num> flag, allowing the user to specify <num> as a cutoff depth, instead of your default. This has no effect when combined with the -w flag. You may print a warning if both are provided.

Estimate: 2, requires story 21


Story 24: Support the -h, --help flag, which should print out a good help message and quit the program.

Estimate: 2, requires story 21


Story 25 (Full Credit): Support the -m <move>, --move <move> flag, which should <move> and print out the resulting board to stdout.

You should print in the input format. If the -v flag is provided, you may pretty-print instead.

The move should be 1-indexed. If a move requires multiple values, the move should be a tuple of numbers separated by a comma with no space. You may use letters instead of numbers if you choose, which should be lower-cased and 'a'-indexed.

Estimate: 1, requires stories 3, 12, 14, and 21


Story 26 (Full Credit): Support the -v, --verbose flag, which should output both the move and a description of how good it is: win, lose, tie, or a rating.

Estimate: 1, , requires stories 21 and 23


Story 27 (Extra Credit): Support the -i, --interactive flag, which start a new game and plays against the computer. Make sure this is compatible with the -d flag. You may also support a file-name argument of a game in progress to play against the computer.

Estimate: 5, requires story 18


As in the previous sprints, we will list error-checking as a separate story, even though it logically is a part of each story. I do not suggest making a branch for these stories: if the branch for the relevant function has already been merged and deleted, make a branch for that function in specific.

Story 28 (Full Credit): Get your program to compile when you type make. You can copying and edit a Makefile from another project. You likely only have to change the executable name. 

Estimate: 1
-}