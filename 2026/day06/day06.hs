import qualified Data.Map as M
import qualified Data.Set as Set
import Data.Maybe (listToMaybe)
import System.IO

type Connections = M.Map Int (Set.Set Int)

parseManual :: [String] -> Connections
parseManual [] = M.empty
parseManual (x:xs) = let (a,b) = span (\c -> c /= '-') x
                         from = read a
                         to = map read $ splitCommas (drop 1 b)
                         mapping = M.insertWith Set.union from (Set.fromList to) (parseManual xs)
                     in foldl (\acc t -> M.insertWith Set.union t (Set.singleton from) acc) mapping to

splitCommas :: String -> [String]
splitCommas s = case dropWhile (==',') s of
                    "" -> []
                    rest -> w : splitCommas remaining
                            where (w, remaining) = break (==',') rest

corners :: Connections -> [Int]
corners = M.keys . M.filter (\x -> length x == 2)

edges :: Connections -> [Int]
edges = M.keys . M.filter (\x -> length x == 3)

inners :: Connections -> [Int]
inners = M.keys . M.filter (\x -> length x == 4)

firstRow :: Connections -> [Int] -> [Int]
firstRow con [] = let first_corner = take 1 (corners con) in firstRow con first_corner
firstRow con (x:xs) = let neighbours = M.findWithDefault Set.empty x con
                          nir a = not $ elem a (x:xs)  -- not in row
                          nin a = not $ elem a (inners con) -- not inner
                          next_neighbour = take 1 (filter (\a -> nir a && nin a) $ Set.toList neighbours)
                      in
                      if length next_neighbour >= 1
                          then if elem (head next_neighbour) (corners con)
                               then next_neighbour ++ (x:xs)
                               else firstRow con (take 1 next_neighbour ++ (x:xs))
                          else (x:xs)

addRow :: Connections -> [[Int]] -> [Int] -> [Int]
addRow con grid row | length grid == 0 = firstRow con []
                    | length row == length (head grid) = row
                    | otherwise = let
                        previous_row = head grid
                        next_to = head (drop (length row) previous_row)
                        new_id = nextTo con (gridSet grid) next_to
                                  in case new_id of
                                    Nothing -> row
                                    Just n -> addRow con grid (row ++ [n])

buildGrid :: Connections -> [[Int]]
buildGrid con = bgh con []

bgh :: Connections -> [[Int]] -> [[Int]]
bgh con g = let new_row = addRow con g [] in
    if new_row == [] then g else bgh con (new_row:g)

printGrid :: [[Int]] -> IO [()]
printGrid grid = do
    mapM print grid

gridSet :: [[Int]] -> Set.Set Int
gridSet a = foldr (\s acc -> Set.union s acc) Set.empty $ map Set.fromList a

nextTo :: Connections -> Set.Set Int -> Int -> Maybe Int
nextTo con set a = listToMaybe (Set.toList $ Set.difference (M.findWithDefault Set.empty a con) set)

peel :: Connections -> Connections
peel con = let peeled = edges con ++ (corners con)
               reduced_con = foldl (\acc b -> M.delete b acc) con peeled
               mf s = Set.difference s (Set.fromList peeled)
           in M.map mf reduced_con

peelToCenter :: Connections -> Int
peelToCenter con | M.size con == 1 = head $ M.keys con
                 | otherwise = peelToCenter $ peel con


main = do
    withFile "input.txt" ReadMode (\handle -> do
        content <- hGetContents handle
        let light_map = parseManual $ lines content
        let light_grid = buildGrid light_map
        print light_grid
        printGrid light_grid
        print $ peelToCenter light_map
        )