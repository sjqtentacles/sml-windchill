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
    (* the international mile is exactly 1.609344 km *)
    val () = close "mphToKmh 1"        (1.609344,   Windchill.mphToKmh 1.0,        1.0E~12)
    val () = close "mphToKmh 26.2"     (42.1648128, Windchill.mphToKmh 26.2,       1.0E~9)
    val () = close "kmhToMph 1.609344" (1.0,        Windchill.kmhToMph 1.609344,   1.0E~12)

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
    val () = close "HI 75F/70%: simple form averaged with T" (75.245,
               Windchill.heatIndexF {tF = 75.0, rh = 70.0}, 1.0E~9)
    (* expected values worked by hand from the published NWS formula *)
    fun hiF (t, r) = Windchill.heatIndexF {tF = t, rh = r}
    val () = close "HI 100F/5%: low-humidity adjustment"  (92.50, hiF (100.0, 5.0), 0.01)
    val () = close "HI 80F/100%: high-humidity adjustment" (89.29, hiF (80.0, 100.0), 0.01)
    val () = close "HI 79.9F/90%: regression below 80F"   (85.368, hiF (79.9, 90.0), 0.001)
    val () = close "HI 80F/0%: simple form averaged with T" (78.85, hiF (80.0, 0.0), 1.0E~9)
    val () = close "HI 100F/13%: no adjustment"           (95.347, hiF (100.0, 13.0), 0.001)
    val () = close "HI 112F/10%: adjustment is zero at 112F" (106.7510, hiF (112.0, 10.0), 0.001)
    val () = close "HI 113F/10%: above the band"          (107.8191, hiF (113.0, 10.0), 0.001)
    val () = close "HI 87F/90%: adjustment is zero at 87F" (109.1832, hiF (87.0, 90.0), 0.001)
    val () = close "HI 90F/70%: unadjusted value"         (105.9220, hiF (90.0, 70.0), 0.001)

    (* values published with NCL's heat_index_nws, "matches NOAA table" *)
    val () = close "HI published 104F/55%" (137.361, hiF (104.0, 55.0), 0.001)
    val () = close "HI published 100F/65%" (135.868, hiF (100.0, 65.0), 0.001)
    val () = close "HI published 92F/60%"  (104.684, hiF (92.0, 60.0), 0.001)
    val () = close "HI published 92F/90%"  (131.256, hiF (92.0, 90.0), 0.001)
    (* 105.294 there, without the NWS high-humidity term, 0.5 * 0.2 here *)
    val () = close "HI 86F/90%: published plus adjustment" (105.394, hiF (86.0, 90.0), 0.001)
    val () = close "HI published 80F/75%"  (83.5751, hiF (80.0, 75.0), 0.001)
    val () = close "HI published 80F/40%"  (79.79, hiF (80.0, 40.0), 0.001)
    val () = close "HI published 60F/90%"  (59.965, hiF (60.0, 90.0), 0.001)
    val () = close "HI published 30F/50%"  (30.0, hiF (30.0, 50.0), 1.0E~9)
    val () = close "HI 40F/50%: lowest averaged T" (38.025, hiF (40.0, 50.0), 1.0E~9)
    val () = close "HI 39.9F/50%: returns T" (39.9, hiF (39.9, 50.0), 1.0E~9)

    val () = section "humidex"
    val hx = Windchill.humidexC {tC = 30.0, dewC = 25.0}
    val () = close "humidex 30C/25C dew ~42" (42.0, hx, 2.0)

    val () = section "dew point"
    val dp = Windchill.dewPointC {tC = 20.0, rh = 1.0}
    val () = close "dewPoint RH=1.0 = tC" (20.0, dp, 0.1)

  in Harness.run () end
end
