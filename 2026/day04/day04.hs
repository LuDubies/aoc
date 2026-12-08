import System.IO
import Debug.Trace

data Bar = R | O | Y | G | B | V | U deriving (Show)
type Barcode = [Bar]

instance Eq Bar where
    R == R = True
    O == O = True
    Y == Y = True
    G == G = True
    B == B = True
    V == V = True
    U == _ = True
    _ == U = True
    _ == _ = False

main = do
    withFile "input.txt" ReadMode (\handle -> do
        content <- hGetContents handle
        let codes = map stringToBarcode $ lines content
        let sls = map sequenceLengthForBarcode codes
        putStr $ unlines $ map show $ zip codes sls
        putStrLn $ "Total required instructions: " ++ show (sum sls)
        let megacode = foldl (++) [] codes
        putStrLn $ "For the big one: " ++ (show $ sequenceLengthForBarcode megacode)
        )

stringToBarcode :: String -> Barcode
stringToBarcode [] = []
stringToBarcode (x:xs) = charToBar x:stringToBarcode xs

charToBar :: Char -> Bar
charToBar 'r' = R
charToBar 'o' = O
charToBar 'y' = Y
charToBar 'g' = G
charToBar 'b' = B
charToBar 'v' = V
charToBar '?' = U

sequenceLengthForBarcode :: Barcode -> Int
sequenceLengthForBarcode bc = head $ dropWhile dp [1..]
    where dp l = not $ testSequenceLength l bc

testSequenceLength :: Int -> Barcode -> Bool
testSequenceLength l bc = let offsets = [0..(l-1)] in all (\o -> allEqual $ everyOffset l o bc) offsets

everyOffset :: Int -> Int -> [a] -> [a]
everyOffset _ _ [] = []
everyOffset n o xs = every n $ drop o xs

every :: Int -> [a] -> [a]
every _ [] = []
every n (x:xs) = let rest = drop (n-1) xs in
                    x : every n rest

allEqual :: Barcode -> Bool
allEqual [] = True
allEqual (U:xs) = allEqual xs
allEqual (x:xs) = foldl (\a b -> a && b == x) True xs