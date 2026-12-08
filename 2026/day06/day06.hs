import qualified Data.Map as M
import qualified Data.Set as Set
import System.IO

parseManual :: [String] -> M.Map Int (Set.Set Int)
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

corners :: M.Map Int (Set.Set Int) -> [Int]
corners = M.keys . M.filter (\x -> length x == 2)

edges :: M.Map Int (Set.Set Int) -> [Int]
edges = M.keys . M.filter (\x -> length x == 3)

inners :: M.Map Int (Set.Set Int) -> [Int]
inners = M.keys . M.filter (\x -> length x == 4)

main = do
    withFile "input.txt" ReadMode (\handle -> do
        content <- hGetContents handle
        let light_map = parseManual $ lines content
        print light_map
        print $ corners light_map
        print $ edges light_map
        print $ inners light_map
        )