import System.IO

main = do
    handle <- openFile "input.txt" ReadMode
    content <- hGetContents handle
    let forest = parseForest content
    print $ countForestSquares forest
    print $ countForestRotSquares forest
    hClose handle

data Tree = Tree Int Int deriving (Eq, Show)

-- list of trees is inefficient here, as we filter and check elem a lot.
-- Efficient tree for trees would be very appropriate :D

parseForest :: String -> [Tree]
parseForest f = let enumerated_rows = zip [0..] (lines f)
                in concat $ map parseForestRow enumerated_rows
                    
parseForestRow :: (Int, String) -> [Tree]
parseForestRow (r, xs) = foldr ff [] (zip [0..] xs)
    where ff (c, x) acc | '#' == x = Tree c r : acc
                        | otherwise = acc

countTreeSquares :: Tree -> [Tree] -> Int
countTreeSquares (Tree x y) ts = foldl ff 0 row_trees
    where row_trees = filter (\(Tree x2 y2) -> y == y2 && x < x2) ts
          ff acc (Tree x2 y2) = if elem (Tree x (y + x2 - x)) ts && elem (Tree x2 (y + x2 - x)) ts then
                                acc + 1 else acc

countForestSquares :: [Tree] -> Int
countForestSquares f = sum . map (flip countTreeSquares f) $ f

countTreeRotSquares :: Tree -> [Tree] -> Int
countTreeRotSquares (Tree x y) ts = foldl ff 0 candidate_trees
    where candidate_trees = filter (\(Tree x2 y2) -> y <= y2 && x < x2) ts
          ff acc (Tree x2 y2) = let x3 = x2 - (y2 - y)
                                    y3 = y2 + (x2 - x)
                                    x4 = x3 - (x2 - x)
                                    y4 = y3 - (y2 - y)
                                in if not (x3 < 0 || y3 < 0 || x4 < 0 || y4 < 0) && elem (Tree x3 y3) ts && elem (Tree x4 y4) ts then
                                    acc + 1 else acc

countForestRotSquares :: [Tree] -> Int
countForestRotSquares f = sum . map (flip countTreeRotSquares f) $ f