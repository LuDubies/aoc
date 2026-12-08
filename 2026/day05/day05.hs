import System.IO
import Data.Char (digitToInt, intToDigit)
import GHC.Internal.Numeric (showOct)
import qualified Data.Set as Set

data Button = Input Int | Multiply Int | Divide Int | Convert Int Int | OCT | BKSP deriving (Eq)
type ButtonCombination = [Button]
data MicrowaveSetting = MicrowaveSetting {combination :: ButtonCombination, value ::  Int} deriving (Show, Eq)


instance Show Button where
    show (Input x) = "[" ++ show x ++ "]"
    show (Multiply x) = "[*" ++ show x ++ "]"
    show (Divide x) = "[/" ++ show x ++ "]"
    show (Convert a b) = "[" ++ show a ++ "->" ++ show b ++ "]"
    show OCT = "[oct]"
    show BKSP = "[bksp]"

instance Read Button where
    readsPrec _ ('[':x:']':xs) = [(Input $ digitToInt x, xs)]
    readsPrec _ ('[':'*':x:']':xs) = [(Multiply $ digitToInt x, xs)]
    readsPrec _ ('[':'/':x:']':xs) = [(Divide $ digitToInt x, xs)]
    readsPrec _ ('[':a:'-':'>':b:']':xs) = [(Convert (digitToInt a) (digitToInt b), xs)]
    readsPrec _ ('[':'o':'c':'t':']':xs) = [(OCT, xs)]
    readsPrec _ ('[':'b':'k':'s':'p':']':xs) = [(BKSP, xs)]

parseMicrowave :: String -> [Button]
parseMicrowave = map read . words

replace :: Int -> Int -> Int -> Int
replace v a b = read . map f $ show v
    where f c = if c == da then db else c
          da = intToDigit a
          db = intToDigit b

octify :: Int -> Int
octify x = read $ showOct x ""

backspacify :: Int -> Int
backspacify x = let remaining_digits = init $ show x in
    if length remaining_digits > 0 then read remaining_digits else 0

applyButton :: MicrowaveSetting -> Button -> MicrowaveSetting
applyButton (MicrowaveSetting c v) (Input x) = MicrowaveSetting ((Input x):c) (v*10+x)
applyButton (MicrowaveSetting c v) (Multiply x) = MicrowaveSetting ((Multiply x):c) (v*x)
applyButton (MicrowaveSetting c v) (Divide x) = MicrowaveSetting ((Divide x):c) (v `div` x)
applyButton (MicrowaveSetting c v) (Convert x y) = MicrowaveSetting ((Convert x y):c) (replace v x y)
applyButton (MicrowaveSetting c v) (OCT) = MicrowaveSetting (OCT:c) (octify v)
applyButton (MicrowaveSetting c v) (BKSP) = MicrowaveSetting (BKSP:c) (backspacify v)

applyButtons :: MicrowaveSetting -> [Button] -> [MicrowaveSetting]
applyButtons ms = map (applyButton ms)

generateCombinations :: [Button] -> [MicrowaveSetting]
generateCombinations buttons = generationStep buttons 1 [MicrowaveSetting [] 0]

generationStep :: [Button] -> Int-> [MicrowaveSetting] -> [MicrowaveSetting]
generationStep buttons 0 settings = settings
generationStep buttons count_new settings = let new_settings = findNewSettings buttons count_new settings in
                 generationStep buttons (length new_settings) (new_settings ++ settings)

findNewSettings :: [Button] -> Int-> [MicrowaveSetting] -> [MicrowaveSetting]
findNewSettings buttons count_new settings = let already_reached = Set.fromList (map value settings)
                                                 filter_applicable acc ms = if Set.member (value ms) already_reached || value ms > 9999 || elem (value ms) (map value acc) then acc else ms:acc
                                                 new_settings = take count_new settings
                       in foldl filter_applicable [] (foldl (++) [] (map (\s -> applyButtons s buttons) new_settings))

extractValues :: [MicrowaveSetting] -> [Int]
extractValues = map value

main = do
    withFile "input.txt" ReadMode (\handle -> do
        content <- hGetContents handle
        let buttons = parseMicrowave content
        let combinations = generateCombinations buttons
        let max3_combinations = filter (\c -> length (combination c) <= 3) combinations
        putStrLn $ "Part 1 - " ++ (show . sum $ extractValues max3_combinations)
        putStrLn $ "Part 2 - " ++ (show . sum $ extractValues combinations)
        )