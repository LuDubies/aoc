import Data.List
import Data.Maybe
import Data.List (sortBy)
import System.IO

pattern = "roygbv"

main = do
    handle <- openFile "input.txt" ReadMode
    content <- hGetContents handle
    let clean_content = takeWhile (`elem` pattern) content
    let steps_1 = processProg clean_content
    print steps_1
    let steps_2 = processProg $ reorderProg 'r' clean_content
    print steps_2
    hClose handle

jumpDistance :: Char -> Char -> Int
jumpDistance a b | a == b = length pattern
                 | elem a pattern && elem b pattern = if ib > ia then ib - ia else length pattern - ia + ib
                 | otherwise = error $ "Bad call: " <> show a <> " " <> show b <> "!"
    where ia = fromJust(elemIndex a pattern)
          ib = fromJust(elemIndex b pattern)

processProg :: String -> Int
processProg prog = snd $ foldl ff ('r', 0) prog
    where ff acc pp = (pp, snd acc + jumpDistance (fst acc) pp)

reorderProg :: Char -> String -> String
reorderProg _ [] = []
reorderProg r xs = filter (== r) xs ++ reorderProg next_inst rem_inst
    where next_inst = candidates !! (fromJust $ elemIndex mj jds)
          mj = maximum jds
          jds = map (jumpDistance r) candidates
          candidates = nub xs
          rem_inst = (filter (/= r) xs)