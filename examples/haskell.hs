-- Dependencies: aeson, http-conduit
{-# LANGUAGE DeriveAnyClass, DeriveGeneric, OverloadedStrings #-}
import Data.Aeson (FromJSON)
import Data.Maybe (fromMaybe)
import GHC.Generics (Generic)
import Network.HTTP.Simple (getResponseBody, httpJSON)

data Location = Location { city :: Maybe String, region :: Maybe String, country :: Maybe String }
  deriving (Show, Generic, FromJSON)

data Network = Network { asn :: Maybe Int, isp :: Maybe String }
  deriving (Show, Generic, FromJSON)

data IpInfo = IpInfo { ip :: String, ipVersion :: Int, location :: Location, network :: Network }
  deriving (Show, Generic, FromJSON)

main :: IO ()
main = do
  info <- getResponseBody <$> httpJSON "https://ip.audvy.me/api/json"
  let loc = location info
      orUnknown = fromMaybe "unknown"
  putStrLn $ "IP:       " ++ ip info ++ " (IPv" ++ show (ipVersion info) ++ ")"
  putStrLn $ "Location: " ++ orUnknown (city loc) ++ ", " ++ orUnknown (country loc)
  putStrLn $ "ISP:      " ++ orUnknown (isp (network info))
