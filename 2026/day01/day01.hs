import System.IO
import Data.List (sortBy)

main = do
    handle <- openFile "input.txt" ReadMode
    content <- hGetContents handle
    let ids = map read (lines content) :: [Int]
    let counts = removeDuplicate (map (flip countElement ids) ids)
    let sorted_counts = sortBy compareCount counts
    let result_1 = calculateFromCounts (reverse sorted_counts)
    print result_1
    let result_2 = calculateFromCounts sorted_counts
    print result_2
    hClose handle


countElement :: Int -> [Int] -> (Int, Int)
countElement a [] = (a, 0)
countElement a xs = (a, length (filter (==a) xs))

removeDuplicate :: Eq a => [a] -> [a]
removeDuplicate xs = foldl ff [] xs
    where ff acc x | elem x acc = acc
                   | otherwise = x : acc

compareCount :: (Int, Int) -> (Int, Int) -> Ordering
compareCount (a1, a2) (b1, b2) = compare a2 b2

calculateFromCounts :: [(Int, Int)] -> Integer
calculateFromCounts xs = foldl (\acc x -> acc * toInteger (fst x)) 1 (take 3 xs)