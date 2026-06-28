structure Windchill :> WINDCHILL =
struct
  fun cToF c     = c * 9.0 / 5.0 + 32.0
  fun fToC f     = (f - 32.0) * 5.0 / 9.0
  fun kmhToMph k = k / 1.60934
  fun mphToKmh m = m * 1.60934

  fun windChillF {tF, windMph} =
    if tF > 50.0 orelse windMph < 3.0 then tF
    else
      let val v016 = Math.pow (windMph, 0.16)
      in 35.74 + 0.6215 * tF - 35.75 * v016 + 0.4275 * tF * v016 end

  fun windChillC {tC, windKmh} =
    fToC (windChillF {tF = cToF tC, windMph = kmhToMph windKmh})

  (* Rothfusz polynomial; rh is a percentage 0..100 *)
  fun heatIndexF {tF, rh} =
    if tF < 80.0 then tF
    else
      let
        val t = tF
        val r = rh
      in
        ~42.379
        + 2.04901523   * t
        + 10.14333127  * r
        - 0.22475541   * t * r
        - 0.00683783   * t * t
        - 0.05481717   * r * r
        + 0.00122874   * t * t * r
        + 0.00085282   * t * r * r
        - 0.00000199   * t * t * r * r
      end

  fun heatIndexC {tC, rh} =
    fToC (heatIndexF {tF = cToF tC, rh = rh})

  (* Canadian Humidex *)
  fun humidexC {tC, dewC} =
    let
      val dewK = dewC + 273.15
      val e    = 6.11 * Math.exp (5417.753 * (1.0 / 273.16 - 1.0 / dewK))
    in tC + 0.5555 * (e - 10.0) end

  (* Steadman apparent temperature; rh is 0..1 *)
  fun apparentTempC {tC, rh, windMs} =
    let val e = rh * 6.105 * Math.exp (17.27 * tC / (237.7 + tC))
    in tC + 0.33 * e - 0.70 * windMs - 4.0 end

  (* Magnus dew point; rh is 0..1 *)
  fun dewPointC {tC, rh} =
    let
      val a     = 17.62
      val b     = 243.12
      val alpha = Math.ln rh + a * tC / (b + tC)
    in b * alpha / (a - alpha) end
end
