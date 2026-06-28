structure Tests =
struct
  open Harness
  fun close name (e, a, eps) = check name (Real.abs (e - a) <= eps)

  fun run () =
  let
    val () = section "unit conversions"
    val () = close "cToF 0"   (32.0,  Windchill.cToF 0.0,   1.0E~9)
    val () = close "fToC 32"  (0.0,   Windchill.fToC 32.0,  1.0E~9)
    val () = close "cToF 100" (212.0, Windchill.cToF 100.0, 1.0E~9)

    val () = section "NWS wind chill"
    val wc = Windchill.windChillF {tF = 0.0, windMph = 15.0}
    val () = close "WC 0F/15mph ~-19F" (~19.0, wc, 1.5)
    val () = close "WC out of range: T > 50F" (60.0,
               Windchill.windChillF {tF = 60.0, windMph = 15.0}, 1.0E~9)
    val () = close "WC low wind: V < 3 mph" (30.0,
               Windchill.windChillF {tF = 30.0, windMph = 2.0}, 1.0E~9)

    val () = section "NOAA heat index"
    val hi = Windchill.heatIndexF {tF = 90.0, rh = 70.0}
    val () = close "HI 90F/70%" (105.0, hi, 3.0)
    val () = close "HI below 80F returns T" (75.0,
               Windchill.heatIndexF {tF = 75.0, rh = 70.0}, 1.0E~9)

    val () = section "humidex"
    val hx = Windchill.humidexC {tC = 30.0, dewC = 25.0}
    val () = close "humidex 30C/25C dew ~42" (42.0, hx, 2.0)

    val () = section "dew point"
    val dp = Windchill.dewPointC {tC = 20.0, rh = 1.0}
    val () = close "dewPoint RH=1.0 = tC" (20.0, dp, 0.1)

  in Harness.run () end
end
